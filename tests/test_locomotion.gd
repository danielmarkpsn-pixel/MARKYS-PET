extends SceneTree
const Scene=preload("res://main.tscn")
const Pet=preload("res://scripts/pet_state.gd")
const Motion=preload("res://scripts/draco_motion.gd")
var failures:=0
func _initialize()->void: call_deferred("run")
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else: failures+=1; printerr("FAIL: "+msg)
func frames(n:int)->void:
	for i in range(n): await physics_frame
	await process_frame
func run()->void:
	check([Motion.frame_index(0),Motion.frame_index(.5),Motion.frame_index(1),Motion.frame_index(1.5),Motion.frame_index(2)]==[0,1,2,3,0],"four ordered footfall frames repeat by measured distance")
	check(Motion.turn_scale(.5)>.7 and Motion.turn_scale(0)==1.0 and is_equal_approx(Motion.turn_scale(1),1.0),"turn never collapses silhouette")
	check(Motion.desired_speed(1,150,500)==0 and Motion.desired_speed(10,150,500)<150,"braking slows before target")
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_locomotion_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.add_child(ui)

	for spec in range(6):
		ui.pet.start(spec,Pet.SPECIES[spec].name,ui.now())
		ui.pet.needs=[85.0,85.0,85.0,75.0,100.0,60.0]
		ui.screen="house"; ui.room=0; ui.redraw()
		var w=ui.art.world
		check(ui.art.walk_cycle_regions.size()==20 and ui.art.jump_cycle_regions.size()==20,"element %d loads complete illustrated motion atlases" % spec)
		var im:Image=ui.art.walk_cycle_tex.get_image()
		# Texture coordinates must enclose the true rows, not truncate upper
		# portions of wings/horns at the theoretical 1/5 texture boundary.
		var bounds_ok:=true
		for frame in ui.art.walk_cycle_regions:
			if frame.size.x<60 or frame.size.y<60 or frame.end.x>im.get_width() or frame.end.y>im.get_height(): bounds_ok=false
		check(bounds_ok,"element %d all motion frames use verified nonempty alpha bounds" % spec)
		for stage in range(5):
			ui.pet.growth_seconds=Pet.GROWTH_THRESHOLDS[stage]
			ui.refresh_stats()
			w.actor.position=Vector2(220,w.FLOOR_Y-1)
			w.resting=false; w.land_pulse=0; w.balance.cancel()
			w.walk_timer=100
			w.moving=true
			var ids:Array=[]
			var hashes:Array=[]
			for i in range(4):
				w.gait=i*.5
				var sel:Dictionary=ui.art.sprite_selection()
				ids.append(sel.frame_index)
				hashes.append(hash(im.get_region(Rect2i(sel.region)).get_data()))
			check(ids==[stage*4,stage*4+1,stage*4+2,stage*4+3] and hashes[0]!=hashes[1] and hashes[1]!=hashes[2] and hashes[2]!=hashes[3],"element %d age %d four unique age-correct illustrated strides" % [spec,stage])
			w.moving=false
			w.jump_queued=true
			var crouch:Dictionary=ui.art.sprite_selection()
			w.jump_queued=false
			w.actor.position.y=220
			var airborne:Dictionary=ui.art.sprite_selection()
			w.actor.position.y=w.FLOOR_Y-1
			w.land_pulse=.8
			var landing:Dictionary=ui.art.sprite_selection()
			w.land_pulse=0
			check(crouch.source=="crouch" and airborne.source=="airborne" and crouch.frame_index==stage*4+(spec%2)*2 and airborne.frame_index==crouch.frame_index+1 and landing.region==crouch.region,"element %d age %d crouch, airborne and landing preserve stage" % [spec,stage])
			check(w.clamp_destination(-100)>=76 and w.clamp_destination(500)<=364 and w.clamp_destination(-100)<220,"element %d age %d bounded room destination" % [spec,stage])
		# Real physics for adult: reach bounded touch, turn, jump and landing.
		w.gait=0; w.last_step=0; w.footsteps=0
		w.walk_timer=100; w.actor.position=Vector2(220,w.FLOOR_Y-1); w.actor.velocity=Vector2.ZERO
		w.walk_to(430); var destination:float=w.target_x
		await frames(120)
		check(absf(w.actor.position.x-destination)<4 and absf(w.actor.velocity.x)<8 and not w.moving,"element %d adult brakes smoothly inside room" % spec)
		var gait_at_stop:float=w.gait
		await frames(13)
		check(is_equal_approx(gait_at_stop,w.gait),"element %d parked paws stop cycling" % spec)
		w.walk_to(0); var min_turn:=1.0; var saw_left:=false
		for i in range(30):
			await physics_frame
			min_turn=minf(min_turn,w.facing_width())
			if w.visual_facing<0: saw_left=true
		check(saw_left and min_turn>=.74,"element %d turn animation preserves width during actual direction change" % spec)
		await frames(95)
		w.walk_timer=100
		var jump_events:Dictionary={"n":0}
		w.interaction.connect(func(kind): 
			if kind=="jump": jump_events.n+=1)
		w.jump()
		check(w.jump_queued and ui.art.sprite_selection().source=="crouch","element %d jumps with a preparation pose" % spec)
		await frames(10)
		check(w.is_airborne() and ui.art.sprite_selection().source=="airborne","element %d uses actual airborne sprite" % spec)
		var air_gait:float=w.gait
		w.jump(); await frames(4)
		check(is_equal_approx(air_gait,w.gait) and jump_events.n==1,"element %d no running in air or repeated jump impulse" % spec)
		var landed:=false
		for i in range(65):
			await physics_frame
			if w.land_pulse>.18 and w.actor.is_on_floor(): landed=true
		check(landed and not w.is_airborne() and absf(w.actor.position.y-w.FLOOR_Y)<4,"element %d lands on physical floor with recovery pose" % spec)
		w.walk_timer=100
		var point:Vector2=w.actor.position-Vector2(0,75)
		w.pointer_down(point)
		w.pointer_move(point+Vector2(0,-42))
		check(w.drag=="pet_gesture" and absf(w.actor.position.y-w.FLOOR_Y)<4,"element %d finger cannot lift character" % spec)
		w.pointer_up(point+Vector2(0,-42))
		check(w.jump_queued,"element %d release starts prepared jump"%spec)
		await frames(80)
		check(not w.is_airborne() and not w.pressed,"element %d self-powered jump lands and unlocks interaction" % spec)
		ui._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		check(not w.foreground and not w.jump_queued and not w.pressed and not w.moving,"element %d app pause cancels queued movement" % spec)
		ui._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	check(ui.art.motion_cache.size()<=4,"movement textures use bounded lazy cache")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	print("LOCOMOTION TESTS: %d failures" % failures)
	quit(1 if failures else 0)
