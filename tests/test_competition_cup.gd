extends SceneTree
const Scene=preload("res://main.tscn")
const Games=preload("res://scripts/game_catalog.gd")
const Arena=preload("res://scripts/competition_arena.gd")
const Cup=preload("res://scripts/competition_cup.gd")
const Archive=preload("res://scripts/cloud_archive.gd")
const Pet=preload("res://scripts/pet_state.gd")
var failures:=0
func _initialize()->void: call_deferred("run")
func check(ok:bool,message:String)->void:
	if ok: print("PASS: "+message)
	else: failures+=1;printerr("FAIL: "+message)
func healthy(ui)->void:
	ui.pet.needs=[96.,96.,98.,95.,100.,70.];ui.pet.sleeping=false
func touch(g:Control,p:Vector2,down:bool,index:=0)->void:
	var e:=InputEventScreenTouch.new();e.pressed=down;e.index=index;e.position=p*g.size/Vector2(Arena.W,Arena.H);g._gui_input(e)
func drag(g:Control,p:Vector2,index:=0)->void:
	var e:=InputEventScreenDrag.new();e.index=index;e.position=p*g.size/Vector2(Arena.W,Arena.H);g._gui_input(e)
func tap(g:Control,p:Vector2)->void:
	touch(g,p,true);touch(g,p,false)
func sim(g,seconds:float)->void:
	for i in range(ceili(seconds*50)): g.advance(.02)
func still(g)->void:
	for a in g.actors: a.target=a.p;a.v=Vector2.ZERO;a.ai=200.0
func start(ui,key:String,level:=1):
	healthy(ui);ui.pet.reward_game(12,key);healthy(ui);ui.start_game(key,level)
	var g=ui.arcade;g.set_process(false);return g
func run()->void:
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_competition43_test.json"
	for suffix in ["",".bak",".egg",".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+suffix))
	root.add_child(ui);await process_frame
	ui.pet.start(1,"Maré",ui.now());healthy(ui);ui.screen="house";ui.redraw()
	ui.open_arcade();ui.choose_arcade_page(4)
	check(ui.arcade_page==4 and Games.ORDER.size()==17 and Games.PAGES[4].is_empty() and Games.FEATURED.size()==9,"mythic trials occupy the fifth category; classic cup remains accessible")
	check(Cup.placements([5,5,2,0])==[1,1,3,4],"ties share deterministic placement; no random tiebreak")
	# Native touch begins a physical round. Second finger cannot hijack movement.
	var g=start(ui,"rune_claim",2)
	var start_pos:Vector2=g.actors[0].p
	var rival_start:Vector2=g.actors[1].p
	sim(g,1.0);check(g.elapsed==0 and g.actors[1].p==rival_start,"AI and countdown wait for player input")
	touch(g,Vector2(214,168),true);touch(g,Vector2(380,400),true,1);drag(g,Vector2(100,220),1)
	check(g.actors[0].target==Vector2(214,168),"second finger is ignored")
	touch(g,Vector2(214,168),false)
	sim(g,.8)
	check(g.actors[0].p.distance_to(start_pos)>30 and g.actors[0].p.distance_to(start_pos)<140 and g.actors[1].p.distance_to(rival_start)>10,"player steers with inertia and rivals independently choose targets")
	g.actors[0].p=g.zones[0].p
	for i in range(1,4): g.actors[i].p=Vector2(370,460+i*15)
	still(g);sim(g,2.6)
	check(g.zones[0].owner==0 and g.actors[0].points>=3,"rune capture requires sustained occupancy and real elapsed scoring")
	g.actors[2].p=Vector2(g.zones[0].p)+Vector2(27,0);still(g)
	var prior:int=g.actors[0].points
	sim(g,2.8)
	check(g.zones[0].contested and g.actors[0].points==prior,"contested rune stops score accumulation")
	g.actors[0].p=Vector2(330,420);still(g);sim(g,1.25)
	check(g.zones[0].owner==2,"rival can capture a rune using same rules")
	ui.pause_game();check(not g.is_processing() and g.pointer.finger==-1,"pause suspends board and releases native touch")
	ui.resume_game();g.set_process(false)
	var coins_before:int=ui.pet.coins
	ui.finish_game()
	check(ui.game_hits==0 and ui.pet.coins==coins_before and not ui.competition_result.complete,"abandoning game pays no placement or medals")
	# Real swipe releases an actual goal-bound ball, and walls rebound.
	g=start(ui,"orb_match",3)
	g.actors[0].p=Vector2(214,185);g.ball=Vector2(214,158)
	for i in range(1,4): g.actors[i].p=Vector2(349,250+i*55)
	still(g)
	touch(g,g.actors[0].p,true);drag(g,Vector2(214,86));touch(g,Vector2(214,86),false)
	check(g.ball_v.y< -400 and g.team_scores[0]==0 and g.player_kicks==1,"native swipe creates kick impulse, not instant goal")
	sim(g,.30)
	check(g.team_scores[0]==1 and g.team_scores[1]==0 and g.player_goals==1 and g.score==8,"goal crossing inside physical mouth credits actual player goal")
	sim(g,1.7);check(g.goal_pause==0 and g.ball.distance_to(Vector2(214,313))<12,"goal celebration returns ball to center")
	g.ball=Vector2(50,TOP_SAFE());g.ball_v=Vector2(0,-350);still(g);sim(g,.12)
	check(g.ball_v.y>0 and g.team_scores[0]==1,"wall outside goal mouth rebounds the orb")
	g.ball=Vector2(30,313);g.ball_v=Vector2.ZERO;g.ball_stall=1.74
	for i in range(4):g.actors[i].p=Vector2(330,170+i*70)
	still(g);g.advance(.02);check(g.ball_v.x>0 and g.team_scores[0]==1,"stalled ball clears wall with physical impulse and no automatic goal")
	# Simulate both AI teams and verify autonomous interactions under actual rules.
	g.reset_kickoff()
	for a in g.actors: a.ai=0.
	g.rng.seed=47
	var rival_start_2:Vector2=g.actors[2].p
	var max_rival_distance:=0.0
	var touched:=false
	# Observe the entire sequence: a real goal resets positions and last
	# touch, so checking only the final instant can miss successful play.
	for tick in range(750):
		g.advance(.02)
		max_rival_distance=maxf(max_rival_distance,g.actors[2].p.distance_to(rival_start_2))
		touched=touched or g.last_touch>=0 or g.team_scores[0]+g.team_scores[1]>1
	check(max_rival_distance>12 and touched,"orb rivals navigate and interact with the ball")
	ui.finish_game()
	# Storm markers warn before scoring impact, and a missed dodge is recoverable.
	g=start(ui,"storm_circle",1);tap(g,g.actors[0].p)
	still(g);g.storm_spawn=200.0
	var p:Vector2=g.actors[0].p
	g.hazards.assign([{"p":p,"r":52.0,"age":0.0,"warn":.9,"hit":[]}])
	sim(g,.7);check(g.actors[0].shield==3,"telegraphed storm does not hit before warning finishes")
	sim(g,.25);check(g.actors[0].shield==2 and g.actors[0].stun>0,"missed dodge triggers brief magical shield response")
	sim(g,1.0);check(g.actors[0].shield==2 and g.actors[0].stun<=0,"same storm cannot hit repeatedly; Draco recovers")
	g.hazards.assign([{"p":p,"r":52.0,"age":0.0,"warn":1.2,"hit":[],"threatened":[0],"resolved":false}])
	var before_dodge:int=g.actors[0].points
	tap(g,p+Vector2(-120,-75));sim(g,1.35)
	check(g.actors[0].shield==2 and g.actors[0].points>=before_dodge+2,"steering out of telegraph avoids collision and earns active dodge bonus")
	ui.finish_game()
	# All species use actual animated textures; difficulty affects time and room.
	for spec in range(6):
		var ids:=Arena.lineup(spec)
		check(ids.size()==4 and ids[0]==spec and ids[0]!=ids[1] and ids[1]!=ids[2] and ids[2]!=ids[3],"unique roster for each of six elements "+str(spec))
	for key in Games.COMPETITIONS:
		var stages:Dictionary={}
		for level in range(1,4): stages[Games.realm(key,level)]=true
		check(stages.size()==3 and Games.duration(key,1)>Games.duration(key,3),"each difficulty has own arena and timing: "+key)
	# Integrated tournament. Results are recorded once, in the actual order.
	healthy(ui);ui.open_competition_cup();ui.begin_cup()
	check(ui.competition_in_cup and ui.cup.running and ui.cup.round_keys.size()==3,"cup opens seeded three-round path")
	for round_i in range(3):
		g=ui.arcade;g.set_process(false)
		tap(g,g.actors[0].p)
		if g.mode=="orb_match": g.team_scores.assign([2,1]);g.orb_medals=12
		else:
			for i in range(4): g.actors[i].points=[24,17,9,3][i]
		g.elapsed=g.duration-.01;g.advance(.02)
		await process_frame;await process_frame
		check(ui.screen=="result" and ui.cup.cursor==round_i+1 and ui.cup_round_recorded,"natural finish records cup proof once: "+str(round_i+1))
		var before:int=ui.cup.cursor;ui.finish_game()
		check(ui.cup.cursor==before,"duplicate finish cannot award twice")
		if round_i<2:
			healthy(ui);ui.open_competition_cup();ui.start_cup_round()
	check(ui.cup.done() and ui.cup.totals[0]==15 and ui.cup.rows.size()==3,"cup totals all three results, same roster, no extra monetary prize")
	ui.open_competition_cup();check(ui.screen=="competition_cup","final classification screen reachable")
	var packed:=Archive.pack(ui.pet)
	check(not packed.is_empty() and Archive.parse_archive(packed).pet.records.has("storm_circle"),"competition records survive cloud archive validation")
	var restored:=Pet.new();restored.save_path=ui.pet.save_path;ui.pet.save()
	check(restored.load_save(ui.now()) and restored.records.has("rune_claim"),"competition records survive local save and reload")
	var path:String=ui.pet.save_path
	root.remove_child(ui);ui.queue_free();await process_frame
	for suffix in ["",".bak",".egg",".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("COMPETITION CUP TESTS: %d failures"%failures)
	quit(1 if failures else 0)
func TOP_SAFE()->float: return Arena.TOP+27
