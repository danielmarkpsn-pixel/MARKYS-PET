extends Node
# Two independent release gates: hard-off in client AND default-off in Worker.
const RELEASED:=false
const Account=preload("res://scripts/account_client.gd")
const Archive=preload("res://scripts/cloud_archive.gd")
const MAX_RESPONSE:=2*Archive.MAX_BYTES+2048
const ROOT:=Archive.PROFILE_ROOT
signal changed
var http:HTTPRequest
var account
var base_url:=Account.HOST
var state:="development"
var available:=false
var operation:=""
var revision:=-1
var updated_at:=0
var remote_json:=""
var remote_digest:=""
var sent_digest:=""
var request_session:=""
var bound_session:=""

func _ready()->void:
	http=HTTPRequest.new()
	http.timeout=10
	http.body_size_limit=MAX_RESPONSE
	http.max_redirects=0
	http.use_threads=true
	add_child(http)
	http.request_completed.connect(_completed)

func gate(test_mode:bool)->bool:
	if base_url==Account.HOST: return RELEASED
	return test_mode and base_url.begins_with("http://127.0.0.1:") and Account.Network.valid_base(base_url,true)

func valid_session()->bool:
	return is_instance_valid(account) and account.active() and Account.hex_ok(account.account_id,32)

func session_marker()->String:
	return account.session_token.sha256_text() if valid_session() else ""

func set_state(value:String)->void:
	state=value
	changed.emit()

func clear_snapshot()->void:
	revision=-1
	updated_at=0
	remote_json=""
	remote_digest=""
	sent_digest=""
	bound_session=""

func suspend()->void:
	if is_instance_valid(http): http.cancel_request()
	operation=""
	request_session=""
	available=false
	clear_snapshot()
	state="development" if not RELEASED else "idle"

func begin(op:String,method:int,body:String,test_mode:bool)->bool:
	if operation!="" or not is_instance_valid(http): return false
	if not gate(test_mode):
		suspend()
		set_state("development")
		return false
	if op!="status" and (not available or not valid_session()):
		clear_snapshot()
		set_state("sign_in" if not valid_session() else "disabled")
		return false
	var headers:=PackedStringArray(["Accept: application/json"])
	request_session=session_marker() if op!="status" else ""
	if op!="status": headers.append("Authorization: Bearer "+account.session_token)
	if body!="": headers.append("Content-Type: application/json")
	operation=op
	state="checking"
	var path:="status" if op=="status" else "backup"
	var error:=http.request(base_url+"/v1/cloud/"+path,headers,method,body)
	if error!=OK:
		operation=""
		request_session=""
		clear_snapshot()
		set_state("offline")
		return false
	changed.emit()
	return true

func check_status(test_mode:=false)->bool:
	return begin("status",HTTPClient.METHOD_GET,"",test_mode)

func fetch_backup(test_mode:=false)->bool:
	if operation!="": return false
	clear_snapshot()
	return begin("get",HTTPClient.METHOD_GET,"",test_mode)

func upload(raw:String,confirmed:bool,test_mode:=false)->bool:
	if operation!="" or not confirmed or revision<0 or not valid_session() or bound_session!=session_marker(): return false
	if Archive.parse_archive(raw).is_empty():
		set_state("invalid_archive")
		return false
	sent_digest=raw.sha256_text()
	# A known remote copy is tied to the session that fetched it; no automatic retry.
	return begin("put",HTTPClient.METHOD_PUT,JSON.stringify({"expected_revision":revision,"archive_json":raw}),test_mode)

func prepare_restore(confirmed:bool,root_dir:String=ROOT,test_mode:=false)->Dictionary:
	if not gate(test_mode) or not confirmed or not valid_session() or bound_session!=session_marker() or revision<1 or remote_json.is_empty(): return {}
	if remote_json.sha256_text()!=remote_digest: return {}
	return Archive.stage_restore(remote_json,root_dir,Time.get_unix_time_from_system())

func confirm_activation(stage:Dictionary,confirmed:bool,pointer:String=Archive.PROFILE_POINTER,root_dir:String=ROOT,test_mode:=false)->bool:
	# After future explicit confirmation, the next launch loads the restored
	# profile. During development even this path is unavailable outside tests.
	if not gate(test_mode) or not confirmed or not valid_session() or bound_session!=session_marker() or revision<1 or remote_json.is_empty(): return false
	return Archive.activate_stage(remote_json,stage,true,pointer,root_dir)

static func integral(value:Variant,lo:int,hi:int)->bool:
	return Archive.numeric(value) and value>=lo and value<=hi and float(value)==floorf(float(value))

static func parse_response(op:String,result:int,code:int,headers:PackedStringArray,body:PackedByteArray)->Dictionary:
	var bad:={"state":"invalid_reply"}
	if result!=HTTPRequest.RESULT_SUCCESS: return {"state":"offline"}
	if body.size()>MAX_RESPONSE: return bad
	var json_type:=false
	for header in headers:
		if header.to_lower().begins_with("content-type:"):
			json_type=header.substr(13).strip_edges().split(";")[0].strip_edges().to_lower()=="application/json"
	if not json_type: return bad
	var data:Variant=JSON.parse_string(body.get_string_from_utf8())
	if not data is Dictionary: return bad
	if code==401: return {"state":"sign_in"}
	if code==429: return {"state":"rate_limited"}
	if code==503: return {"state":"disabled"}
	if code==400 and data.get("error")=="invalid_archive": return {"state":"invalid_archive"}
	if code!=200 and code!=409: return bad
	if data.get("service")!="encantics" or not integral(data.get("cloud_version"),1,1): return bad
	if op=="status":
		if code!=200 or not data.get("available") is bool: return bad
		return {"state":"ready" if data.available else "disabled"}
	if not integral(data.get("revision"),0,2147483647) or not integral(data.get("updated_at"),0,4102444800): return bad
	var rev:=int(data.revision)
	var timestamp:=int(data.updated_at)
	if rev==0:
		if timestamp!=0 or data.get("digest")!=null: return bad
	else:
		if timestamp<=0 or not Account.hex_ok(data.get("digest"),64): return bad
	if code==409:
		return {"state":"conflict"} if op=="put" and data.get("error")=="revision_conflict" else bad
	if op=="get":
		if rev==0: return {"state":"empty","revision":0,"updated_at":0} if data.has("archive_json") and data.archive_json==null else bad
		if not data.get("archive_json") is String or data.archive_json.sha256_text()!=data.digest or Archive.parse_archive(data.archive_json).is_empty(): return bad
		return {"state":"downloaded","revision":rev,"updated_at":timestamp,"digest":data.digest,"archive":data.archive_json}
	if op=="put" and rev>0 and Account.hex_ok(data.get("request_digest"),64):
		return {"state":"uploaded","revision":rev,"updated_at":timestamp,"digest":data.digest,"request_digest":data.request_digest}
	return bad

func _completed(result:int,code:int,headers:PackedStringArray,body:PackedByteArray)->void:
	if operation=="": return
	var op:=operation
	operation=""
	var marker:=request_session
	request_session=""
	if op!="status" and (marker=="" or marker!=session_marker()):
		clear_snapshot()
		set_state("sign_in")
		return
	var parsed:=parse_response(op,result,code,headers,body)
	var next:String=parsed.state
	if op=="status":
		available=next=="ready"
		clear_snapshot()
	elif next in ["empty","downloaded"]:
		revision=parsed.revision
		updated_at=parsed.updated_at
		remote_digest=parsed.get("digest","")
		remote_json=parsed.get("archive","")
		bound_session=marker
	elif next=="uploaded":
		if parsed.request_digest!=sent_digest or parsed.revision<revision:
			clear_snapshot()
			next="invalid_reply"
		else:
			revision=parsed.revision
			updated_at=parsed.updated_at
			remote_digest=parsed.digest
			remote_json=""
			sent_digest=""
			bound_session=marker
	else:
		clear_snapshot()
		if next=="disabled": available=false
	set_state(next)
