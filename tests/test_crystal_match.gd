extends SceneTree
const Rules=preload("res://scripts/crystal_match_state.gd")
const Scene=preload("res://main.tscn")
const Games=preload("res://scripts/game_catalog.gd")
const Habits=preload("res://scripts/draco_habits.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else: failures+=1;printerr("FAIL: "+msg)
func _initialize()->void: call_deferred("run")
func settle(s)->void:
	for i in range(180):
		if s.phase in ["idle","end"]: return
		s.advance(.12)
func run()->void:
	for seed_value in range(24):
		var s=Rules.new()
		s.start(seed_value)
		check(s.runs().is_empty() and s.legal_pair().x>=0 and s.board.size()==49,"seed %d starts fair and playable"%seed_value)
		var previous:=0
		while s.active:
			var pair:=s.legal_pair()
			if pair.x<0 or not s.request_swap(pair.x,pair.y): break
			var before:int=s.moves
			settle(s)
			if s.moves!=before-1 or s.points<previous or s.points>20 or -1 in s.board or (s.active and (s.phase!="idle" or not s.runs().is_empty() or s.legal_pair().x<0)): break
			previous=s.points
		check(not s.active and s.points<=20 and (s.points==20 or s.moves==0),"seed %d cascades settle and round ends fairly"%seed_value)
	var s=Rules.new()
	s.start(35)
	# A known non-matching swap: visually returns, changes no score or moves.
	var bad:=Vector2i(-1,-1)
	for i in range(49):
		for j in [i+1,i+7]:
			if not s.neighbor(i,j): continue
			s.flip(i,j);var valid:=not s.runs().is_empty();s.flip(i,j)
			if not valid: bad=Vector2i(i,j);break
		if bad.x>=0: break
	var snapshot:Array=s.board.duplicate()
	s.request_swap(bad.x,bad.y);settle(s)
	check(s.board==snapshot and s.moves==18 and s.points==0 and s.invalid_swaps==1,"invalid swap returns both crystals without spending move")
	check(not s.request_swap(6,7),"edges do not wrap")
	for i in range(49): s.board[i]=(i%7+2*(i/7))%6;s.powers[i]=0
	s.board[0]=2;s.board[1]=2;s.board[2]=1;s.board[3]=2;s.board[9]=2
	s.request_swap(2,9);s.advance(.2)
	check(s.phase=="clear" and s.special_kind==1 and s.special_at==2 and not 2 in s.pending,"four matched gems create a persistent beam rune")
	settle(s)
	check(s.moves==17 and s.cleared>=3 and s.points>=1,"beam creation scores real removals only")
	# Check the actual six-species game entry, scoring, pause and persistence.
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_match_test.json"
	for suffix in ["",".bak",".egg",".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+suffix))
	root.add_child(ui);await process_frame
	for species in range(6):
		ui.pet.start(species,"Cristal",ui.now())
		ui.pet.needs=[95.,95.,95.,75.,100.,50.]
		ui.open_arcade();ui.choose_arcade_page(3)
		check(ui.arcade_page==3 and Games.ORDER.size()==14,"element %d can find Cristais do Reino"%species)
		ui.start_game("match")
		var g=ui.arcade
		g.set_process(false)
		var pair:Vector2i=g.state.legal_pair()
		if species%2==0:
			g.press_at(g.center(pair.x));g.press_at(g.center(pair.y))
		else:
			var a:Vector2=g.center(pair.x)
			var b:Vector2=g.center(pair.y)
			g.begin_drag(a);g.move_drag(a+(b-a)*3.8);g.end_drag(a+(b-a)*3.8)
			check(g.state.phase=="swap" and g.state.first==pair.x and g.state.second==pair.y,"fast long swipe commits one neighboring swap")
		ui.pause_game()
		var timer:float=g.state.timer
		await process_frame
		check(g.state.timer==timer and ui.game_paused,"paused match keeps swap state")
		ui.resume_game();g.set_process(false)
		for k in range(180):
			if g.state.phase in ["idle","end"]: break
			g._process(.12)
		check(g.state.points>0 and ui.game_hits==g.state.points,"element %d match reports true score"%species)
		ui.finish_game()
		check(ui.pet.element_record(species,"match")>0 and ui.game_reward==ui.game_hits*2,"element %d saves match medal and coins"%species)
		await process_frame
	var fresh:=preload("res://scripts/pet_state.gd").new()
	fresh.save_path=ui.pet.save_path
	check(fresh.load_save(ui.now()) and fresh.element_record(5,"match")>0 and "match" in Habits.KEYS.game,"new game record and learned taste supported in saves")
	var path:String=ui.pet.save_path
	root.remove_child(ui);ui.queue_free();await process_frame
	for suffix in ["",".bak",".egg",".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("MATCH TESTS: %d failures"%failures)
	quit(1 if failures else 0)
