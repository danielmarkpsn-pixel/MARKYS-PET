extends SceneTree
const Scene=preload("res://main.tscn")
const Pet=preload("res://scripts/pet_state.gd")
func _initialize()->void: call_deferred("run")
func capture(name:String)->void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	if img==null or img.is_empty(): push_error("Empty care rendering");quit(1);return
	if img.save_png(ProjectSettings.globalize_path("res://build/screenshots/care40-"+name+".png"))!=OK: quit(1)
func wait_time(seconds:float)->void: await create_timer(seconds).timeout
func offer(w)->void:
	w.pointer_down(w.prop.position)
	w.pointer_move(w.mouth_pos())
	w.pointer_up(w.mouth_pos())
func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/screenshots"))
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_care40_visual.json"
	root.add_child(ui);await process_frame
	ui.pet.start(1,"Maré",ui.now())
	ui.pet.growth_seconds=Pet.GROWTH_THRESHOLDS[1]
	ui.pet.needs=[40.,24.,90.,65.,100.,40.];ui.pet.inventory["root_soup"]=2;ui.pet.inventory["rune_cookie"]=2
	ui.market_use("rune_cookie");await wait_time(.25)
	var w=ui.art.world;w.walk_timer=99;offer(w)
	await wait_time(1.35);await capture("01-biscoito")
	ui.market_use("root_soup");await wait_time(.22)
	w=ui.art.world;w.walk_timer=99;offer(w)
	await wait_time(.72);await capture("02-gole")
	await wait_time(.95);await capture("03-tigela")
	ui.room=2;ui.redraw();await wait_time(.2)
	w=ui.art.world;w.walk_timer=99
	ui.choose_object("soap")
	w.pointer_down(w.prop.position)
	for y in [.60,.84]:
		for i in range(14):
			w.pointer_move(w.coat_world(Vector2(-.27 if i%2==0 else .27,y)))
			await wait_time(.045)
	w.pointer_up(w.prop.position);await wait_time(.25);await capture("04-espuma")
	w.begin_manual_rinse();await wait_time(1.10);await capture("05-enxague")
	await wait_time(1.65);await capture("06-limpo")
	ui.room=3;ui.redraw();await wait_time(.2)
	ui.choose_object("feather");await wait_time(.78);await capture("07-pluma")
	await wait_time(1.25)
	ui.choose_object("magic");await wait_time(1.0);await capture("08-magia")
	await wait_time(1.12)
	ui.room=0;ui.redraw();await wait_time(.2)
	ui.toggle_sleep();await wait_time(3.0);await capture("09-descanso")
	ui.toggle_sleep();await wait_time(.28);await capture("10-acordando")
	await wait_time(.95);await capture("11-espreguicar")
	quit()
