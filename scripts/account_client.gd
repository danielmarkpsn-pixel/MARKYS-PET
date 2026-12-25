extends Node

# No reference to PetState or disk. Recovery key and session are memory-only.
const Network=preload("res://scripts/network_status.gd")
const HOST:="https://encantics-api.danielmarkpsn.workers.dev"
const SESSION_MAX:=1800
const HEADERS:=["Accept: application/json"]
signal changed
var request:HTTPRequest
var base_url:=""
var state:="idle"
var operation:=""
var available:=false
var pending_code:=""
var account_id:=""
var session_token:=""
var session_until:=-1

func _ready() -> void:
	base_url=str(ProjectSettings.get_setting(Network.CONFIG_KEY,"")).trim_suffix("/")
	request=HTTPRequest.new()
	request.timeout=Network.TIMEOUT
	request.body_size_limit=1024
	request.max_redirects=0
	request.use_threads=true
	add_child(request)
	request.request_completed.connect(_completed)

static func hex_ok(value:Variant, length:int) -> bool:
	if not value is String or value.length()!=length: return false
	for c in value:
		if not c in "0123456789abcdef": return false
	return true

static func code_ok(value:Variant) -> bool:
	return value is String and value.begins_with("ECA1-") and hex_ok(value.substr(5),64)

func active() -> bool:
	return hex_ok(session_token,64) and session_until>Time.get_ticks_msec()

func forget_session() -> void:
	session_token=""
	account_id=""
	session_until=-1

func generate_code() -> bool:
	if not available or operation!="" or active(): return false
	var bytes:=Crypto.new().generate_random_bytes(32)
	if bytes.size()!=32: return false
	pending_code="ECA1-"+bytes.hex_encode()
	return true

func clear_pending() -> void:
	pending_code=""

func cancel_pending() -> void:
	if operation!="" and is_instance_valid(request):
		request.cancel_request()
		operation=""
		state="signed_in" if active() else "idle"
	clear_pending()

func suspend() -> void:
	cancel_pending()
	forget_session()
	available=false
	state="idle"
	changed.emit()

func set_state(value:String) -> void:
	state=value
	changed.emit()

func valid_host(test_mode:bool) -> bool:
	# Auth is pinned to our configured production host; never send secrets to
	# arbitrary hosts selected by remote content or captive portals.
	return base_url==HOST or (test_mode and Network.valid_base(base_url,true) and base_url.begins_with("http://127.0.0.1:"))

func start_request(path:String, method:int, body:String="", bearer:String="", test_mode:=false) -> bool:
	if operation!="" or not is_instance_valid(request): return false
	if path not in ["status","register","login","me","logout","delete"]: return false
	if not valid_host(test_mode):
		set_state("unconfigured")
		return false
	if path!="status" and not available:
		set_state("disabled")
		return false
	var headers:=PackedStringArray(HEADERS)
	if body!="": headers.append("Content-Type: application/json")
	if bearer!="": headers.append("Authorization: Bearer "+bearer)
	operation=path
	state="checking"
	var error:=request.request(base_url+"/v1/account/"+path,headers,method,body)
	changed.emit()
	if error!=OK:
		operation=""
		if path=="logout": forget_session()
		set_state("logout_local" if path=="logout" else "offline")
		return false
	return true

func check_status(test_mode:=false) -> bool:
	return start_request("status",HTTPClient.METHOD_GET,"","",test_mode)

func register(test_mode:=false) -> bool:
	if not code_ok(pending_code) or active(): return false
	return start_request("register",HTTPClient.METHOD_POST,JSON.stringify({"recovery_code":pending_code}),"",test_mode)

func login(code:String,test_mode:=false) -> bool:
	if active(): return false
	var clean:=code.strip_edges()
	if not code_ok(clean):
		set_state("bad_code")
		return false
	return start_request("login",HTTPClient.METHOD_POST,JSON.stringify({"recovery_code":clean}),"",test_mode)

func verify(test_mode:=false) -> bool:
	if not active():
		forget_session()
		set_state("bad_session")
		return false
	return start_request("me",HTTPClient.METHOD_GET,"",session_token,test_mode)

func logout(test_mode:=false) -> bool:
	if operation!="": return false
	if not active() or not available:
		forget_session()
		set_state("logout_local")
		return false
	var sent:=start_request("logout",HTTPClient.METHOD_POST,"",session_token,test_mode)
	# Release local credential even if the remote request cannot complete.
	forget_session()
	if not sent: set_state("logout_local")
	return sent

func delete_account(code:String,test_mode:=false) -> bool:
	if not active():
		set_state("bad_session")
		return false
	var clean:=code.strip_edges()
	if not code_ok(clean):
		set_state("bad_code")
		return false
	return start_request("delete",HTTPClient.METHOD_POST,JSON.stringify({"recovery_code":clean}),session_token,test_mode)

static func integer_is(value:Variant,target:int) -> bool:
	return (value is int or value is float) and value==target

static func valid_expiry(value:Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value)==floorf(float(value)) and value>0 and value<=SESSION_MAX

static func parse_response(op:String,result:int,code:int,headers:PackedStringArray,body:PackedByteArray) -> Dictionary:
	var bad:={"state":"invalid_reply"}
	if result!=HTTPRequest.RESULT_SUCCESS: return {"state":"offline"}
	if body.size()>1024: return bad
	var json_type:=false
	for header in headers:
		if header.to_lower().begins_with("content-type:"):
			json_type=header.substr(13).strip_edges().split(";")[0].strip_edges().to_lower()=="application/json"
	if not json_type: return bad
	var data:Variant=JSON.parse_string(body.get_string_from_utf8())
	if not data is Dictionary: return bad
	if code!=200:
		match code:
			400: return {"state":"bad_code"} if data.get("error")=="invalid_request" else bad
			401: return {"state":"bad_session" if op=="me" else "bad_code"}
			409: return {"state":"full"} if data.get("error")=="pilot_full" else bad
			429: return {"state":"rate_limited"}
			503: return {"state":"disabled"}
		return bad
	if data.get("service")!="encantics" or not integer_is(data.get("account_version"),1): return bad
	match op:
		"status":
			if not integer_is(data.get("api_version"),1) or not data.get("available") is bool: return bad
			return {"state":"ready" if data.available else "disabled"}
		"login","register":
			if not hex_ok(data.get("account_id"),32) or not hex_ok(data.get("session_token"),64) or not valid_expiry(data.get("expires_in")): return bad
			return {"state":"signed_in","id":data.account_id,"token":data.session_token,"expires":int(data.expires_in)}
		"me":
			if not hex_ok(data.get("account_id"),32) or not valid_expiry(data.get("expires_in")): return bad
			return {"state":"verified","id":data.account_id,"expires":int(data.expires_in)}
		"logout":
			if data.get("status")=="logged_out": return {"state":"logged_out"}
		"delete":
			if data.get("status")=="deleted": return {"state":"deleted"}
	return bad

func _completed(result:int,code:int,headers:PackedStringArray,body:PackedByteArray) -> void:
	if operation=="": return
	var op:=operation
	operation=""
	var reply:=parse_response(op,result,code,headers,body)
	var next:String=reply.state
	if op=="status": available=next=="ready"
	if next=="disabled": available=false
	if next=="signed_in":
		account_id=reply.id
		session_token=reply.token
		session_until=Time.get_ticks_msec()+int(reply.expires)*1000
		clear_pending()
	elif next=="verified":
		if reply.id!=account_id or not active():
			forget_session()
			next="bad_session"
		else: session_until=mini(session_until,Time.get_ticks_msec()+int(reply.expires)*1000)
	elif op=="logout":
		forget_session()
		if next!="logged_out": next="logout_local"
	elif next in ["deleted","bad_session"]:
		forget_session()
		clear_pending()
	set_state(next)
