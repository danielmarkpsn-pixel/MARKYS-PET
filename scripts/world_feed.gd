extends Node

# Public read-only feed. No Pet reference, credentials, save or player details.
const Network=preload("res://scripts/network_status.gd")
const MAX_BODY:=4096
const FRESH_MS:=300000
const MAX_ITEMS:=2
const REWARDS:Dictionary={"welcome":25,"arcade10":40}
signal changed
var base_url:=""
var state:="idle"
var request:HTTPRequest
var news:Array=[]
var events:Array=[]
var server_time:=0
var received_ms:=-1
var has_snapshot:=false

func _ready() -> void:
	base_url=str(ProjectSettings.get_setting(Network.CONFIG_KEY,"")).strip_edges()
	request=HTTPRequest.new()
	request.timeout=Network.TIMEOUT
	request.max_redirects=0
	request.body_size_limit=MAX_BODY
	request.use_threads=true
	add_child(request)
	request.request_completed.connect(_completed)
	if not Network.valid_base(base_url): state="unconfigured"

func set_state(value:String) -> void:
	state=value
	changed.emit()

func fetch_feed(test_mode:=false) -> bool:
	if state=="checking" or not is_instance_valid(request): return false
	received_ms=-1
	if not Network.valid_base(base_url,test_mode):
		set_state("unconfigured")
		return false
	set_state("checking")
	var error:=request.request(base_url.trim_suffix("/")+"/v1/world",PackedStringArray(["Accept: application/json"]),HTTPClient.METHOD_GET)
	if error!=OK:
		set_state("offline")
		return false
	return true

func invalidate() -> void:
	if state=="checking" and is_instance_valid(request): request.cancel_request()
	received_ms=-1
	if state in ["checking","online"]: set_state("stale" if has_snapshot else "idle")

func fresh() -> bool:
	return state=="online" and received_ms>=0 and Time.get_ticks_msec()-received_ms<FRESH_MS

func current_time() -> int:
	if received_ms<0: return server_time
	return server_time+int(maxi(0,Time.get_ticks_msec()-received_ms)/1000.0)

func event_open(event:Dictionary) -> bool:
	return fresh() and current_time()>=int(event.get("starts_at",0)) and current_time()<int(event.get("ends_at",0))

func reward_event(id:String) -> Dictionary:
	for event in events:
		if event.id==id and event_open(event) and REWARDS.has(event.reward): return event.duplicate()
	return {}

static func valid_id(value:Variant) -> bool:
	if not value is String or value.length()<1 or value.length()>48: return false
	var regex:=RegEx.new()
	regex.compile("^[a-z0-9][a-z0-9-]*$")
	return regex.search(value)!=null

static func text_ok(value:Variant, limit:int) -> bool:
	if not value is String or value.is_empty() or value.length()>limit: return false
	for i in range(value.length()):
		if value.unicode_at(i)<32 or value.unicode_at(i)==127: return false
	return true

static func epoch_ok(value:Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value)==floorf(float(value)) and float(value)>=1577836800.0 and float(value)<=4102444800.0

static func numeric_eq(value:Variant, expected:int) -> bool:
	return (value is int or value is float) and value==expected

static func parse_feed(result:int, code:int, headers:PackedStringArray, body:PackedByteArray) -> Dictionary:
	var bad:={"state":"unavailable"}
	if result!=HTTPRequest.RESULT_SUCCESS: return {"state":"offline"}
	if code!=200 or body.size()>MAX_BODY: return bad
	var content_type:=false
	for header in headers:
		if header.to_lower().begins_with("content-type:"):
			content_type=header.substr(13).strip_edges().split(";")[0].strip_edges().to_lower()=="application/json"
	if not content_type: return bad
	var data:Variant=JSON.parse_string(body.get_string_from_utf8())
	if not data is Dictionary or data.get("service")!="encantics": return bad
	if not numeric_eq(data.get("api_version"),1) or not numeric_eq(data.get("feed_version"),1): return {"state":"incompatible"}
	if not epoch_ok(data.get("server_time")): return bad
	if data.get("status")=="maintenance": return {"state":"maintenance"}
	if data.get("status")!="ok": return bad
	var raw_news:Variant=data.get("news")
	var raw_events:Variant=data.get("events")
	if not raw_news is Array or not raw_events is Array or raw_news.size()>MAX_ITEMS or raw_events.size()>MAX_ITEMS: return bad
	var clean_news:Array=[]
	var clean_events:Array=[]
	var ids:Dictionary={}
	for item in raw_news:
		if not item is Dictionary or not valid_id(item.get("id")) or ids.has(item.id) or not text_ok(item.get("title"),56) or not text_ok(item.get("body"),150) or not epoch_ok(item.get("published_at")) or item.published_at>data.server_time: return bad
		ids[item.id]=true
		clean_news.append({"id":item.id,"title":item.title,"body":item.body,"published_at":int(item.published_at)})
	ids.clear()
	for item in raw_events:
		if not item is Dictionary or not valid_id(item.get("id")) or ids.has(item.id) or not text_ok(item.get("title"),56) or not text_ok(item.get("body"),150) or not epoch_ok(item.get("starts_at")) or not epoch_ok(item.get("ends_at")) or item.ends_at<=item.starts_at or item.ends_at-item.starts_at>366*86400 or item.ends_at<=data.server_time or not valid_id(item.get("reward")): return bad
		ids[item.id]=true
		# Only known local templates can be paid. Unknown ones are display-only.
		clean_events.append({"id":item.id,"title":item.title,"body":item.body,"starts_at":int(item.starts_at),"ends_at":int(item.ends_at),"reward":item.reward})
	return {"state":"online","news":clean_news,"events":clean_events,"server_time":int(data.server_time)}

func _completed(result:int, code:int, headers:PackedStringArray, body:PackedByteArray) -> void:
	if state!="checking": return
	var parsed:=parse_feed(result,code,headers,body)
	if parsed.state=="online":
		news=parsed.news
		events=parsed.events
		server_time=parsed.server_time
		received_ms=Time.get_ticks_msec()
		has_snapshot=true
	else:
		received_ms=-1
		if parsed.state=="maintenance":
			news=[]
			events=[]
			has_snapshot=false
	set_state(parsed.state)
