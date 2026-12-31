extends SceneTree
const Scene=preload("res://main.tscn")
const Rules=preload("res://scripts/dragon_trials_state.gd")
func _initialize()->void:call_deferred("run")
func capture(name:String)->void:
	await create_timer(.20).timeout
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	if img==null or img.is_empty() or img.save_png(ProjectSettings.globalize_path("res://build/screenshots/v48-"+name+".png"))!=OK:
		printerr("Failed capture "+name);quit(1)
	else:print("CAPTURE: "+name)
func refresh(board)->void:
	board.snapshot=board.sim.snapshot();board.queue_redraw()
func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/screenshots"))
	var ui=Scene.instantiate();ui.pet.save_path="user://encantics_trials_preview48.json"
	root.add_child(ui);await process_frame
	ui.pet.start(0,"Flamy",ui.now());ui.pet.needs=[100.,100.,100.,90.,100.,70.]
	ui.open_trials();await capture("01-menu")
	ui.open_trial_detail(0);await capture("02-rules")
	ui.start_trial_solo();await process_frame
	var b=ui.trial_board;b.countdown=0;b.sim.begin();b.sim.command(0,Vector2(0,1))
	await create_timer(4.0).timeout
	await capture("03-mountain")
	b.sim.rocks.append({"id":999,"p":Vector2(b.sim.players[0].p.x,b.sim.players[0].p.y+25),"r":39.0,"speed":190.0,"roll":0.0,"hit":[]})
	await create_timer(.16).timeout;await capture("04-impact")
	ui.abandon_trial();ui.open_trial_detail(1);ui.start_trial_solo();await process_frame
	b=ui.trial_board;b.countdown=0;b.sim.begin();await create_timer(.45).timeout
	await capture("05-guardian-asleep")
	b.sim.wake_phase="warning";b.sim.wake_timer=.8;refresh(b);await capture("06-wakes")
	b.sim.wake_phase="sweep";b.sim.wake_timer=2.6;b.sim.sweep_id=1;b.sim.players[0].armor=7;b.sim.players[0].double=8;b.sim.command(0,Vector2.ZERO,"jump");refresh(b)
	await capture("07-chain-powers")
	ui.abandon_trial();ui.open_trial_detail(2);ui.start_trial_solo();await process_frame
	b=ui.trial_board;b.countdown=0;b.sim.begin();b.sim.spawn_due=90
	b.sim.chains.append({"id":122,"kind":"high","y":270.0,"hit":[]});b.sim.chains.append({"id":123,"kind":"low","y":155.0,"hit":[]})
	refresh(b);await capture("08-flight")
	b.sim.command(0,Vector2.ZERO,"duck");b.sim.command(1,Vector2.ZERO,"jump");refresh(b);await capture("09-flight-actions")
	b.sim.drop_player(1);b.sim.drop_player(2);b.sim.drop_player(3);b.sim.tick();ui.finish_trial(ui.trial_session,b.sim.snapshot());await capture("10-result")
	ui.release_presentation_audio();await create_timer(.4).timeout
	root.remove_child(ui);ui.queue_free();b=null;ui=null;await process_frame;await process_frame;await create_timer(.3).timeout
	quit()
