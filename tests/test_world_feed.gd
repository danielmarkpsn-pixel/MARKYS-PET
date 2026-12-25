extends SceneTree
const Feed=preload("res://scripts/world_feed.gd")
const Pet=preload("res://scripts/pet_state.gd")
const Scene=preload("res://main.tscn")
const HEADERS:=["Content-Type: application/json; charset=utf-8"]
const NOW:=1798156800
const PATH:="user://encantics-world-feed-test.json"
var failures:=0

func _initialize() -> void: call_deferred("run")
func check(ok:bool,msg:String) -> void:
	if ok: print("PASS: "+msg)
	else: failures+=1; printerr("FAIL: "+msg)

func fixture() -> Dictionary:
	return {"service":"encantics","api_version":1,"feed_version":1,"status":"ok","server_time":NOW,
		"news":[{"id":"news","title":"O portal se abriu!","body":"O mundo dos Dracos tem novidades.","published_at":NOW}],
		"events":[
			{"id":"aurora-2026","title":"Festival da Aurora","body":"Presente de boas-vindas.","starts_at":NOW-60,"ends_at":NOW+600,"reward":"welcome"},
			{"id":"estrelas-2027","title":"Desafio das Estrelas","body":"Tenha um recorde de 10 pontos.","starts_at":NOW+600,"ends_at":NOW+3600,"reward":"arcade10"}]}

func parse(data:Variant, code:=200, result:=HTTPRequest.RESULT_SUCCESS, headers:Array=HEADERS) -> Dictionary:
	return Feed.parse_feed(result,code,PackedStringArray(headers),JSON.stringify(data).to_utf8_buffer())

func run() -> void:
	var data:=fixture()
	var good:=parse(data)
	check(good.state=="online" and good.events.size()==2 and good.news.size()==1 and good.server_time==NOW,"feed validated contract and bounded items")
	var invalid:=fixture(); invalid.feed_version=2
	check(parse(invalid).state=="incompatible","feed protocol version rejected")
	invalid=fixture(); invalid.api_version=true
	check(parse(invalid).state=="incompatible","feed rejects bool version")
	invalid=fixture(); invalid.status="maintenance"
	check(parse(invalid).state=="maintenance","feed maintenance is not claimable")
	invalid=fixture(); invalid.service="other"
	check(parse(invalid).state=="unavailable","feed rejects another service")
	check(parse(data,503).state=="unavailable","feed HTTP error")
	check(parse(data,302).state=="unavailable","feed disallows redirect")
	check(parse(data,200,HTTPRequest.RESULT_TIMEOUT).state=="offline","feed timeout fallback")
	check(parse(data,200,HTTPRequest.RESULT_SUCCESS,["Content-Type: text/html"]).state=="unavailable","feed rejects captive portal")
	check(Feed.parse_feed(HTTPRequest.RESULT_SUCCESS,200,PackedStringArray(HEADERS),"x".repeat(4097).to_utf8_buffer()).state=="unavailable","feed rejects oversized body")
	invalid=fixture(); invalid.news.append(invalid.news[0].duplicate()); invalid.news.append(invalid.news[0].duplicate())
	check(parse(invalid).state=="unavailable","feed rejects excess items")
	invalid=fixture(); invalid.events[1].id=invalid.events[0].id
	check(parse(invalid).state=="unavailable","feed rejects duplicate event id")
	invalid=fixture(); invalid.events[0].id="../bad"
	check(parse(invalid).state=="unavailable","feed rejects unsafe event identifiers")
	invalid=fixture(); invalid.events[0].body="x".repeat(151)
	check(parse(invalid).state=="unavailable","feed rejects long text")
	invalid=fixture(); invalid.news[0].body="bad\ntext"
	check(parse(invalid).state=="unavailable","feed rejects control characters")
	invalid=fixture(); invalid.events[0].ends_at=NOW-1
	check(parse(invalid).state=="unavailable","feed rejects ended event")
	invalid=fixture(); invalid.events[0].starts_at=NOW+.5
	check(parse(invalid).state=="unavailable","feed rejects fractional epoch")
	invalid=fixture(); invalid.news[0].published_at=NOW+1
	check(parse(invalid).state=="unavailable","feed rejects future news")
	invalid=fixture(); invalid.events[0].reward="unknown"; invalid.events[0].coins=1000000
	var unknown:=parse(invalid)
	check(unknown.state=="online" and not unknown.events[0].has("coins") and not Feed.REWARDS.has(unknown.events[0].reward),"remote reward amounts ignored; unknown types display only")
	var world=Feed.new()
	root.add_child(world)
	check(world.request.timeout==5.0 and world.request.body_size_limit==4096 and world.request.max_redirects==0,"bounded public-only HTTP client")
	world.base_url=""
	check(not world.fetch_feed() and world.state=="unconfigured","unconfigured feed never requests")
	# Actual loopback transport, no live service or personal data.
	var server:=TCPServer.new()
	check(server.listen(0,"127.0.0.1")==OK,"feed loopback fixture ready")
	world.base_url="http://127.0.0.1:"+str(server.get_local_port())
	check(world.fetch_feed(true) and not world.fetch_feed(true),"feed single in-flight request")
	var deadline:=Time.get_ticks_msec()+4500
	var peer:StreamPeerTCP
	var incoming:=""
	var body:=JSON.stringify(data)
	while Time.get_ticks_msec()<deadline and world.state=="checking":
		if peer==null and server.is_connection_available(): peer=server.take_connection()
		if peer!=null:
			peer.poll()
			if peer.get_available_bytes()>0: incoming+=peer.get_utf8_string(peer.get_available_bytes())
			if incoming.contains("\r\n\r\n"):
				check(incoming.begins_with("GET /v1/world HTTP/1.1\r\n") and not incoming.to_lower().contains("authorization:") and not incoming.to_lower().contains("cookie:"),"feed GET has no player identifiers or credentials")
				peer.put_data(("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: "+str(body.to_utf8_buffer().size())+"\r\nConnection: close\r\n\r\n"+body).to_utf8_buffer())
				await create_timer(.05).timeout
				peer.disconnect_from_host()
				break
		await create_timer(.01).timeout
	while Time.get_ticks_msec()<deadline and world.state=="checking": await create_timer(.01).timeout
	check(world.fresh() and world.news.size()==1,"real transport updates feed")
	check(not world.reward_event("aurora-2026").is_empty() and world.reward_event("estrelas-2027").is_empty(),"server window controls active versus upcoming reward")
	world.server_time=NOW+600
	check(world.reward_event("aurora-2026").is_empty() and not world.reward_event("estrelas-2027").is_empty(),"exclusive event end and next window")
	world.invalidate()
	check(not world.fresh() and world.reward_event("estrelas-2027").is_empty() and world.events.size()==2,"stale snapshot visible without rewards")
	check(world.fetch_feed(true),"manual re-fetch")
	world.invalidate()
	check(world.state=="stale" and not world.fresh(),"cancel invalidates pending request")
	server.stop()
	world.queue_free()

	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	var pet=Pet.new()
	pet.save_path=PATH
	pet.start(0,"Teste Mural",Time.get_unix_time_from_system())
	var coins:int=pet.coins
	var needs:Array=pet.needs.duplicate()
	check(not pet.claim_world_reward({"id":"fake","reward":"unknown"}),"unknown reward blocked")
	check(not pet.claim_world_reward({"id":"estrelas-2027","reward":"arcade10"}),"arcade requirement enforced")
	check(pet.claim_world_reward({"id":"aurora-2026","reward":"welcome","coins":9999}) and pet.coins==coins+25,"only fixed local reward applied")
	check(not pet.claim_world_reward({"id":"aurora-2026","reward":"welcome"}) and pet.coins==coins+25,"duplicate claim blocked")
	check(pet.needs==needs and pet.xp==0 and pet.growth_seconds==0,"reward does not change care, growth or XP")
	var saved=Pet.new(); saved.save_path=PATH
	check(saved.load_save(Time.get_unix_time_from_system()) and "aurora-2026" in saved.world_claimed and saved.coins==coins+25,"claim and coins persist together")
	check(not saved.claim_world_reward({"id":"aurora-2026","reward":"welcome"}),"reload cannot redeem twice")
	saved.records["stars"]=10
	check(saved.claim_world_reward({"id":"estrelas-2027","reward":"arcade10"}) and saved.coins==coins+65,"qualified arcade reward")
	saved.save_path="user://nonexistent-feed-test-dir/no-save.json"
	check(not saved.claim_world_reward({"id":"save-fail","reward":"welcome"}) and saved.coins==coins+65 and not "save-fail" in saved.world_claimed,"failed disk write rolls back reward and marker")
	saved.start(1,"Novo",Time.get_unix_time_from_system())
	check(saved.world_claimed.is_empty() and saved.coins==100,"new prototype profile resets local rewards")
	# Legacy v9 save without extra field still loads.
	var file:=FileAccess.open(PATH,FileAccess.READ)
	var old:Dictionary=JSON.parse_string(file.get_as_text())
	file.close()
	old.erase("world_claimed")
	file=FileAccess.open(PATH,FileAccess.WRITE); file.store_string(JSON.stringify(old)); file.close()
	var legacy=Pet.new(); legacy.save_path=PATH
	check(legacy.load_save(Time.get_unix_time_from_system()) and legacy.world_claimed.is_empty(),"legacy v9 save compatibility")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	# Real screen navigation using simulated response; no external network.
	var ui=Scene.instantiate()
	ui.pet.save_path=PATH
	root.add_child(ui)
	ui.pet.start(0,"Mural",ui.now())
	ui.world_feed.base_url=""
	ui.open_world("daily")
	check(ui.screen=="world" and ui.world_feed.state=="unconfigured","world mural available from diary")
	ui.world_feed.state="checking"
	ui.world_feed._completed(HTTPRequest.RESULT_SUCCESS,200,PackedStringArray(HEADERS),body.to_utf8_buffer())
	check(ui.world_feed.fresh() and ui.world_tab=="events","world screen renders event cards")
	var before:int=ui.pet.coins
	ui.world_claim("estrelas-2027")
	check(ui.pet.coins==before,"coming event cannot grant reward")
	ui.world_claim("aurora-2026")
	check(ui.pet.coins==before+25 and ui.world_notice.contains("25"),"active event redeem via UI")
	ui.world_claim("aurora-2026")
	check(ui.pet.coins==before+25,"UI cannot double claim")
	ui.world_tab="news"; ui.redraw()
	check(ui.screen=="world","news renders without changing pet")
	ui.world_back()
	check(ui.screen=="daily" and not ui.world_feed.fresh(),"return to diary disables stale claims")
	ui.home()
	check(ui.screen=="house" and ui.pet.born,"offline care continues")
	ui.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	print("World feed failures: ",failures)
	quit(1 if failures else 0)
