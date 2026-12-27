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
	check(p.child_mode,"child mode is the default")
	p.save_path="user://encantics_child_mode_test.json"
	for suffix in ["",".bak",".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p.save_path+suffix))
	p.start(0,"Brasa",100)
	# A month away: guardian care, never death or critical needs.
	p.advance(100+30*24*H)
	check(p.born and p.pending_loss.is_empty() and p.legacy.is_empty(),"child mode never dies from absence")
	check(p.needs[0]>=30 and p.needs[1]>=30 and p.needs[2]>=30 and p.needs[4]>=60,"needs rest at gentle floors")
	check(p.diagnosis()=="healthy" and p.current_mood()!="sick","no sickness after long absence")
	check(p.growth_seconds>0 and p.growth_seconds<=Pet.CHILD_OFFLINE_GROWTH_CAP,"offline growth credit is capped")
	# Gentle growth rhythm and no departure.
	var q=Pet.new()
	q.start(1,"Maré",100)
	check(q.growth_stage()==0,"newborn stage")
	q.grow_active(900)
	check(q.growth_stage()==1 and q.stage()=="Filhote","first evolution in 15 minutes of care")
	q.growth_seconds=Pet.DEPARTURE_SECONDS
	check(not q.ready_to_depart() and q.growth_progress()==1.0,"child mode Draco never departs")
	# A loss recorded in classic mode becomes a rescue in child mode.
	var classic=Pet.new()
	classic.child_mode=false
	classic.save_path=p.save_path
	classic.start(2,"Broto",100)
	classic.needs=[0.0,0.0,0.0,0.0,1.0,0.0]
	classic.critical_hours=4
	classic.advance(100+10*H)
	check(not classic.born and not classic.pending_loss.is_empty(),"classic loss fixture")
	check(classic.save(),"classic loss saved")
	var rescued=Pet.new()
	rescued.save_path=p.save_path
	check(rescued.load_save(100+11*H) and rescued.born and rescued.pet_name=="Broto" and rescued.pending_loss.is_empty(),"child mode rescues a previous loss")
	# Rotating backup: corrupt main save recovers from .bak.
	rescued.coins=777
	check(rescued.save(),"save before backup rotation")
	rescued.coins=888
	check(rescued.save(),"second save rotates backup")
	var corrupt:=FileAccess.open(p.save_path,FileAccess.WRITE)
	corrupt.store_string("{corrompido")
	corrupt.close()
	var recovered=Pet.new()
	recovered.save_path=p.save_path
	check(recovered.load_save(100+12*H) and recovered.born and recovered.coins==777,"corrupt save recovers from backup")
	# Older save version migrates with defaults.
	var data:Dictionary=recovered.export_snapshot()
	data["version"]=7
	data.erase("world_claimed")
	var old:=FileAccess.open(p.save_path,FileAccess.WRITE)
	old.store_string(JSON.stringify(data))
	old.close()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.save_path+".bak"))
	var migrated=Pet.new()
	migrated.save_path=p.save_path
	check(migrated.load_save(100+12*H) and migrated.born and migrated.pet_name=="Broto","version 7 save migrates")
	# Parent export/import round-trip, invalid import refused.
	var copy_path:="user://encantics_child_copy_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(copy_path))
	check(migrated.export_backup(copy_path),"export backup")
	migrated.coins=1
	check(migrated.import_backup(copy_path,100+12*H) and migrated.coins==777,"import backup restores progress")
	check(not migrated.import_backup("user://encantics_missing_copy.json",100),"missing import refused")
	# Parental gate protects microphone and parents area in child mode.
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_child_ui_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	root.add_child(ui)
	ui.pet.child_mode=true
	ui.parent_unlocked=false
	ui.pet.start(0,"Brasa",ui.now())
	ui.screen="house"
	ui.room=4
	ui.redraw()
	ui.open_echo()
	check(ui.screen=="parent_gate","microphone asks for an adult in child mode")
	ui.answer_gate(ui.gate_a+ui.gate_b+2)
	check(ui.screen=="parent_gate" and not ui.parent_unlocked,"wrong answer keeps gate closed")
	ui.answer_gate(ui.gate_a+ui.gate_b)
	check(ui.parent_unlocked and ui.screen=="echo","adult answer opens echo")
	ui.open_parents_gate("parents")
	check(ui.screen=="parents","unlocked parents area opens")
	check(ui.incubation_seconds()==60.0,"child egg hatches in 60 seconds")
	ui.pet.child_mode=false
	check(ui.incubation_seconds()==180.0,"classic egg keeps 180 seconds")
	var path:String=ui.pet.save_path
	root.remove_child(ui)
	ui.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path+".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(copy_path))
	for suffix in ["",".bak",".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p.save_path+suffix))
	print("CHILD MODE TESTS: %d failures" % failures)
	quit(1 if failures else 0)
