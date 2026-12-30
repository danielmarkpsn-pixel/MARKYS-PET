extends SceneTree
const Tracker=preload("res://scripts/motion_tracker.gd")
const Balance=preload("res://scripts/balance_reaction.gd")
const Scene=preload("res://main.tscn")
const Pet=preload("res://scripts/pet_state.gd")
const Personal=preload("res://scripts/draco_personality.gd")
var failures:=0
func _initialize()->void: call_deferred("run")
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else: failures+=1; printerr("FAIL: "+msg)
func frames(n:int)->void:
	for i in range(n): await physics_frame
	await process_frame
func run()->void:
	var tracker=Tracker.new()
	var gravity:=Vector3(0,9.81,0)
	var quiet:Dictionary={}
	check(not tracker.sample(Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,.02).available,"no sensor returns neutral unavailable result")
	for i in range(40): quiet=tracker.sample(gravity,Vector3.ZERO,gravity,.02)
	check(quiet.available and quiet.wobble<.05 and absf(quiet.lean)<.05 and not quiet.fall,"stationary phone calibrates without a fall")
	var falls:=0
	for i in range(65):
		var angle:=minf(i*.02,.65)
		var g:=Vector3(sin(angle)*9.81,cos(angle)*9.81,0)
		var sample:Dictionary=tracker.sample(g,Vector3.ZERO,g,.02)
		if sample.fall: falls+=1
		quiet=sample
	check(falls==0 and quiet.lean>.35,"gradual tilt creates lean, not a fall")
	tracker.reset()
	for i in range(35): tracker.sample(gravity,Vector3.ZERO,gravity,.02)
	for i in range(70):
		var force:=Vector3(7,0,0) if i==5 else Vector3(sin(i*.43)*.65,0,0)
		if tracker.sample(gravity+force,Vector3.ZERO,gravity,.02).fall: falls+=1
	check(falls==0,"one bump and ordinary low-amplitude noise do not trigger tumble")
	tracker.reset()
	for i in range(35): tracker.sample(gravity,Vector3.ZERO,gravity,.02)
	for i in range(60):
		var force:=Vector3(5.5*(1 if (i/7)%2==0 else -1),0,0)
		if tracker.sample(gravity+force,Vector3.ZERO,gravity,.02).fall: falls+=1
	check(falls==1,"repeated alternating acceleration triggers one fall with debounce")
	tracker.reset()
	for i in range(35): tracker.sample(gravity,Vector3.ZERO,gravity,.02)
	var gyro_falls:=0
	for i in range(55):
		if tracker.sample(gravity,Vector3(0,0,2.4*(1 if (i/7)%2==0 else -1)),gravity,.02).fall: gyro_falls+=1
	check(gyro_falls==1,"alternating gyroscope rotation triggers a fall")
	check(not tracker.sample(Vector3(NAN,0,0),Vector3.ZERO,gravity,.02).available,"non-finite sample rejected")
	check(not tracker.sample(gravity,Vector3.ZERO,gravity,1.0).fall,"long suspended frame cannot trigger a fall")
	var b=Balance.new()
	var phases:Array[String]=[]
	b.changed.connect(func(s): phases.append(s))
	b.feed({"lean":.6,"wobble":0.0,"fall":false})
	check(b.state=="sway" and not b.blocked(),"gentle tilt creates interruptible sway")
	b.feed({"lean":0.0,"wobble":0.0,"fall":false})
	b.step(.4)
	check(b.state=="idle","returns to balance after tilt stops")
	phases.clear()
	check(b.request_demo(),"touch/demo starts from neutral stance")
	for i in range(300): b.step(.02)
	check(phases==["sway","fall","dizzy","rise","angry","idle"],"complete choreography in correct order")
	check(not b.request_demo(),"cooldown prevents rapid repeated falls")
	b.step(3)
	check(b.request_demo(),"can play again after cooldown")
	b.cancel()
	check(b.state=="idle" and not b.blocked(),"cancel releases all locks")
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_motion_test.json"
	ui.motion_path="user://encantics_motion_test.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.motion_path))
	root.add_child(ui)
	ui.pet.start(0,"Flamy",ui.now())
	ui.pet.needs=[85.0,85.0,85.0,75.0,100.0,60.0]
	ui.screen="settings"; ui.redraw()
	check(ui.motion_enabled,"phone motion defaults to enabled")
	ui.toggle_motion()
	ui.motion_enabled=true; ui.load_motion_preference()
	check(not ui.motion_enabled,"explicit sensor opt-out persists after migration")
	ui.demo_balance()
	var w=ui.art.world
	check(w.balance.state=="sway" and not ui.motion_enabled,"demo works without motion sensor")
	var coins:int=ui.pet.coins
	var xp:int=ui.pet.xp
	var health:float=ui.pet.needs[4]
	w.balance.step(.7)
	check(w.balance.state=="fall" and w.balance.blocked(),"fall locks movement temporarily")
	w.pointer_down(Vector2(220,200))
	check(not w.pressed,"during fall touches cannot drag or farm care")
	w.balance.step(.5)
	check(w.balance.state=="dizzy" and ui.art.sprite_selection().source=="dizzy","dizzy uses the ground pose")
	w.balance.step(1.4)
	check(w.balance.state=="rise","recovers from dizziness")
	w.balance.step(.73)
	check(w.balance.state=="angry" and ui.art.sprite_selection().source=="angry" and ui.status==Personal.text("balance_angry",0),"rises looking and sounding irritated")
	check(ui.pet.coins==coins and ui.pet.xp==xp and ui.pet.needs[4]==health,"comic tumble never grants currency, XP or damage")
	w.balance.step(1.8)
	w.balance.step(3)
	check(w.balance.state=="idle","normal activity resumes automatically")
	w.actor.position=Vector2(220,w.FLOOR_Y)
	w.pointer_down(Vector2(220,235))
	for i in range(5): w.pointer_move(Vector2(220+(-75 if i%2==0 else 75),235))
	w.pointer_up(Vector2(220,235))
	check(not w.pending_tumble and not w.is_airborne() and w.balance.state=="idle","touch may signal but cannot throw or shake body")
	# Drive the same merged sensor pipeline used by the real phone.
	ui.motion.reset()
	for i in range(40): ui.feed_motion(gravity,Vector3.ZERO,gravity,.02)
	for i in range(60):
		var force:=Vector3(5.5*(1 if (i/7)%2==0 else -1),0,0)
		ui.feed_motion(gravity+force,Vector3.ZERO,gravity,.02)
	check(w.balance.state=="fall","accelerometer samples travel from UI to body and trigger stumble")
	ui._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	check(w.balance.state=="idle" and not w.pending_tumble and not w.foreground,"pause cancels choreography and input")
	ui._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	ui.pet.sleeping=true; ui.refresh_stats()
	check(not w.request_balance_demo(),"sleeping pet cannot be tumbled")
	ui.pet.sleeping=false; ui.pet.needs[2]=12; ui.refresh_stats()
	check(not w.request_balance_demo(),"exhausted pet cannot be tumbled")
	for spec in range(6):
		ui.pet.start(spec,Pet.SPECIES[spec].name,ui.now())
		ui.pet.needs=[85.0,85.0,85.0,75.0,100.0,60.0]
		ui.screen="house"; ui.redraw()
		w=ui.art.world
		for stage in range(5):
			ui.pet.growth_seconds=ui.pet.thresholds()[stage]
			ui.refresh_stats()
			w.balance.cancel()
			w.balance.cooldown=0
			w.balance.transition("dizzy")
			var ground:Dictionary=ui.art.sprite_selection()
			w.balance.transition("angry")
			var angry:Dictionary=ui.art.sprite_selection()
			w.balance.cancel()
			w.resting=true
			var rest:Dictionary=ui.art.sprite_selection()
			w.resting=false
			check(ground.source=="dizzy" and angry.source=="angry" and rest.source=="sleep" and (angry.tex!=rest.tex or angry.region!=rest.region) and (ground.tex!=rest.tex or ground.region!=rest.region) and (ground.tex!=angry.tex or ground.region!=angry.region) and ground.region.size.x>10 and angry.region.size.x>10,"species %d stage %d has stage-correct poses" % [spec,stage])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.motion_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	print("MOTION TESTS: %d failures" % failures)
	quit(1 if failures else 0)
