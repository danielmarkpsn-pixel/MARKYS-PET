extends SceneTree
const Account=preload("res://scripts/account_client.gd")
const Scene=preload("res://main.tscn")
const HEADERS=["Content-Type: application/json; charset=utf-8"]
const ID="0123456789abcdef0123456789abcdef"
const TOKEN="0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
const PATH="user://encantics-account-test.json"
var failures:=0

func _initialize() -> void: call_deferred("run")
func check(ok:bool,msg:String) -> void:
	if ok: print("PASS: "+msg)
	else: failures+=1; printerr("FAIL: "+msg)

func parse(op:String,data:Variant,code:=200,result:=HTTPRequest.RESULT_SUCCESS,headers:Array=HEADERS) -> Dictionary:
	return Account.parse_response(op,result,code,PackedStringArray(headers),JSON.stringify(data).to_utf8_buffer())

func fixture() -> Dictionary:
	return {"service":"encantics","account_version":1,"account_id":ID,"session_token":TOKEN,"expires_in":1800}

func run() -> void:
	var data={"service":"encantics","api_version":1,"account_version":1,"available":true}
	check(parse("status",data).state=="ready","account feature explicitly available")
	data.available=false
	check(parse("status",data).state=="disabled","account pilot disabled")
	data.available=1
	check(parse("status",data).state=="invalid_reply","availability must be boolean")
	check(parse("login",fixture()).state=="signed_in","valid session accepted")
	for bad in [true,0,1801,1.5,"1800"]:
		var malformed:=fixture(); malformed.expires_in=bad
		check(parse("login",malformed).state=="invalid_reply","invalid expiry rejected")
	var malformed:=fixture(); malformed.session_token="invalid"
	check(parse("register",malformed).state=="invalid_reply","malformed token rejected")
	malformed=fixture(); malformed.account_id="X".repeat(32)
	check(parse("register",malformed).state=="invalid_reply","malformed id rejected")
	check(parse("login",fixture(),302).state=="invalid_reply","redirect rejected")
	check(parse("login",fixture(),200,HTTPRequest.RESULT_TIMEOUT).state=="offline","timeout handled")
	check(parse("login",fixture(),200,HTTPRequest.RESULT_SUCCESS,["content-type: text/html"]).state=="invalid_reply","captive portal rejected")
	check(Account.parse_response("status",HTTPRequest.RESULT_SUCCESS,200,PackedStringArray(HEADERS),"x".repeat(1025).to_utf8_buffer()).state=="invalid_reply","response size limit")
	check(parse("me",{"error":"invalid_session"},401).state=="bad_session","expired remote session")
	check(parse("register",{"error":"pilot_full"},409).state=="full","pilot cap shown")
	check(parse("register",{"error":"rate_limited"},429).state=="rate_limited","rate limit shown")
	var client=Account.new()
	root.add_child(client)
	check(client.request.max_redirects==0 and client.request.body_size_limit==1024 and client.request.timeout==5.0,"bounded credential transport")
	client.base_url="https://example.com"
	check(not client.check_status() and client.state=="unconfigured","untrusted domain blocked")
	client.available=true
	check(client.generate_code() and Account.code_ok(client.pending_code),"generated 256-bit secret")
	var previous:String=client.pending_code
	check(client.generate_code() and Account.code_ok(client.pending_code) and previous!=client.pending_code,"separate random recovery code")
	check(not client.login("ECA1-invalid") and client.state=="bad_code","invalid key rejected before network")
	# Loopback is explicit and never reaches the production service.
	var server:=TCPServer.new()
	check(server.listen(0,"127.0.0.1")==OK,"loopback fixture ready")
	client.base_url="http://127.0.0.1:"+str(server.get_local_port())
	check(not client.valid_host(false) and client.valid_host(true),"loopback restricted to test flag")
	var key:String=client.pending_code
	check(client.register(true) and not client.register(true),"only one request at a time")
	var deadline:=Time.get_ticks_msec()+4500
	var peer:StreamPeerTCP
	var incoming:=""
	var body:=JSON.stringify(fixture())
	while Time.get_ticks_msec()<deadline and client.operation!="":
		if peer==null and server.is_connection_available(): peer=server.take_connection()
		if peer!=null:
			peer.poll()
			if peer.get_available_bytes()>0: incoming+=peer.get_utf8_string(peer.get_available_bytes())
			if incoming.contains("\r\n\r\n"+JSON.stringify({"recovery_code":key})):
				check(incoming.begins_with("POST /v1/account/register HTTP/1.1\r\n") and not incoming.split("\r\n")[0].contains(key) and not incoming.to_lower().contains("authorization:"),"registration sends only recovery credential in body")
				peer.put_data(("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: "+str(body.to_utf8_buffer().size())+"\r\nConnection: close\r\n\r\n"+body).to_utf8_buffer())
				await create_timer(.05).timeout
				peer.disconnect_from_host()
				break
		await create_timer(.01).timeout
	while Time.get_ticks_msec()<deadline and client.operation!="": await create_timer(.01).timeout
	check(client.active() and client.account_id==ID and client.pending_code=="","transport signs in and clears recovery key")
	client.session_until=Time.get_ticks_msec()-1
	check(not client.active() and not client.verify(true) and client.session_token=="","expired local session cleared")
	client.operation="login"
	client._completed(HTTPRequest.RESULT_SUCCESS,200,PackedStringArray(HEADERS),body.to_utf8_buffer())
	client.suspend()
	check(not client.active() and client.account_id=="" and client.session_token=="" and client.pending_code=="","suspending purges session and recovery code")
	server.stop()
	client.queue_free()
	# Test the real menu without public network or a player's save.
	var app=Scene.instantiate()
	app.pet.save_path=PATH
	root.add_child(app)
	app.account.base_url=""
	app.screen="account"
	app.account.available=true
	app.account.state="ready"
	app.redraw()
	app.begin_account()
	check(app.account_mode=="create" and Account.code_ok(app.account.pending_code),"account creation screen")
	app.account_cancel_form()
	check(app.account.pending_code=="" and app.account_mode=="menu","cancel clears secret")
	app.account.operation="login"
	app.account._completed(HTTPRequest.RESULT_SUCCESS,200,PackedStringArray(HEADERS),body.to_utf8_buffer())
	check(app.account.active(),"account session displayed in real menu")
	app.pet.start(0,"Draco Teste",Time.get_unix_time_from_system())
	app.pet.save()
	var saved:=FileAccess.get_file_as_string(PATH)
	check(saved!="" and not saved.contains(TOKEN) and not saved.contains(key) and not saved.contains(ID),"pet save excludes online credentials and identity")
	app.account.suspend()
	check(app.pet.pet_name=="Draco Teste","session teardown preserves local pet")
	app.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	print("ACCOUNT CLIENT TESTS: ",failures," failures")
	quit(1 if failures else 0)
