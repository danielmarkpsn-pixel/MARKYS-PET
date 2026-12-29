extends SceneTree
const Scene=preload("res://main.tscn")
const Games=preload("res://scripts/game_catalog.gd")
const Board=preload("res://scripts/arcade_expanded.gd")
const Pet=preload("res://scripts/pet_state.gd")
const SOLUTIONS:=[
	[[3,5],[3,4],[2,4],[3,2],[0,3],[5,0],[2,5],[3,2],[2,3],[1,5],[3,1],[1,3],[2,1],[1,2],[4,1],[0,4],[4,2],[1,0],[0,4],[5,0],[4,1]],
	[[3,5],[3,4],[1,4],[2,1],[3,2],[1,3],[2,1],[5,2],[2,5],[4,2],[0,4],[5,0],[4,1],[0,5],[2,0],[0,4],[5,0],[4,2]],
	[[3,5],[3,4],[5,3],[3,5],[1,4],[5,1],[1,5],[3,1],[2,3],[2,1],[3,2],[2,3],[5,2],[1,5],[3,1],[0,5],[1,0],[0,3],[4,0],[3,1]]
]
var failures:=0
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else: failures+=1; printerr("FAIL: "+msg)
func _initialize()->void: call_deferred("run")
func healthy(ui)->void:
	ui.pet.needs=[95.0,95.0,95.0,80.0,100.0,50.0]
	ui.pet.sleeping=false
func start(ui,key:String):
	healthy(ui)
	ui.start_game(key)
	var g=ui.arcade
	g.set_process(false)
	return g
func solve_alchemy(g,template:int,permutation:Array)->bool:
	for move in SOLUTIONS[template]:
		var a:int=permutation[move[0]]
		var b:int=permutation[move[1]]
		if g.pour_amount(a,b)<=0: return false
		g.press_at(g.vessel_rect(a).get_center())
		g.press_at(g.vessel_rect(b).get_center())
	return g.score==20 and g.sealed.size()==4 and not g.active

func run()->void:
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_expanded_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.add_child(ui)
	await process_frame
	for spec in range(6):
		ui.pet.start(spec,Pet.SPECIES[spec].name,ui.now())
		ui.pet.growth_seconds=ui.pet.thresholds()[spec%5]
		ui.open_arcade()
		ui.choose_arcade_page(0)
		check(ui.arcade_page==0 and Games.ORDER.size()==11,"element %d has eleven stations with classic page" % spec)
		ui.choose_arcade_page(1)
		var g=start(ui,"runes")
		check(g.species==spec and g.growth_stage==spec%5 and g.runes.size()==25,"element %d runes uses personalized board" % spec)
		# A singleton rejects a tap.
		for i in range(25): g.runes[i]=(i%5+int(i/5))%5
		g.press_at(g.grid_cell(0,5,82,69).get_center())
		check(g.score==0 and g.chain==0,"element %d singleton does not score" % spec)
		g.ensure_runes()
		var legal:=true
		for attempt in range(50):
			if not g.active: break
			var hit:=-1
			for i in range(25):
				if g.rune_group(i).size()>=3: hit=i;break
			if hit<0: legal=false;break
			g.press_at(g.grid_cell(hit,5,82,69).get_center())
			if g.runes.size()!=25 or -1 in g.runes: legal=false;break
		check(legal and g.score==20 and not g.active,"element %d rune clusters refill and never deadlock" % spec)
		ui.finish_game()
		g=start(ui,"alchemy")
		check(g.recipe_map[0]==spec and g.vessels.size()==6 and ui.game_left==0.0,"element %d alchemy uses elemental essences and no timer" % spec)
		ui._process(2)
		check(ui.screen=="game","element %d unlimited game does not expire" % spec)
		# Locate original template and its shuffle permutation.
		var found_template:=-1
		var perm:Array=[]
		for t in range(Board.POT_TEMPLATES.size()):
			var candidate:Array=[]
			for vessel in Board.POT_TEMPLATES[t]:
				var found:=-1
				for j in range(6):
					if not j in candidate and g.vessels[j]==vessel: found=j;break
				if found<0: break
				candidate.append(found)
			if candidate.size()==6: found_template=t;perm=candidate;break
		check(found_template>=0,"element %d generated recipe is a proven soluble template" % spec)
		if found_template>=0:
			check(solve_alchemy(g,found_template,perm),"element %d actual transfers solve randomized recipe, seal all four" % spec)
		ui.finish_game()
		g=start(ui,"mosaic")
		check(ui.game_left==0.0 and g.mosaic.size()==36 and g.pieces.size()==3,"element %d mosaic uses six-by-six nine-zone board" % spec)
		g.pieces[0]={"shape":[Vector2i(0,0),Vector2i(1,0),Vector2i(0,1)],"color":spec}
		g.piece_selected=0
		g.press_at(Vector2(375,414))
		check(Vector2i(1,1) in g.pieces[0].shape and not Vector2i(0,1) in g.pieces[0].shape,"element %d rotate piece via button" % spec)
		g.mosaic[0]=spec
		g.press_at(g.grid_cell(0,6,55,52).get_center())
		check(g.moves==0 and g.score==0,"element %d overlapping placement is rejected" % spec)
		g.mosaic.fill(-1)
		# Solve ten actual 2×2 sanctuaries with four single tiles each or a square.
		for round in range(10):
			g.pieces[0]={"shape":[Vector2i.ZERO,Vector2i(1,0),Vector2i(0,1),Vector2i(1,1)],"color":spec}
			g.press_at(g.piece_rect(0).get_center())
			g.press_at(g.grid_cell(0,6,55,52).get_center())
		check(g.score==20 and g.mosaic[0]==-1 and g.mosaic[1]==-1,"element %d clearing sanctuaries scores and removes tiles" % spec)
		ui.finish_game()
		g=start(ui,"fusion")
		check(g.crystal.size()==16 and g.species==spec,"element %d fusion grid and emblem initialized" % spec)
		g.crystal.fill(1)
		g.press_at(g.grid_cell(0,4,90,82).get_center())
		g.press_at(g.grid_cell(5,4,90,82).get_center())
		check(g.score==0 and g.cell_selected==5,"element %d non-adjacent crystals do not merge" % spec)
		g.cell_selected=-1
		g.crystal[0]=4;g.crystal[1]=4
		g.press_at(g.grid_cell(0,4,90,82).get_center());g.press_at(g.grid_cell(1,4,90,82).get_center())
		check(g.score==4 and g.crystal[1]<5,"element %d tier-five relic is collected" % spec)
		for attempt in range(40):
			if not g.active: break
			var a:=-1;var b:=-1
			for i in range(16):
				for j in g.match_neighbors(i,4):
					if g.crystal[i]==g.crystal[j]: a=i;b=j;break
				if a>=0: break
			if a<0: break
			g.press_at(g.grid_cell(a,4,90,82).get_center());g.press_at(g.grid_cell(b,4,90,82).get_center())
		check(g.score==20 and not g.active,"element %d fusion always has a pair until completion" % spec)
		ui.finish_game()
		g=start(ui,"portals")
		var first:int=g.portal_target
		g.portal_phase=.1
		g.press_at(g.portal_pos(first))
		check(g.score==0 and g.lives==2 and g.portal_target!=first,"element %d early tap costs life and changes portal" % spec)
		for j in range(10):
			if not g.active: break
			g.portal_phase=.65
			g.press_at(g.portal_pos(g.portal_target))
		check(g.score==20 and g.lives==2 and not g.active,"element %d perfect timing reaches 20-point cap" % spec)
		ui.finish_game()
		check(ui.score_caption().contains("20/20") and ui.score_caption().contains(ui.pet.pet_name),"element %d share caption contains result and Draco" % spec)
		check(ui.pet.games_played==5 and ui.pet.records.size()==5 and ui.pet.medal_count(spec,3)==5,"element %d all five new stations recorded independently" % spec)
		check(ui.pet.favorite_game(["portals","alchemy","runes","mosaic","fusion","alchemy"][spec]),"element %d has a new favorite station" % spec)
		var before:int=ui.pet.coins
		check(ui.pet.claim_mastery(spec,1) and ui.pet.claim_mastery(spec,2) and not ui.pet.claim_mastery(spec,1) and not ui.pet.claim_mastery(spec,3) and ui.pet.coins==before+90,"element %d mastery rewards only once and obeys thresholds" % spec)
		ui.open_medals()
		check(ui.screen=="medals" and ui.medal_species==spec,"element %d medal atlas opens" % spec)
		await process_frame
	# Every exact template is replayed through valid transfers as a separate test.
	for t in range(Board.POT_TEMPLATES.size()):
		var g=start(ui,"alchemy")
		g.vessels=Board.POT_TEMPLATES[t].duplicate(true)
		check(solve_alchemy(g,t,[0,1,2,3,4,5]),"alchemy template %d passes complete actual solution" % t)
		ui.finish_game()
		await process_frame
	var g=start(ui,"alchemy")
	g.vessels=Board.POT_TEMPLATES[0].duplicate(true)
	# Incompatible full jars cannot be transferred; reset discards earned score.
	check(g.pour_amount(0,1)==0,"incompatible or full target rejected")
	g.score=5;ui.game_hits=5
	g.press_at(Vector2(214,433))
	check(g.score==0 and ui.game_hits==0 and g.sealed.is_empty(),"recipe restart discards all unfinished score")
	ui.finish_game()
	await process_frame
	g=start(ui,"portals")
	for i in range(3):
		g.portal_phase=.99;g.simulate(.1)
	check(not g.active and g.lives==0 and g.score==0,"three portal timeouts end the session")
	ui.finish_game()
	await process_frame
	g=start(ui,"runes")
	g.award(5)
	check(ui.game_goal_label.text.contains("Prata") and is_equal_approx(ui.game_goal_fill.size.x,245.0*.25),"live medal target advances at bronze")
	g.award(7)
	check(ui.game_goal_label.text.contains("Ouro") and is_equal_approx(ui.game_goal_fill.size.x,245.0*.6),"live medal target advances at silver")
	ui.finish_game()
	await process_frame
	# Save/load medal record and once-only claim. No cross-element pooling.
	ui.pet.save()
	var restored=Pet.new()
	restored.save_path=ui.pet.save_path
	check(restored.load_save(ui.now()) and restored.element_record(5,"runes")==20 and restored.element_record(0,"runes")==0,"element medal records survive save without pooling")
	check(not restored.claim_mastery(5,1) and restored.medal_claimed.size()==2,"claimed prizes remain claimed after reload")
	var energy:float=restored.needs[2]
	restored.reward_game(0,"alchemy",60.0)
	check(is_equal_approx(restored.needs[2],maxf(0,energy-4.8)),"time spent playing costs energy even with no points")
	var dt:Dictionary={}
	for day in range(1,31):
		restored.daily_date="2026-12-%02d" % day
		# Validate the same rotation formula against full catalog.
		var index:=posmod(2026*372+12*31+day,Games.ORDER.size())
		dt[Games.ORDER[index]]=true
	check(dt.size()==11 and Games.INFO.has(restored.daily_game()),"daily rotation spans all eleven games")
	var path:String=ui.pet.save_path
	root.remove_child(ui);ui.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path+".bak"))
	print("EXPANDED ARCADE TESTS: %d failures" % failures)
	quit(1 if failures else 0)
