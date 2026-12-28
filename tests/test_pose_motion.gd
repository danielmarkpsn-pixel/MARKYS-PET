extends SceneTree
const Scene=preload("res://main.tscn")
const Pet=preload("res://scripts/pet_state.gd")
const Pose=preload("res://scripts/draco_pose_motion.gd")
const Data=preload("res://scripts/draco_pose_data.gd")
var failures:=0
func _initialize()->void: call_deferred("run")
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else: failures+=1; printerr("FAIL: "+msg)
func frames(n:int)->void:
	for i in range(n): await physics_frame
	await process_frame
func valid_mesh(rig:RefCounted)->bool:
	for i in range(rig.frame.size()):
		if not rig.frame[i].is_finite(): return false
		if i>=rig.frame.size()-Pose.N and absf(rig.frame[i].y-1.0)>.0001: return false
	for i in range(0,rig.indices.size(),3):
		var a:Vector2=rig.frame[rig.indices[i]]
		var b:Vector2=rig.frame[rig.indices[i+1]]
		var c:Vector2=rig.frame[rig.indices[i+2]]
		if (b-a).cross(c-a)<=.0003: return false
	return true

func evaluate(art:Control,rig:RefCounted,plan:Dictionary)->Dictionary:
	var selected:Dictionary=art.motion_pose(int(plan.pose))
	var tex:Texture2D=selected.tex
	var base:Vector2=selected.size
	var blend:Vector2=art.motion_blended_size(plan,base)
	rig.prepare(selected.region,Vector2(tex.get_size()))
	rig.deform(art.species,art.stage,plan,base,blend,base.y/float(selected.ratio))
	var shift:=0.0
	for i in range(rig.points.size()): shift=maxf(shift,rig.points[i].distance_to(rig.frame[i]))
	var total:=0.0
	for w in plan.weights: total+=float(w)
	return {"size":blend,"valid":valid_mesh(rig) and total<=.5001 and shift<.25,"shift":shift}

func run()->void:
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_pose_motion_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.add_child(ui)
	ui.pet.child_mode=false
	var rig:=Pose.new()
	for spec in range(6):
		ui.pet.start(spec,Pet.SPECIES[spec].name,ui.now())
		ui.pet.needs=[85.0,85.0,85.0,75.0,100.0,60.0]
		ui.screen="house"; ui.room=0; ui.redraw()
		var w=ui.art.world
		check(rig.load_species(spec) and rig.bytes.size()==Data.RAW_SIZE,"element %d loads its own verified geometry fields"%spec)
		for stage in range(5):
			ui.pet.growth_seconds=Pet.GROWTH_THRESHOLDS[stage]
			ui.refresh_stats()
			var continuity:=true
			var valid:=true
			var real_offsets:=0
			for pair:Vector2i in Data.PAIRS:
				var left:=evaluate(ui.art,rig,Pose.pair_plan(pair.x,pair.y,.499))
				var right:=evaluate(ui.art,rig,Pose.pair_plan(pair.x,pair.y,.501))
				var a:Vector2=left.size;var b:Vector2=right.size
				continuity=continuity and a.distance_to(b)<1.0
				valid=valid and left.valid and right.valid
				if left.shift>.001 and right.shift>.001: real_offsets+=1
			check(continuity,"element %d age %d all 11 illustrated transitions preserve size through the handoff"%[spec,stage])
			check(valid,"element %d age %d all 22 directional mesh fields have positive triangles and floor-locked bottoms"%[spec,stage])
			check(real_offsets>=8,"element %d age %d measured interior motion, not only whole-body resize"%[spec,stage])
			var mixed:=true
			for k in range(16):
				var sample:=evaluate(ui.art,rig,Pose.cycle_plan(k/8.0,.75))
				mixed=mixed and sample.valid
			check(mixed,"element %d age %d moving/settling fields combine without folded geometry"%[spec,stage])
		# Real physics: move, reverse, stop, jump and recover with no fake steps.
		w.walk_timer=100
		w.actor.position=Vector2(220,w.FLOOR_Y-1)
		w.actor.velocity=Vector2.ZERO
		w.walk_to(430)
		await frames(14)
		w.walk_to(0)
		var backwards:=false
		var saw_turn:=false
		for i in range(80):
			await physics_frame
			if w.moving and absf(w.actor.velocity.x)>12 and signf(w.actor.velocity.x)!=w.visual_facing: backwards=true
			if w.turn_progress<1: saw_turn=true
		check(saw_turn and not backwards,"element %d brakes and pivots before accelerating in reverse"%spec)
		await frames(100)
		var still_gait:float=w.gait
		await frames(18)
		check(w.walk_presence<.01 and is_equal_approx(still_gait,w.gait),"element %d finishes the visible stride without fabricating steps"%spec)
		w.walk_timer=100
		w.jump()
		var start:Dictionary=ui.art.motion_plan()
		check(w.jump_prepare_duration>=.10 and start.pose==0,"element %d jump begins in its original grounded pose"%spec)
		var saw_air:=false
		var saw_landing:=false
		var full_recovery:=false
		for i in range(100):
			await physics_frame
			if w.is_airborne(): saw_air=true
			if w.land_recovery>.1:
				saw_landing=saw_landing or (w.actor.is_on_floor() and not w.is_airborne())
			if saw_landing and w.land_recovery<=.001: full_recovery=true
		check(saw_air and saw_landing and full_recovery,"element %d actual contact triggers bounded recovery then returns to rest"%spec)
		w.jump()
		ui._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		check(w.walk_presence==0 and w.land_recovery==0 and w.air_time==0 and not w.jump_queued,"element %d suspension clears visual motion state"%spec)
		ui._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	print("POSE MOTION TESTS: %d failures"%failures)
	quit(1 if failures else 0)
