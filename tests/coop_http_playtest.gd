extends SceneTree
# Two independent real Godot HTTP clients talking to the real local Worker.
const Account=preload("res://scripts/account_client.gd")
const Social=preload("res://scripts/social_client.gd")
const Coop=preload("res://scripts/coop_client.gd")
const Practice=preload("res://scripts/coop_preview.gd")
var failures:=0
func _initialize()->void:call_deferred("run")
func check(ok:bool,message:String)->bool:
	if ok: print("PASS: "+message)
	else: failures+=1;printerr("FAIL: "+message)
	return ok
func wait_state(client:Node,expected:String)->bool:
	var deadline:=Time.get_ticks_msec()+8000
	while not client.operation.is_empty() and Time.get_ticks_msec()<deadline:
		await create_timer(.012).timeout
	return check(client.operation.is_empty() and client.state==expected,"HTTP "+expected+" (received "+client.state+")")
func correct(p:Dictionary,wanted:bool)->int:
	for i in range(9):
		if Practice.correct(p,i)==wanted:return i
	return -1
func run()->void:
	var url:=OS.get_environment("ENCANTICS_COOP_TEST_URL")
	if not url.begins_with("http://127.0.0.1:"):printerr("Missing isolated loopback test server");quit(1);return
	var accounts:Array=[];var socials:Array=[];var clients:Array=[]
	for i in range(2):
		var identity=Account.new();root.add_child(identity);identity.base_url=url
		accounts.append(identity)
		var social=Social.new();social.account=identity;social.base_url=url;root.add_child(social);socials.append(social)
		var duo=Coop.new();duo.account=identity;duo.base_url=url;root.add_child(duo);clients.append(duo)
		if not check(identity.check_status(true),"player %d status request"%i) or not await wait_state(identity,"ready"):quit(1);return
		if not check(identity.generate_code() and identity.register(true),"player %d separate account registration"%i) or not await wait_state(identity,"signed_in"):quit(1);return
		if not social.check_status(true) or not await wait_state(social,"ready"):quit(1);return
		if not social.share_profile(i*3,3,true,true) or not await wait_state(social,"profile"):quit(1);return
		if not duo.check_status(true) or not await wait_state(duo,"ready"):quit(1);return
	if not check(accounts[0].account_id!=accounts[1].account_id,"two distinct authenticated identities"):quit(1);return
	if not socials[0].issue_invite(true,true) or not await wait_state(socials[0],"invite"):quit(1);return
	var invite:String=socials[0].invite_code
	if not socials[1].accept_invite(invite,true,true) or not await wait_state(socials[1],"accepted"):quit(1);return
	var friend_id:String=socials[1].accepted_friend_id
	for mode in ["expedition","duel"]:
		if not clients[0].start(friend_id,mode,true,true) or not await wait_state(clients[0],"match"):quit(1);return
		var id:String=clients[0].observed.match_id
		if not clients[1].fetch_state(true) or not await wait_state(clients[1],"matches"):quit(1);return
		if not check(clients[1].select_match(id) and clients[1].observed.status=="pending","guest sees "+mode+" invitation"):quit(1);return
		if not clients[1].accept(true,true) or not await wait_state(clients[1],"match"):quit(1);return
		for step in range(8):
			var turn:int=step%2
			var actor=clients[turn];var other=clients[1-turn]
			if not actor.fetch_state(true) or not await wait_state(actor,"matches") or not actor.select_match(id):quit(1);return
			if not other.fetch_state(true) or not await wait_state(other,"matches") or not other.select_match(id):quit(1);return
			var own:Dictionary=actor.observed
			if not check(own.turn=="you" and int(own.step)==step and other.observed.turn=="friend" and other.observed.puzzle==null and not other.act(0,true),mode+" turn %d: correct actor and private puzzle"%(step+1)):quit(1);return
			var choice:=correct(own.puzzle,mode=="expedition" or turn==0)
			if not check(choice>=0 and actor.act(choice,true) and not actor.act(choice,true),"server move, no concurrent duplicate") or not await wait_state(actor,"match"):quit(1);return
			if not check(int(actor.observed.step)==step+1,"authoritative step advanced once"):quit(1);return
		for i in range(2):
			var c=clients[i]
			if not c.fetch_state(true) or not await wait_state(c,"matches") or not c.select_match(id):quit(1);return
			var expected:String="success" if mode=="expedition" else "win" if i==0 else "loss"
			if not check(c.observed.status=="finished" and c.observed.outcome==expected,"final "+mode+" player %d: %d-%d · %s"%[i+1,int(c.observed.your_score),int(c.observed.friend_score),expected]):quit(1);return
	if clients[0].fetch_event(true) and await wait_state(clients[0],"event"):
		check(int(clients[0].community.completed)==1,"only one completed expedition counted")
	else:failures+=1
	for c in clients: c.suspend()
	for s in socials: s.suspend()
	for a in accounts:a.suspend()
	print("REAL HTTP DUO PLAYTEST: %d failures"%failures)
	quit(1 if failures else 0)
