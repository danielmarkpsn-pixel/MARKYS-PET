extends SceneTree
# Actual WebSocket client-to-dedicated-server integration, no mock transport.
const Client=preload("res://scripts/dragon_trials_client.gd")
const Rules=preload("res://scripts/dragon_trials_state.gd")
var fails:=0
var url:="ws://127.0.0.1:8791"
func _initialize()->void:call_deferred("run")
func check(ok:bool,label:String)->void:
	if ok:print("PASS: "+label)
	else:fails+=1;printerr("FAIL: "+label)
func wait_for(condition:Callable,seconds:=7.0)->bool:
	var until:=Time.get_ticks_msec()+int(seconds*1000)
	while Time.get_ticks_msec()<until:
		if condition.call():return true
		await create_timer(.06).timeout
	return false
func new_client():
	var c=Client.new();root.add_child(c);c.endpoint=url;return c
func run()->void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--url="):url=arg.substr(6)
	for mode in Rules.MODES:
		var host=new_client();var guest=new_client()
		check(host.connect_room(mode,0,"",true),mode+" host connects")
		var a:bool=await wait_for(func():return host.status=="lobby")
		check(a,mode+" server issues private code")
		if not a:host.queue_free();guest.queue_free();continue
		guest.connect_room(mode,3,host.room_code,true)
		var b:bool=await wait_for(func():return guest.status=="lobby" and host.species.size()==2)
		check(b and guest.slot==1 and host.slot==0,mode+" two independent clients share room")
		if not b:host.close_room();guest.close_room();host.queue_free();guest.queue_free();continue
		# Guests cannot start; and forged player/score fields have no meaning.
		guest.send({"op":"start"})
		await create_timer(.18).timeout
		check(host.status=="lobby",mode+" only host can start")
		host.start_room()
		var c:bool=await wait_for(func():return host.status=="playing" and guest.status=="playing" and not host.view.is_empty() and bool(host.view.started),8)
		check(c,mode+" authoritative countdown and shared start")
		if not c:host.close_room();guest.close_room();host.queue_free();guest.queue_free();continue
		var p0:Vector2=host.view.players[0].p;var p1:Vector2=host.view.players[1].p
		if mode=="mountain":
			host.input_action(Vector2.UP*-1);guest.input_action(Vector2(-1,.4))
		elif mode=="vault":
			host.input_action(Vector2.LEFT,"jump");guest.input_action(Vector2.RIGHT,"jump")
		else:
			host.input_action(Vector2.ZERO,"jump");guest.input_action(Vector2.ZERO,"duck")
		var moving:bool=await wait_for(func():
			if mode=="sky":return not host.view.is_empty() and host.view.players[0].jump>0 and host.view.players[1].duck>0
			return not host.view.is_empty() and Vector2(host.view.players[0].p).distance_to(p0)>10 and Vector2(host.view.players[1].p).distance_to(p1)>10,2.5)
		check(moving,mode+" both live commands affect distinct server players")
		host.input_action(Vector2.ZERO);guest.input_action(Vector2.ZERO)
		guest.send({"op":"score","points":999999});await create_timer(.2).timeout
		check(host.view.players[1].crystals<999999,mode+" injected score rejected")
		guest.close_room()
		var done:bool=await wait_for(func():return not host.view.is_empty() and bool(host.view.complete),5)
		check(done and host.view.ranks[0]==1,mode+" disconnect concludes authoritative competition once")
		host.close_room();host.queue_free();guest.queue_free();await process_frame
	print("TRIALS NETWORK: %d failures"%fails);quit(1 if fails else 0)
