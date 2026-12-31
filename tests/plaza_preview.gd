extends SceneTree
const Scene=preload("res://main.tscn")
const Plaza=preload("res://scripts/social_plaza.gd")
const Journal=preload("res://scripts/cup_journal.gd")
func _initialize()->void: call_deferred("run")
func capture(name:String)->void:
	await create_timer(.36).timeout
	await process_frame
	await RenderingServer.frame_post_draw
	var frame:=root.get_texture().get_image()
	if frame==null or frame.is_empty(): push_error("Empty frame "+name);quit(1);return
	if frame.save_png(ProjectSettings.globalize_path("res://build/screenshots/v44-"+name+".png"))!=OK: quit(1)
func tap(g:Control,p:Vector2)->void:
	for down in [true,false]:
		var e:=InputEventScreenTouch.new();e.pressed=down;e.position=p*g.size/Vector2(Plaza.W,Plaza.H);g._gui_input(e)
func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/screenshots"))
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_v44_preview.json"
	for suffix in ["",".bak",".egg",".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+suffix))
	root.add_child(ui);await process_frame
	ui.pet.start(1,"Maré",ui.now());ui.pet.needs=[95.,95.,96.,85.,100.,70.]
	ui.room=3;ui.screen="house";ui.redraw();await capture("01-jardim")
	ui.open_plaza()
	var g=ui.plaza
	g.set_process(false)
	await capture("02-praca")
	for a in g.actors: a.ai=1000.
	tap(g,Vector2(220,100))
	for i in range(250):
		g.advance(.02)
		if g.actors[0].action=="fountain": break
	g.queue_redraw();await capture("03-fonte")
	var rival:Dictionary=g.actors[1]
	tap(g,rival.p-Vector2(0,g.actor_height(rival)*.48))
	for i in range(250):
		g.advance(.02)
		if g.actors[0].action=="greet": break
	g.queue_redraw();await capture("04-cumprimento")
	# A real partial result reconstructed from the saved round.
	ui.cup.begin(ui.pet.species,ui.pet.generation,ui.pet.slot_id,1)
	ui.cup.record_round(ui.cup.next_key(),{"complete":true,"scores":[20,15,9,6]})
	Journal.persist(ui.pet.cup_book,ui.cup)
	ui.pet.save();ui.pet.load_save(ui.now())
	ui.open_competition_cup();await capture("05-copa-retomada")
	# The greeting plays several seconds of actual Foley. Let the audio
	# server release the playback before shutting down the graphical runner.
	for fx in ui.foley_players:
		fx.stop()
		fx.stream=null
	rival={}
	g=null
	await create_timer(.5).timeout
	root.remove_child(ui);ui.queue_free()
	ui=null
	await process_frame
	await process_frame
	await create_timer(.25).timeout
	quit()
