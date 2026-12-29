extends SceneTree
const Practice=preload("res://scripts/coop_preview.gd")
const Client=preload("res://scripts/coop_client.gd")
const Account=preload("res://scripts/account_client.gd")
const Scene=preload("res://main.tscn")
const PATH:="user://encantics-coop-test.json"
const ID:="aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
const FRIEND:="bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"
const TOKEN:="cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc"
const HEADERS:=["Content-Type: application/json"]
var failures:=0

func _initialize()->void: call_deferred("run")
func check(ok:bool,message:String)->void:
	if ok: print("PASS: "+message)
	else:
		failures+=1
		printerr("FAIL: "+message)

func envelope(extra:Dictionary)->Dictionary:
	var d:={"service":"encantics","coop_version":1,"season":"luzes-piloto"}
	d.merge(extra)
	return d

func parse(op:String,d:Dictionary,code:=200,result:=HTTPRequest.RESULT_SUCCESS,headers:Array=HEADERS)->Dictionary:
	return Client.parse_response(op,result,code,PackedStringArray(headers),JSON.stringify(d).to_utf8_buffer())

func card(p:Dictionary)->Dictionary:
	return {"friend_id":FRIEND,"match_id":ID,"mode":"expedition","status":"playing","role":"host","step":0,"your_score":0,"friend_score":0,"turn":"you","puzzle":p,"remaining_seconds":86400,"outcome":null}

func correct_choice(p:Dictionary)->int:
	for i in range(9):
		if Practice.correct(p,i): return i
	return -1

func incorrect_choice(p:Dictionary)->int:
	for i in range(9):
		if not Practice.correct(p,i): return i
	return -1

func find_button(parent:Node,title:String)->Button:
	for node in parent.get_children():
		if node is Button and node.text==title: return node
		var found:=find_button(node,title)
		if found!=null: return found
	return null

func press(parent:Node,title:String)->bool:
	var button:=find_button(parent,title)
	if button==null or button.disabled: return false
	button.pressed.emit()
	return true

func click_tile(parent:Node,choice:int)->bool:
	var target:=Vector2(50+(choice%3)*130,445+int(choice/3)*102)
	for child in parent.get_children():
		if child is Button and child.position==target and child.size==Vector2(120,93):
			child.pressed.emit()
			return true
	return false

func layout_fits(parent:Node)->bool:
	for child in parent.get_children():
		if child is Label:
			var font:Font=child.get_theme_font("font")
			var fs:int=child.get_theme_font_size("font_size")
			if font.get_string_size(child.text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x>child.size.x+1:
				printerr("CLIPPED: ",child.text)
				return false
		if child is Control and (child.position.x<0 or child.position.y<0 or child.position.x+child.size.x>481 or child.position.y+child.size.y>901):
			printerr("OUT OF FRAME: ",child.name," ",child.position," ",child.size)
			return false
	return true

func run()->void:
	var p=Practice.new()
	check(not p.start("unknown"),"only two modes")
	for seed_value in range(12):
		for mode in Practice.MODES:
			check(p.start(mode,seed_value),"new local "+mode+" "+str(seed_value))
			for turn in range(8):
				var board:Dictionary=p.data.puzzle
				check(Client.puzzle_ok(board,turn),"valid rune distribution at step "+str(turn))
				var choice:=correct_choice(board)
				check(choice>=0 and incorrect_choice(board)>=0,"puzzle has correct and incorrect choices")
				if turn%2==0:
					check(p.partner().is_empty(),"companion cannot take player's turn")
					check(p.play(choice).get("correct",false),"player correct move")
				else:
					check(p.play(choice).is_empty() and p.view().puzzle==null,"player cannot view or take companion turn")
					var result:Dictionary=p.partner()
					check(not result.is_empty() and result.role==1,"simulated partner plays exactly once")
			var v:Dictionary=p.view()
			check(v.step==8 and v.your_score==4 and v.friend_score<=4 and v.puzzle==null and v.outcome!=null,"bounded 8-turn outcome")
			check(p.play(0).is_empty() and p.partner().is_empty(),"finished practice immutable")
	p.start("expedition",1)
	for turn in range(8):
		p.advance(turn%2,correct_choice(p.data.puzzle) if turn<6 else incorrect_choice(p.data.puzzle))
	check(p.view().outcome=="success" and p.view().your_score+p.view().friend_score==6,"cooperative threshold is six")
	p.start("expedition",2)
	for turn in range(8): p.advance(turn%2,incorrect_choice(p.data.puzzle))
	check(p.view().outcome=="try_again","failed cooperative round")
	p.start("duel",2)
	for turn in range(8): p.advance(turn%2,correct_choice(p.data.puzzle) if turn%2==0 else incorrect_choice(p.data.puzzle))
	check(p.view().outcome=="win","duel result compares own scores")
	p.clear()
	check(p.view().is_empty(),"leaving discards practice")

	p.start("expedition",2)
	var m:=card(p.data.puzzle)
	check(parse("status",envelope({"available":false,"modes":Practice.MODES})).state=="disabled","status gate off")
	check(parse("status",envelope({"available":true,"modes":Practice.MODES})).state=="ready","status shape")
	check(parse("event",envelope({"event":{"id":"lanternas-do-reino","goal":100,"completed":0}})).state=="event","aggregate event no individual data")
	check(parse("event",envelope({"event":{"id":"lanternas-do-reino","goal":100,"completed":5001}})).state=="invalid_reply","unbounded aggregate rejected")
	check(parse("state",envelope({"matches":[m]})).state=="matches","valid current turn")
	check(parse("state",envelope({"matches":[m,m]})).state=="invalid_reply","duplicate match rejected")
	var altered:=m.duplicate(true);altered.your_score=4
	check(not Client.match_ok(altered),"impossible score rejected")
	altered=m.duplicate(true);altered.role="guest"
	check(not Client.match_ok(altered),"wrong viewer turn rejected")
	altered.turn="friend";altered.puzzle=null
	check(Client.match_ok(altered),"other participant board concealed")
	altered.puzzle=m.puzzle
	check(not Client.match_ok(altered),"board disclosure for inactive player rejected")
	altered=m.duplicate(true);altered.puzzle.board.fill(0)
	check(not Client.match_ok(altered),"ambiguous puzzle rejected")
	altered=m.duplicate(true);altered.host_id="c".repeat(32)
	check(not Client.match_ok(altered),"private account identity not accepted")
	altered=m.duplicate(true);altered.step=8;altered.status="finished";altered.your_score=3;altered.friend_score=3;altered.turn=null;altered.puzzle=null;altered.remaining_seconds=0;altered.outcome="success"
	check(Client.match_ok(altered),"completed cooperative match")
	altered.outcome="try_again"
	check(not Client.match_ok(altered),"inconsistent outcome rejected")
	altered.mode="duel";altered.outcome="tie"
	check(Client.match_ok(altered),"duel tie")
	check(parse("act",{},409).state=="conflict","stale turn conflict")
	check(parse("state",{},401).state=="sign_in","session error")
	check(parse("state",envelope({"matches":[m]}),302).state=="invalid_reply","no redirects")
	check(parse("state",envelope({"matches":[m]}),200,HTTPRequest.RESULT_TIMEOUT).state=="offline","timeout")
	check(parse("state",envelope({"matches":[m]}),200,HTTPRequest.RESULT_SUCCESS,["Content-Type: text/html"]).state=="invalid_reply","unexpected media type")

	var c=Client.new()
	var identity=Account.new()
	root.add_child(identity);root.add_child(c)
	c.account=identity
	identity.account_id=ID
	identity.session_token=TOKEN
	identity.session_until=Time.get_ticks_msec()+60000
	check(not Client.RELEASED and not c.gate(true) and not c.check_status(true),"client and social dual hard gate")
	check(c.operation=="" and c.state=="development","no request in production")
	c.base_url="https://example.org"
	check(not c.gate(true),"untrusted host refused")
	check(not c.start(FRIEND,"expedition",false,true),"explicit challenge consent")
	var server:=TCPServer.new()
	check(server.listen(0,"127.0.0.1")==OK,"private HTTP fixture")
	c.base_url="http://127.0.0.1:"+str(server.get_local_port())
	check(c.gate(true) and not c.gate(false),"loopback explicitly enabled only in tests")
	c.available=true
	c.observed=m.duplicate(true)
	c.bound_session=c.marker()
	var choice:=correct_choice(m.puzzle)
	var sent:=JSON.stringify({"match_id":ID,"step":0,"choice":choice})
	var reply:=m.duplicate(true)
	reply.step=1;reply.your_score=1;reply.turn="friend";reply.puzzle=null
	var response:=JSON.stringify(envelope({"match":reply}))
	check(c.http.max_redirects==0 and c.http.body_size_limit==Client.MAX_RESPONSE,"bounded transport")
	check(c.act(choice,true) and not c.act(choice,true),"one in-flight move")
	var deadline:=Time.get_ticks_msec()+4500
	var peer:StreamPeerTCP
	var incoming:=""
	while Time.get_ticks_msec()<deadline and c.operation!="":
		if peer==null and server.is_connection_available(): peer=server.take_connection()
		if peer!=null:
			peer.poll()
			if peer.get_available_bytes()>0: incoming+=peer.get_utf8_string(peer.get_available_bytes())
			if incoming.contains("\r\n\r\n"+sent):
				check(incoming.begins_with("POST /v1/coop/act HTTP/1.1\r\n") and incoming.to_lower().contains("authorization: bearer "+TOKEN),"actual move route and header")
				check(incoming.split("\r\n\r\n")[1]==sent and not sent.contains("score") and not sent.contains(TOKEN),"only choice, match and step in body")
				peer.put_data(("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: "+str(response.to_utf8_buffer().size())+"\r\nConnection: close\r\n\r\n"+response).to_utf8_buffer())
				await create_timer(.03).timeout
				peer.disconnect_from_host()
				break
		await create_timer(.01).timeout
	while Time.get_ticks_msec()<deadline and c.operation!="": await create_timer(.01).timeout
	check(c.state=="match" and c.observed.step==1 and c.observed.your_score==1,"actual reply validated")
	check(not c.act(choice,true),"cannot send rival turn")
	c.operation="act";c.request_session=c.marker();c.wanted_id=FRIEND
	c._completed(HTTPRequest.RESULT_SUCCESS,200,PackedStringArray(HEADERS),response.to_utf8_buffer())
	check(c.state=="invalid_reply" and c.observed.is_empty(),"wrong match reply rejected")
	c.operation="state";c.request_session=c.marker()
	identity.session_token="e".repeat(64)
	c._completed(HTTPRequest.RESULT_SUCCESS,200,PackedStringArray(HEADERS),JSON.stringify(envelope({"matches":[m]})).to_utf8_buffer())
	check(c.state=="sign_in" and c.matches.is_empty(),"session change discards in-flight snapshot")
	c.suspend()
	check(c.observed.is_empty() and c.matches.is_empty() and c.community.is_empty() and not c.available,"suspend clears data")
	server.stop();c.queue_free();identity.queue_free()

	var app=Scene.instantiate()
	app.pet.save_path=PATH
	root.add_child(app)
	app.pet.start(0,"Teste Altar",app.now())
	var coins:int=app.pet.coins
	var xp:int=app.pet.xp
	var records:Dictionary=app.pet.records.duplicate(true)
	var needs:Array=app.pet.needs.duplicate()
	app.parent_unlocked=true
	app.open_network()
	app.open_social()
	check(press(app.content,"Abrir altar das runas") and app.screen=="coop","real UI opens altar")
	check(layout_fits(app.content),"altar menu fits portrait layout")
	for mode in Practice.MODES:
		check(press(app.content,"Treinar expedição" if mode=="expedition" else "Treinar duelo"),"real UI opens "+mode)
		for turn in range(8):
			check(layout_fits(app.content),"turn layout "+str(turn))
			if turn%2==0:
				check(click_tile(app.content,correct_choice(app.coop_preview.data.puzzle)),"real rune tile click")
				check(app.coop_due>=0 and app.coop_preview.data.step==turn+1,"player UI choice advances")
			else:
				app.coop_due=Time.get_ticks_msec()-1
				app._process(0)
				check(app.coop_due==-1 and app.coop_preview.data.step==turn+1,"companion UI choice advances")
		check(app.coop_preview.view().outcome!=null and layout_fits(app.content),"results displayed with no clipped labels")
		check(press(app.content,"Voltar ao altar"),"leave finished mode")
		check(app.coop_preview.data.is_empty(),"practice discarded")
	check(app.pet.coins==coins and app.pet.xp==xp and app.pet.records==records and app.pet.needs==needs,"no pet or economy changes from training")
	check(app.coop.operation=="" and app.coop.community.is_empty(),"no network or fabricated collective progress")
	app.start_coop("expedition")
	app.coop_choose(correct_choice(app.coop_preview.data.puzzle))
	app._notification(NOTIFICATION_APPLICATION_PAUSED)
	check(app.coop_preview.data.is_empty() and app.coop_due==-1,"pausing cancels companion and clears practice")
	app._notification(NOTIFICATION_APPLICATION_RESUMED)
	check(app.screen=="house" and not app.parent_unlocked,"resuming closes private network activity")
	app.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	await process_frame
	print("COOP TESTS: ",failures," failures")
	quit(1 if failures else 0)
