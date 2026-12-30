extends SceneTree
const Scene=preload("res://main.tscn")
func _initialize()->void: call_deferred("run")
func capture(name:String)->void:
	await process_frame
	await RenderingServer.frame_post_draw
	var frame:=root.get_texture().get_image()
	if frame==null or frame.is_empty(): push_error("Empty frame "+name);quit(1);return
	if frame.save_png(ProjectSettings.globalize_path("res://build/screenshots/v42-"+name+".png"))!=OK: quit(1)
func settle(seconds:float)->void:
	await create_timer(seconds).timeout
func travel(ui,dest:int)->void:
	ui.change_room(dest)
	for i in range(90):
		if ui.room==dest and not ui.portal_busy: return
		await settle(.1)
	push_error("Room transition timed out");quit(1)
func tap(c:Control,p:Vector2,logical:Vector2)->void:
	for down in [true,false]:
		var e:=InputEventScreenTouch.new();e.pressed=down;e.position=p*c.size/logical;c._gui_input(e)
func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/screenshots"))
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_v42_preview.json"
	for suffix in ["",".bak",".egg",".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+suffix))
	root.add_child(ui);await process_frame
	ui.pet.start(1,"Maré",ui.now());ui.pet.needs=[95.,95.,95.,85.,100.,70.]
	ui.screen="house";ui.room=0;ui.redraw()
	ui.art.world.walk_timer=100
	tap(ui.art,Vector2(412,160),Vector2(440,400))
	await capture("01-lampada")
	for i in range(6): tap(ui.art,ui.art.world.head_pos(),Vector2(440,400))
	await settle(.2);await capture("02-irritado")
	await settle(3)
	ui.toggle_sleep();await settle(2.5);await capture("03-dormindo")
	ui.change_room(2);await settle(.35);await capture("04-despertando")
	for i in range(90):
		if ui.room==2 and not ui.portal_busy: break
		await settle(.1)
	if ui.room!=2 or ui.pet.sleeping: push_error("Did not wake in bathroom");quit(1);return
	tap(ui.art,Vector2(402,181),Vector2(440,400))
	tap(ui.art,Vector2(63,174),Vector2(440,400))
	await settle(3.4)
	await capture("05-banheira")
	if ui.art.world.perch_progress<.8: push_error("Bathtub not reached");quit(1);return
	await travel(ui,3)
	tap(ui.art,Vector2(218,198),Vector2(440,400))
	await settle(2);await capture("06-jardim")
	ui.open_arcade();ui.choose_arcade_page(2);await capture("07-menu-aventura")
	ui.choose_arcade_page(3);await capture("08-menu-magia")
	for key in ["islands","wings","hurdles","blasts","lanterns"]:
		ui.pet.needs=[95.,95.,95.,85.,100.,70.]
		ui.pet.reward_game(12,key)
		ui.start_game(key,3)
		var g=ui.arcade
		await settle(.2)
		tap(g,Vector2(214,155 if key=="blasts" else 300),Vector2(428,470))
		await settle(.25)
		await capture("09-"+key)
		ui.finish_game()
	root.remove_child(ui);ui.queue_free();await process_frame
	quit()
