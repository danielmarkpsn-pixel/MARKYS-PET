extends SceneTree
const Main=preload("res://main.tscn")
const Pet=preload("res://scripts/pet_state.gd")
var failures:=0

func _initialize()->void:
	call_deferred("run")

func check(ok:bool,message:String)->void:
	if ok: print("PASS: "+message)
	else: failures+=1;printerr("FAIL: "+message)

func find_age_button(ui:Control,stage_index:int)->Button:
	for node in ui.content.get_children():
		if node is Button and node.accessibility_name=="Testar idade: "+Pet.GROWTH_STAGES[stage_index]:
			return node
	return null

func run()->void:
	var ui=Main.instantiate()
	ui.pet.save_path="user://age_selector_qa.json"
	for suffix in ["",".bak",".egg",".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+suffix))
	root.add_child(ui)
	await process_frame
	ui.pet.start(0,"Ambar",ui.now())
	ui.pet.coins=900
	ui.pet.needs=[93.0,86.0,78.0,90.0,100.0,75.0]
	ui.pet.bond=72
	ui.pet.xp=27
	ui.pet.sync_current()
	ui.screen="house";ui.room=3;ui.redraw()
	ui.open_growth()
	check(not ui.age_test_mode and find_age_button(ui,4)==null and not ui.select_test_age(4),"normal edition has no age controls and rejects the age command")
	ui.age_test_mode=true
	ui.redraw()
	var initial:Dictionary=ui.pet.snapshot()
	initial.erase("growth_seconds")
	for index in [4,0,3,1,2]:
		ui.open_growth()
		var pick:=find_age_button(ui,index)
		check(pick!=null and not pick.disabled,"real button for "+Pet.GROWTH_STAGES[index])
		if pick==null: continue
		pick.pressed.emit()
		check(ui.screen=="house" and ui.room==3 and ui.pet.growth_stage()==index and ui.art.stage==index and ui.art.world.temperament_stage==index,"age selection changes appearance and physical temperament in the same room: "+Pet.GROWTH_STAGES[index])
		var state:Dictionary=ui.pet.snapshot();state.erase("growth_seconds")
		check(state==initial and ui.pet.coins==900 and ui.pet.xp==27,"age selection preserves other state")
		var age:float=ui.pet.growth_seconds
		ui.tick_growth(1.0)
		check(ui.pet.growth_seconds==age,"test age remains fixed while playing")
	ui.open_growth()
	check(not ui.select_test_age(-1) and not ui.select_test_age(5),"invalid age indices rejected")
	var loaded=Pet.new()
	loaded.save_path=ui.pet.save_path
	check(loaded.load_save(ui.now()) and loaded.growth_stage()==2,"chosen age persists across restart")
	ui.home()
	ui.open_network()
	check(ui.screen=="house","network entry disabled in test edition")
	ui.open_trial_room()
	check(ui.screen=="house","online arena disabled in test edition")
	# Individual age changes must not age any other resident.
	check(ui.pet.adopt_extra(1,"Nuvem",ui.now()),"second resident created")
	ui.pet.growth_seconds=Pet.GROWTH_THRESHOLDS[1]
	ui.pet.sync_current()
	var second_slot:int=ui.pet.slot_id
	ui.visit_slot(0)
	ui.open_growth()
	check(ui.select_test_age(4) and ui.pet.collection[str(second_slot)].growth_seconds==Pet.GROWTH_THRESHOLDS[1],"age changes affect only the selected Felidraco")
	ui.release_presentation_audio()
	await create_timer(.35).timeout
	root.remove_child(ui)
	ui.queue_free()
	ui=null
	await process_frame
	await process_frame
	print("AGE SELECTOR: %d failures"%failures)
	quit(1 if failures else 0)
