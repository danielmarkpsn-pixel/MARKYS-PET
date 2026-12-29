extends SceneTree
const Scene=preload("res://main.tscn")
const Pet=preload("res://scripts/pet_state.gd")
const Intent=preload("res://scripts/draco_intent.gd")
const Face=preload("res://scripts/draco_expression.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else: failures+=1;printerr("FAIL: "+msg)
func _initialize():call_deferred("run")
func frames(n:int)->void:
	for i in range(n): await physics_frame
	await process_frame
func run():
	for spec in range(6):
		var young:=Intent.weights(spec,1,80,1,false,true,"")
		var adult:=Intent.weights(spec,4,80,1,false,true,"")
		var stranger:=Intent.weights(spec,1,0,1,false,true,"")
		var absent:=Intent.weights(spec,1,80,0,false,false,"")
		check(young.walk>adult.walk and young.inspect>adult.inspect and adult.stretch>young.stretch and young.greet>0 and stranger.greet==0 and absent.inspect==0,"species %d context, age and trust change actual intentions"%spec)
		for stage in range(5):
			var seen:Dictionary={}
			for roll in range(100):
				var kind:=Intent.pick(spec,stage,80,1,false,true,"walk",float(roll)/100.0)
				seen[kind]=true
			check(seen.size()>=4 and not seen.has("walk"),"species %d phase %d varied actions never repeat prior walk"%[spec,stage])
			for kind in ["sniff","stretch","scan","greet"]:
				var start:=Face.sample(kind,0,spec,stage,80)
				var end:=Face.sample(kind,1,spec,stage,80)
				var mid:=Face.sample(kind,.5,spec,stage,80)
				check(start.body.scale.is_equal_approx(Vector2.ONE) and end.body.scale.is_equal_approx(Vector2.ONE) and absf(mid.body.tilt)<.16 and mid.body.scale.y>=.85 and mid.body.scale.y<=1.16 and (mid.look_mix>0),"species %d phase %d %s eased bounded performance"%[spec,stage,kind])
	check(Intent.weights(2,2,80,1,false,true,"").inspect>Intent.weights(0,2,80,1,false,true,"").inspect and Intent.weights(5,4,80,0,false,true,"").stretch>Intent.weights(3,4,80,0,false,true,"").stretch,"curious nature and reserved shadow have different preferences")
	var app=Scene.instantiate()
	app.pet.save_path="user://encantics_intents_test.json"
	for suffix in ["",".bak",".egg",".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(app.pet.save_path+suffix))
	root.add_child(app)
	app.pet.start(2,"Broto",app.now())
	app.pet.bond=85
	app.screen="house";app.room=1;app.redraw()
	await frames(5)
	var w=app.art.world
	w.walk_timer=90
	var x:float=w.actor.position.x
	var initial_inventory:Dictionary=app.pet.inventory.duplicate(true)
	var initial_coins:int=app.pet.coins
	var initial_xp:int=app.pet.xp
	w.actor.velocity=Vector2.ZERO
	check(w.start_idle_intent("inspect") and w.inspection_pending and w.target_x>x+20,"real kitchen Draco approaches the existing fruit")
	var arrived:=false
	for i in range(180):
		await physics_frame
		if w.expression_kind=="sniff":
			arrived=true
			break
	check(arrived and not w.inspection_pending and w.actor.position.x>x+20,"inspection walks physically and begins sniff at arrival")
	check(app.pet.coins==initial_coins and app.pet.xp==initial_xp and app.pet.inventory==initial_inventory and not w.meal_active(),"inspection never eats, spends, or grants rewards")
	if arrived:
		await frames(18)
		check(w.expression_frame().look_mix>0 and app.art.performance_pose().tilt!=0,"live art consumes sniff pose and directed gaze")
		w.pointer_down(Vector2(180,190))
		w.pointer_up(Vector2(180,190))
		check(w.expression_kind=="" and not w.inspection_pending,"player input immediately interrupts curiosity")
	w.target_x=w.actor.position.x;w.actor.velocity=Vector2.ZERO
	w.cancel_expression();w.interrupt_gesture();w.walk_timer=90
	check(w.start_idle_intent("stretch") and w.expression_kind=="stretch","autonomous stretch starts through same animation system")
	w.configure_life(0,85,false)
	check(w.expression_kind=="" and not w.start_idle_intent("greet"),"unwell or exhausted Draco does not initiate autonomous play")
	w.configure_life(0,85,true)
	w.target_x=w.actor.position.x;w.actor.velocity=Vector2.ZERO
	check(w.start_idle_intent("greet") and w.expression_kind=="greet","bonded companion initiates greeting")
	w.suspend_interaction()
	check(w.expression_kind=="" and not w.inspection_pending and not w.foreground,"background cancels autonomous intent")
	w.resume_interaction()
	check(w.foreground and w.is_physics_processing(),"resume returns to normal decisions")
	app.queue_free()
	await process_frame
	for suffix in ["",".bak",".egg",".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path("user://encantics_intents_test.json"+suffix))
	print("INTENT TESTS: %d failures"%failures)
	quit(1 if failures else 0)
