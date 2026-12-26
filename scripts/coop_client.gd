extends Node
# Separate gated transport. No live calls, economy or pet data in development.
const RELEASED:=false
const Social=preload("res://scripts/social_client.gd")
const Account=preload("res://scripts/account_client.gd")
const Practice=preload("res://scripts/coop_preview.gd")
const SEASON:="luzes-piloto"
const MAX_RESPONSE:=32768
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
var wanted_friend:=""
var wanted_mode:=""
var matches:Array=[]
var observed:Dictionary={}
var community:Dictionary={}

func _ready()->void:
	http=HTTPRequest.new()
	http.timeout=7
	http.body_size_limit=MAX_RESPONSE
	http.max_redirects=0
	http.use_threads=true
	add_child(http)
	http.request_completed.connect(_completed)

func gate(test_mode:bool)->bool:
	if base_url==Account.HOST: return RELEASED and Social.RELEASED
	return test_mode and base_url.begins_with("http://127.0.0.1:") and Account.Network.valid_base(base_url,true)

func marker()->String:
	return account.session_token.sha256_text() if is_instance_valid(account) and account.active() else ""

func clear_private()->void:
	matches=[]
	observed={}
	bound_session=""

func suspend()->void:
	if is_instance_valid(http): http.cancel_request()
	operation=""
	request_session=""
	wanted_id=""
	wanted_friend=""
	wanted_mode=""
	available=false
	clear_private()
	community={}
	state="development" if not RELEASED else "idle"

func _process(_delta:float)->void:
	if bound_session!="" and bound_session!=marker():
		clear_private()
		if operation=="": set_state("sign_in")

func set_state(next:String)->void:
	state=next
	changed.emit()

func begin(op:String,payload:Dictionary,test_mode:bool)->bool:
	if operation!="" or not is_instance_valid(http) or not op in ["status","event","state","start","accept","act","cancel"]: return false
	if not gate(test_mode):
		suspend()
		set_state("development")
		return false
	if op!="status" and not available: return false
	var private_request:=not op in ["status","event"]
	var session:=marker() if private_request else ""
	if private_request and session.is_empty():
		clear_private()
		set_state("sign_in")
		return false
	if bound_session!="" and bound_session!=marker(): clear_private()
	var headers:=PackedStringArray(["Accept: application/json"])
	if private_request: headers.append("Authorization: Bearer "+account.session_token)
	var method:=HTTPClient.METHOD_GET if op in ["status","event","state"] else HTTPClient.METHOD_POST
	var raw:=""
	if method==HTTPClient.METHOD_POST:
		headers.append("Content-Type: application/json")
		raw=JSON.stringify(payload)
	wanted_id=payload.get("match_id","")
	wanted_friend=payload.get("friend_id","")
	wanted_mode=payload.get("mode","")
	request_session=session
	operation=op
	if http.request(base_url+"/v1/coop/"+op,headers,method,raw)!=OK:
		operation=""
		request_session=""
		clear_private()
		set_state("offline")
		return false
	set_state("checking")
	return true

func check_status(test_mode:=false)->bool:
	return begin("status",{},test_mode)

func fetch_event(test_mode:=false)->bool:
	community={}
	return begin("event",{},test_mode)

func fetch_state(test_mode:=false)->bool:
	return begin("state",{},test_mode)

func start(friend_id:String,mode:String,confirmed:bool,test_mode:=false)->bool:
	return confirmed and Account.hex_ok(friend_id,32) and mode in Practice.MODES and begin("start",{"friend_id":friend_id,"mode":mode,"confirm":true},test_mode)

func select_match(match_id:String)->bool:
	if bound_session=="" or bound_session!=marker(): return false
	for m in matches:
		if m.match_id==match_id:
			observed=m.duplicate(true)
			return true
	return observed.get("match_id")==match_id

func accept(confirmed:bool,test_mode:=false)->bool:
	if not confirmed or bound_session=="" or bound_session!=marker() or observed.get("status")!="pending" or observed.get("role")!="guest": return false
	return begin("accept",{"match_id":observed.match_id,"confirm":true},test_mode)

func act(choice:int,test_mode:=false)->bool:
	if bound_session=="" or bound_session!=marker() or observed.get("turn")!="you" or observed.get("status")!="playing" or not Social.integer(choice,0,8): return false
	return begin("act",{"match_id":observed.match_id,"step":int(observed.step),"choice":choice},test_mode)

func cancel(confirmed:bool,test_mode:=false)->bool:
	if not confirmed or bound_session=="" or bound_session!=marker() or not observed.get("status") in ["pending","playing"]: return false
	return begin("cancel",{"match_id":observed.match_id,"confirm":true},test_mode)

static func puzzle_ok(p:Variant,step:int)->bool:
	if not Social.exact(p,["kind","element","board"]) or p.kind!=Practice.KINDS[step%3] or not p.board is Array or p.board.size()!=9: return false
	var counts:Dictionary={}
	for v in p.board:
		if not Social.integer(v,0,5): return false
		counts[int(v)]=counts.get(int(v),0)+1
	if p.kind=="element": return Social.integer(p.element,0,5) and counts.get(int(p.element),0)==1
	if p.element!=null: return false
	var values:=counts.values()
	values.sort()
	return values==[1,2,2,2,2] if p.kind=="solo" else values==[2,2,2,3]

static func match_ok(m:Variant)->bool:
	if not Social.exact(m,["friend_id","match_id","mode","status","role","step","your_score","friend_score","turn","puzzle","remaining_seconds","outcome"]): return false
	if not Account.hex_ok(m.friend_id,32) or not Account.hex_ok(m.match_id,32) or not m.mode in Practice.MODES or not m.status in ["pending","playing","finished","cancelled","expired"] or not m.role in ["host","guest"]: return false
	if not Social.integer(m.step,0,8) or not Social.integer(m.remaining_seconds,0,86400): return false
	var host_max:=ceili(float(m.step)/2.0)
	var guest_max:=floori(float(m.step)/2.0)
	if not Social.integer(m.your_score,0,host_max if m.role=="host" else guest_max) or not Social.integer(m.friend_score,0,guest_max if m.role=="host" else host_max): return false
	if m.status=="pending" and m.step!=0: return false
	if m.status=="finished":
		if m.step!=8: return false
		var expected:=""
		if m.mode=="expedition": expected="success" if m.your_score+m.friend_score>=6 else "try_again"
		else: expected="tie" if m.your_score==m.friend_score else "win" if m.your_score>m.friend_score else "loss"
		if m.outcome!=expected: return false
	elif m.outcome!=null or m.step>=8: return false
	if m.status in ["pending","playing"]:
		if m.remaining_seconds<=0: return false
	elif m.remaining_seconds!=0: return false
	if m.status=="playing":
		var your_turn:bool=(int(m.step)%2==0)==(m.role=="host")
		if m.turn!=("you" if your_turn else "friend"): return false
		return puzzle_ok(m.puzzle,int(m.step)) if your_turn else m.puzzle==null
	return m.turn==null and m.puzzle==null

static func parse_response(op:String,result:int,code:int,headers:PackedStringArray,body:PackedByteArray)->Dictionary:
	var bad:={"state":"invalid_reply"}
	if result!=HTTPRequest.RESULT_SUCCESS: return {"state":"offline"}
	if body.size()>MAX_RESPONSE: return bad
	var json_type:=false
	for h in headers:
		if h.to_lower().begins_with("content-type:"): json_type=h.substr(13).strip_edges().split(";")[0].strip_edges().to_lower()=="application/json"
	if not json_type: return bad
	var v:Variant=JSON.parse_string(body.get_string_from_utf8())
	if not v is Dictionary: return bad
	if code!=200: return {"state":{401:"sign_in",404:"not_found",409:"conflict",429:"rate_limited",503:"disabled"}.get(code,"invalid_reply")}
	if v.get("service")!="encantics" or not Social.integer(v.get("coop_version"),1,1) or v.get("season")!=SEASON: return bad
	var d:Dictionary=v.duplicate()
	for key in ["service","coop_version","season"]: d.erase(key)
	match op:
		"status":
			if Social.exact(d,["available","modes"]) and d.available is bool and d.modes==Practice.MODES: return {"state":"ready" if d.available else "disabled"}
		"event":
			if Social.exact(d,["event"]) and Social.exact(d.event,["id","goal","completed"]) and d.event.id=="lanternas-do-reino" and Social.integer(d.event.goal,100,100) and Social.integer(d.event.completed,0,5000): return {"state":"event","event":d.event}
		"state":
			if not Social.exact(d,["matches"]) or not d.matches is Array or d.matches.size()>40: return bad
			var ids:Array=[]
			var pairs:Array=[]
			for m in d.matches:
				if not match_ok(m) or m.match_id in ids or (m.friend_id+":"+m.mode) in pairs: return bad
				ids.append(m.match_id)
				pairs.append(m.friend_id+":"+m.mode)
			return {"state":"matches","matches":d.matches}
		"start","accept","act","cancel":
			if Social.exact(d,["match"]) and match_ok(d.match): return {"state":"match","match":d.match}
	return bad

func _completed(result:int,code:int,headers:PackedStringArray,body:PackedByteArray)->void:
	if operation=="": return
	var op:=operation
	operation=""
	var session:=request_session
	request_session=""
	if not op in ["event","status"] and (session=="" or session!=marker()):
		clear_private()
		set_state("sign_in")
		return
	var parsed:=parse_response(op,result,code,headers,body)
	if parsed.state=="match":
		if op=="start" and (parsed.match.friend_id!=wanted_friend or parsed.match.mode!=wanted_mode): parsed={"state":"invalid_reply"}
		elif op!="start" and parsed.match.match_id!=wanted_id: parsed={"state":"invalid_reply"}
	if op=="status": available=parsed.state=="ready"
	if parsed.state=="disabled":
		available=false
		clear_private()
		community={}
	if op=="event":
		community=parsed.get("event",{})
	elif parsed.state=="matches":
		clear_private()
		matches=parsed.matches
		bound_session=session
	elif parsed.state=="match":
		# The response is authoritative; stale list requires explicit refresh.
		clear_private()
		observed=parsed.match
		bound_session=session
	elif not op in ["status","event"]: clear_private()
	set_state(parsed.state)
