extends SceneTree
const Scene=preload("res://main.tscn")
const Pet=preload("res://scripts/pet_state.gd")
var failures:=0
func check(ok:bool,name:String)->void:
	if ok: print("PASS: "+name)
	else:
		failures+=1
		printerr("FAIL: "+name)
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_collection_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.add_child(ui)
	await process_frame
	ui.pet.start(0,"Brasa",ui.now())
	ui.pet.xp=700
	ui.pet.growth_seconds=432000.0
	ui.pet.needs[0]=45
	ui.pet.coins=150
	ui.screen="house"
	ui.redraw()
	await process_frame
	check(ui.pet.owned_count()==1 and ui.pet.stage()=="Adulto","first Draco is catalogued and evolves")
	check(ui.art.guardian_regions.size()==6 and ui.art.stage==4,"six distinct guardian forms loaded")
	ui.open_collection()
	check(ui.screen=="collection","collection navigation")
	ui.select_collection(1)
	check(ui.screen=="hatch" and ui.incubation_species==1,"second egg starts real incubation")
	ui.advance_incubation(30)
	ui.save_incubation()
	check(ui.incubation_elapsed>=30 and ui.pet.coins==150,"egg does not charge until adoption")
	ui.screen="collection"
	ui.redraw()
	ui.select_collection(2)
	check(ui.screen=="collection" and ui.incubation_species==1,"one egg at a time")
	ui.select_collection(1)
	ui.advance_incubation(30)
	await process_frame
	check(ui.screen=="birth","incubation reaches the birth animation")
	ui.advance_birth(preload("res://scripts/draco_birth_motion.gd").DURATION)
	check(ui.screen=="name","second egg hatches on elapsed foreground time")
	ui.name_field.text="Maré"
	ui.adopt()
	await process_frame
	check(ui.pet.owned_count()==2 and ui.pet.pet_name=="Maré" and ui.pet.coins==90,"adopting second Draco charges once and retains first")
	check(not ui.pet.adopt_extra(1,"Clone",ui.now()),"duplicate species rejected")
	ui.pet.xp=120
	ui.pet.needs[0]=77
	ui.pet.needs[2]=56
	ui.pet.sleeping=true
	ui.open_collection()
	ui.select_collection(0)
	await process_frame
	check(ui.pet.pet_name=="Brasa" and ui.pet.xp==700 and not ui.pet.sleeping and ui.pet.needs[0]<=45.01,"original Draco retains own stats")
	check(ui.pet.coins==90,"wallet shared across the sanctuary")
	ui.open_wardrobe()
	ui.choose_cosmetic("halo")
	check(ui.pet.coins==55 and ui.pet.worn=="halo" and "halo" in ui.pet.wardrobe,"buy and equip cosmetic")
	ui.choose_cosmetic("halo")
	check(ui.pet.coins==55,"cosmetic does not charge twice")
	ui.choose_cosmetic("flames")
	check(ui.pet.coins==55 and ui.pet.worn=="halo","insufficient coins prevent cosmetic purchase")
	ui.open_collection()
	ui.select_collection(1)
	await process_frame
	check(ui.pet.pet_name=="Maré" and ui.pet.xp==120 and ui.pet.sleeping and ui.pet.needs[2]>=56 and ui.pet.worn=="none","second Draco maintains independent sleep and cosmetic")
	ui.pet.sleeping=false
	ui.pet.needs[0]=10
	ui.pet.care(0,15,0)
	ui.pet.care(0,15,0)
	ui.open_daily()
	check(ui.pet.daily_progress.get("food",0)==2,"feeding advances daily mission")
	var old_coins:int=ui.pet.coins
	ui.claim_task("food")
	check(ui.pet.coins==old_coins+20,"claim daily reward")
	ui.claim_task("food")
	check(ui.pet.coins==old_coins+20,"daily reward cannot be claimed twice")
	ui.pet.reward_game(12,ui.pet.daily_game())
	check(ui.pet.daily_progress.get("challenge",0)==1,"rotating daily game challenge scores")
	ui.open_photo()
	ui.photo_select_pose("laugh")
	check(ui.photo_art.mood=="laugh" and ui.photo_caption().contains("Maré") and ui.photo_caption().contains("2/6"),"photo pose and personalized sharing caption")
	ui.photo_select_pose("sleep")
	check(ui.photo_art.sleeping,"photo sleep pose")
	ui.pet.save()
	var saved=Pet.new()
	saved.save_path=ui.pet.save_path
	check(saved.load_save(ui.now()) and saved.owned_count()==2 and saved.pet_name=="Maré","sanctuary persists within prototype")
	check(saved.switch_to(0,ui.now()) and saved.xp==700 and saved.worn=="halo","per-Draco guardian and cosmetic persisted")
	check("food" in saved.daily_claimed and saved.daily_progress.get("challenge",0)==1,"mission state persisted")
	saved.ensure_daily("2000-01-01")
	check(saved.daily_claimed.is_empty() and saved.daily_progress.is_empty(),"new day refreshes missions without taking coins")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.remove_child(ui)
	ui.queue_free()
	await process_frame
	print("COLLECTION TESTS: %d failures" % failures)
	quit(1 if failures else 0)
