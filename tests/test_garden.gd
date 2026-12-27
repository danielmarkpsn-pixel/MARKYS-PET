extends SceneTree
const Pet=preload("res://scripts/pet_state.gd")
const Garden=preload("res://scripts/garden_catalog.gd")
const Scene=preload("res://main.tscn")
var failures:=0
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else: failures+=1;printerr("FAIL: "+msg)
func _initialize()->void: call_deferred("run")
func run()->void:
	var p=Pet.new()
	p.child_mode=false
	var stamp:=1000.0
	p.start(0,"Flamy",stamp)
	p.save_path="user://encantics_garden_test.json"
	var balance:int=p.coins
	check(not p.plant_crop(3,"valley",stamp) and not p.plant_crop(0,"invented",stamp),"garden rejects unknown crop and slot")
	check(p.plant_crop(0,"valley",stamp) and p.coins==balance-3 and not p.plant_crop(0,"valley",stamp),"planting charges exactly once and reserves slot")
	check(Garden.phase(p.garden_plots[0],stamp)=="sprout" and not p.water_crop(0,stamp),"seed needs time before watering")
	check(Garden.phase(p.garden_plots[0],stamp+720)=="thirsty" and p.harvest_crop(0,stamp+5000).is_empty(),"unwatered plants wait at checkpoint indefinitely")
	check(p.water_crop(0,stamp+720) and not p.water_crop(0,stamp+721),"watering is one-time")
	check(Garden.phase(p.garden_plots[0],stamp+721)=="growing" and p.harvest_crop(0,stamp+900).is_empty(),"watered plant must still ripen")
	var qty:int=p.quantity("valley_fruit")
	check(p.harvest_crop(0,stamp+1440)=="valley_fruit" and p.quantity("valley_fruit")==qty+2 and p.garden_plots[0].is_empty(),"harvest yields two fruits to shared pantry")
	check(p.harvest_crop(0,stamp+1441).is_empty(),"harvest cannot repeat")
	for i in range(6):
		p.start(i,Pet.SPECIES[i].name,stamp)
		check(p.plant_crop(0,"elemental",stamp) and p.garden_plots[0].item==Garden.FAVORITES[i],"element %d grows its favorite food" % i)
		p.coins=1000
		p.adopt_extra((i+1)%6,"Next",stamp)
		check(p.garden_plots[0].item==Garden.FAVORITES[i],"element %d switching preserves planted ingredient" % i)
		p.water_crop(0,stamp+1000)
		p.inventory[Garden.FAVORITES[i]]=98
		check(p.harvest_crop(0,stamp+3100).is_empty() and not p.garden_plots[0].is_empty(),"element %d full pantry does not lose harvest" % i)
		p.inventory[Garden.FAVORITES[i]]=0
		check(p.harvest_crop(0,stamp+3100)==Garden.FAVORITES[i] and p.quantity(Garden.FAVORITES[i])==2,"element %d favorite yields correct pantry ingredient" % i)
	p.start(2,"Broto",stamp)
	p.plant_crop(2,"nectar",stamp)
	p.water_crop(2,stamp+1500)
	p.save()
	var restored=Pet.new()
	restored.child_mode=false
	restored.save_path=p.save_path
	check(restored.load_save(stamp+2000) and restored.garden_plots[2].crop=="nectar" and Garden.phase(restored.garden_plots[2],stamp+2000)=="growing","watering and elapsed crop stage survive restart")
	check(restored.harvest_crop(2,stamp+5000)=="crystal_nectar" and restored.quantity("crystal_nectar")==2,"offline ripening produces pantry item")
	check(restored.growth_seconds==0,"gardening elapsed time does not skip Draco age")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.save_path+".bak"))
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_garden_ui.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	root.add_child(ui)
	ui.pet.child_mode=false
	await process_frame
	ui.pet.start(2,"Broto",ui.now())
	ui.open_garden()
	check(ui.screen=="garden" and ui.garden_buttons.size()==3 and ui.garden_icons.size()==3,"garden interface has three interactive plots")
	ui.select_crop("elemental")
	ui.garden_action(0)
	check(ui.pet.garden_plots[0].item=="forest_fruit" and ui.garden_buttons[0].disabled,"UI plant action locks growing plot")
	ui.pet.garden_plots[0].planted=ui.now()-1000
	ui.refresh_garden()
	check(ui.garden_buttons[0].text=="Regar" and not ui.garden_buttons[0].disabled,"UI watering appears when due")
	ui.garden_action(0)
	ui.pet.garden_plots[0].watered=ui.now()-2000
	ui.refresh_garden()
	check(ui.garden_buttons[0].text=="Colher","UI shows harvest when ripe")
	ui.garden_action(0)
	check(ui.pet.quantity("forest_fruit")==2 and ui.pet.garden_plots[0].is_empty(),"UI harvest credits pantry")
	var path:String=ui.pet.save_path
	root.remove_child(ui);ui.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path+".bak"))
	print("GARDEN TESTS: %d failures" % failures)
	quit(1 if failures else 0)
