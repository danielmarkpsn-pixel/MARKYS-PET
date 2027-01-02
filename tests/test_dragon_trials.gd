extends SceneTree
const Rules=preload("res://scripts/dragon_trials_state.gd")
const Board=preload("res://scripts/dragon_trials_board.gd")
const Scene=preload("res://main.tscn")
var fails:=0
func _initialize()->void:call_deferred("run")
func check(ok:bool,label:String)->void:
	if ok:print("PASS: "+label)
	else:fails+=1;printerr("FAIL: "+label)
func fresh(mode:String,level:=1,seed_value:=44):
	var s=Rules.new();s.setup(mode,[0,1,2,3],[],level,seed_value);s.begin();return s
func ticks(s,n:int)->void:
	for i in range(n):s.tick()
func touch(board,id:int,p:Vector2,down:bool)->void:
	var e:=InputEventScreenTouch.new();e.index=id;e.position=p;e.pressed=down;board._gui_input(e)
func run()->void:
	var s=fresh("mountain");var a:Dictionary=s.players[0]
	s.command(0,Vector2(0,1),"jump");ticks(s,60)
	check(a.p.y>90 and a.jump==0 and a.duck==0,"mountain accepts only directional movement; no jump or duck")
	s.command(0,Vector2.ZERO);var old:float=a.p.y
	s.rocks.assign([{"id":77,"p":Vector2(a.p.x,a.p.y+25),"r":31.0,"speed":190.0,"roll":0.0,"hit":[]}])
	s.spawn_due=99;ticks(s,18)
	check(a.stun>0 and a.p.y<old-30 and a.v.y<0,"giant rock applies collision, stun and downhill impulse")
	var safe:float=a.safe;ticks(s,20)
	check(a.safe<safe and a.p.y>=0,"collision grace expires and slope clamps player")
	var easy=fresh("mountain",1,974);var hard=fresh("mountain",3,974)
	ticks(easy,400);ticks(hard,400)
	check(easy.rocks==hard.rocks and easy.duration==hard.duration and easy.players==hard.players,"CPU difficulty does not change shared physics or hazard stream")
	s=fresh("mountain");s.players[2].p.y=Rules.SUMMIT-1;s.command(2,Vector2(0,1));ticks(s,15)
	check(s.complete and s.ranks()[2]==1,"summit ends race and first climber wins")
	s=fresh("vault");a=s.players[0];s.items.clear();s.item_due=99;s.power_due=99
	s.spawn_item("double",a.p);s.tick();s.spawn_item("gem",a.p);s.tick()
	check(a.double>7.8 and a.crystals==2,"x2 doubles collected crystals and expires on timer")
	s.spawn_item("armor",a.p);s.tick();a.crystals=20;s.wake_phase="sweep";s.wake_timer=3.0;s.angle=Vector2(a.p-Rules.CENTER).angle();s.sweep_id=1;s.tick()
	check(a.armor>6.8 and a.crystals==20,"armor makes player invulnerable to rotating chain")
	a.armor=0;a.safe=0;a.sweep_hit=-1;s.angle=Vector2(a.p-Rules.CENTER).angle();s.tick()
	check(a.crystals==14 and a.stun>0 and a.v.length()>100,"chain deducts 30 percent and knocks player physically")
	s=fresh("vault");a=s.players[0];a.crystals=11;s.items.clear();s.item_due=99;s.power_due=99
	s.command(0,Vector2.ZERO,"jump");ticks(s,23);s.wake_phase="sweep";s.wake_timer=2;s.angle=Vector2(a.p-Rules.CENTER).angle();s.sweep_id=4;s.tick()
	check(a.z>21 and a.crystals==11,"ballistic jump clears low rotating chain")
	s=fresh("vault");s.players[0].crystals=8;s.players[1].crystals=19;s.elapsed=s.duration-Rules.STEP;s.tick()
	check(s.complete and s.ranks()[1]==1,"timer winner is competitor with most crystals")
	s=fresh("sky");a=s.players[0];s.spawn_due=99
	s.command(0,Vector2.ONE,"jump");ticks(s,22)
	s.chains.assign([{"id":1,"kind":"low","y":a.p.y-1,"hit":[]}]);s.tick()
	check(a.lives==3 and a.p==Vector2(187,350),"low chain clears only with jump on fixed saddle")
	ticks(s,42);s.command(0,Vector2.ZERO,"duck");s.chains.assign([{"id":2,"kind":"high","y":a.p.y-1,"hit":[]}]);s.tick()
	check(a.lives==3 and a.duck>0,"high chain clears only with duck")
	s=fresh("sky");a=s.players[0];s.spawn_due=99
	for i in range(1,4):s.players[i].p.y=540
	for i in range(3):
		s.chains.assign([{"id":3+i,"kind":"low","y":a.p.y-1,"hit":[]}]);s.tick()
		ticks(s,20)
	check(a.lives==0 and not a.alive,"three hits eliminate rider")
	s.drop_player(1);s.drop_player(2);s.tick()
	check(s.complete and s.players[3].alive and s.ranks()[3]==1,"last survivor wins")
	s=fresh("sky");var low:float=s.chain_speed();s.elapsed=75
	check(s.chain_speed()>low*2,"sky speed increases with elapsed play, independent of CPU")
	s.elapsed=100.0;s.spawn_due=99;s.tick()
	check(not s.complete and s.elapsed>100.0,"sky continues without time limit until last survivor")
	# Full CPU simulations must remain finite and complete; stronger CPUs
	# must use same speed, duration and action timers as a human.
	for mode in Rules.MODES:
		for level in range(1,4):
			var game=Rules.new();game.setup(mode,[0,1,2,3],[1,2,3],level,11);game.begin()
			while not game.complete:game.tick()
			var healthy:bool=game.players.all(func(p):return Vector2(p.p).is_finite() and p.lives>=0 and p.crystals>=0)
			check(healthy and game.complete and game.ranks().size()==4,"%s CPU level %d full round"%[mode,level])
	# Real multi-touch: preserve directional finger while a second taps jump.
	var board=Board.new();board.mode="vault";board.size=Vector2(428,680);board.fixed_seed=5;root.add_child(board)
	board.countdown=0;board.sim.begin()
	touch(board,2,Vector2(155,618),true)
	check(board.direction==Vector2.ZERO,"center of visible vault medallion is neutral")
	board.control_up(2)
	touch(board,2,Vector2(185,618),true)
	touch(board,3,Vector2(355,620),true)
	check(board.move_finger==2 and board.sim.players[0].move.x>0 and board.sim.players[0].jump>0,"two-finger move plus independent jump")
	touch(board,3,Vector2(355,620),false)
	check(board.move_finger==2 and board.direction.x>0,"releasing jump keeps movement held")
	touch(board,2,Vector2(185,618),false)
	check(board.direction==Vector2.ZERO and board.sim.players[0].move==Vector2.ZERO,"release clears movement")
	board.queue_free();await process_frame
	var ui=Scene.instantiate();ui.pet.save_path="user://trials_test48.json";root.add_child(ui);await process_frame
	ui.pet.start(0,"Teste",ui.now());ui.pet.needs=[95.,95.,95.,75.,100.,60.]
	ui.open_trials();check(ui.screen=="trials_menu" and ui.content.get_child_count()>10,"new native trial menu accessible")
	ui.open_trial_detail(2);ui.start_trial_solo();await process_frame
	check(ui.screen=="trials_game" and is_instance_valid(ui.trial_board) and ui.trial_board.mode=="sky","main starts selected trial")
	var coins:int=ui.pet.coins
	var endgame=ui.trial_board.sim;endgame.begin();endgame.drop_player(1);endgame.drop_player(2);endgame.drop_player(3);endgame.tick()
	ui.finish_trial(ui.trial_session,endgame.snapshot())
	check(ui.screen=="trials_result" and ui.pet.coins==coins+40,"solo completion awards placement exactly once")
	ui.finish_trial(ui.trial_session,endgame.snapshot())
	check(ui.pet.coins==coins+40,"duplicate finish cannot reward again")
	ui.release_presentation_audio()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	ui.queue_free();await process_frame
	print("DRAGON TRIALS: %d failures"%fails);quit(1 if fails else 0)
