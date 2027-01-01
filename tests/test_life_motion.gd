extends SceneTree
const Scene=preload("res://main.tscn")
const Pet=preload("res://scripts/pet_state.gd")
const Rig=preload("res://scripts/draco_life_motion.gd")
const Mouth=preload("res://scripts/draco_mouth_motion.gd")
var failures:=0
func _initialize()->void: call_deferred("run")
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else: failures+=1; printerr("FAIL: "+msg)
func frames(n:int)->void:
	for i in range(n): await physics_frame
	await process_frame

func run()->void:
	check(Rig.blink_curve(0)==0 and Rig.blink_curve(.4)==1 and Rig.blink_curve(1)==0,"blink closes quickly and eases open")
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_life_motion_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.add_child(ui)

	var rig:=Rig.new()
	for spec in range(6):
		ui.pet.start(spec,Pet.SPECIES[spec].name,ui.now())
		ui.pet.needs=[65.0,85.0,85.0,75.0,100.0,60.0]
		ui.screen="house"; ui.room=1; ui.redraw()
		var world=ui.art.world
		world.walk_timer=100
		world.target_x=world.actor.position.x
		world.actor.velocity=Vector2.ZERO
		for stage in range(5):
			ui.pet.growth_seconds=Pet.GROWTH_THRESHOLDS[stage]
			ui.refresh_stats()
			var form:Dictionary=ui.art.form_sprite()
			var tex:Texture2D=form.tex
			rig.prepare(spec,stage,form.region,Vector2(tex.get_size()))
			var ok:=rig.landmarks.size()==8 and rig.points.size()>500 and rig.points.size()<2500
			for l in rig.landmarks:
				ok=ok and l.x>0 and l.y>0 and l.x<1 and l.y<1 and l.z>0 and l.w>0
			check(ok,"species %d age %d eight unique anatomical landmarks inside the actual crop"%[spec,stage])
			rig.reset(spec,stage)
			# Fully closed eyes and strongest normal gaze, respiration and tips.
			rig.eyes=1
			rig.gaze=Vector2(.65,-.65)
			rig.head=Vector2(.7,-.7)
			rig.jaw=.7; rig.breath=.8; rig.tip_a=1; rig.tip_b=-1; rig.tail=1
			rig.update_mesh()
			var min_area:=100.0
			var min_point:=Vector2.ZERO
			var max_move:=0.0
			for i in range(rig.points.size()):
				max_move=maxf(max_move,rig.points[i].distance_to(rig.frame[i]))
			for i in range(0,rig.indices.size(),3):
				var a:=rig.indices[i]; var b:=rig.indices[i+1]; var c:=rig.indices[i+2]
				var base:float=(rig.points[b]-rig.points[a]).cross(rig.points[c]-rig.points[a])
				var moved:float=(rig.frame[b]-rig.frame[a]).cross(rig.frame[c]-rig.frame[a])
				var ratio:=moved/maxf(.0000001,base)
				if ratio<min_area: min_point=rig.points[a]; min_area=ratio
			check(min_area>0.01 and max_move<.12,"species %d age %d continuous mesh remains unfolded (min area %.3f at %s)"%[spec,stage,min_area,str(min_point)])
			var floor:=Vector2(.5,1)
			check(rig.deformed(floor,rig.influences(floor)).distance_to(floor)<.002,"species %d age %d breathing and tips do not slide paws"%[spec,stage])
			var eye:=rig.landmarks[0]
			var up:=Vector2(eye.x,eye.y-eye.w*.62)
			var down:=Vector2(eye.x,eye.y+eye.w*.62)
			var closed:float=rig.deformed(down,rig.influences(down)).y-rig.deformed(up,rig.influences(up)).y
			rig.eyes=0
			var opened:float=rig.deformed(down,rig.influences(down)).y-rig.deformed(up,rig.influences(up)).y
			check(closed<opened*.40 and closed>0,"species %d age %d true local eyelid compression"%[spec,stage])
			rig.reset(spec,stage)
			var mouth:=rig.mouth_uv()
			rig.jaw=.85
			check(rig.mouth_uv().distance_to(mouth)>.002,"species %d age %d original muzzle moves during chewing"%[spec,stage])
			# v0.30: aperture stretches ORIGINAL lip pixels, not a removable
			# face patch. Verify the maximum funny bite and closed pose.
			rig.reset(spec,stage)
			rig.meal_strength=1
			var m:Dictionary=rig.mouth_profile
			var lip:Vector2=m.center
			var lower:=lip+Vector2(0,float(m.depth))
			rig.mouth_open=0
			var closed_gap:=rig.deformed(lower,rig.influences(lower)).y-rig.deformed(lip,rig.influences(lip)).y
			rig.mouth_open=1
			var open_gap:=rig.deformed(lower,rig.influences(lower)).y-rig.deformed(lip,rig.influences(lip)).y
			check(open_gap>float(m.depth)*1.45 and open_gap>closed_gap*2.5,"species %d age %d wide comic opening and real closure"%[spec,stage])
			var oral_min:=100.0
			var oral_max:=0.0
			rig.eyes=.45; rig.head=Vector2(.55,-.35); rig.gaze=Vector2(.5,-.2); rig.breath=.55
			for aperture in [0.0,.19,.5,1.0]:
				rig.mouth_open=aperture
				rig.update_mesh()
				for i in range(0,rig.indices.size(),3):
					var a:=rig.indices[i]; var b:=rig.indices[i+1]; var c:=rig.indices[i+2]
					var area:float=(rig.points[b]-rig.points[a]).cross(rig.points[c]-rig.points[a])
					var moved:float=(rig.frame[b]-rig.frame[a]).cross(rig.frame[c]-rig.frame[a])
					oral_min=minf(oral_min,moved/maxf(.0000001,area))
				for i in range(rig.points.size()):
					oral_max=maxf(oral_max,rig.frame[i].distance_to(rig.points[i]))
			check(oral_min>.015 and oral_max<.18,"species %d age %d aperture mesh unfolded across bite (min %.3f max %.3f)"%[spec,stage,oral_min,oral_max])
			if spec in [2,5]:
				var triangulates:=true
				for aperture in [.08,.19,.5,1.0]:
					rig.mouth_open=aperture
					var contour:=PackedVector2Array()
					for p in Mouth.cavity_points(m,aperture):
						contour.append(rig.deformed(p,rig.influences(p)))
					triangulates=triangulates and Geometry2D.triangulate_polygon(contour).size()>0
				check(triangulates,"species %d age %d cavity follows the original smile without overlapping itself"%[spec,stage])
			# Wait for the actual rendered rig rather than counting physics ticks:
			# first scene setup can batch several ticks before its first draw.
			world.art_mouth_valid=false
			for attempt in range(30):
				await process_frame
				if world.art_mouth_valid: break
			check(world.art_mouth_valid and world.mouth_pos().distance_to(world.visual_feet())>20,"species %d age %d care target follows drawn muzzle"%[spec,stage])
		# The real world supplies a touch target and food; ensure smoothing,
		# chewing and the existing care reward are tied to the same action.
		world.walk_timer=100
		world.pressed=true
		world.pointer=world.visual_feet()+Vector2(100,-100)
		await frames(20)
		check(ui.art.life.gaze.x>.10,"species %d gaze follows the actual finger"%spec)
		world.pointer=world.visual_feet()+Vector2(-100,-100)
		await frames(25)
		check(ui.art.life.gaze.x<-.10,"species %d eyes smoothly follow reversed attention"%spec)
		world.pressed=false
		world.start_care("fruit")
		await frames(100)
		var chewing:=false
		for i in range(100):
			await physics_frame
			chewing=chewing or ui.art.life.jaw>.20
		check(chewing,"species %d jaw flexes during actual care animation"%spec)
		await frames(120)
		check(world.care_kind=="" and ui.pet.needs[0]>65,"species %d care still completes and updates hunger"%spec)
	var last_world=ui.art.world
	ui.art.mood="angry"
	last_world.start_care("fruit")
	await frames(10)
	var before:float=last_world.care_t
	last_world.start_care("fruit")
	check(is_equal_approx(before,last_world.care_t),"repeated care tap does not restart the same bite timeline")
	check(ui.art.sprite_selection().source=="growth" and last_world.art_mouth_valid,"grumpy Draco uses its real face to eat without masking urgent mood tint")
	last_world.start_care("ball")
	check(last_world.care_kind=="" and last_world.prop_kind=="ball","changing toy cancels unfinished feeding")
	last_world.start_care("fruit")
	last_world.set_sleeping(true)
	check(last_world.care_kind=="" and last_world.care_t==0,"sleep cancels a pending care animation")
	last_world.set_sleeping(false)
	# Evaluate the complete blink sequence, not an arbitrary final frame
	# which can coincide with a separate random sideways glance.
	for spec in range(6):
		var valid:=true
		for seed_value in range(24):
			rig.rng.seed=seed_value+100*spec
			rig.reset(spec,1);rig.micro.reset(spec,1,seed_value+400)
			rig.blink_wait=.05
			var seen:=false
			var reopened:=false
			for i in range(44):
				rig.step(1.0/60,spec,1,"happy",false,Vector2.ZERO,0,"",0,0,3)
				seen=seen or rig.eyes>.88
				if seen and rig.blink_time<0 and rig.eyes<.05:reopened=true
			valid=valid and seen and reopened
		check(valid,"species %d closes and reopens timed eyes across 24 seeded blink sequences"%spec)
	rig.reset(0,1)
	for i in range(30): rig.step(1.0/60,0,1,"tired",true,Vector2.ONE,0,"",0,0,3)
	check(rig.eyes>.95 and rig.gaze.length()<.01,"rest suppresses gaze and closes eyelids")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	print("LIFE MOTION TESTS: %d failures"%failures)
	quit(1 if failures else 0)
