extends SceneTree
const Scene=preload("res://main.tscn")
const Garden=preload("res://scripts/garden_catalog.gd")
func _initialize()->void: call_deferred("run")
func frames(n:int)->void:
	for i in range(n):await physics_frame
func capture(name:String)->void:
	await process_frame
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	if im==null or im.is_empty() or im.save_png("res://build/screenshots/v60-"+name+".png")!=OK:
		push_error("CAPTURE FAILED: "+name);quit(1)
func run()->void:
	DirAccess.make_dir_recursive_absolute("res://build/screenshots")
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_v60_visual.json"
	for suffix in ["",".bak",".egg",".tmp"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+suffix))
	root.add_child(ui);await process_frame
	ui.pet.start(3,"Celeste",ui.now())
	ui.pet.coins=100
	ui.pet.needs=[95.,50.,95.,85.,100.,70.]
	ui.room=3;ui.screen="house";ui.redraw()
	var stamp:float=ui.now()
	ui.pet.garden_plots[0]=Garden.new_plot("valley",3,stamp-120)
	ui.pet.garden_plots[1]=Garden.new_plot("elemental",3,stamp-2000)
	ui.pet.garden_plots[1].watered=stamp-600
	ui.pet.garden_plots[2]=Garden.new_plot("nectar",3,stamp-5000)
	ui.pet.garden_plots[2].watered=stamp-4000
	ui.refresh_stats();await frames(6);await capture("01-jardim-vivo")
	ui.open_garden();await frames(4);await capture("02-cultivos")
	ui.pet.garden_plots[0].planted=stamp-500
	ui.refresh_garden();await capture("03-sede")
	ui.garden_action(0);await capture("04-rega")
	ui.garden_action(2);await capture("05-colheita")
	ui.select_crop("nectar");ui.garden_action(2);await capture("06-plantio")
	ui.room=2;ui.screen="house";ui.redraw();await frames(5)
	var w=ui.art.world
	w.walk_timer=100;w.actor.position=Vector2(w.bath_approach(),w.FLOOR_Y);w.target_x=w.actor.position.x
	w.request_room_object("tub")
	var guard:=0
	while w.bath_jump_t<0 and guard<200:await physics_frame;guard+=1
	await frames(6);await capture("07-preparacao")
	await frames(23);await capture("08-salto")
	await frames(40);await capture("09-contato")
	w.start_care("soap")
	await frames(65);await capture("10-espuma")
	guard=0
	while not w.shower_on() and guard<400:await physics_frame;guard+=1
	await frames(10);await capture("11-enxague")
	guard=0
	while w.bath_jump_t<0 and guard<300:await physics_frame;guard+=1
	await frames(24);await capture("12-saida")
	guard=0
	while w.shake_t<0 and guard<200:await physics_frame;guard+=1
	await frames(18);await capture("13-secagem")
	await frames(95);await capture("14-patas-secas")
	ui.release_presentation_audio();await create_timer(.35).timeout
	root.remove_child(ui);ui.queue_free();w=null;ui=null;await process_frame;await process_frame
	quit()
