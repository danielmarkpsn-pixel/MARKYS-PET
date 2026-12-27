extends SceneTree
const Scene=preload("res://main.tscn")
const Voice=preload("res://scripts/draco_voice.gd")
const DATA=preload("res://scripts/pet_state.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else:
		failures+=1
		printerr("FAIL: "+msg)
func _initialize()->void: call_deferred("run")
func healthy(ui)->void:
	ui.pet.needs=[95.0,95.0,95.0,80.0,100.0,50.0]
	ui.pet.sleeping=false
func run()->void:
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_arcade_all_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.add_child(ui)
	await process_frame
	var portraits:Dictionary={}
	for spec in range(6):
		ui.pet.start(spec,DATA.SPECIES[spec].name,ui.now())
		ui.pet.growth_seconds=ui.pet.thresholds()[spec%5]
		healthy(ui)
		ui.start_game("stars")
		check(ui.game_symbols.size()==9 and ui.game_symbols[ui.game_target].visible and ui.game_symbols[ui.game_target].species==spec,"element %d reflex board has its own emblem" % spec)
		var prev:int=ui.game_target
		ui.game_cells[(prev+1)%9].pressed.emit()
		check(ui.game_hits==0,"element %d wrong reflex target does not score" % spec)
		for i in range(20): ui.game_cells[ui.game_target].pressed.emit()
		check(ui.screen=="result" and ui.game_hits==20 and ui.game_reward==40,"element %d reflex game completes at score cap" % spec)
		healthy(ui)
		ui.start_game("catch")
		var g=ui.arcade
		g.set_process(false)
		portraits[str(g.draco_texture.resource_path)+str(g.draco_region)]=true
		check(g.species==spec and g.growth_stage==spec%5 and g.accent==Color(DATA.SPECIES[spec].color),"element %d catch uses its own age and color" % spec)
		# Exercise real falling objects and the player following touch input.
		g.spawn=99
		g.press_at(Vector2(121,405))
		g.objects.clear(); g.objects.append({"x":121.0,"y":150.0,"speed":200.0,"bad":false})
		for i in range(90): g._process(1.0/60)
		check(g.score==1 and absf(g.player_x-121)<1,"element %d catching falling item works over time" % spec)
		for i in range(3):
			g.objects.clear(); g.objects.append({"x":121.0,"y":370.0,"speed":205.0,"bad":true})
			for frame in range(15): g._process(1.0/60)
		check(g.lives==0 and not g.active,"element %d catching three hazards ends game" % spec)
		ui.finish_game()
		healthy(ui)
		# A queued finish from the previous game must not end the new game.
		ui.start_game("runner")
		await process_frame
		g=ui.arcade
		check(ui.screen=="game" and g!=null and g.species==spec,"element %d runner starts despite stale completion signal" % spec)
		g.set_process(false)
		g.spawn=99
		g.objects.clear(); g.objects.append({"x":154.0,"height":55.0,"scored":false})
		g.press_at(Vector2(90,260))
		for i in range(42): g._process(1.0/60)
		check(g.score==2 and g.lives==3,"element %d timed jump clears obstacle" % spec)
		g.player_y=405;g.vy=0
		g.objects.clear(); g.objects.append({"x":104.0,"height":40.0,"scored":false})
		g._process(.04)
		check(g.lives==2,"element %d runner collision costs life" % spec)
		ui.finish_game()
		healthy(ui)
		ui.start_game("memory")
		g=ui.arcade
		g.set_process(false)
		var first:int=0
		var wrong:int=1
		while g.cards[first]==g.cards[wrong]: wrong+=1
		g.press_at(g.card_rect(first).get_center())
		g.press_at(g.card_rect(wrong).get_center())
		check(g.score==0 and g.open_cards.size()==2,"element %d incorrect memory pair stays visible before hiding" % spec)
		for j in range(10): g._process(.1)
		check(g.open_cards.is_empty(),"element %d mismatched memory pair closes" % spec)
		for card in range(6):
			var a:int=g.cards.find(card)
			var b:int=g.cards.find(card,a+1)
			g.press_at(g.card_rect(a).get_center())
			g.press_at(g.card_rect(b).get_center())
		check(g.found.size()==12 and g.score==20 and not g.active and g.portrait_regions.size()==6,"element %d memory uses all six Draco portraits and completes at cap" % spec)
		ui.finish_game()
		healthy(ui)
		ui.start_game("rhythm")
		g=ui.arcade
		g.set_process(false)
		g.melody.clear(); g.melody.append(0); g.melody.append(0)
		g.start_sequence()
		var saw_first:=false
		var saw_gap:=false
		var saw_repeat:=false
		for j in range(160):
			g._process(1.0/60)
			if g.selected_note==0 and g.show_index==0: saw_first=true
			if saw_first and g.selected_note==-1 and g.playing_sequence: saw_gap=true
			if saw_gap and g.selected_note==0 and g.show_index==1: saw_repeat=true
		check(saw_first and saw_gap and saw_repeat and not g.playing_sequence,"element %d repeated rhythm notes show a distinct dark gap" % spec)
		g.press_at(g.pad_rect(1).get_center())
		check(g.score==0 and g.playing_sequence,"element %d wrong rhythm note restarts sequence" % spec)
		while g.active:
			for j in range(1000):
				g._process(1.0/60)
				if not g.playing_sequence: break
			if g.playing_sequence: break
			var seq:Array=g.melody.duplicate()
			for note in seq: g.press_at(g.pad_rect(note).get_center())
		check(g.score==20 and not g.active,"element %d rhythm sequence grows and completes" % spec)
		ui.finish_game()
		check(ui.pet.games_played==5 and ui.pet.records.size()==5,"element %d all 5 games independently reward and record" % spec)
		await process_frame
	check(portraits.size()==6,"six personalized hero sprite regions are distinct")
	check(Voice.voice("sick",0,0).data!=Voice.voice("sick",0,4).data,"age changes sickness voice")
	var path:String=ui.pet.save_path
	root.remove_child(ui);ui.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path+".bak"))
	print("ALL ARCADE TESTS: %d failures" % failures)
	quit(1 if failures else 0)
