extends SceneTree

const Pet = preload("res://scripts/pet_state.gd")
const Scene = preload("res://main.tscn")
var failures := 0

func verify(ok: bool, description: String) -> void:
	if ok: print("PASS: "+description)
	else:
		failures += 1
		printerr("FAIL: "+description)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var p=Pet.new()

	p.save_path="user://markys_test_state.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.save_path+".bak"))
	p.start(3,"Lua",1000.0)
	verify(p.born and p.pet_name=="Lua" and p.species==3,"adoption and name")
	verify(p.care(0,25,10) and p.coins==90 and p.needs[0]==100,"food updates coins and cap")
	verify(not p.care(0,25,10) and p.coins==90,"full need prevents payment")
	verify(not p.care(1,25,1000),"insufficient funds rejected")
	p.sleeping=true
	p.needs[2]=20
	p.advance(4600.0)
	verify(is_equal_approx(float(p.needs[2]),45.0) and p.needs[0]<100,"sleep recovers while other needs decay")
	verify(p.save(),"save created")
	p.reward_game(12)
	verify(p.coins==114 and p.xp==48,"minigame rewards")
	p.xp=700
	verify(p.level()==8 and p.stage()=="Recém-nascido","XP levels do not accelerate growth")
	verify(p.save(),"save can replace prior file")
	var q=Pet.new()

	q.save_path=p.save_path
	verify(q.load_save(4600.0) and q.pet_name=="Lua" and q.xp==700 and q.coins==114,"load saved data")
	q.needs[0]=0
	q.advance(4600.0+3600*300)
	verify(q.needs[4]==Pet.HEALTH_FLOOR and q.born and q.pending_loss.is_empty(),"prolonged neglect is reversible")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.save_path+".bak"))
	var ui=Scene.instantiate()
	ui.pet.save_path="user://markys_test_ui.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.add_child(ui)

	await process_frame
	verify(ui.screen=="select","fresh launch opens egg selection")
	for idx in range(6):
		ui.selected=idx
		ui.redraw()
		await process_frame
	ui.start_incubation()
	ui.hatch()
	ui.hatch()
	ui.hatch()
	verify(ui.screen=="hatch","tapping does not skip incubation")
	ui.app_active=false
	var prior:float=ui.incubation_elapsed
	ui.advance_incubation(60)
	verify(ui.screen=="hatch" and ui.incubation_elapsed==prior,"incubation pauses when backgrounded")
	ui.app_active=true
	ui.advance_incubation(30)
	verify(ui.screen=="hatch" and ui.incubation_elapsed>=30,"incubation progresses only in foreground")
	ui.save_incubation()
	verify(FileAccess.file_exists(ui.incubation_path()),"incubation progress persists")
	ui.advance_incubation(30)
	await process_frame
	verify(ui.screen=="birth","incubation reaches the birth animation")
	ui.advance_birth(preload("res://scripts/draco_birth_motion.gd").DURATION)
	verify(ui.screen=="name","one minute incubation finishes")
	ui.name_field.text="Nimbus"
	ui.adopt()
	await process_frame
	verify(ui.screen=="house" and ui.pet.pet_name=="Nimbus" and ui.pet.species==5,"adoption opens home")
	verify(ui.art.atlas!=null,"illustrated room atlas loaded")
	verify(ui.art.egg_atlas!=null and ui.art.egg_regions.size()==6,"all six illustrated egg regions loaded")
	verify(ui.bars[0].size.y<=8.0,"status bars fit within cards")
	verify(ui.art.pet_atlas!=null and ui.art.pet_regions.size()==6,"all six sprite regions loaded")
	verify(ResourceLoader.exists("res://assets/icon.png"),"launcher icon imported")
	for i in range(5):
		ui.room=i
		ui.redraw()
		await process_frame
		verify(ui.art.room==i,"room %d renders scene" % i)
	ui.care(0,10,5,"Food!")
	verify(ui.pet.needs[0]>80 and ui.pet.coins==95,"care works from UI")
	verify(ui.art.effect=="food" and ui.art.reaction_until>ui.art.t,"feeding triggers visual effect")
	ui.cuddle()
	verify(ui.art.effect=="cuddle","touching pet triggers affection effect")
	ui.toggle_sleep()
	verify(ui.pet.sleeping,"sleep toggled on")
	ui.toggle_sleep()
	verify(not ui.pet.sleeping,"sleep toggled off")
	ui.start_game()
	await process_frame
	verify(ui.screen=="game","minigame starts")
	ui.hit_target(ui.game_target)
	ui.hit_target(ui.game_target)
	ui.finish_game()
	await process_frame
	verify(ui.screen=="result" and ui.game_hits==2 and ui.pet.coins==99,"minigame awards once")
	ui.finish_game()
	verify(ui.pet.coins==99,"duplicate finish gives no reward")
	ui.screen="settings"
	ui.redraw()
	await process_frame
	verify(ui.pet.save(),"UI saves")
	var save_ui=ui.pet.save_path
	root.remove_child(ui)
	ui.queue_free()
	await process_frame
	var restored=Scene.instantiate()
	restored.pet.save_path=save_ui
	root.add_child(restored)
	await process_frame
	verify(restored.screen=="house" and restored.pet.pet_name=="Nimbus" and restored.pet.coins==99,"restart restores progress")
	root.remove_child(restored)
	restored.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_ui))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_ui+".bak"))
	print("TESTS: %d failures" % failures)
	quit(1 if failures else 0)
