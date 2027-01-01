extends SceneTree
const Scene=preload("res://main.tscn")
const Pet=preload("res://scripts/pet_state.gd")
const Face=preload("res://scripts/draco_expression.gd")
const Voice=preload("res://scripts/draco_voice.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else: failures+=1; printerr("FAIL: "+msg)
func _initialize()->void: call_deferred("run")
func frames(n:int)->void:
	for i in range(n): await physics_frame
	await process_frame

func run()->void:
	for species in range(6):
		for stage in range(5):
			var a:Dictionary=Face.sample("yawn",0.0,species,stage,75)
			var b:Dictionary=Face.sample("yawn",.50,species,stage,75)
			var c:Dictionary=Face.sample("yawn",1.0,species,stage,75)
			check(a.open==0 and c.open==0 and b.open>.95 and b.eyes>.9 and b.body.scale.y>1.0,"element %d age %d timed yawn closes, stretches and returns"%[species,stage])
			var pleased:Dictionary=Face.sample("satisfied",.56,species,stage,75)
			check(pleased.eyes>.7 and pleased.open<.31 and pleased.body.bob<0,"element %d age %d quiet satisfaction, not another exaggerated bite"%[species,stage])
			var left:Dictionary=Face.stroking(1.0,Vector2(-1,0),species,stage,90)
			var right:Dictionary=Face.stroking(1.0,Vector2(1,0),species,stage,90)
			var shy:Dictionary=Face.stroking(1.0,Vector2(1,0),species,stage,5)
			check(left.body.tilt<0 and right.body.tilt>0 and right.eyes>shy.eyes,"element %d age %d touch direction and trust shape the reaction"%[species,stage])
		check(Face.duration("yawn",species,4)>Face.duration("yawn",species,1),"element %d adult expression is slower"%species)
		var yawn:=Voice.voice("yawn",species,1,0)
		var sigh:=Voice.voice("satisfied",species,1,0)
		check(yawn.data!=sigh.data and yawn.get_length()>.7 and sigh.get_length()>.3,"element %d distinct voiced yawn and contented exhale"%species)
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_expression_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.add_child(ui)

	for species in range(6):
		ui.pet.start(species,Pet.SPECIES[species].name,ui.now())
		ui.pet.growth_seconds=Pet.GROWTH_THRESHOLDS[species%5]
		ui.pet.needs=[55.0,95.0,90.0,55.0,100.0,50.0]
		ui.pet.bond=80
		ui.screen="house"; ui.room=1; ui.redraw()
		var w=ui.art.world
		# Arrest autonomous motion before the first simulated frame. A walking
		# sprite uses fallback landmarks until the illustrated resting rig returns.
		w.walk_timer=100
		w.target_x=w.actor.position.x
		w.actor.velocity=Vector2.ZERO
		for attempt in range(30):
			await process_frame
			if w.art_head_valid: break
		check(w.art_head_valid and w.head_near(w.head_pos()),"element %d head touch uses the living illustrated landmarks"%species)
		var origin:Vector2=w.head_pos()
		var foot:Vector2=w.actor.position
		var initial_xp:int=ui.pet.xp
		var wallet:int=ui.pet.coins
		var sounds:Array[String]=[]
		w.expression_sound.connect(func(kind:String): sounds.append(kind))
		ui.cuddle_ready=0
		w.pointer_down(origin)
		for i in range(48):
			w.pointer_move(origin+Vector2(sin(i*.28)*13.0,sin(i*.18)*2.0))
			await physics_frame
		await process_frame
		check(w.drag=="stroke" and w.actor.position.distance_to(foot)<3.0 and w.petting_strength>.5,"element %d gentle rub is not a lift"%species)
		check(ui.art.life.eyes>.55 and ui.pet.xp==initial_xp,"element %d closes eyes without repeated care rewards"%species)
		w.pointer_up(origin)
		check(not w.pressed and ui.pet.xp==initial_xp+1 and ui.pet.coins==wallet,"element %d release rewards one ordinary cuddle"%species)
		await frames(75)
		check(sounds.count("purr")>=1,"element %d contented vocal reaction"%species)
		w.pointer_down(w.head_pos())
		var lift:Vector2=w.origin_pointer-Vector2(0,42)
		w.pointer_move(lift)
		check(w.drag=="pet_gesture" and not w.is_airborne(),"element %d upward motion never lifts the pet before release"%species)
		w.pointer_up(lift)
		check(w.jump_queued,"element %d swipe releases one jump"%species)
		await frames(80)
		w.actor.position=Vector2(220,w.FLOOR_Y)
		w.actor.velocity=Vector2.ZERO; w.target_x=220; w.walk_timer=100
		ui.pet.needs[2]=15
		ui.pet.condition="healthy"
		ui.refresh_stats()
		await frames(2)
		w.yawn_wait=.02
		var xp:int=ui.pet.xp
		await frames(6)
		check(w.expression_kind=="yawn" and not ui.pet.sleeping,"element %d tired awake Draco yawns spontaneously"%species)
		var max_open:=0.0
		for i in range(170):
			await physics_frame
			max_open=maxf(max_open,ui.art.life.mouth_open*ui.art.life.meal_strength)
		check(max_open>.8 and sounds.count("yawn")==1 and ui.pet.xp==xp and not ui.pet.sleeping,"element %d yawn opens the real mouth, sounds once, never advances care or forces sleep"%species)
		# Yawning cannot begin while sick or while feeding.
		ui.pet.needs[2]=15; ui.pet.needs[4]=45; ui.pet.condition="weakness"; ui.refresh_stats()
		check(not w.begin_expression("yawn"),"element %d sickness does not masquerade as sleepy yawn"%species)
		ui.pet.needs=[55.0,95.0,90.0,55.0,100.0,50.0]
		ui.pet.condition="healthy"; ui.refresh_stats()
		w.walk_timer=100
		ui.choose_object("banquet")
		check(w.serve_kind=="banquet" and not w.begin_expression("yawn"),"element %d expression cannot interrupt pantry serving or the meal"%species)
		await frames(320)
		check(not w.meal_active() and w.expression_kind=="satisfied","element %d completed meal triggers only post-meal expression"%species)
		var fed_xp:int=ui.pet.xp
		await frames(60)
		check(sounds.count("satisfied")==1 and ui.pet.xp==fed_xp,"element %d sigh once, without duplicating meal reward"%species)
		w.walk_to(290)
		check(not w.expression_active(),"element %d new player order cancels facial performance"%species)
		ui._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		check(w.expression_kind=="" and not w.foreground and not w.pressed,"element %d background cancels expression and touch"%species)
		ui._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	root.remove_child(ui);ui.queue_free()
	await process_frame
	print("EXPRESSION TESTS: %d failures"%failures)
	quit(1 if failures else 0)
