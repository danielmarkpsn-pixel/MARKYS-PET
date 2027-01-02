extends SceneTree
const Scene=preload("res://main.tscn")
const Birth=preload("res://scripts/draco_birth_motion.gd")
func _initialize()->void:call_deferred("run")
func capture(name:String)->void:
	await create_timer(.20).timeout
	await process_frame
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	if img==null or img.is_empty() or img.save_png(ProjectSettings.globalize_path("res://build/screenshots/v46-"+name+".png"))!=OK:
		printerr("Failed capture "+name);quit(1)
func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/screenshots"))
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_v46_preview.json"
	for suffix in ["",".bak",".egg",".tmp"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+suffix))
	root.add_child(ui);await process_frame
	ui.selected=1;ui.start_incubation();ui.advance_incubation(40);ui.set_process(false);await create_timer(.40).timeout
	await capture("01-ovo")
	ui.advance_incubation(20);ui.advance_birth(.6);await create_timer(.40).timeout
	await capture("02-rachaduras")
	ui.advance_birth(1.45);await capture("03-espiando")
	ui.advance_birth(1.24);await capture("04-salto")
	ui.advance_birth(Birth.DURATION);await capture("05-nascimento")
	ui.name_field.text="Maré";ui.adopt();ui.pet.needs=[95.,95.,45.,75.,100.,50.];ui.pet.sleeping=true
	ui.open_arcade();ui.room=0;ui.home();await create_timer(.4).timeout
	await capture("06-cama")
	ui.open_arcade();ui.open_station("dash");ui.open_arcade_tutorial();await create_timer(.4).timeout
	await capture("07-tutorial")
	ui.start_game("dash",1);ui.arcade.run.countdown=0;await create_timer(2.5).timeout
	await capture("08-corrida")
	ui.finish_game();ui.start_game("hurdles",1);ui.arcade.started=true;await create_timer(1.5).timeout
	await capture("09-trilha")
	ui.release_presentation_audio()
	await create_timer(.35).timeout
	root.remove_child(ui);ui.queue_free();await process_frame
	await create_timer(.25).timeout
	quit()
