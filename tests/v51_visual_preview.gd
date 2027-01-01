extends SceneTree
const Scene=preload("res://main.tscn")
const Birth=preload("res://scripts/draco_birth_motion.gd")
func _initialize()->void:call_deferred("run")
func capture(name:String)->void:
	await create_timer(.16).timeout
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path("res://build/screenshots/v51-"+name+".png"))
func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/screenshots"))
	var ui=Scene.instantiate();ui.pet.save_path="user://v51_preview.json"
	for suffix in ["",".bak",".egg",".tmp"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+suffix))
	root.add_child(ui);await process_frame
	ui.selected=2;ui.start_incubation();ui.advance_incubation(60);ui.advance_birth(3.2)
	await capture("birth-peek")
	ui.advance_birth(1.55);await capture("birth-leap")
	ui.advance_birth(3.0)
	ui.name_field.text="Leafy";ui.adopt();await create_timer(.6).timeout
	ui.pet_says("Eu tô com fome, me alimenta?",true);await capture("home")
	ui.open_trials();ui.open_trial_detail(1);ui.start_trial_solo();await process_frame
	var b=ui.trial_board;b.countdown=0;b.sim.begin();await capture("vault")
	ui.abandon_trial();ui.open_trial_detail(2);ui.start_trial_solo();await process_frame
	b=ui.trial_board;b.countdown=0;b.sim.begin();b.sim.spawn_due=99
	b.sim.chains.append({"id":12,"kind":"high","y":275.0,"hit":[]});b.sim.chains.append({"id":13,"kind":"low","y":395.0,"hit":[]})
	await capture("sky")
	ui.release_presentation_audio();await create_timer(.3).timeout
	root.remove_child(ui);ui.queue_free();b=null;ui=null;await process_frame;await process_frame;quit()
