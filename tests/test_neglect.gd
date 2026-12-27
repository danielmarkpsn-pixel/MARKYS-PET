extends SceneTree
const Pet=preload("res://scripts/pet_state.gd")
const Scene=preload("res://main.tscn")
var failures:=0
const H:=3600.0
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else:
		failures+=1
		printerr("FAIL: "+msg)
func _initialize()->void: call_deferred("run")
func run()->void:
	var p=Pet.new()
	p.child_mode=false
	p.save_path="user://encantics_neglect_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.save_path+".bak"))
	for spec in range(6):
		p.start(spec,"Draco "+str(spec),100)
		p.advance(100+8*H)
		check(p.born and p.needs[0]<80 and p.needs[1]<85 and p.needs[4]>=99,"element %d loses needs offline without dying after 8h" % spec)
		p.advance(100+24*H)
		check(p.born and p.needs[0]<15 and p.needs[4]<100 and p.needs[4]>0,"element %d starvation progressively damages health" % spec)
		p.advance(100+72*H)
		check(not p.born and p.needs[4]==0 and p.pending_loss.get("outcome")=="neglect" and p.pending_legacy.is_empty(),"element %d can die after prolonged neglect, no inherited egg" % spec)
		check(p.owned_count()==0 and p.legacy.size()==1 and not p.care(0,100,0),"element %d permanent death blocks care and frees slot" % spec)
		p.advance(100+150*H)
		check(p.legacy.size()==1,"element %d death cannot be archived twice" % spec)
	p.start(0,"Faísca",100)
	p.needs=[0.0,10.0,90.0,80.0,50.0,25.0]
	p.advance(100+H)
	check(p.born and is_equal_approx(float(p.needs[4]),50.0),"critical needs have a grace period before health damage")
	p.advance(100+3*H)
	check(p.born and p.needs[4]<50 and p.current_mood()=="sick","untreated critical needs produce sickness")
	p.coins=0
	check(p.food_cost()==0 and p.potion_cost()==0 and p.care(0,55,p.food_cost()) and p.care(1,75,0) and p.care(4,45,p.potion_cost()),"basic recovery available without coins")
	p.advance(100+6*H)
	check(p.born and p.needs[4]>85 and p.critical_hours==0,"treatment stops deterioration and permits recovery")
	p.start(1,"Maré",100)
	p.coins=300
	check(p.adopt_extra(2,"Broto",100),"second Draco adopted")
	p.collection["0"].needs=[0.0,0.0,0.0,0.0,10.0,0.0]
	p.collection["0"].critical_hours=3.0
	p.advance(100+4*H)
	check(p.born and p.pet_name=="Broto" and p.owned_count()==1 and p.legacy.size()==1 and p.legacy[0].name=="Maré","inactive sanctuary residents can die independently")
	p.needs=[0.0,0.0,0.0,0.0,10.0,0.0]
	p.critical_hours=3.0
	p.advance(100+10*H)
	check(not p.born and p.pending_loss.name=="Broto" and p.legacy.size()==2 and p.pending_legacy.is_empty(),"active loss is distinct from earlier inactive loss")
	check(p.save(),"death saved")
	var q=Pet.new()
	q.child_mode=false
	q.save_path=p.save_path
	check(q.load_save(100+100*H) and not q.born and q.pending_loss.name=="Broto" and q.legacy.size()==2,"death and memorial persist across reload")
	var wallet:int=q.coins
	check(not q.acknowledge_loss(100+100*H) and q.restart_after_loss(5,"Lua",100+100*H) and q.born and q.generation==1 and q.coins==wallet and q.legacy.size()==2,"fresh egg after loss preserves unrelated memories and wallet")
	p.start(0,"Antigo",100)
	p.coins=300
	p.adopt_extra(3,"Novo",100)
	p.needs=[0.0,0.0,0.0,0.0,10.0,0.0]
	p.critical_hours=4
	p.advance(100+3*H)
	check(not p.born and p.collection.size()==1 and p.acknowledge_loss(100+3*H) and p.pet_name=="Antigo" and p.born,"acknowledging loss switches to a surviving Draco")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.save_path+".bak"))
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_neglect_ui_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.add_child(ui)
	ui.pet.child_mode=false
	ui.pet.start(0,"Flama",ui.now())
	ui.pet.needs=[5.0,5.0,12.0,25.0,30.0,10.0]
	ui.screen="house"
	ui.redraw()
	check(ui.warning_button.visible and ui.art.mood=="sick" and ui.art.hygiene==5,"visible warning, sick mood and dirt in home")
	ui.warning_button.pressed.emit()
	check(ui.room==1,"warning jumps to priority care room")
	ui.pet.coins=0
	ui.refresh_stats()
	check(ui.fruit_button.text.contains("grátis"),"free food displayed in kitchen")
	ui.on_world_interaction("fruit")
	check(ui.pet.needs[0]>20 and ui.pet.coins==0,"free ration feeds animal")
	ui.pet.needs[4]=20
	ui.room=2
	ui.redraw()
	check(ui.potion_button.text.contains("grátis"),"free emergency medicine is displayed")
	ui.on_world_interaction("potion")
	check(ui.pet.needs[4]>35 and ui.pet.coins==0,"free potion restores health")
	ui.pet.needs[4]=20
	ui.start_game("runner")
	check(ui.screen=="house","critically ill Draco cannot play games")
	ui.pet.needs=[80.0,85.0,80.0,80.0,100.0,40.0]
	ui.start_game("stars")
	check(ui.screen=="game","healthy Draco can play")
	ui.pet.needs[4]=0
	ui.pet.advance(ui.now()+10)
	ui._process(.1)
	check(ui.screen=="loss" and not ui.pet.born and ui.pet.pending_legacy.is_empty(),"death interrupts running game")
	ui.finish_game()
	check(ui.pet.games_played==0,"aborted game does not reward a dead Draco")
	ui.pet.save()
	var save_path:String=ui.pet.save_path
	root.remove_child(ui);ui.queue_free()
	await process_frame
	var restored=Scene.instantiate()
	restored.pet.save_path=save_path
	restored.pet.child_mode=false
	root.add_child(restored)
	check(restored.screen=="loss" and not restored.pet.born,"restart presents loss instead of dead pet")
	restored.acknowledge_loss()
	check(restored.screen=="select","loss permits new egg, not instant revival")
	restored.start_incubation()
	restored.advance_incubation(180)
	restored.name_field.text="Luz"
	restored.adopt()
	check(restored.screen=="house" and restored.pet.born and restored.pet.pet_name=="Luz" and restored.pet.legacy.size()==1 and restored.pet.generation==1,"new egg hatch after permanent death preserves memorial")
	restored.open_memorial()
	check(restored.screen=="memorial","loss appears in memorial")
	root.remove_child(restored);restored.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path+".egg"))
	print("NEGLECT TESTS: %d failures" % failures)
	quit(1 if failures else 0)
