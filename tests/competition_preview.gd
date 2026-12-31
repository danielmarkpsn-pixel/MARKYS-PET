extends SceneTree
# Graphical validation captures actual live boards and the standings view.
const Scene=preload("res://main.tscn")
const Arena=preload("res://scripts/competition_arena.gd")
const Games=preload("res://scripts/game_catalog.gd")
func _initialize()->void: call_deferred("run")
func capture(name:String)->void:
	await create_timer(.32).timeout
	await process_frame
	await RenderingServer.frame_post_draw
	var frame:=root.get_texture().get_image()
	if frame==null or frame.is_empty(): push_error("Empty frame "+name);quit(1);return
	if frame.save_png(ProjectSettings.globalize_path("res://build/screenshots/v43-"+name+".png"))!=OK: quit(1)
func tap(g:Control,p:Vector2)->void:
	for down in [true,false]:
		var e:=InputEventScreenTouch.new();e.pressed=down;e.position=p*g.size/Vector2(Arena.W,Arena.H);g._gui_input(e)
func healthy(ui)->void:
	ui.pet.needs=[95.,95.,96.,85.,100.,70.];ui.pet.sleeping=false
func wait_time(t:float)->void:
	await create_timer(t).timeout
func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/screenshots"))
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_v43_preview.json"
	for suffix in ["",".bak",".egg",".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+suffix))
	root.add_child(ui);await process_frame
	ui.pet.start(1,"Maré",ui.now());healthy(ui);ui.screen="house";ui.redraw()
	for k in Games.COMPETITIONS: ui.pet.reward_game(12,k)
	healthy(ui);ui.open_arcade();ui.choose_arcade_page(4);await capture("01-menu-arena")
	ui.open_competition_cup();await capture("02-copa")
	# Capture the three original courts during play, not just a menu.
	for key in Games.COMPETITIONS:
		healthy(ui);ui.start_game(key,1)
		var g=ui.arcade
		tap(g,Vector2(214,447) if key=="rune_claim" else Vector2(214,313) if key=="orb_match" else Vector2(100,365))
		await wait_time(2.5)
		await capture("03-"+key)
		ui.finish_game()
	# A deterministic visual fixture of the cup progress after real rounds.
	healthy(ui);ui.open_competition_cup()
	ui.cup.begin(ui.pet.species,ui.pet.generation,ui.pet.slot_id,1)
	for k in Games.COMPETITIONS:
		ui.start_cup_round()
		var g=ui.arcade;g.set_process(false);tap(g,g.actors[0].p)
		if g.mode=="orb_match":g.team_scores.assign([2,1]);g.orb_medals=12
		else:
			for i in range(4):g.actors[i].points=[24,18,9,3][i]
		g.elapsed=g.duration-.01;g.advance(.02)
		await process_frame;await process_frame
		if ui.screen!="result" or not ui.cup_round_recorded:push_error("Competition result not reached");quit(1);return
		if ui.cup.cursor==1:await capture("04-resultado")
		healthy(ui);ui.open_competition_cup()
		if ui.cup.cursor==1:await capture("05-classificacao-parcial")
	await capture("06-classificacao-final")
	ui.release_presentation_audio()
	await create_timer(.35).timeout
	root.remove_child(ui);ui.queue_free();ui=null;await process_frame
	await create_timer(.25).timeout
	quit()
