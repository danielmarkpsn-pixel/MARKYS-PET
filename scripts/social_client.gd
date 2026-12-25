extends Node
# Future private garden client. Production stays hard-off until authorized.
const RELEASED:=false
const Account=preload("res://scripts/account_client.gd")
const Archive=preload("res://scripts/cloud_archive.gd")
const MAX_RESPONSE:=65536
const GESTURES:=["wave","heart","sparkle"]
const FRIEND_LIMIT:=20
signal changed
var account
var http:HTTPRequest
var base_url:=Account.HOST
var state:="development"
var available:=false
var operation:=""
var request_session:=""
var bound_session:=""
var wanted_id:=""
var wanted_species:=-1
var wanted_room:=-1
var snapshot:Dictionary={}
var visit_card:Dictionary={}
var invite_code:=""
var invite_until:=-1
var accepted_friend_id:=""

func _ready()->void:
	http=HTTPRequest.new()
	http.timeout=7
	http.body_size_limit=MAX_RESPONSE
	http.max_redirects=0
	http.use_threads=true
	add_child(http)
	http.request_completed.connect(_completed)

func gate(test_mode:bool)->bool:
	if base_url==Account.HOST: return RELEASED
	return test_mode and base_url.begins_with("http://127.0.0.1:") and Account.Network.valid_base(base_url,true)

func marker()->String:
	return account.session_token.sha256_text() if is_instance_valid(account) and account.active() else ""

func clear_private()->void:
	bound_session=""
	snapshot={}
	visit_card={}
	invite_code=""
	invite_until=-1
	accepted_friend_id=""

func suspend()->void:
	if is_instance_valid(http): http.cancel_request()
	operation=""
	request_session=""
	wanted_id=""
	wanted_species=-1
	wanted_room=-1
	available=false
	clear_private()
	state="development" if not RELEASED else "idle"

func _process(_delta:float)->void:
	if not bound_session.is_empty() and bound_session!=marker():
		clear_private()
		if operation=="": set_state("sign_in")
	if not invite_code.is_empty() and invite_until<=Time.get_ticks_msec():
		invite_code=""
		invite_until=-1
		changed.emit()

func set_state(next:String)->void:
	state=next
	changed.emit()

func begin(op:String,payload:Dictionary,test_mode:bool)->bool:
	if operation!="" or not is_instance_valid(http) or not op in ["status","state","profile","leave","invite","revoke","accept","visit","gesture","remove","block","unblock"]: return false
	# No production check, even when a caller passes the loopback test flag.
	if not gate(test_mode):
		suspend()
		set_state("development")
		return false
	if op!="status" and not available: return false
	var private_request:=op!="status"
	var session:=marker() if private_request else ""
	if private_request and session.is_empty():
		clear_private()
		set_state("sign_in")
		return false
	var headers:=PackedStringArray(["Accept: application/json"])
	if private_request: headers.append("Authorization: Bearer "+account.session_token)
	var method:=HTTPClient.METHOD_GET if op in ["status","state"] else HTTPClient.METHOD_POST
	var raw:=""
	if method==HTTPClient.METHOD_POST:
		headers.append("Content-Type: application/json")
		raw=JSON.stringify(payload)
	# Keep no stale snapshots or invite codes when beginning a different operation.
	clear_private()
	wanted_id=payload.get("friend_id","")
	wanted_species=int(payload.get("species",-1))
	wanted_room=int(payload.get("room",-1))
	request_session=session
	operation=op
	if http.request(base_url+"/v1/social/"+op,headers,method,raw)!=OK:
		operation=""
		request_session=""
		set_state("offline")
		return false
	set_state("checking")
	return true

func check_status(test_mode:=false)->bool:
	return begin("status",{},test_mode)

func fetch_state(test_mode:=false)->bool:
	return begin("state",{},test_mode)

func share_profile(species:int,room:int,confirmed:bool,test_mode:=false)->bool:
	if not confirmed or not integer(species,0,5) or not integer(room,0,3): return false
	return begin("profile",{"species":species,"room":room,"share":true},test_mode)

func leave(confirmed:bool,test_mode:=false)->bool:
	return confirmed and begin("leave",{"confirm":true},test_mode)

func issue_invite(confirmed:bool,test_mode:=false)->bool:
	return confirmed and begin("invite",{"confirm":true},test_mode)

func revoke_invite(confirmed:bool,test_mode:=false)->bool:
	return confirmed and begin("revoke",{"confirm":true},test_mode)

func accept_invite(code:String,confirmed:bool,test_mode:=false)->bool:
	return confirmed and valid_code(code) and begin("accept",{"invite_code":code,"confirm":true},test_mode)

func visit(friend_id:String,test_mode:=false)->bool:
	return Account.hex_ok(friend_id,32) and begin("visit",{"friend_id":friend_id},test_mode)

func gesture(friend_id:String,kind:String,test_mode:=false)->bool:
	return Account.hex_ok(friend_id,32) and kind in GESTURES and begin("gesture",{"friend_id":friend_id,"gesture":kind},test_mode)

func remove_friend(friend_id:String,confirmed:bool,test_mode:=false)->bool:
	return confirmed and Account.hex_ok(friend_id,32) and begin("remove",{"friend_id":friend_id,"confirm":true},test_mode)

func block_friend(friend_id:String,confirmed:bool,test_mode:=false)->bool:
	return confirmed and Account.hex_ok(friend_id,32) and begin("block",{"friend_id":friend_id,"confirm":true},test_mode)

func unblock(block_id:String,confirmed:bool,test_mode:=false)->bool:
	return confirmed and Account.hex_ok(block_id,32) and begin("unblock",{"block_id":block_id,"confirm":true},test_mode)

static func integer(v:Variant,lo:int,hi:int)->bool:
	return Archive.numeric(v) and v>=lo and v<=hi and floorf(float(v))==float(v)

static func exact(d:Variant,keys:Array)->bool:
	if not d is Dictionary or d.size()!=keys.size(): return false
	for key in keys:
		if not d.has(key): return false
	return true

static func valid_code(v:Variant)->bool:
	return v is String and v.begins_with("ECF1-") and Account.hex_ok(v.substr(5),32)

static func tag_ok(v:Variant)->bool:
	return v is String and v.begins_with("Guardião-") and Account.hex_ok(v.substr(9),16)

static func portrait_ok(p:Variant,friend_card:=false)->bool:
	var keys:=["tag","species","room"]
	if friend_card: keys.append_array(["friend_id","gesture"])
	if not exact(p,keys) or not tag_ok(p.tag) or not integer(p.species,0,5) or not integer(p.room,0,3): return false
	if friend_card: return Account.hex_ok(p.friend_id,32) and (p.gesture==null or p.gesture in GESTURES)
	return true

static func state_ok(d:Dictionary)->bool:
	if d.profile!=null and not portrait_ok(d.profile): return false
	if not d.friends is Array or d.friends.size()>FRIEND_LIMIT or not d.blocks is Array or d.blocks.size()>500: return false
	if d.profile==null and not d.friends.is_empty(): return false
	var ids:Array=[]
	var tags:Array=[]
	for f in d.friends:
		if not portrait_ok(f,true) or f.friend_id in ids or f.tag in tags or f.tag==d.profile.tag: return false
		ids.append(f.friend_id)
		tags.append(f.tag)
	ids=[]
	for b in d.blocks:
		if not exact(b,["block_id","tag"]) or not Account.hex_ok(b.block_id,32) or not tag_ok(b.tag) or b.block_id in ids: return false
		ids.append(b.block_id)
	return true

static func parse_response(op:String,result:int,code:int,headers:PackedStringArray,body:PackedByteArray)->Dictionary:
	var bad:={"state":"invalid_reply"}
	if result!=HTTPRequest.RESULT_SUCCESS: return {"state":"offline"}
	if body.size()>MAX_RESPONSE: return bad
	var json_type:=false
	for h in headers:
		if h.to_lower().begins_with("content-type:"): json_type=h.substr(13).strip_edges().split(";")[0].strip_edges().to_lower()=="application/json"
	if not json_type: return bad
	var value:Variant=JSON.parse_string(body.get_string_from_utf8())
	if not value is Dictionary: return bad
	if code!=200:
		return {"state":{401:"sign_in",404:"not_found",409:"unavailable",429:"rate_limited",503:"disabled"}.get(code,"invalid_reply")}
	if value.get("service")!="encantics" or not integer(value.get("social_version"),1,1): return bad
	var d:Dictionary=value.duplicate()
	d.erase("service")
	d.erase("social_version")
	match op:
		"status":
			if not exact(d,["available","friend_limit"]) or not d.available is bool or not integer(d.friend_limit,FRIEND_LIMIT,FRIEND_LIMIT): return bad
			return {"state":"ready" if d.available else "disabled"}
		"state":
			if not exact(d,["profile","friends","blocks"]) or not state_ok(d): return bad
			return {"state":"snapshot","snapshot":d}
		"profile":
			if not exact(d,["profile"]) or not portrait_ok(d.profile): return bad
			return {"state":"profile","profile":d.profile}
		"visit":
			if not exact(d,["friend"]) or not portrait_ok(d.friend,true): return bad
			return {"state":"visit","friend":d.friend}
		"invite":
			if not exact(d,["invite_code","expires_in"]) or not valid_code(d.invite_code) or not integer(d.expires_in,900,900): return bad
			return {"state":"invite","invite_code":d.invite_code,"expires_in":900}
		"accept":
			if not exact(d,["friend_id"]) or not Account.hex_ok(d.friend_id,32): return bad
			return {"state":"accepted","friend_id":d.friend_id}
		"leave","revoke","gesture","remove","block","unblock":
			if exact(d,["status"]) and d.status=="ok": return {"state":"ok"}
	return bad

func _completed(result:int,code:int,headers:PackedStringArray,body:PackedByteArray)->void:
	if operation=="": return
	var op:=operation
	operation=""
	var session:=request_session
	request_session=""
	if op!="status" and (session.is_empty() or session!=marker()):
		clear_private()
		set_state("sign_in")
		return
	var p:=parse_response(op,result,code,headers,body)
	if p.state=="visit" and p.friend.friend_id!=wanted_id: p={"state":"invalid_reply"}
	if p.state=="profile" and (p.profile.species!=wanted_species or p.profile.room!=wanted_room): p={"state":"invalid_reply"}
	clear_private()
	if op=="status": available=p.state=="ready"
	if p.state=="disabled": available=false
	if p.state=="snapshot":
		snapshot=p.snapshot
		bound_session=session
	elif p.state=="profile":
		snapshot={"profile":p.profile}
		bound_session=session
	elif p.state=="visit":
		visit_card=p.friend
		bound_session=session
	elif p.state=="invite":
		invite_code=p.invite_code
		invite_until=Time.get_ticks_msec()+900000
		bound_session=session
	elif p.state=="accepted":
		accepted_friend_id=p.friend_id
		bound_session=session
	set_state(p.state)
