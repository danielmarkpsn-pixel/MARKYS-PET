extends SceneTree
const Network = preload("res://scripts/network_status.gd")
const Scene = preload("res://main.tscn")
const JSON_HEADERS := ["Content-Type: application/json; charset=utf-8"]
var failures := 0

func _initialize() -> void: call_deferred("run")
func check(ok: bool, msg: String) -> void:
	if ok: print("PASS: "+msg)
	else: failures+=1; printerr("FAIL: "+msg)

func classify(body: String, code:=200, result:=HTTPRequest.RESULT_SUCCESS, headers: Array=JSON_HEADERS) -> String:
	return Network.classify_response(result,code,PackedStringArray(headers),body.to_utf8_buffer())

func run() -> void:
	var ok_body := '{"service":"encantics","api_version":1,"status":"ok"}'
	check(Network.valid_base("https://example.invalid") and Network.valid_base("https://example.invalid/"),"network HTTPS configuration")
	for url in ["","http://example.invalid","https://example.invalid?secret=x","https://user@host","https://host/path","https://host:8080","https://host#x","http://127.0.0.1:1234"]:
		check(not Network.valid_base(url),"network rejects unsafe/invalid base "+url)
	check(classify(ok_body)=="online","network accepts protocol v1 status")
	check(classify(ok_body.replace('"ok"','"maintenance"'))=="maintenance","network maintenance distinct from offline")
	check(classify(ok_body.replace(':1,',':2,'))=="incompatible","network detects incompatible protocol")
	for content in ["{}", "[]", "null", "{}", '{"service":"other","api_version":1,"status":"ok"}',ok_body.replace(':1,',':true,'),ok_body.replace(':1,',':"1",'),ok_body.replace('"ok"','"other"'),"x".repeat(4097)]:
		check(classify(content)=="unavailable","network rejects invalid or excessive reply")
	check(classify(ok_body,503)=="unavailable","network HTTP service error")
	check(classify(ok_body,302)=="unavailable","network refuses redirect")
	check(classify(ok_body,200,HTTPRequest.RESULT_TIMEOUT)=="offline","network timeout fallback")
	check(classify(ok_body,200,HTTPRequest.RESULT_SUCCESS,["Content-Type: text/html"])=="unavailable","network rejects captive portal HTML")
	var net=Network.new()
	root.add_child(net)
	check(net.request.timeout==5.0 and net.request.body_size_limit==4096 and net.request.max_redirects==0,"bounded nonredirecting HTTP client")
	net.base_url=""
	check(not net.check_connection() and net.state=="unconfigured","unconfigured network does not contact any endpoint")
	# Real loopback HTTP request, never sends player details.
	var server:=TCPServer.new()
	var listen_result:=server.listen(0,"127.0.0.1")
	check(listen_result==OK,"network local fixture started")
	if listen_result==OK:
		net.base_url="http://127.0.0.1:"+str(server.get_local_port())
		check(net.check_connection(true) and net.state=="checking" and not net.check_connection(true),"single asynchronous GET")
		var deadline:=Time.get_ticks_msec()+4500
		var peer:StreamPeerTCP
		var incoming:=""
		while Time.get_ticks_msec()<deadline and net.state=="checking":
			if peer==null and server.is_connection_available(): peer=server.take_connection()
			if peer!=null:
				peer.poll()
				if peer.get_available_bytes()>0:
					incoming+=peer.get_utf8_string(peer.get_available_bytes())
				if incoming.contains("\r\n\r\n"):
					check(incoming.begins_with("GET /v1/status HTTP/1.1\r\n") and not incoming.contains("Authorization:") and not incoming.contains("Cookie:"),"status only; no account/player credentials")
					var response:="HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: "+str(ok_body.to_utf8_buffer().size())+"\r\nConnection: close\r\n\r\n"+ok_body
					peer.put_data(response.to_utf8_buffer())
					await create_timer(.05).timeout
					peer.disconnect_from_host()
					break
			await create_timer(.01).timeout
		while Time.get_ticks_msec()<deadline and net.state=="checking":
			await create_timer(.01).timeout
		check(net.state=="online","real local HTTP transport received status")
		check(net.check_connection(true),"network manual retry")
		net.cancel()
		check(net.state=="idle","cancelling pending check resets to idle")
		server.stop()
	net.queue_free()
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics-network-test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	root.add_child(ui)
	ui.parent_unlocked=true
	ui.pet.start(1,"Teste Rede",ui.now())
	ui.screen="settings"
	ui.redraw()
	var old_coins:int=ui.pet.coins
	var old_needs:Array=ui.pet.needs.duplicate()
	ui.open_network()
	check(ui.screen=="network" and ui.network.base_url==str(ProjectSettings.get_setting(Network.CONFIG_KEY)) and ui.network.state=="idle","configured network available without automatic HTTP request")
	check(Network.valid_base(ui.network.base_url),"configured network uses a valid HTTPS base")
	ui.network.base_url=""
	ui.open_network()
	check(ui.screen=="network" and ui.network.state=="unconfigured","unconfigured network remains available in settings")
	ui.network.set_state("offline")
	check(ui.pet.coins==old_coins and ui.pet.needs==old_needs,"offline status cannot alter pet")
	ui.home()
	check(ui.screen=="house" and ui.pet.born,"offline return to care")
	ui.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	print("Network failures: ",failures)
	quit(1 if failures else 0)
