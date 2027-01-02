extends SceneTree
const World=preload("res://scripts/pet_world.gd")
const Play=preload("res://scripts/draco_ball_play.gd")
const Emotion=preload("res://scripts/draco_emotion.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else: failures+=1;printerr("FAIL: "+msg)
func _initialize()->void: call_deferred("run")
func frames(n:int)->void:
	for i in range(n): await physics_frame
	await process_frame

func gentle_throw(w,from_x:float,at:Vector2)->void:
	w.prop.freeze=true
	w.ball_depth=0.0
	w.prop.position=Vector2(from_x,280)
	w.pointer_down(w.ball_visual_position())
	w.pointer_move(at)
	# A held ball is released with no flick; real falling/rolling follows.
	w.throw_velocity=Vector2.ZERO
	w.pointer_up(at)

func run()->void:
	var gentle:=Play.impact_sound(.1,0)
	var strong:=Play.impact_sound(.95,1)
	check(gentle.get_length()>.09 and strong.data!=gentle.data and strong.get_length()<.15,"physical contact has distinct short original Foley")
	for spec in range(6):
		for stage in range(5):
			var initial:=Play.preparation(0,spec,stage,1)
			var ready:=Play.preparation(1,spec,stage,-1)
			var v:=Play.return_velocity(240,350,200,spec,stage)
			check(initial.body.scale.is_equal_approx(Vector2.ONE) and ready.body.scale.y<1 and ready.look.x<0 and ready.open==0 and v.x>0 and v.y<0,"element %d stage %d prepares grounded, aims toward player"%[spec,stage])
		check(Play.round_seconds(spec,4)<Play.round_seconds(spec,1) and Play.run_scale(4)<Play.run_scale(1) and Play.observe_seconds(spec,4)>Play.observe_seconds(spec,1) and Play.prepare_seconds(spec,4)>Play.prepare_seconds(spec,1),"element %d adult play is more deliberate"%spec)
		check(Emotion.voice("ball_pass",4,80)=="call_soft" and Emotion.voice("ball_pass",1,80)=="laugh","element %d adult celebrates softly"%spec)
		for stage in [1,4]:
			var w=World.new()
			w.species=spec;w.room=3;w.temperament_stage=stage;w.bond=75
			root.add_child(w)
			await frames(5)
			w.walk_timer=90
			w.actor.position=Vector2(200,w.FLOOR_Y-1)
			w.target_x=200
			var hits:Array[int]=[]
			var sounds:Array[String]=[]
			var impacts:Array[float]=[]
			w.ball_impact.connect(func(power:float): impacts.append(power))
			w.interaction.connect(func(kind:String):
				if kind=="ball_hit": hits.append(1))
			w.expression_sound.connect(func(kind:String): sounds.append(kind))
			gentle_throw(w,350,Vector2(245,310))
			check(w.ball_phase=="watch" and hits.is_empty(),"element %d stage %d looks before chasing"%[spec,stage])
			var prepared:=false
			var saw_return:=false
			var return_speed:=0.0
			var invited:=false
			for i in range(600):
				await physics_frame
				if w.ball_phase=="prepare":
					prepared=true
					if i%60==0: check(not w.is_airborne() and w.expression_frame().open==0,"preparation has planted paws and closed mouth")
				if w.ball_phase=="return" and not saw_return:
					saw_return=true
					return_speed=w.prop.linear_velocity.x
				if w.ball_phase=="invite": invited=true
				if w.ball_phase=="": break
			check(prepared and saw_return and return_speed>0 and hits.size()==1 and impacts.size()==1 and impacts[0]>0,"element %d stage %d returns one physical pass"%[spec,stage])
			check(invited and w.ball_phase=="" and w.chase_left==0 and sounds.count(Emotion.voice("ball_pass",stage,75))>0,"element %d stage %d waits, signals, and goes back to idle"%[spec,stage])
			await frames(180)
			check(hits.size()==1 and impacts.size()==1,"no automatic repeat reward or impact sound")
			# Re-grab is a new turn; changing need before contact interrupts it.
			gentle_throw(w,350,Vector2(245,310))
			check(w.ball_phase=="watch","player starts another independent turn")
			w.configure_appetite("","tired");w.energy=18
			await frames(4)
			check(w.ball_phase=="" and w.chase_left==0 and w.refusal_reason=="tired" and hits.size()==1,"need interrupts without issuing another pass")
			w.clear_refusal();w.configure_appetite("","");w.energy=85
			gentle_throw(w,350,Vector2(245,310))
			w.suspend_interaction()
			await frames(30)
			check(w.ball_phase=="" and w.chase_left==0 and w.prop.freeze and hits.size()==1,"background cancels turn and freezes toy")
			w.resume_interaction()
			gentle_throw(w,350,Vector2(245,310))
			w.select_prop("soap")
			await frames(60)
			check(w.ball_phase=="" and w.prop_kind=="soap" and hits.size()==1,"changing activity leaves no stale pass")
			root.remove_child(w);w.queue_free()
			await process_frame
	# Real leftward return, then a high missed throw that times out without
	# a fake hit; manual interaction and going to sleep interrupt a turn.
	var w=World.new()
	w.room=3;w.species=3;w.temperament_stage=1
	root.add_child(w);await frames(5)
	w.walk_timer=90
	w.actor.position=Vector2(240,w.FLOOR_Y-1);w.target_x=240
	var left_hits:Array[int]=[]
	w.interaction.connect(func(kind:String):
		if kind=="ball_hit": left_hits.append(1))
	gentle_throw(w,80,Vector2(195,310))
	for i in range(300):
		await physics_frame
		if w.ball_phase=="return": break
	check(w.ball_phase=="return" and w.prop.linear_velocity.x<0 and left_hits.size()==1,"left-side launch receives a real leftward pass")
	gentle_throw(w,350,Vector2(80,80))
	w.chase_left=.15
	await frames(30)
	check(w.ball_phase=="" and left_hits.size()==1,"high unreachable throw times out without imaginary contact")
	gentle_throw(w,350,Vector2(245,310))
	w.walk_to(180)
	check(w.ball_phase=="" and w.active_move,"direct movement takes priority")
	gentle_throw(w,350,Vector2(245,310))
	w.set_sleeping(true)
	check(w.ball_phase=="" and w.sleep_goal and left_hits.size()==1,"sleep cancels pending play")
	root.remove_child(w);w.queue_free();await process_frame
	print("BALL PLAY TESTS: %d failures"%failures)
	quit(1 if failures else 0)
