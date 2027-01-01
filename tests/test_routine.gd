extends SceneTree

const Pet=preload("res://scripts/pet_state.gd")
const Guide=preload("res://scripts/care_guide.gd")
const Scene=preload("res://main.tscn")
var failures:=0
func _initialize()->void: call_deferred("run")
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else:
		failures+=1
		printerr("FAIL: "+msg)
func fit(b:Button)->bool:
	return b.get_theme_font("font").get_string_size(b.text,HORIZONTAL_ALIGNMENT_LEFT,-1,b.get_theme_font_size("font_size")).x<=b.size.x-14

func run()->void:
	var p=Pet.new()

	p.start(0,"Brasa",100)
	for spec in range(6):
		p.start(spec,"Draco",100)
		for stage in range(5):
			p.growth_seconds=p.thresholds()[stage]
			p.needs=[90.0,90.0,90.0,90.0,100.0,90.0]
			check(p.care_priority()==-1 and p.care_warning().is_empty(),"element %d stage %d healthy without care warning" % [spec,stage])
			p.needs[2]=22
			check(p.care_priority()==2 and p.care_room()==0 and p.care_warning().contains("sono"),"element %d stage %d tired Draco routes to rest" % [spec,stage])
			p.sleeping=true
			check(p.care_priority()==-1 and p.care_warning().is_empty(),"element %d stage %d resting is not flagged for fatigue" % [spec,stage])
			p.sleeping=false
			p.needs=[3.0,4.0,5.0,40.0,20.0,30.0]
			check(p.care_priority()==0 and p.care_room()==1 and p.care_warning().contains("URGENTE"),"element %d stage %d emergency hunger beats other needs" % [spec,stage])
	p.start(0,"Brasa",100)
	p.needs=[65.0,10.0,65.0,65.0,45.0,60.0]
	check(p.care_priority()==1 and p.care_room()==2 and p.care_warning().contains("sujo"),"hygiene emergency gets bathroom route")
	p.needs=[65.0,60.0,65.0,65.0,45.0,60.0]
	check(p.care_priority()==4 and p.care_warning().contains("doente"),"illness without critical food or dirt gets health route")
	p.condition="malnutrition"
	p.needs=[65.0,65.0,65.0,65.0,65.0,60.0]
	check(p.care_priority()==4 and p.care_warning().contains("recuperação"),"persistent illness continues to recommend checkup")
	p.needs=[5.0,65.0,10.0,65.0,65.0,60.0]
	p.sleeping=true
	check(p.care_priority()==0 and p.care_warning().contains("Acorde"),"sleep does not suppress urgent hunger")
	check(Guide.severity(4,25)==2 and Guide.severity(0,14.9)==2 and Guide.severity(0,35)==0,"critical and warning color thresholds correct")
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_routine_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.add_child(ui)

	ui.pet.start(0,"Brasa",ui.now())
	ui.pet.needs=[40.0,40.0,24.0,50.0,85.0,40.0]
	ui.screen="house"
	ui.room=3
	ui.redraw()
	ui.warning_button.pressed.emit()
	check(ui.room==0 and ui.screen=="house","tired warning visits bedroom instead of bathroom")
	ui.room=3
	ui.screen="house"
	ui.redraw()
	var entry:Button
	for child in ui.content.get_children():
		if child is Button and child.text=="Cuidar ›": entry=child
	check(is_instance_valid(entry),"quick care entry visible from house")
	if is_instance_valid(entry): entry.pressed.emit()
	else: ui.open_routine()
	check(ui.screen=="routine" and ui.routine_buttons.size()==6 and ui.art.mode=="care_portrait" and not is_instance_valid(ui.art.world),"quick care shows six touch actions and nonphysical portrait")
	check(ui.routine_cards[2].get_theme_stylebox("panel").border_width_top==2,"priority highlighted on energy row")
	for b in ui.routine_buttons:
		check(fit(b),"quick care action fits fixed mobile button: "+b.text)
	var wallet:int=ui.pet.coins
	var before:float=ui.pet.needs[0]
	ui.routine_buttons[0].pressed.emit()
	check(ui.pet.coins==wallet-5 and is_equal_approx(ui.pet.needs[0],before+22),"touch fruit has original price and benefit")
	before=ui.pet.needs[1]
	ui.routine_buttons[1].pressed.emit()
	check(ui.screen=="house" and ui.room==2 and is_equal_approx(ui.pet.needs[1],before) and ui.pet.coins==wallet-5,"quick care leads to interactive bath without free hygiene")
	ui.open_routine()
	ui.pet.coins=0
	ui.pet.needs[0]=25
	ui.pet.needs[4]=40
	ui.refresh_routine()
	check(ui.routine_buttons[0].text=="Ração grátis" and ui.routine_buttons[4].text=="Poção grátis","free emergency options displayed when wallet is empty")
	ui.routine_action(0)
	ui.routine_action(4)
	check(ui.pet.coins==0 and ui.pet.needs[0]>=40.9 and ui.pet.needs[4]>=57.9,"free food and potion rescue without monetization")
	ui.pet.needs[0]=100
	ui.pet.coins=50
	ui.refresh_routine()
	check(ui.routine_buttons[0].disabled,"full need disables spending")
	var xp:int=ui.pet.xp
	ui.routine_action(0)
	check(ui.pet.coins==50 and ui.pet.xp==xp,"direct repeat on full need cannot spend coins or yield XP")
	ui.pet.needs=[80.0,80.0,50.0,50.0,100.0,40.0]
	ui.pet.condition="healthy"
	ui.elapsed=10
	ui.cuddle_ready=0
	ui.refresh_routine()
	before=ui.pet.needs[3]
	ui.routine_buttons[3].pressed.emit()
	check(ui.pet.needs[3]>before+2.9 and ui.routine_notice==Guide.FAVORITE_GREETING[0] and ui.routine_buttons[3].disabled,"element-specific affection increases joy and shares cooldown")
	xp=ui.pet.xp
	ui.routine_action(3)
	check(ui.pet.xp==xp,"rapid affection repeat cannot farm rewards")
	ui.elapsed=15
	ui.refresh_routine()
	check(not ui.routine_buttons[3].disabled,"affection returns after same cooldown")
	ui.pet.needs[2]=7
	ui.refresh_routine()
	before=ui.pet.needs[5]
	check(ui.routine_buttons[5].disabled,"magic disabled when exhausted")
	ui.routine_action(5)
	check(ui.pet.needs[5]<=before,"exhausted Draco cannot perform magic through direct action")
	ui.pet.needs[2]=50
	ui.refresh_routine()
	ui.routine_action(5)
	check(ui.pet.needs[5]>before+23 and ui.pet.needs[2]<46.1,"magic consumes actual energy while increasing power")
	ui.routine_action(2)
	check(ui.pet.sleeping and ui.art.sleeping and ui.routine_buttons[2].text=="Acordar" and ui.routine_buttons[0].disabled,"sleep updates portrait and disables other actions")
	before=ui.pet.needs[2]
	ui.active_tick=0
	ui._process(1)
	check(ui.pet.needs[2]>=before+.7,"foreground quick-care sleep recovers energy")
	before=ui.pet.needs[2]
	var age:float=ui.pet.growth_seconds
	ui.app_active=false
	ui._process(10)
	check(ui.pet.needs[2]==before and ui.pet.growth_seconds==age,"background routine cannot grant active sleep or age")
	ui.routine_action(2)
	check(ui.pet.sleeping,"background actions ignored")
	ui.app_active=true
	ui.routine_action(2)
	check(not ui.pet.sleeping,"tap wakes up")
	age=ui.pet.growth_seconds
	ui.tick_growth(.2)
	check(is_equal_approx(ui.pet.growth_seconds,age+.2),"time spent with Draco in quick care counts normally")
	ui.open_clinic("routine")
	check(ui.screen=="clinic","quick care offers detailed health sheet")
	ui.clinic_back()
	check(ui.screen=="routine","clinic back restores quick care")
	ui.routine_back()
	check(ui.screen=="house" and ui.room==2,"return restores the bathroom where routine reopened")
	ui.pet.needs=[80.0,80.0,8.0,80.0,100.0,40.0]
	ui.start_game("stars")
	check(ui.screen=="game" and ui.game_projection,"tired Draco uses arcade projection")
	ui.pet.needs=[4.0,80.0,80.0,80.0,100.0,40.0]
	ui.start_game("stars")
	check(ui.screen=="game" and ui.game_projection,"hungry Draco uses arcade projection")
	ui.home()
	ui.pet.sleeping=true
	ui.refresh_stats()
	ui.warning_button.pressed.emit()
	check(ui.screen=="routine" and ui.routine_buttons[2].text=="Acordar","sleeping urgent Draco can be woken in quick care")
	ui.routine_action(2)
	ui.pet.coins=200
	var slot:int=ui.pet.slot_id
	ui.pet.needs=[60.0,60.0,60.0,60.0,100.0,40.0]
	ui.pet.adopt_extra(4,"Luz",ui.now())
	ui.pet.needs[2]=20
	ui.pet.sync_current()
	ui.pet.switch_slot(slot,ui.now())
	ui.open_collection()
	var found:=false
	for child in ui.content.get_children():
		if child is Label and child.text=="Cansaço!": found=true
	check(not found and ui.pet.collection["1"].needs[2]>=Pet.GUARDIAN_FLOORS[2],"guardian protects inactive resident from exhausting needs")
	ui.open_routine()
	ui.pet.needs=[0.0,0.0,0.0,0.0,0.0,0.0]
	ui.pet.advance(ui.now()+1)
	wallet=ui.pet.coins
	ui.routine_action(0)
	check(ui.screen=="routine" and ui.pet.born and ui.pet.needs[4]>=Pet.HEALTH_FLOOR and ui.pet.needs[0]>0,"zero-health value remains recoverable in routine")
	var path:String=ui.pet.save_path
	root.remove_child(ui)
	ui.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path+".bak"))
	print("ROUTINE TESTS: %d failures" % failures)
	quit(1 if failures else 0)
