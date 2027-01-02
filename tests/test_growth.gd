extends SceneTree

const Pet = preload("res://scripts/pet_state.gd")
const Scene = preload("res://main.tscn")
const BallPlay=preload("res://scripts/draco_ball_play.gd")
var failures:=0
func check(ok:bool, description:String)->void:
	if ok: print("PASS: "+description)
	else:
		failures+=1
		printerr("FAIL: "+description)
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var p=Pet.new()

	p.save_path="user://encantics_growth_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.save_path+".bak"))
	p.start(0,"Brasa",1000)
	p.xp=999999
	p.advance(1000+3600*8)
	p.reward_game(100)
	check(p.growth_seconds==0 and p.stage()=="Recém-nascido","neither off-screen time, XP nor minigame score ages Draco")
	for i in range(1,5):
		p.grow_active(Pet.GROWTH_THRESHOLDS[i]-p.growth_seconds-1)
		check(p.growth_stage()==i-1,"stage %d does not unlock early" % i)
		p.grow_active(1)
		check(p.growth_stage()==i and p.growth_progress()==0,"stage %d unlocks at exact active-time milestone" % i)
	check(p.stage()=="Adulto" and p.growth_seconds==216000,"adult only at 60 active hours")
	check(p.play_drive()<0.5,"adult much less playful")
	check(not p.depart_active(),"adult remains until end of journey")
	p.grow_active(Pet.DEPARTURE_SECONDS-p.growth_seconds-1)
	check(not p.ready_to_depart(),"departure cannot occur before 100 hours")
	p.grow_active(1)
	var balance:int=p.coins
	check(p.ready_to_depart() and p.depart_active(),"100-hour journey completes")
	check(not p.born and p.legacy.size()==1 and p.free_slot()==0 and int(p.pending_legacy.species)!=0,"departure archives parent and reserves a different inherited egg")
	var next_species:int=p.pending_legacy.species
	check(not p.depart_active() and p.save(),"pending legacy persists without duplicate departure")
	var q=Pet.new()

	q.save_path=p.save_path
	check(q.load_save(9999999) and not q.born and int(q.pending_legacy.species)==next_species and q.legacy.size()==1,"restart recovers the same inherited egg")
	check(q.adopt_legacy("Faísca",9999999) and q.generation==2 and q.species==next_species and q.growth_seconds==0 and q.xp==0 and q.coins==balance and q.slot_id==0,"next generation starts at zero age without spending coins")
	check(q.discovered_count()==2 and q.legacy[0].name=="Brasa","memory and element discovery survive lineage")
	check(not q.adopt_legacy("Duplicate",9999999),"successor can only be adopted once")
	q.start(0,"Primeiro",100)
	q.coins=1000
	for i in range(1,6):
		check(q.adopt_extra(i,"Draco "+str(i),100),"sanctuary slot %d filled" % i)
	check(q.owned_count()==6 and q.discovered_count()==6,"all 6 species discovered")
	q.grow_active(Pet.DEPARTURE_SECONDS)
	check(q.depart_active() and int(q.pending_legacy.species)!=5,"full sanctuary still receives a different element")
	check(q.adopt_legacy("Nova geração",101) and q.owned_count()==6 and q.slot_id==5 and q.generation==2,"successor uses vacated slot even with duplicate element")
	check(q.switch_slot(0,102) and q.pet_name=="Primeiro" and q.growth_seconds==0 and q.switch_slot(5,103) and q.pet_name=="Nova geração","individual slots preserve independent ages even with duplicate species")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.save_path+".bak"))
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_growth_ui_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.add_child(ui)

	ui.pet.start(0,"Flamy",ui.now())
	ui.screen="house"
	ui.redraw()
	ui.tick_growth(0.5)
	check(ui.pet.growth_seconds>=0.5,"house ages by elapsed foreground time")
	var before:float=ui.pet.growth_seconds
	ui.app_active=false
	ui.tick_growth(900)
	check(ui.pet.growth_seconds==before,"background suspends growth")
	ui.app_active=true
	ui.open_growth()
	ui.tick_growth(900)
	check(ui.pet.growth_seconds==before,"timeline menu does not age pet")
	ui.screen="house"
	ui.redraw()
	ui.tick_growth(900)
	check(is_equal_approx(ui.pet.growth_seconds,before+1),"resume spikes cannot accelerate age")
	ui.pet.growth_seconds=Pet.GROWTH_THRESHOLDS[3]-0.5
	ui.tick_growth(1)
	check(ui.pet.growth_stage()==3 and ui.art.stage==3 and ui.art.world.temperament_stage==3,"adolescent appearance and personality update")
	check(ui.art.growth_regions.size()==18 and ui.art.realm_atlas!=null,"new growth sprites and enchanted portal imported")
	var w=ui.art.world
	w.manual_orders=2
	w.order_cooldown=0
	w.walk_to(345)
	check(w.stubborn_hold>0,"adolescent sometimes delays a voluntary command")
	ui.pet.growth_seconds=Pet.GROWTH_THRESHOLDS[4]
	ui.room=3
	ui.redraw()
	w=ui.art.world
	w.prop.freeze=true
	w.ball_depth=0.0
	w.place_held_prop(Vector2(350,250))
	w.pointer_down(w.ball_visual_position())
	w.pointer_move(Vector2(285,200))
	w.pointer_up(Vector2(285,200))
	check(w.temperament_stage==4 and w.ball_phase=="watch" and is_equal_approx(w.chase_left,BallPlay.round_seconds(w.species,4)) and w.chase_left<BallPlay.round_seconds(w.species,1),"adult plays for a shorter time")
	ui.pet.growth_seconds=Pet.DEPARTURE_SECONDS-0.25
	ui.tick_growth(.5)
	check(ui.screen=="house" and ui.pet.born and ui.pet.ready_to_depart() and ui.pet.legacy.is_empty(),"100 hours unlocks optional journey without removing companion")
	ui.open_growth()
	ui.ask_departure()
	check(ui.screen=="journey_choice" and ui.pet.born,"celebration asks before changing generation")
	ui.home()
	check(ui.pet.born and ui.pet.ready_to_depart(),"declining celebration preserves companion")
	ui.open_growth()
	ui.ask_departure()
	ui.begin_departure()
	check(ui.screen=="farewell" and not ui.pet.born and ui.pet.legacy.size()==1,"explicit celebration reserves new egg")
	var element:int=ui.pet.pending_legacy.species
	ui.begin_legacy_egg()
	check(ui.screen=="hatch" and ui.incubation_species==element and element!=0,"inherited egg enters incubation")
	ui.hatch()
	check(ui.screen=="hatch","inherited egg cannot hatch early")
	ui.app_active=false
	ui.advance_incubation(60)
	check(ui.screen=="hatch","legacy incubation pauses in background")
	ui.app_active=true
	ui.advance_incubation(60)
	check(ui.screen=="birth","incubation reaches the birth animation")
	ui.advance_birth(preload("res://scripts/draco_birth_motion.gd").DURATION)
	check(ui.screen=="name","legacy egg hatches after one minutes")
	ui.name_field.text="Estrela"
	ui.adopt()
	check(ui.screen=="house" and ui.pet.generation==2 and ui.pet.growth_stage()==0 and ui.pet.species==element and ui.pet.legacy.size()==1,"legacy UI starts another cycle from newborn")
	ui.open_memorial()
	check(ui.screen=="memorial","memory album available")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.remove_child(ui)
	ui.queue_free()
	await process_frame
	print("GROWTH TESTS: %d failures" % failures)
	quit(1 if failures else 0)
