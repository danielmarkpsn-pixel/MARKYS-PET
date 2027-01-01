extends SceneTree
# Render the actual gameplay view and model at real positions, not mockups.
const Scene=preload("res://main.tscn")
const Dash=preload("res://scripts/dash_run.gd")
func _initialize()->void: call_deferred("preview")
func shot(name:String)->void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	if img==null or img.is_empty() or img.save_png(ProjectSettings.globalize_path("res://build/screenshots/v50-"+name+".png"))!=OK:
		printerr("Failed capture "+name);quit(1)
	else: print("CAPTURE: "+name)
func scenario(view,zone:int,action:String,seed_value:int)->void:
	view.run=Dash.new()
	var r=view.run
	r.difficulty=zone+1
	r.independent_stamina=true
	r.start(seed_value)
	r.countdown=0
	r.distance=48.0
	r.elapsed=8.0
	r.next_wave=220.0
	r.speed=23.0
	r.objects.clear()
	r.passed.clear()
	r.waves.clear()
	r.lane=1
	r.lane_pos=1.0
	r.lane_from=1.0
	r.lane_age=r.lane_duration
	r.add_object("rock",0,62.0)
	r.add_object("fire",1,70.0)
	r.add_object("arch",2,82.0)
	r.add_object("thorns",0,111.0)
	for gap in [8.0,15.0,22.0,30.0,40.0,58.0,66.0,77.0,92.0]:
		r.add_object("crystal",1 if gap<20 else 2 if gap<35 else 1,r.distance+gap)
	r.add_object("shield",2,99.0)
	r.add_object("magnet",0,120.0)
	r.crystals=12
	r.combo=7
	view.camera_lane=0
	view.camera_curve=view.curve_slope(r.distance)
	view.run_phase=1.3
	if action=="jump":
		r.jump_age=Dash.JUMP_DURATION*.46
		r.add_object("fire",1,49.3)
	elif action=="slide":
		r.slide_left=.58
		r.add_object("arch",1,49.0)
	view.queue_redraw()
func preview()->void:
	DirAccess.make_dir_recursive_absolute("res://build/screenshots")
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_v50_runner_preview.json"
	root.add_child(ui);await process_frame
	ui.pet.start(0,"Flamy",ui.now())
	ui.pet.needs=[95.,90.,100.,80.,100.,65.]
	ui.start_game("dash")
	var view=ui.arcade
	ui.set_process(false)
	view.set_process(false)
	scenario(view,0,"run",32)
	await shot("01-cascatas")
	scenario(view,1,"jump",32)
	await shot("02-floresta")
	scenario(view,2,"slide",32)
	await shot("03-caverna")
	scenario(view,0,"run",32)
	view.run.distance=210.0
	view.run.objects.clear()
	view.run.add_object("rock",1,225.0)
	for z in [12.,23.,40.,49.,62.]: view.run.add_object("crystal",2,210.0+z)
	view.queue_redraw()
	await shot("04-curva")
	ui.release_presentation_audio()
	await create_timer(.4).timeout
	root.remove_child(ui);ui.queue_free();view=null;ui=null
	await process_frame;await process_frame
	await create_timer(.3).timeout
	quit()
