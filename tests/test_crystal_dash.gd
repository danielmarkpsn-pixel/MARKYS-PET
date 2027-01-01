extends SceneTree
const Run=preload("res://scripts/dash_run.gd")
const View=preload("res://scripts/crystal_dash.gd")
const Rear=preload("res://scripts/runner_art.gd")
const Pet=preload("res://scripts/pet_state.gd")
const Games=preload("res://scripts/game_catalog.gd")
const Cloud=preload("res://scripts/cloud_archive.gd")
const Scene=preload("res://main.tscn")
var failures:=0
func _initialize()->void: call_deferred("run_tests")
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else: failures+=1; printerr("FAIL: "+msg)
func model(seed_value:int)->Run:
	var r:=Run.new()
	r.start(seed_value)
	r.countdown=0
	return r
func event(kind:String,which:int=1,high:bool=false)->Dictionary:
	return {"kind":kind,"lane":which,"at":0.0,"high":high}
func healthy(p)->void:
	p.needs=[92.0,95.0,100.0,60.0,100.0,60.0]
	p.condition="healthy"
	p.sleeping=false

func run_tests()->void:
	# Thousands of seeded patterns across all 3 zones, including speed cap.
	for seed_value in range(96):
		var r:=model(seed_value)
		var valid:=true
		var prior:=1
		var last:=-1.0
		r.objects.clear(); r.waves.clear(); r.wave_index=0; r.safe_lane=1
		for i in range(110):
			var at:=39.0+i*40.0
			r.generate_wave(at)
			var w:Dictionary=r.waves.back()
			valid=valid and w.blocked.size() in [1,2] and not int(w.safe) in w.blocked and absi(int(w.safe)-prior)<=1 and float(w.at)>last
			prior=int(w.safe); last=float(w.at)
		check(valid,"seed %d: every wave has a reachable safe lane; never all three blocked"%seed_value)
	var r:=model(321)
	check(r.command("left") and not r.command("left") and r.lane==0,"left movement bounded to three lanes")
	r.advance(.17)
	check(absf(r.lane_pos)<.02,"continuous lane change reaches target")
	check(r.command("right") and r.command("right") and not r.command("right") and r.lane==2,"right movement bounded")
	r.advance(.25)
	r.advance(.05)
	check(absf(r.lane_pos-2)<.03,"two lane movements complete smoothly")
	r=model(3)
	r.jump_age=Run.JUMP_DURATION*.5
	r.resolve(event("fire"),1)
	r.resolve(event("thorns"),1)
	check(r.lives==3 and r.dodged==2,"real jump clears fire and brambles")
	r.resolve(event("rock"),1)
	check(r.lives==2,"large rock requires dodging, cannot be jumped")
	r.resolve(event("rock"),1)
	check(r.lives==2,"invulnerability prevents multiple instant hits")
	r.invul=0
	r.jump_age=-1
	check(r.command("slide") and r.sliding(),"down swipe enters slide")
	r.resolve(event("arch"),1)
	check(r.lives==2 and r.dodged==3,"slide passes under low arch")
	r.slide_left=0
	r.resolve(event("arch"),1)
	check(r.lives==1,"standing hits arch")
	r.invul=0
	r.resolve(event("shield"),1)
	r.resolve(event("rock"),1)
	check(r.lives==1 and r.shield_left==0,"shield absorbs one hit")
	r.invul=0
	r.resolve(event("rock"),1)
	check(not r.active and r.reason=="collision" and r.lives==0,"third uncovered collision ends the run")
	r=model(4)
	r.resolve(event("crystal",1,true),1)
	check(r.crystals==0,"high crystal requires jump")
	r.jump_age=.42
	r.resolve(event("crystal",1,true),1)
	r.resolve(event("crystal",2),1)
	check(r.crystals==1,"jump collects high crystal; other lane missed")
	r.resolve(event("magnet"),1)
	r.resolve(event("crystal",0),1)
	check(r.crystals==2 and r.magnet_left>0,"magnet collects neighboring crystals")
	r=model(8)
	r.objects.clear()
	r.add_object("crystal",1,1.0)
	r.advance(.25);r.advance(.25)
	check(r.crystals==1 and not r.objects.any(func(ob:Dictionary): return float(ob.at)==1.0),"swept crossing cannot miss or double award a crystal")
	var initial:float=r.speed
	r.elapsed=100
	r.advance(.25)
	check(r.speed>initial and r.speed<=Run.MAX_SPEED,"progressively faster but safely bounded")
	r=model(9)
	r.energy_start=Run.MIN_ENERGY+.01
	r.advance(.2)
	check(not r.active and r.reason=="tired","fatigue ends adventure without health penalty")
	# Actual safe-lane play across 75 seconds at real simulation speed.
	r=model(222)
	for i in range(75*60):
		if not r.active: break
		for w in r.waves:
			if w.at>=r.distance and w.at-r.distance<=12.0:
				if int(w.safe)<r.lane: r.command("left")
				elif int(w.safe)>r.lane: r.command("right")
				break
		r.advance(1.0/60)
	check(r.elapsed>=74 and r.crystals>60 and r.lives==3 and r.biome()>=0,"75s real runner remains playable beyond 20 points: %d crystals, %dm"%[r.crystals,floori(r.distance)])
	check(r.wave_index>30 and r.objects.size()<100 and r.waves.size()<=20,"infinite generation memory remains bounded")
	check(r.energy_used>0 and r.food_used>0 and r.dirt_used>0,"running consumes energy, hunger and hygiene")
	# The actual rear action frames used by the draw function, at every age scale.
	for species in range(6):
		for stage in range(5):
			var view:=View.new()
			view.species=species; view.growth_stage=stage; view.fixed_seed=12; view.size=Vector2(436,650)
			root.add_child(view)
			view.set_process(false)
			var h:=view.runner_height()
			var a:=Rear.frame_info(species,h,0.0)
			var b:=Rear.frame_info(species,h,.5)
			var jump:=Rear.frame_info(species,h,0.0,"jump")
			var slide:=Rear.frame_info(species,h,0.0,"slide")
			check(a.path==Rear.A_PATH and b.path==Rear.B_PATH and jump.path==Rear.JUMP_PATH and slide.path==Rear.CROUCH_PATH and a.scale==b.scale and a.scale==jump.scale and a.scale==slide.scale and slide.rect.size.y<a.rect.size.y,"element %d age %d uses four real rear poses at shared scale"%[species,stage])
			root.remove_child(view);view.queue_free()
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_dash_test.json"
	for path in [ui.pet.save_path,ui.pet.save_path+".bak",ui.pet.save_path+".egg"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	root.add_child(ui)
	ui.pet.start(3,"Sky",ui.now()); healthy(ui.pet)
	ui.arcade_page=2; ui.open_arcade()
	check(ui.screen=="arcade_menu" and ui.arcade_page==2 and "dash" in Games.ORDER,"featured runner accessible from games menu")
	ui.start_game("dash")
	var view=ui.arcade
	check(ui.screen=="game" and view is View and view.run.countdown>0 and ui.game_left==0,"real three-lane endless scene has ready countdown")
	view.run.countdown=0
	var down:=InputEventMouseButton.new(); down.button_index=MOUSE_BUTTON_LEFT; down.pressed=true; down.position=Vector2(224,400)
	view._gui_input(down)
	var drag:=InputEventMouseMotion.new(); drag.position=Vector2(164,401); drag.button_mask=MOUSE_BUTTON_MASK_LEFT
	view._gui_input(drag)
	check(view.run.lane==0 and view.gesture_consumed,"mobile mouse-from-touch swipe chooses left lane immediately")
	drag.position=Vector2(65,400);view._gui_input(drag)
	check(view.run.lane==0,"one gesture does not repeatedly change lanes")
	view.clear_gesture()
	var before_energy:float=ui.pet.needs[2]
	view.run.objects.clear()
	view.run.distance=0
	view.run.add_object("crystal",0,1.0)
	view.run.lane_pos=0
	view.run.lane_from=0
	view.run.lane_age=view.run.lane_duration
	view._process(.15)
	ui.settle_dash_exertion()
	var paid_energy:float=ui.pet.needs[2]
	ui.settle_dash_exertion()
	check(ui.game_hits==1 and paid_energy<before_energy and ui.pet.needs[2]==paid_energy,"score signal and live exertion reach actual pet once")
	ui.pause_game()
	var distance:float=view.run.distance
	var age:float=ui.pet.growth_seconds
	ui._process(.4)
	ui.dash_command("right")
	check(ui.game_paused and not view.is_processing() and view.run.distance==distance and view.run.lane==0 and ui.pet.growth_seconds==age,"pause freezes input, distance, costs, growth")
	ui.resume_game()
	check(ui.arcade==view and view.is_processing() and not ui.game_paused,"resume preserves original run")
	view.run.crystals=85
	view.run.distance=900
	var balance:int=ui.pet.coins
	var xp:int=ui.pet.xp
	ui.finish_game()
	check(ui.screen=="result" and ui.game_hits==85 and ui.game_reward==85 and ui.pet.coins==balance+85 and ui.pet.xp==xp+150 and ui.pet.element_record(3,"dash")==20,"raw records over 20, coins and XP awarded once with economy caps")
	var energy_after_finish:float=ui.pet.needs[2]
	ui.finish_game()
	check(ui.pet.coins==balance+85 and ui.pet.needs[2]==energy_after_finish and absf(energy_after_finish-paid_energy)<.01,"cannot duplicate reward or exertion")
	check(ui.pet.dash_best(3).crystals==85 and ui.pet.dash_best(3).meters==900 and Games.dash_points(60)==20,"raw records persist separately from shared medals")
	var saved=Pet.new()
	saved.save_path=ui.pet.save_path
	check(saved.load_save(ui.now()) and saved.dash_best(3).crystals==85 and saved.element_record(3,"dash")==20,"raw score and medal survive save/restart")
	check(Cloud.valid_archive({"format":1,"pet":saved.export_snapshot(),"egg":null}),"cloud allowlist recognizes new station/records without enabling network")
	ui.pet.needs[2]=35
	ui.start_game("dash")
	check(ui.screen=="game" and ui.arcade.run.independent_stamina,"low energy cannot block a long run")
	healthy(ui.pet)
	ui.start_game("dash")
	var game=ui.arcade
	ui._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	ui._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	check(ui.game_paused and not game.is_processing(),"mobile background keeps runner paused until explicit resume")
	ui.resume_game();ui.finish_game()
	print("CRYSTAL DASH TESTS: %d failures"%failures)
	for path in [ui.pet.save_path,ui.pet.save_path+".bak"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(1 if failures else 0)
