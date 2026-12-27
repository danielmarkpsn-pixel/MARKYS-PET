extends SceneTree
const Client=preload("res://scripts/social_client.gd")
const Preview=preload("res://scripts/social_preview.gd")
const Account=preload("res://scripts/account_client.gd")
const Scene=preload("res://main.tscn")
const PATH:="user://encantics-social-test.json"
const ID:="aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
const OTHER:="bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"
const TOKEN:="cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc"
const CODE:="ECF1-dddddddddddddddddddddddddddddddd"
const HEADERS:=["Content-Type: application/json"]
var failures:=0

func _initialize()->void: call_deferred("run")
func check(ok:bool,message:String)->void:
	if ok: print("PASS: "+message)
	else:
		failures+=1
		printerr("FAIL: "+message)

func envelope(extra:Dictionary)->Dictionary:
	var value:={"service":"encantics","social_version":1}
	value.merge(extra)
	return value

func parse(op:String,extra:Dictionary,code:=200,result:=HTTPRequest.RESULT_SUCCESS,headers:Array=HEADERS)->Dictionary:
	return Client.parse_response(op,result,code,PackedStringArray(headers),JSON.stringify(extra).to_utf8_buffer())

func find_button(parent:Node,title:String)->Button:
	for node in parent.get_children():
		if node is Button and node.text==title: return node
		var nested:=find_button(node,title)
		if nested!=null: return nested
	return null

func press(parent:Node,title:String)->bool:
	var b:=find_button(parent,title)
	if b==null or b.disabled: return false
	b.pressed.emit()
	return true

func layout_fits(parent:Node)->bool:
	for child in parent.get_children():
		if child is Label:
			var font:Font=child.get_theme_font("font")
			var fs:int=child.get_theme_font_size("font_size")
			var measured:=font.get_string_size(child.text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs)
			if measured.x>child.size.x+1:
				printerr("CLIPPED: ",child.text," (",measured.x," > ",child.size.x,")")
				return false
		if child is Control and (child.position.x<0 or child.position.y<0 or child.position.x+child.size.x>481 or child.position.y+child.size.y>901):
			printerr("OUT OF FRAME: ",child.name, " ",child.position," ",child.size)
			return false
	return true

func run()->void:
	var demo=Preview.new()
	for species in range(6):
		check(demo.choose_species(species) and demo.species==species,"preview species "+str(species))
		check(demo.choose_sample(species) and demo.sample_room()>=0 and demo.sample_room()<4,"sample sanctuary "+str(species))
	for room in range(4):
		check(demo.choose_room(room) and demo.room==room,"preview room "+str(room))
	check(not demo.choose_species(6) and not demo.choose_room(-1) and not demo.choose_sample(7),"unknown choices rejected")
	check(not demo.react("unknown",0),"custom/free text gesture rejected")
	check(demo.react("wave",1000) and not demo.react("heart",1001),"preview uses gentle gesture cooldown")
	check(demo.react("heart",2500) and demo.last_gesture=="heart","heart preview")
	check(demo.react("sparkle",4000) and demo.last_gesture=="sparkle","sparkle preview")
	demo.reset()
	check(demo.last_gesture.is_empty() and demo.species==0 and demo.room==3,"preview reset")
	var p:={"tag":"Guardião-aaaaaaaaaaaaaaaa","species":2,"room":3}
	var f:={"friend_id":ID,"tag":"Guardião-bbbbbbbbbbbbbbbb","species":4,"room":1,"gesture":"heart"}
	var b:={"block_id":OTHER,"tag":"Guardião-cccccccccccccccc"}
	var snap:=envelope({"profile":p,"friends":[f],"blocks":[b]})
	check(parse("status",envelope({"available":false,"friend_limit":20})).state=="disabled","disabled status")
	check(parse("status",envelope({"available":true,"friend_limit":20})).state=="ready","valid status")
	check(parse("state",snap).state=="snapshot","valid bounded friend and block state")
	check(parse("state",envelope({"profile":null,"friends":[],"blocks":[b]})).state=="snapshot","hidden profile retains private safety blocks")
	check(parse("state",envelope({"profile":null,"friends":[f],"blocks":[]})).state=="invalid_reply","hidden profile cannot expose friends")
	check(parse("state",envelope({"profile":p,"friends":[f,f],"blocks":[]})).state=="invalid_reply","duplicate friends rejected")
	check(parse("state",envelope({"profile":p,"friends":[f],"blocks":[b,b]})).state=="invalid_reply","duplicate block IDs rejected")
	var illicit:=f.duplicate();illicit.name="personal name"
	check(parse("visit",envelope({"friend":illicit})).state=="invalid_reply","friend payload cannot contain personal details")
	illicit=f.duplicate();illicit.gesture="custom text"
	check(parse("visit",envelope({"friend":illicit})).state=="invalid_reply","no custom message")
	illicit=f.duplicate();illicit.species=6
	check(parse("visit",envelope({"friend":illicit})).state=="invalid_reply","unknown Draco rejected")
	illicit=f.duplicate();illicit.room=4
	check(parse("visit",envelope({"friend":illicit})).state=="invalid_reply","unknown room rejected")
	illicit=f.duplicate();illicit.tag="Someone"
	check(parse("visit",envelope({"friend":illicit})).state=="invalid_reply","non-generated nickname rejected")
	check(parse("visit",envelope({"friend":f})).state=="visit","friend visit parsed")
	check(parse("profile",envelope({"profile":p})).state=="profile","portrait parsed")
	check(parse("invite",envelope({"invite_code":CODE,"expires_in":900})).state=="invite","bounded one-use code parsed")
	check(parse("invite",envelope({"invite_code":CODE,"expires_in":901})).state=="invalid_reply","unexpected invite duration rejected")
	check(parse("invite",envelope({"invite_code":"ECA1-"+TOKEN,"expires_in":900})).state=="invalid_reply","never confuse recovery and friendship code")
	check(parse("accept",envelope({"friend_id":ID})).state=="accepted","friendship receipt parsed")
	for op in ["leave","revoke","gesture","remove","block","unblock"]:
		check(parse(op,envelope({"status":"ok"})).state=="ok","validated acknowledgment "+op)
	check(parse("state",{},401).state=="sign_in","session expiry")
	check(parse("accept",{},409).state=="unavailable","generic invite unavailable")
	check(parse("state",{},429).state=="rate_limited","rate limiter feedback")
	check(parse("state",snap,302).state=="invalid_reply","redirect refused")
	check(parse("state",snap,200,HTTPRequest.RESULT_TIMEOUT).state=="offline","timeout handled")
	check(parse("state",snap,200,HTTPRequest.RESULT_SUCCESS,["Content-Type: text/html"]).state=="invalid_reply","captive portal refused")

	var c=Client.new()
	var identity=Account.new()
	root.add_child(identity);root.add_child(c)
	c.account=identity
	identity.account_id=ID
	identity.session_token=TOKEN
	identity.session_until=Time.get_ticks_msec()+60000
	check(not Client.RELEASED and not c.gate(true) and not c.check_status(true),"hard-off production")
	check(c.operation=="" and c.state=="development","no live HTTP request")
	c.base_url="https://example.org"
	check(not c.gate(true),"no untrusted API endpoint")
	check(not c.share_profile(0,3,false,true),"share requires explicit consent")
	check(not c.issue_invite(false,true) and not c.accept_invite(CODE,false,true),"invites require explicit consent")
	check(not c.accept_invite("ECA1-"+TOKEN,true,true),"recovery code not accepted as invitation")
	check(not c.block_friend(ID,false,true) and not c.remove_friend(ID,false,true) and not c.leave(false,true),"privacy actions require confirmation")

	# Actual HTTP transport to a local fixture. No requests to production.
	var server:=TCPServer.new()
	check(server.listen(0,"127.0.0.1")==OK,"private social loopback fixture")
	c.base_url="http://127.0.0.1:"+str(server.get_local_port())
	check(c.gate(true) and not c.gate(false),"loopback requires explicit test opt-in")
	check(c.http.max_redirects==0 and c.http.body_size_limit==Client.MAX_RESPONSE,"bounded reply and redirects disabled")
	c.available=true
	check(c.accept_invite(CODE,true,true) and not c.accept_invite(CODE,true,true),"single in-flight acceptance")
	var deadline:=Time.get_ticks_msec()+4500
	var peer:StreamPeerTCP
	var incoming:=""
	var sent:=JSON.stringify({"invite_code":CODE,"confirm":true})
	var response:=JSON.stringify(envelope({"friend_id":ID}))
	while Time.get_ticks_msec()<deadline and c.operation!="":
		if peer==null and server.is_connection_available(): peer=server.take_connection()
		if peer!=null:
			peer.poll()
			if peer.get_available_bytes()>0: incoming+=peer.get_utf8_string(peer.get_available_bytes())
			if incoming.contains("\r\n\r\n"+sent):
				var request_line:String=incoming.split("\r\n")[0]
				check(request_line=="POST /v1/social/accept HTTP/1.1" and not request_line.contains(CODE),"invite token never in URL")
				check(incoming.to_lower().contains("authorization: bearer "+TOKEN),"session credential only in header")
				check(incoming.split("\r\n\r\n")[1]==sent and not sent.contains(TOKEN),"exact confirmed request without personal data")
				peer.put_data(("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: "+str(response.to_utf8_buffer().size())+"\r\nConnection: close\r\n\r\n"+response).to_utf8_buffer())
				await create_timer(.03).timeout
				peer.disconnect_from_host()
				break
		await create_timer(.01).timeout
	while Time.get_ticks_msec()<deadline and c.operation!="": await create_timer(.01).timeout
	check(c.state=="accepted" and c.accepted_friend_id==ID,"real loopback acceptance validated")
	c.operation="visit"
	c.wanted_id=OTHER
	c.request_session=c.marker()
	c._completed(HTTPRequest.RESULT_SUCCESS,200,PackedStringArray(HEADERS),JSON.stringify(envelope({"friend":f})).to_utf8_buffer())
	check(c.state=="invalid_reply" and c.visit_card.is_empty(),"wrong friend response rejected")
	c.operation="state"
	c.request_session=c.marker()
	identity.session_token="e".repeat(64)
	c._completed(HTTPRequest.RESULT_SUCCESS,200,PackedStringArray(HEADERS),JSON.stringify(snap).to_utf8_buffer())
	check(c.state=="sign_in" and c.snapshot.is_empty(),"session rotation drops response")
	c.operation="invite"
	c.request_session=c.marker()
	c._completed(HTTPRequest.RESULT_SUCCESS,200,PackedStringArray(HEADERS),JSON.stringify(envelope({"invite_code":CODE,"expires_in":900})).to_utf8_buffer())
	check(c.invite_code==CODE,"invite held in memory")
	c.invite_until=Time.get_ticks_msec()-1
	c._process(0)
	check(c.invite_code.is_empty(),"expired invite cleared from memory")
	c.operation="state";c.request_session=c.marker()
	c._completed(HTTPRequest.RESULT_SUCCESS,200,PackedStringArray(HEADERS),JSON.stringify(snap).to_utf8_buffer())
	check(c.snapshot.get("friends",[]).size()==1,"snapshot received")
	identity.session_token="f".repeat(64)
	c._process(0)
	check(c.snapshot.is_empty() and c.state=="sign_in","cached private data cleared on rotation")
	c.suspend()
	check(not c.available and c.invite_code.is_empty() and c.visit_card.is_empty() and c.accepted_friend_id.is_empty(),"suspend clears all private data")
	server.stop()
	c.queue_free();identity.queue_free()

	# Actual UI paths from the live project, with no live service or pet writes.
	var app=Scene.instantiate()
	app.pet.save_path=PATH
	root.add_child(app)
	app.pet.start(0,"Teste social",app.now())
	var coins:int=app.pet.coins
	var xp:int=app.pet.xp
	var records:Dictionary=app.pet.records.duplicate(true)
	var needs:Array=app.pet.needs.duplicate()
	var growth:float=app.pet.growth_seconds
	app.parent_unlocked=true
	app.open_network()
	check(press(app.content,"Amizades  ›") and app.screen=="social" and app.social_view=="menu","network opens actual social garden button")
	check(app.social.operation=="" and app.social.state=="development","no request on screen opening")
	check(layout_fits(app.content),"garden labels fit portrait layout")
	check(press(app.content,"Montar prévia") and app.social_view=="portrait","actual portrait preview opens")
	check(press(app.content,"Sombra") and app.social_preview.species==5,"choose another Draco")
	check(press(app.content,"Cozinha") and app.social_preview.room==1,"choose another room")
	check(layout_fits(app.content),"portrait labels fit layout")
	check(press(app.content,"Voltar ao jardim") and app.social_view=="menu","portrait returns to garden")
	check(press(app.content,"Experimentar uma visita") and app.social_view=="visit" and is_instance_valid(app.social_art),"actual sample visit")
	for i in range(6):
		check(app.social_art.species==app.social_preview.sample and app.social_art.room==app.social_preview.sample_room(),"sample art and room "+str(i))
		check(layout_fits(app.content),"visit labels fit species "+str(i))
		check(press(app.content,"›"),"cycle example sanctuary")
	for kind in Client.GESTURES:
		app.social_preview.gesture_at=Time.get_ticks_msec()-1600
		app.social_react(kind)
		check(app.social_preview.last_gesture==kind and app.social_art.reaction_until>app.social_art.t,"visual reaction "+kind)
	check(app.pet.coins==coins and app.pet.xp==xp and app.pet.records==records and app.pet.needs==needs and app.pet.growth_seconds==growth,"demo never changes pet, records, or rewards")
	check(app.social.operation=="" and app.social.snapshot.is_empty(),"demo has no real friends")
	check(press(app.content,"Voltar ao jardim") and press(app.content,"Voltar à Rede Encantada") and app.screen=="network","return to original network screen")
	check(app.social_preview.species==0 and app.social_preview.last_gesture.is_empty(),"leaving clears preview")
	app.open_social();app.social_page("visit");app.social_react("wave")
	app._notification(NOTIFICATION_APPLICATION_PAUSED)
	check(app.social_view=="menu" and app.social_preview.last_gesture.is_empty() and app.social.invite_code.is_empty(),"background clears private and simulated state")
	app.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	await process_frame
	print("SOCIAL TESTS: ",failures," failures")
	quit(1 if failures else 0)
