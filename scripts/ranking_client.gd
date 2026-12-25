extends Node
# Future competitive transport. No production calls while RELEASED is false.
const RELEASED:=false
const Account=preload("res://scripts/account_client.gd")
const Practice=preload("res://scripts/rank_practice.gd")
const Archive=preload("res://scripts/cloud_archive.gd")
const GAMES=Practice.GAMES
const MAX_RESPONSE:=8192
signal changed
var account
var http:HTTPRequest
var base_url:=Account.HOST
var state:="development"
var available:=false
var operation:=""
var wanted_game:=""
var request_session:=""
var bound_session:=""
var match_id:=""
var match_view:Dictionary={}
var entries:Array=[]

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

func clear_match()->void:
	bound_session=""
	match_id=""
	match_view={}

func suspend()->void:
	if is_instance_valid(http): http.cancel_request()
	available=false
	operation=""
	request_session=""
	wanted_game=""
	clear_match()
	entries=[]
	state="development" if not RELEASED else "idle"

func set_state(next:String)->void:
	state=next
	changed.emit()

func begin(op:String,path:String,method:int,payload:Dictionary,private_request:bool,test_mode:bool,game:String="")->bool:
	if operation!="" or not is_instance_valid(http): return false
	if not gate(test_mode):
		suspend()
		set_state("development")
		return false
	if op!="status" and not available: return false
	var session:=marker() if private_request else ""
	if private_request and session.is_empty():
		clear_match()
		set_state("sign_in")
		return false
	var headers:=PackedStringArray(["Accept: application/json"])
	if private_request: headers.append("Authorization: Bearer "+account.session_token)
	var raw:=""
	if method==HTTPClient.METHOD_POST:
		headers.append("Content-Type: application/json")
		raw=JSON.stringify(payload)
	operation=op
	wanted_game=game
	request_session=session
	if http.request(base_url+"/v1/rank/"+path,headers,method,raw)!=OK:
		operation=""
		clear_match()
		set_state("offline")
		return false
	set_state("checking")
	return true

func check_status(test_mode:=false)->bool:
	return begin("status","status",HTTPClient.METHOD_GET,{},false,test_mode)

func board(game:String,test_mode:=false)->bool:
	if not game in GAMES: return false
	return begin("board","board?game="+game,HTTPClient.METHOD_GET,{},false,test_mode,game)

func resume(test_mode:=false)->bool:
	return begin("match","match",HTTPClient.METHOD_GET,{},true,test_mode)

func start(game:String,confirmed:bool,test_mode:=false)->bool:
	if not confirmed or not game in GAMES: return false
	return begin("start","start",HTTPClient.METHOD_POST,{"game":game,"publish":true},true,test_mode,game)

func act(choice:int,test_mode:=false)->bool:
	if match_view.get("status")!="playing" or bound_session.is_empty() or bound_session!=marker(): return false
	var game:String=match_view.game
	var limit:int=9 if game=="stars" else 12 if game=="memory" else 25
	if choice<0 or choice>=limit: return false
	return begin("act","act",HTTPClient.METHOD_POST,{"match_id":match_id,"step":int(match_view.step),"choice":choice},true,test_mode,game)

func cancel(test_mode:=false)->bool:
	if match_view.get("status")!="playing" or bound_session.is_empty() or bound_session!=marker(): return false
	return begin("cancel","cancel",HTTPClient.METHOD_POST,{"match_id":match_id,"step":int(match_view.step)},true,test_mode,match_view.game)

static func integer(v:Variant,lo:int,hi:int)->bool:
	return Archive.numeric(v) and v>=lo and v<=hi and floorf(float(v))==float(v)

static func index_list(v:Variant,max_size:int)->bool:
	if not v is Array or v.size()>max_size: return false
	var seen:Array=[]
	for i in v:
		if not integer(i,0,11) or i in seen: return false
		seen.append(i)
	return true

static func valid_match(m:Variant)->bool:
	if not m is Dictionary or not m.get("game") in GAMES: return false
	var game:String=m.game
	var expected:=["game","score","step","max_turns","status","remaining_ms"]
	expected.append_array(["target"] if game=="stars" else ["cards","open","matched"] if game=="memory" else ["board"])
	if m.size()!=expected.size(): return false
	for key in expected:
		if not m.has(key): return false
	if not integer(m.get("score"),0,20) or not integer(m.get("step"),0,Practice.TURNS[game]) or not integer(m.get("max_turns"),Practice.TURNS[game],Practice.TURNS[game]): return false
	if not m.get("status") in ["playing","finished","expired","cancelled"] or not integer(m.get("remaining_ms"),0,Practice.TTL[game]): return false
	if m.status!="playing" and m.remaining_ms!=0: return false
	if m.status=="playing" and (m.remaining_ms<=0 or m.score>=20 or m.step>=m.max_turns): return false
	if m.status=="finished" and m.score<20 and m.step<m.max_turns: return false
	match game:
		"stars": return integer(m.get("target"),0,8) if m.status=="playing" else m.get("target")==-1
		"runes":
			if not m.get("board") is Array or m.board.size()!=25: return false
			for v in m.board:
				if not integer(v,0,4): return false
		"memory":
			if not m.get("cards") is Array or m.cards.size()!=12 or not index_list(m.get("open"),2) or not index_list(m.get("matched"),12) or m.matched.size()%2!=0: return false
			for i in range(12):
				if i in m.open and i in m.matched: return false
				if not integer(m.cards[i],0 if i in m.open or i in m.matched else -1,5 if i in m.open or i in m.matched else -1): return false
	return true

static func parse_response(op:String,game:String,result:int,code:int,headers:PackedStringArray,body:PackedByteArray)->Dictionary:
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
		return {"state":{401:"sign_in",409:"conflict",429:"rate_limited",503:"disabled"}.get(code,"invalid_reply")}
	if value.get("service")!="encantics" or not integer(value.get("rank_version"),1,1) or value.get("season")!="pilot-01": return bad
	if op=="status":
		if not value.get("available") is bool or value.get("games")!=GAMES: return bad
		return {"state":"ready" if value.available else "disabled"}
	if op=="board":
		if value.get("game")!=game or not value.get("entries") is Array or value.entries.size()>20: return bad
		var last:=21
		var place:=0
		var tags:Array=[]
		for i in range(value.entries.size()):
			var e:Variant=value.entries[i]
			if not e is Dictionary or e.size()!=3 or not integer(e.get("score"),1,20) or e.score>last or not e.get("tag") is String: return bad
			if not e.tag.begins_with("Guardião-") or not Account.hex_ok(e.tag.substr(9),16) or e.tag in tags: return bad
			if e.score!=last: place=i+1
			if not integer(e.get("position"),place,place): return bad
			last=int(e.score)
			tags.append(e.tag)
		return {"state":"board","entries":value.entries}
	if op=="match" and value.has("match_id") and value.has("match") and value.match_id==null and value.match==null: return {"state":"empty"}
	if not Account.hex_ok(value.get("match_id"),32) or not valid_match(value.get("match")): return bad
	if game!="" and value.match.game!=game: return bad
	return {"state":"match","match_id":value.match_id,"match":value.match}

func _completed(result:int,code:int,headers:PackedStringArray,body:PackedByteArray)->void:
	if operation=="": return
	var op:=operation
	operation=""
	var session:=request_session
	request_session=""
	if op not in ["status","board"] and (session.is_empty() or session!=marker()):
		clear_match()
		set_state("sign_in")
		return
	var parsed:=parse_response(op,wanted_game,result,code,headers,body)
	if parsed.state=="match" and op in ["act","cancel"] and parsed.match_id!=match_id: parsed={"state":"invalid_reply"}
	if op=="status": available=parsed.state=="ready"
	if op=="board": entries=parsed.get("entries",[])
	elif parsed.state=="match":
		match_id=parsed.match_id
		match_view=parsed.match
		bound_session=session
	else: clear_match()
	if parsed.state=="disabled": available=false
	set_state(parsed.state)
