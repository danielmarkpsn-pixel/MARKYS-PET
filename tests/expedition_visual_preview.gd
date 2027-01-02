extends SceneTree
const Scene=preload("res://main.tscn")
const C=preload("res://scripts/trial_campaign.gd")
func _initialize()->void:call_deferred("run")
func capture(name:String)->void:
 await create_timer(.35).timeout
 await RenderingServer.frame_post_draw
 var img:=root.get_texture().get_image()
 if img==null or img.is_empty() or img.save_png(ProjectSettings.globalize_path("res://build/screenshots/v59-"+name+".png"))!=OK:
  printerr("CAPTURE FAILED: "+name);quit(1)
 else:print("CAPTURE: "+name)
func run()->void:
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/screenshots"))
 var ui=Scene.instantiate();ui.pet.save_path="user://v59_preview.json"
 for ext in ["",".bak",".expeditions",".expeditions.bak"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+ext))
 root.add_child(ui);await process_frame
 ui.pet.start(0,"Flamy",ui.now());ui.pet.needs=[100.,100.,100.,90.,100.,75.]
 ui.open_trial_detail(0);ui.open_trials_campaign();await capture("01-map")
 ui.select_trial_mission(1);await capture("02-briefing")
 ui.start_trial_mission();await process_frame
 var b=ui.trial_board;b.countdown=0;b.sim.begin();b.sim.spawn_rocks()
 b.sim.rocks[0].p=Vector2(180,160)
 b.sim.command(0,Vector2(0,1));await capture("03-mountain")
 b.sim.players[0].p.y=b.sim.summit;b.sim.tick();ui.finish_trial(ui.trial_session,b.sim.snapshot())
 await create_timer(1.5).timeout;await capture("04-result")
 ui.open_trial_detail(1);ui.open_trials_campaign();ui.select_trial_mission(1);await capture("05-vault-briefing")
 ui.start_trial_mission();await process_frame
 b=ui.trial_board;b.countdown=0;b.sim.begin()
 b.sim.spawn_item("double",Vector2(130,340));b.sim.spawn_item("armor",Vector2(290,335))
 await capture("06-vault")
 ui.abandon_trial();ui.open_trial_detail(2);ui.open_trials_campaign();ui.select_trial_mission(1)
 ui.start_trial_mission();await process_frame
 b=ui.trial_board;b.countdown=0;b.sim.begin();b.sim.spawn_due=90
 b.sim.chains.append({"id":90,"kind":"low","y":280.0,"hit":[]})
 b.sim.command(0,Vector2.ZERO,"jump")
 await create_timer(.32).timeout
 b.snapshot=b.sim.snapshot();b.set_paused(true);b.paused=false;b.set_process(false);b.queue_redraw()
 await capture("07-airborne")
 ui.release_presentation_audio();await create_timer(.35).timeout
 root.remove_child(ui);ui.queue_free();b=null;ui=null;await process_frame;await process_frame;quit()
