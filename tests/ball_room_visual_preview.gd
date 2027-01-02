extends SceneTree
const Scene=preload("res://main.tscn")
const Art=preload("res://scripts/art.gd")
func _initialize()->void:call_deferred("run")
func frames(n:int)->void:
	for i in range(n):await physics_frame
func capture(name:String)->void:
	await process_frame
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	if im==null or im.is_empty() or im.save_png(ProjectSettings.globalize_path("res://build/screenshots/v61-"+name+".png"))!=OK:
		push_error("CAPTURE FAILED: "+name);quit(1)
	else:print("CAPTURE: "+name)
func run()->void:
	DirAccess.make_dir_recursive_absolute("res://build/screenshots")
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_v61_visual.json"
	for suffix in ["",".bak",".egg",".tmp"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+suffix))
	root.add_child(ui);await process_frame
	ui.pet.start(0,"Flamy",ui.now());ui.pet.needs=[95.,95.,95.,85.,100.,80.]
	ui.room=3;ui.screen="house";ui.redraw();await frames(10)
	var w=ui.art.world
	w.walk_timer=100;w.bond=80;w.actor.position=Vector2(190,w.FLOOR_Y-1);w.target_x=w.actor.position.x
	w.prop.freeze=true;w.ball_depth=0.0;w.place_held_prop(Vector2(270,285))
	w.pointer_down(w.ball_visual_position());w.pointer_move(Vector2(270,295));w.throw_velocity=Vector2.ZERO
	await capture("01-mira-a-bola")
	w.pointer_up(Vector2(270,295))
	var guard:=0
	while w.ball_phase!="seek" and guard<120:await physics_frame;guard+=1
	await frames(8);await capture("02-persegue")
	guard=0
	while w.ball_phase!="prepare" and guard<400:await physics_frame;guard+=1
	if w.ball_phase!="prepare":push_error("CAPTURE FAILED: no preparation");quit(1);return
	await frames(3);await capture("03-prepara")
	guard=0
	while w.ball_phase=="prepare" and w.ball_phase_left>w.ball_prepare_duration*.34 and guard<100:await physics_frame;guard+=1
	await capture("04-pata-erguida")
	guard=0
	while w.ball_strike_t<0 and guard<120:await physics_frame;guard+=1
	if w.ball_strike_t<0:push_error("CAPTURE FAILED: no contact");quit(1);return
	await capture("05-contato")
	await frames(10);await capture("06-acompanha")
	await frames(60);await capture("07-passe")
	# Five rooms, ball projected into the back and near floor.
	for room in range(5):
		ui.room=room;ui.redraw();await frames(4)
		w=ui.art.world;w.select_prop("ball");w.walk_timer=100
		w.ball_depth=.8;w.prop.freeze=true;w.place_held_prop(Vector2(300,317))
		w.actor.position=Vector2(185,w.FLOOR_Y-1);w.depth=.4;w.target_depth=.4;w.target_x=185
		await capture("room-%d"%room)
	ui.release_presentation_audio();await create_timer(.35).timeout
	root.remove_child(ui);ui.queue_free();w=null;ui=null;await process_frame;await process_frame;quit()
