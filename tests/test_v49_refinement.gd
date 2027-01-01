extends SceneTree
const Scene=preload("res://main.tscn")
const Games=preload("res://scripts/game_catalog.gd")
const Trial=preload("res://scripts/dragon_trials_state.gd")
const World=preload("res://scripts/pet_world.gd")
const DSP=preload("res://scripts/echo_dsp.gd")
var failures:=0
func _initialize()->void:call_deferred("run")
func check(ok:bool,msg:String)->void:
	if ok:print("PASS: "+msg)
	else:failures+=1;printerr("FAIL: "+msg)
func frames(n:int)->void:
	for i in range(n):await physics_frame
	await process_frame
func run()->void:
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_v49_refinement.json"
	for suffix in ["",".bak",".egg",".tmp"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+suffix))
	root.add_child(ui);await process_frame
	ui.pet.start(0,"Fagulha",ui.now())
	ui.pet.needs=[90.,30.,90.,70.,100.,45.]
	ui.screen="house";ui.room=0;ui.redraw()
	await frames(4)
	var w=ui.art.world
	w.walk_timer=99
	var gravity:=Vector3(0,9.81,0)
	for i in range(100):
		ui.feed_motion(gravity+Vector3(5.0*sin(i),0,0),Vector3(0,0,4*sin(i)),gravity,.016)
	check(not ui.motion_enabled and w.balance.state=="idle" and not ProjectSettings.get_setting("input_devices/sensors/enable_gyroscope"),"physical sensors are completely disconnected")
	var center:Vector2=w.head_pos()
	for i in range(2):
		w.pointer_down(center);w.pointer_up(center);w._physics_process(.075)
	check(w.balance.state=="idle","normal taps never cause a fall")
	for i in range(4):
		w.pointer_down(center);w.pointer_up(center);w._physics_process(.075)
	check(w.balance.state=="sway","six quick body taps initiate physical tumble")
	var coins:int=ui.pet.coins
	var hp:float=ui.pet.needs[4]
	await frames(115)
	check(w.balance.state in ["dizzy","rise"],"actual ground pose during tumble")
	await frames(245)
	check(w.balance.state=="idle" and ui.pet.coins==coins and ui.pet.needs[4]==hp,"tumble recovers without farming or damaging the companion")
	w.balance.cooldown=0.0;w.walk_timer=99
	var tap_at:Vector2=w.head_pos()
	w.pointer_down(tap_at)
	for i in range(6):w.extra_tap(tap_at)
	check(w.balance.state=="sway" and not w.pressed,"multiple fingers create the same safe stumble and release the gesture")
	ui.room=2;ui.redraw();await frames(4);w=ui.art.world;w.walk_timer=99
	var before:float=ui.pet.needs[1]
	w.pointer_down(w.prop.position)
	for i in range(20):w.pointer_move(w.coat_world(Vector2(-.28 if i%2==0 else .28,.60)))
	check(not w.wash_ready() and not w.begin_manual_rinse(),"one coat band cannot unlock rinse")
	for i in range(18):w.pointer_move(w.coat_world(Vector2(-.28 if i%2==0 else .28,.84)))
	check(w.wash_ready() and is_equal_approx(before,ui.pet.needs[1]),"four zones create foam without granting hygiene")
	w.pointer_up(w.prop.position)
	check(w.begin_manual_rinse(),"manual rinse begins only after full contact")
	await frames(80)
	check(ui.pet.needs[1]<before+1 and w.wash_rinse_progress()>.3,"visible rinse not yet rewarded")
	await frames(90)
	check(ui.pet.needs[1]>=99.8 and w.scrub==0.0,"full rinse leaves a truly clean Draco and pays exactly once")
	ui.pet.sleeping=true;ui.pet.needs=[8.,30.,10.,30.,70.,40.]
	ui.room=0;ui.home()
	ui.change_room(4)
	check(ui.screen=="arcade_menu" and ui.pet.sleeping,"game tab does not wake a sleeping companion")
	for key in Games.FEATURED:
		ui.start_game(key)
		check(ui.screen=="game" and ui.pet.sleeping and ui.game_projection,"sleeping companion: play "+key)
		if key=="dash":
			var run=ui.arcade.run
			run.countdown=0;run.energy_used=150;run.food_used=150;run.advance(.02)
			check(run.active and run.independent_stamina,"runner does not stop for virtual hunger or fatigue")
		ui.finish_game()
	for mode in Trial.MODES:
		ui.trial_mode=mode;ui.start_trial_solo()
		check(ui.screen=="trials_game" and ui.trial_projection and ui.pet.sleeping,"mythic arena works during sleep: "+mode)
		ui.abandon_trial()
	ui.pet.sleeping=false;ui.pet.needs=[8.,30.,10.,30.,70.,40.]
	ui.start_game("match")
	check(ui.screen=="game" and ui.game_projection,"sick/tired companion does not block a puzzle")
	ui.finish_game()
	var rule:=Trial.new();rule.setup("sky",[0,1],[1],1,49);rule.begin()
	rule.command(0,Vector2.ZERO,"jump")
	rule.players[0].jump=.085
	rule.command(0,Vector2.ZERO,"duck")
	for i in range(8):rule.tick()
	check(rule.players[0].duck>0,"second gesture buffered near end of first action")
	check(DSP.MAX_SECONDS==30.0,"echo capture budget is thirty seconds")
	check(Games.FEATURED.size()==9 and "runner" not in Games.FEATURED and "hurdles" not in Games.FEATURED and "portals" not in Games.FEATURED,"low-variety duplicates removed from main hall")
	var path:String=ui.pet.save_path
	ui.release_presentation_audio();root.remove_child(ui);ui.queue_free();await process_frame
	for suffix in ["",".bak",".egg",".tmp"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("V49 REFINEMENT: %d failures"%failures)
	quit(1 if failures else 0)
