extends SceneTree
const Practice=preload("res://scripts/rank_practice.gd")
const Rank=preload("res://scripts/ranking_client.gd")
const Account=preload("res://scripts/account_client.gd")
const Scene=preload("res://main.tscn")
const PATH:="user://encantics-ranking-test.json"
const ID:="aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
const HEADERS:=["Content-Type: application/json"]
var failures:=0

func _initialize()->void: call_deferred("run")
func check(ok:bool,message:String)->void:
	if ok: print("PASS: "+message)
	else:
		failures+=1
		printerr("FAIL: "+message)

func envelope(extra:Dictionary)->Dictionary:
	var d:={"service":"encantics","rank_version":1,"season":"pilot-01"}
	d.merge(extra)
	return d

func parse(op:String,game:String,d:Dictionary,code:int=200)->Dictionary:
	return Rank.parse_response(op,game,HTTPRequest.RESULT_SUCCESS,code,PackedStringArray(HEADERS),JSON.stringify(d).to_utf8_buffer())

func run()->void:
	var p=Practice.new()
	check(not p.start("catch",0,1),"only three competitive variants")
	check(p.start("stars",0,2),"stars start")
	check(p.play(p.data.target,50)=="too_fast" and p.data.step==0,"minimum step interval")
	check(p.play(p.data.target,5200)=="ok" and p.data.score==0,"late target is a miss")
	var clock:=5200
	for i in range(9):
		clock+=200
		var old:int=p.data.target
		check(p.play(old,clock)=="ok" and p.data.target!=old,"stars target advances "+str(i))
	check(p.data.score==18 and p.data.status=="finished","stars bounded by turns and time")
	check(p.play(0,clock+200)=="expired","completed cannot be modified")
	p.start("memory",0,5)
	check(p.view(0).cards==[-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1],"deck concealed")
	var deck:Array=p.data.cards.duplicate()
	var other:=0
	for i in range(1,12):
		if deck[i]!=deck[0]:
			other=i
			break
	check(p.play(0,200)=="ok" and p.view(200).cards[0]==deck[0],"only chosen revealed")
	check(p.play(0,400)=="invalid_move","same card cannot pair")
	check(p.play(other,400)=="ok" and p.view(400).open.size()==2,"mismatch remains visible")
	check(p.play(0,600)=="ok" and p.view(600).cards[other]==-1,"mismatch resets on next selection")
	p.start("memory",0,8)
	clock=0
	for v in range(6):
		for i in range(12):
			if p.data.cards[i]==v:
				clock+=200
				check(p.play(i,clock)=="ok","match memory card")
	check(p.data.score==20 and p.data.matched.size()==12 and p.data.status=="finished","all six pairs finish at 20")
	for seed_value in range(10):
		p.start("runes",0,seed_value)
		clock=0
		while p.data.status=="playing":
			var choice:=-1
			for i in range(25):
				if Practice.group(p.data.board,i).size()>=3:
					choice=i
					break
			check(choice>=0,"rune board has a playable group")
			if choice<0: break
			clock+=200
			var wanted:=mini(20,int(p.data.score)+mini(5,Practice.group(p.data.board,choice).size()-2))
			check(p.play(choice,clock)=="ok" and p.data.score==wanted,"rune score based on connected group")
		check(p.data.score<=20 and p.data.step<=10,"runes capped")
	check(Practice.group([0,1,1,1,1,1,0,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1],0)==[0],"diagonal cells are not connected")
	p.start("stars",0,1)
	check(p.view(90000).status=="expired" and p.view(90000).target==-1,"expired target concealed")
	var c=Rank.new()
	root.add_child(c)
	check(not Rank.RELEASED and not c.gate(false) and not c.gate(true),"production hard gate")
	check(not c.check_status() and c.operation=="" and c.state=="development","no production requests")
	c.base_url="https://example.org"
	check(not c.gate(true),"only explicit loopback mock accepted")
	c.base_url="http://127.0.0.1:18999"
	check(c.gate(true) and not c.gate(false),"explicit opt-in test transport")
	check(not c.start("stars",false,true),"requires consent")
	check(parse("status","",envelope({"available":false,"games":Practice.GAMES})).state=="disabled","disabled status")
	check(parse("status","",envelope({"available":true,"games":Practice.GAMES})).state=="ready","valid pilot status")
	var entries:=[{"position":1,"tag":"Guardião-aaaaaaaaaaaaaaaa","score":20},{"position":1,"tag":"Guardião-bbbbbbbbbbbbbbbb","score":20},{"position":3,"tag":"Guardião-cccccccccccccccc","score":19}]
	check(parse("board","stars",envelope({"game":"stars","entries":entries})).state=="board","competition ranks and ties")
	entries[2].position=2
	check(parse("board","stars",envelope({"game":"stars","entries":entries})).state=="invalid_reply","invalid rank sequence")
	entries[2].position=3
	entries[2].score=21
	check(parse("board","stars",envelope({"game":"stars","entries":entries})).state=="invalid_reply","forged out-of-range score")
	var invalid:Dictionary={"game":"memory","score":0,"step":0,"max_turns":24,"status":"playing","remaining_ms":150000,"cards":[-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1],"open":[],"matched":[]}
	check(parse("start","memory",envelope({"match_id":ID,"match":invalid})).state=="match","valid initial memory state")
	invalid.cards[0]=2
	check(parse("start","memory",envelope({"match_id":ID,"match":invalid})).state=="invalid_reply","reject concealed card disclosure")
	invalid.cards[0]=-1
	invalid.deck=[]
	check(not Rank.valid_match(invalid),"reject extra private state")
	check(parse("act","memory",{},401).state=="sign_in","expired authorization")
	check(parse("match","",envelope({"match_id":null,"match":null})).state=="empty","no active match")
	# Exercise the actual HTTPRequest on a private loopback fixture, never the live API.
	var identity=Account.new()
	root.add_child(identity)
	identity.account_id=ID
	identity.session_token="b".repeat(64)
	identity.session_until=Time.get_ticks_msec()+60000
	c.account=identity
	var server:=TCPServer.new()
	check(server.listen(0,"127.0.0.1")==OK,"private HTTP fixture")
	c.base_url="http://127.0.0.1:"+str(server.get_local_port())
	c.available=true
	p.start("stars",0,2)
	c.match_id=ID
	c.match_view=p.view(0)
	c.bound_session=c.marker()
	var choice:int=c.match_view.target
	var sent:=JSON.stringify({"match_id":ID,"step":0,"choice":choice})
	p.play(choice,200)
	var response:=JSON.stringify(envelope({"match_id":ID,"match":p.view(200)}))
	check(c.http.max_redirects==0 and c.http.body_size_limit==Rank.MAX_RESPONSE,"transport bounded and redirects forbidden")
	check(c.act(choice,true) and not c.act(choice,true),"single in-flight step")
	var deadline:=Time.get_ticks_msec()+4500
	var peer:StreamPeerTCP
	var incoming:=""
	while Time.get_ticks_msec()<deadline and c.operation!="":
		if peer==null and server.is_connection_available(): peer=server.take_connection()
		if peer!=null:
			peer.poll()
			if peer.get_available_bytes()>0: incoming+=peer.get_utf8_string(peer.get_available_bytes())
			if incoming.contains("\r\n\r\n"+sent):
				check(incoming.begins_with("POST /v1/rank/act HTTP/1.1\r\n") and incoming.to_lower().contains("authorization: bearer "+identity.session_token),"real request uses bearer header and exact step body")
				check(not incoming.split("\r\n")[0].contains(identity.session_token) and not incoming.split("\r\n\r\n")[1].contains("score"),"no score or credential in URL/body")
				peer.put_data(("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: "+str(response.to_utf8_buffer().size())+"\r\nConnection: close\r\n\r\n"+response).to_utf8_buffer())
				await create_timer(.03).timeout
				peer.disconnect_from_host()
				break
		await create_timer(.01).timeout
	while Time.get_ticks_msec()<deadline and c.operation!="": await create_timer(.01).timeout
	check(c.state=="match" and c.match_view.get("step")==1 and c.match_view.get("score")==2,"real loopback match reply validated")
	c.operation="act"
	c.request_session=c.marker()
	identity.session_token="c".repeat(64)
	c._completed(HTTPRequest.RESULT_SUCCESS,200,PackedStringArray(HEADERS),response.to_utf8_buffer())
	check(c.state=="sign_in" and c.match_view.is_empty(),"rotated session discards in-flight reply")
	check(not c.act(0,true),"stale match cannot send")
	c.suspend()
	check(not c.available and c.entries.is_empty() and c.match_id.is_empty(),"suspend clears transient competitive data")
	server.stop()
	identity.queue_free()
	c.queue_free()
	# Actual screen navigation and playable button handlers; no reward or online call.
	var app=Scene.instantiate()
	app.pet.save_path=PATH
	root.add_child(app)
	app.pet.start(0,"Draco teste",app.now())
	var coins:int=app.pet.coins
	var xp:int=app.pet.xp
	var records:Dictionary=app.pet.records.duplicate(true)
	app.parent_unlocked=true
	app.open_network()
	app.open_ranking("network")
	check(app.screen=="ranking" and app.ranking.operation=="","arena entry does not contact server")
	app.train_rank("runes")
	check(app.rank_practice.data.is_empty(),"retired rune mode not accessible on the client")
	for game in ["stars","memory"]:
		app.train_rank(game)
		check(app.rank_practice.data.game==game and app.screen=="ranking","real UI opens "+game)
		app.rank_practice.data.turn_at=Time.get_ticks_msec()-200
		var chosen:int=app.rank_practice.data.target if game=="stars" else 0
		app.play_rank(chosen)
		check(app.rank_practice.data.step==1,"real UI accepts a move in "+game)
		app.rank_practice.clear()
		app.redraw()
	check(app.pet.coins==coins and app.pet.xp==xp and app.pet.records==records,"training cannot modify pet rewards or records")
	app.leave_ranking()
	check(app.screen=="network" and app.rank_practice.data.is_empty() and app.ranking.operation=="","exit clears transient training")
	app.open_arcade()
	app.open_ranking("arcade_menu")
	app.leave_ranking()
	check(app.screen=="arcade_menu","return to original arcade")
	app.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	await process_frame
	print("RANKING TESTS: ",failures," failures")
	quit(1 if failures else 0)
