extends SceneTree

const Scene = preload("res://main.tscn")
var failures := 0

func verify(ok: bool, description: String) -> void:
	if ok: print("PASS: "+description)
	else:
		failures+=1
		printerr("FAIL: "+description)

func frames(count: int) -> void:
	for i in range(count):
		await physics_frame
	await process_frame

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_physics_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.add_child(ui)
	ui.pet.start(0,"Draco",ui.now())
	ui.screen="house"
	ui.room=0
	ui.redraw()
	await frames(4)
	var w=ui.art.world
	verify(w.actor is CharacterBody2D and w.prop is RigidBody2D,"real Godot physics bodies")
	verify(ui.art.walk_regions.size()==12 and ui.art.sleep_regions.size()==6,"all walking and sleep frames loaded")
	var x:float=w.actor.position.x
	w.walk_to(346)
	await frames(80)
	verify(w.actor.position.x>x+70 and w.actor.position.x<=365,"draco walks to touch destination")
	var floor_y:float=w.actor.position.y
	w.jump()
	# The 0.28 anticipation is an intentional grounded visual phase.
	# Verify preparation separately, then retain the physical rise target
	# measured relative to launch rather than the touch timestamp.
	await frames(3)
	verify(w.jump_queued and absf(w.actor.position.y-floor_y)<3,"jump prepares on grounded paws before impulse")
	var remaining:=ceili(w.jump_prepare_duration*60.0)-3
	await frames(maxi(0,remaining)+6)
	verify(w.actor.position.y<floor_y-25,"jump rises against gravity after the preparation")
	await frames(75)
	verify(absf(w.actor.position.y-w.FLOOR_Y)<3,"jump lands on physical floor")
	var foot:Vector2=w.actor.position
	w.pointer_down(foot-Vector2(0,83))
	w.pointer_move(Vector2(210,100))
	verify(w.drag=="pet_gesture" and absf(w.actor.position.y-w.FLOOR_Y)<4,"finger cannot lift Draco")
	w.pointer_up(Vector2(210,100))
	verify(w.jump_queued,"upward swipe release queues physical jump")
	await frames(85)
	verify(absf(w.actor.position.y-w.FLOOR_Y)<4,"Draco completes self-propelled jump and lands")
	ui.pet.needs[2]=20
	ui.toggle_sleep()
	await frames(440)
	verify(w.resting and w.rest_progress>.9,"walk to bed and settle into sleeping pose")
	var energy:float=ui.pet.needs[2]
	await frames(80)
	verify(ui.pet.needs[2]>energy+.3,"sleep restores energy over elapsed foreground time")
	ui.toggle_sleep()
	ui.room=1
	ui.redraw()
	await frames(3)
	w=ui.art.world
	ui.pet.needs[0]=42
	ui.refresh_stats()
	var coins:int=ui.pet.coins
	w.select_prop("fruit")
	var mouth:Vector2=w.mouth_pos()
	w.pointer_down(w.prop.position)
	w.pointer_move(mouth)
	w.pointer_up(mouth)
	verify(w.meal_active() and ui.pet.coins==coins,"drag starts animated meal without premature charge")
	await frames(240)
	verify(ui.pet.needs[0]>63 and ui.pet.coins==coins-5,"drag food from pantry shelf to mouth actually feeds")
	w.select_prop("fruit")
	w.pointer_down(w.prop.position)
	w.pointer_move(Vector2(380,180))
	w.pointer_up(Vector2(380,180))
	await frames(100)
	verify(not w.prop.freeze and w.prop.position.y>265,"missed food drop falls under physics")
	ui.room=2
	ui.pet.needs[1]=40
	ui.redraw()
	await frames(3)
	w=ui.art.world
	w.pointer_down(w.prop.position)
	for y in [.60,.84]:
		for i in range(14):
			w.pointer_move(w.coat_world(Vector2(-.28 if i%2==0 else .28,y)))
	w.pointer_up(w.prop.position)
	w.begin_manual_rinse()
	verify(w.care_kind=="soap" and w.wash_manual_finish and ui.pet.needs[1]<41,"actual soap strokes begin a rinse without premature reward")
	await frames(170)
	verify(ui.pet.needs[1]>71 and ui.art.hygiene>71,"soap rinse finishes and updates visible dirt")
	ui.room=3
	ui.pet.needs[2]=70
	ui.redraw()
	await frames(4)
	w=ui.art.world
	# Drop a ball from height and sample the velocity sign at ground impact.
	w.prop.freeze=true
	w.ball_depth=0.0
	w.place_held_prop(Vector2(305,110))
	await frames(2)
	w.release_prop_physics(Vector2(75,0),0.0,Vector2(305,110))
	var fell:=false
	var bounced:=false
	for i in range(90):
		await physics_frame
		if w.prop.position.y>210: fell=true
		if fell and w.prop.linear_velocity.y < -20: bounced=true
	verify(fell and bounced and w.prop.position.y<=w.FLOOR_Y,"ball falls, contacts floor and bounces")
	w.prop.freeze=true
	w.ball_depth=0.0
	w.prop.position=Vector2(350,250)
	w.pointer_down(w.ball_visual_position())
	w.pointer_move(Vector2(285,200))
	w.pointer_up(Vector2(285,200))
	verify(w.chase_left>0 and not w.prop.freeze,"throw starts draco pursuit")
	ui.pet.needs[3]=40
	ui.pet.needs[2]=70
	ui.pet.needs[1]=80
	ui.pet.needs[0]=80
	w.prop.freeze=false
	w.prop.position=w.actor.position+Vector2(32,-18)
	w.prop.linear_velocity=Vector2.ZERO
	w.chase_left=2
	await frames(90)
	verify(ui.pet.needs[3]>40 and ui.pet.needs[2]<70 and ui.pet.needs[1]<80 and ui.pet.needs[0]<80,"real ball contact increases fun and consumes energy, hunger, hygiene")
	verify(ui.pet.save(),"updated draco state persists")
	var save_path:String=ui.pet.save_path
	root.remove_child(ui)
	ui.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	print("PHYSICS TESTS: %d failures" % failures)
	quit(1 if failures else 0)
