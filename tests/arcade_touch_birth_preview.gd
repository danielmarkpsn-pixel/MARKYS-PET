extends SceneTree
const Scene=preload("res://main.tscn")
const Games=preload("res://scripts/game_catalog.gd")
func _initialize()->void: call_deferred("run")
func capture(name:String)->void:
	await process_frame
	await RenderingServer.frame_post_draw
	var frame:=root.get_texture().get_image()
	if frame==null or frame.is_empty(): push_error("Empty frame: "+name);quit(1);return
	if frame.save_png(ProjectSettings.globalize_path("res://build/screenshots/v41-"+name+".png"))!=OK: quit(1)
func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/screenshots"))
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_v41_preview.json"
	for suffix in ["",".bak",".egg",".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+suffix))
	root.add_child(ui);await process_frame
	ui.selected=1;ui.start_incubation();ui.advance_incubation(83)
	await capture("01-ovo-no-ninho")
	ui.advance_incubation(180);ui.advance_birth(.46)
	await capture("02-casca-rachando")
	ui.advance_birth(.61)
	await capture("03-casca-aberta")
	ui.advance_birth(.36)
	await capture("04-salto")
	ui.advance_birth(.92)
	await capture("05-pouso")
	ui.advance_birth(3);await capture("06-nome-no-ninho")
	ui.name_field.text="Maré";ui.adopt()
	ui.pet.needs=[95.,95.,95.,75.,100.,50.]
	ui.change_room(1);await create_timer(.12).timeout
	await capture("07-transicao-cozinha")
	await create_timer(.52).timeout
	await capture("08-chegada-cozinha")
	ui.open_arcade();ui.choose_arcade_page(0);await capture("09-menu-arcade")
	ui.choose_arcade_page(1);await capture("10-menu-desafios")
	ui.choose_arcade_page(2);await capture("11-menu-corrida")
	ui.choose_arcade_page(3);await capture("12-menu-cristais")
	for key in Games.ORDER:
		ui.pet.reward_game(12,key)
		ui.pet.needs=[95.,95.,95.,75.,100.,50.]
		ui.open_station(key);ui.choose_level(3)
		if key=="match": await capture("13-niveis")
		ui.start_game(key,3)
		await create_timer(.35).timeout
		await capture("14-"+key+"-nivel3")
		ui.finish_game()
	quit()
