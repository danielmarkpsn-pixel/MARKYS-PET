extends SceneTree
const Client=preload("res://scripts/dragon_trials_client.gd")
const Rules=preload("res://scripts/dragon_trials_state.gd")
var rooms:Array=[]
var fails:=0
func _initialize():call_deferred("run")
func wait_for(f:Callable,seconds:=8.0)->bool:
	var until=Time.get_ticks_msec()+int(seconds*1000)
	while Time.get_ticks_msec()<until:
		if f.call():return true
		await create_timer(.06).timeout
	return false
func client(spec:int,mode:String,code:String=""):
	var c=Client.new();root.add_child(c);c.endpoint="ws://127.0.0.1:8793";c.connect_room(mode,spec,code,true,spec%5);return c
func run():
	for mode in Rules.MODES:
		var host=client(0,mode)
		if not await wait_for(func():return host.status=="lobby"):printerr("FAIL host "+mode);quit(1);return
		var players=[host]
		for i in range(1,4):players.append(client(i,mode,host.room_code))
		if not await wait_for(func():return host.species.size()==4):printerr("FAIL 4-player "+mode);quit(1);return
		print("PASS four distinct WebSocket peers in "+mode)
		rooms.append({"mode":mode,"players":players,"done":false,"last_action":[-1,-1,-1,-1]})
		host.start_room()
	var until=Time.get_ticks_msec()+115000
	while Time.get_ticks_msec()<until:
		var finished:=0
		for r in rooms:
			if r.done:finished+=1;continue
			var host=r.players[0]
			if host.view.is_empty() or not host.view.started:continue
			var v:Dictionary=host.view
			if v.complete:
				for c in r.players:
					if not await wait_for(func():return not c.view.is_empty() and c.view.complete,3):fails+=1
					elif c.view.scores!=v.scores or c.view.ranks!=v.ranks:fails+=1
				print("PASS natural server completion %s · time %.1f · score %s · ranks %s"%[r.mode,v.elapsed,str(v.scores),str(v.ranks)])
				r.done=true;finished+=1
				for c in r.players:c.close_room()
				continue
			for i in range(4):
				var c=r.players[i]
				if c.view.is_empty() or not c.view.started:continue
				var a=c.view.players[i]
				if not a.alive:continue
				var m:=Vector2.ZERO;var act:=""
				if r.mode=="mountain":
					var best:=-INF
					for d in [Vector2(0,1),Vector2(-.75,.66),Vector2(.75,.66),Vector2(-1,0),Vector2(1,0)]:
						var utility:float=d.y*100
						for rock in c.view.rocks:
							var t:float=(rock.p.y-a.p.y)/(float(rock.speed)+d.y*Rules.SPEED)
							if t>=0 and t<1.35:utility-=maxf(0,float(rock.r)+23-absf(clampf(a.p.x+d.x*Rules.SPEED*t,31,397)-rock.p.x))*6
						if utility>best:best=utility;m=d
				elif r.mode=="vault":
					var best:=-INF
					for item in c.view.items:
						var utility:float=120-Vector2(a.p).distance_to(item.p)+(45 if item.kind!="gem" else 0)
						if utility>best:best=utility;m=(item.p-Vector2(a.p)).limit_length(18)/18
					if c.view.wake_phase=="sweep":
						var gap:=fposmod(Vector2(a.p-Rules.CENTER).angle()-float(c.view.angle),TAU)/(TAU/3.6)
						if gap<.38 and gap>.05:act="jump"
				else:
					# Only first rider uses reflex controls; other peers send idle or late commands.
					if i==0:
						for chain in c.view.chains:
							var speed:float=107+minf(198.,float(c.view.elapsed)*2.65)
							var t:float=(a.p.y-chain.y)/speed
							if t<.38 and t>.10 and r.last_action[i]!=chain.id:
								r.last_action[i]=chain.id;act="jump" if chain.kind=="low" else "duck";break
				c.input_action(m,act)
		if finished==rooms.size():break
		await create_timer(.075).timeout
	for r in rooms:
		if not r.done:fails+=1;printerr("FAIL full match timed out "+r.mode)
	print("FULL NETWORK MATCHES: %d failures"%fails);quit(1 if fails else 0)
