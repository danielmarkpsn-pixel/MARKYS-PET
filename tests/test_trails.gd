extends SceneTree
const Pet=preload("res://scripts/pet_state.gd")
const T=preload("res://scripts/trail_catalog.gd")
const Games=preload("res://scripts/game_catalog.gd")
const Cloud=preload("res://scripts/cloud_archive.gd")
const Scene=preload("res://main.tscn")
var failures:=0
func _initialize()->void: call_deferred("run")
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else: failures+=1; printerr("FAIL: "+msg)
func healthy(p)->void:
	p.needs=[90.0,95.0,100.0,60.0,100.0,60.0]
	p.sleeping=false
	p.condition="healthy"

func run()->void:
	for region in range(T.REGION_COUNT):
		for variant in range(T.VARIANTS):
			var layout:=T.board(region,variant)
			check(layout.length()==36 and layout.count("@")==1 and layout.count("O")==1 and layout.count("*")==3 and layout.count("+")==1,"region %d variant %d well-formed map"%[region,variant])
			for species in range(6):
				var r:=T.fresh_run(region,variant,0,1,species)
				var route:=T.route(r,true)
				check(not route.is_empty() and not route.path.is_empty() and route.cost<=r.steps-3,"region %d variant %d species %d reachable gold with chest without magic"%[region,variant,species])
				var p=Pet.new()
				p.start(species,"Explore",1000)
				healthy(p)
				for old in range(region): p.trails.medals[old]=1; p.trails.clears[old]=1
				check(p.start_trail(region,variant),"all species can enter unlocked region %d"%region)
				var balance:int=p.coins
				var energy:float=p.needs[2]
				var magic:float=p.needs[5]
				var result:Dictionary={}
				for step in route.path: result=p.trail_move(step)
				check(result.get("status")=="won" and result.medal==3 and p.trails.active.is_empty() and p.trails.medals[region]==3 and p.coins==balance+T.REGION_DATA[region].prize+6 and p.needs[2]<energy and p.needs[5]==magic,"gold run pays once, costs real energy, grants relic and loot")
				var paid:int=p.coins
				check(p.finish_trail().is_empty() and p.coins==paid,"cannot repeat completed reward")
	var pet=Pet.new()
	pet.child_mode=false
	pet.start(0,"Flamy",1000)
	check(not pet.trail_unlocked(1) and not pet.start_trail(1),"next region initially locked")
	check(pet.start_trail(0,0),"first expedition free")
	var r:Dictionary=pet.trails.active
	check(pet.trail_move(35).status=="adjacent" and r.steps==22,"cannot teleport or spend for invalid move")
	check(pet.trail_move(1).status=="move" and r.steps==21,"neighbor traversal costs a step")
	var steps:int=r.steps
	var magic:float=pet.needs[5]
	check(pet.trail_boost() and r.steps==steps+4 and pet.needs[5]==magic-10 and not pet.trail_boost(),"single paid magic boost")
	pet.needs[2]=20
	check(pet.trail_move(2).status=="care" and r.steps==steps+4,"tired Draco refuses but route stays saved")
	healthy(pet)
	pet.save_path="user://encantics_trail_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(pet.save_path+".bak"))
	var before:Dictionary=pet.trails.duplicate(true)
	check(pet.save(),"active route saved")
	# Exhaustion is a safe retreat, never a payout or loss of the creature.
	var retreat=Pet.new()
	retreat.start(1,"Aqualy",1000)
	healthy(retreat)
	retreat.start_trail(0,0)
	retreat.trails.active.steps=1
	retreat.trails.active.boost=true
	var wallet:int=retreat.coins
	check(retreat.trail_move(1).status=="exhausted" and retreat.born and retreat.trails.active.is_empty() and retreat.coins==wallet and not retreat.trail_unlocked(1),"exhaustion safely ends only this run without rewards")
	var replay=Pet.new()
	replay.start(0,"Flamy",1000)
	healthy(replay)
	replay.start_trail(0)
	var first_route:=T.route(replay.trails.active)
	for step in first_route.path: replay.trail_move(step)
	var initial:int=replay.coins
	healthy(replay)
	check(replay.start_trail(0) and replay.trails.active.variant==1,"replay uses next map orientation")
	var repeat_result:Dictionary={}
	for step in T.route(replay.trails.active).path: repeat_result=replay.trail_move(step)
	check(repeat_result.status=="won" and not repeat_result.first and replay.coins-initial<=14 and replay.trails.clears[0]==2,"repeat cannot collect first-discovery bonus again")
	var restored=Pet.new()
	restored.child_mode=false
	restored.save_path=pet.save_path
	check(restored.load_save(1000) and restored.trails==before and restored.trail_ours(),"restore exact position, steps, ability and owner without new charge")
	check(Cloud.valid_archive({"format":1,"pet":restored.export_snapshot(),"egg":null}),"strict cloud schema accepts optional trail state")
	var old:Dictionary=restored.export_snapshot()
	old.erase("trails")
	check(Cloud.valid_archive({"format":1,"pet":old,"egg":null}),"old cloud backups remain valid")
	var malformed:Dictionary=before.duplicate(true)
	malformed.active.pos=999
	check(T.sanitize(malformed).active.is_empty(),"invalid saved route discarded safely")
	check(restored.adopt_extra(1,"Aqualy",1000),"adopt second companion while route paused")
	check(not restored.trail_ours() and restored.trail_move(2).status=="owner" and not restored.start_trail(0),"second Draco cannot spend or collect original route")
	check(restored.switch_slot(0,1000) and restored.trail_ours(),"return to original companion, continue exactly")
	check(restored.abandon_trail() and restored.trails.active.is_empty(),"abandon removes only pending run")
	pet.trails.active={}
	check(not pet.claim_chapter(),"cannot claim chapter early")
	pet.needs[0]=40; pet.care(0,20,0)
	pet.needs[1]=40; pet.care(1,20,0)
	pet.needs[3]=30; pet.care(3,20,0)
	pet.reward_game(5,"stars",10)
	check(pet.chapter_ready(),"real care and arcade results complete first chapter")
	var bank:int=pet.coins
	var food:int=pet.quantity("valley_fruit")
	check(pet.claim_chapter() and pet.trails.chapter==1 and pet.coins==bank+35 and pet.quantity("valley_fruit")==food+2 and not pet.claim_chapter(),"claim chapter once, unlock next goal and deposit food")
	pet.coins=100
	check(pet.plant_crop(0,"valley",1000) and pet.water_crop(0,1300) and pet.harvest_crop(0,2000)!="" and pet.trail_progress("harvest")==1,"garden progress counts successful harvest only")
	# Legacy migration, not just schema acceptance.
	var f:=FileAccess.open(pet.save_path,FileAccess.WRITE)
	f.store_string(JSON.stringify(old)); f.close()
	var migrated=Pet.new()
	migrated.save_path=pet.save_path
	migrated.child_mode=false
	check(migrated.load_save(1000) and migrated.trails==T.empty_progress(),"version 9 without optional keys migrates with empty trail map")
	# UI flow: real scene, board/hint/taps, result, resume, and arcade pause.
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_trail_ui_test.json"
	for path in [ui.pet.save_path,ui.pet.save_path+".bak",ui.pet.save_path+".egg"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	root.add_child(ui)
	ui.pet.start(5,"Shadow",ui.now()); healthy(ui.pet)
	ui.screen="house"; ui.redraw()
	ui.journey_button.pressed.emit()
	check(ui.screen=="journey","home journey button opens actionable book")
	ui.open_trails(); ui.enter_trail(0)
	check(ui.screen=="trail" and is_instance_valid(ui.trail_board) and ui.trail_board.marker.species==5,"trail board has correct living companion")
	ui.hint_trail()
	check(ui.trail_board.hint>=0,"hint highlights valid next tile")
	var route:=T.route(ui.pet.trails.active,true)
	var first:int=route.path[0]
	ui.trail_board.tile_pressed.emit(first)
	check(ui.pet.trails.active.pos==first,"board signal commits actual player move")
	var saved:Dictionary=ui.pet.trails.active.duplicate(true)
	ui.open_trails(); ui.enter_trail(0)
	check(ui.screen=="trail" and ui.pet.trails.active==saved,"pause and resume exact route on UI")
	for step in route.path.slice(1): ui.trail_board.tile_pressed.emit(step)
	check(ui.screen=="trail_result" and ui.trail_result.status=="won" and ui.pet.trail_unlocked(1),"route victory opens next region and result")
	healthy(ui.pet)
	ui.start_game("catch")
	var game=ui.arcade
	ui.pause_game()
	var remaining:float=ui.game_left
	var arena_time:float=game.elapsed
	ui._process(.5)
	await process_frame
	check(ui.game_paused and ui.game_left==remaining and game.elapsed==arena_time and not game.is_processing(),"arcade pause freezes timer and board")
	ui.resume_game()
	check(not ui.game_paused and ui.arcade==game and game.is_processing(),"resume same round without resetting")
	ui._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	check(ui.game_paused and not ui.app_active,"app background pauses game")
	ui._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	check(ui.game_paused and not game.is_processing(),"resume app does not consume player timer before consent")
	ui.resume_game()
	ui.finish_game()
	check(ui.screen=="result","paused game can finish normally")
	for game_id in Games.ORDER:
		healthy(ui.pet)
		ui.start_game(game_id)
		var game_node=ui.arcade
		var timer:float=ui.game_left
		var played:float=ui.game_play_seconds
		var age:float=ui.pet.growth_seconds
		ui.pause_game()
		ui._process(.7)
		if game_id=="stars": ui.hit_target(ui.game_target)
		check(ui.screen=="game" and ui.game_paused and ui.game_left==timer and ui.game_play_seconds==played and ui.pet.growth_seconds==age and ui.game_hits==0 and (game_id=="stars" or not game_node.is_processing()),"pause freezes %s timer, input, growth and simulation"%game_id)
		ui.resume_game()
		check(not ui.game_paused and ui.arcade==game_node and (game_id=="stars" or game_node.is_processing()),"same %s session resumes"%game_id)
		ui.finish_game()
	print("TRAIL TESTS: %d failures"%failures)
	for path in [pet.save_path,pet.save_path+".bak",ui.pet.save_path,ui.pet.save_path+".bak"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(1 if failures else 0)
