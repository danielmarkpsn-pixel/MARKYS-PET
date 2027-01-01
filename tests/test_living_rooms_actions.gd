extends SceneTree
const Scene=preload("res://main.tscn")
const Games=preload("res://scripts/game_catalog.gd")
const Board=preload("res://scripts/adventure_arcade.gd")
const RoomObjects=preload("res://scripts/room_interaction.gd")
const Archive=preload("res://scripts/cloud_archive.gd")
const Pet=preload("res://scripts/pet_state.gd")
var failures:=0
func _initialize()->void: call_deferred("run")
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else: failures+=1;printerr("FAIL: "+msg)
func frames(n:int)->void:
	for i in range(n): await physics_frame
	await process_frame
func healthy(ui)->void:
	ui.pet.needs=[95.,95.,95.,85.,100.,70.];ui.pet.sleeping=false
func tap(c:Control,p:Vector2,logical:=Vector2(428,470))->void:
	for down in [true,false]:
		var e:=InputEventScreenTouch.new();e.pressed=down;e.index=0;e.position=p*c.size/logical
		c._gui_input(e)
func drag(c:Control,from:Vector2,to:Vector2,logical:=Vector2(440,400))->void:
	var d:=InputEventScreenTouch.new();d.pressed=true;d.position=from*c.size/logical;c._gui_input(d)
	var move:=InputEventScreenDrag.new();move.position=to*c.size/logical;c._gui_input(move)
	var u:=InputEventScreenTouch.new();u.pressed=false;u.position=to*c.size/logical;c._gui_input(u)
func start(ui,key:String,level:int=1):
	healthy(ui);ui.pet.reward_game(12,key);healthy(ui);ui.start_game(key,level);return ui.arcade
func advance(g,time:float)->void:
	for i in range(ceili(time*100)): g.advance(.01)
func run()->void:
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_v42_test.json"
	ui.motion_path="user://encantics_v42_motion.cfg"
	for suffix in ["",".bak",".egg",".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+suffix))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.motion_path))
	var legacy:=ConfigFile.new();legacy.set_value("device","motion",false);legacy.save(ui.motion_path)
	root.add_child(ui);await process_frame
	check(not ui.motion_enabled,"legacy sensor preferences remain disabled")
	ui.pet.start(1,"Maré",ui.now());healthy(ui);ui.screen="house";ui.room=0;ui.redraw()
	var w=ui.art.world
	w.walk_timer=100
	var origin:Vector2=w.head_pos()
	var foot:Vector2=w.actor.position
	drag(ui.art,origin,origin-Vector2(0,60))
	check(w.jump_queued and w.actor.position.distance_to(foot)<2,"native upward drag on Draco queues jump without teleporting")
	await frames(90)
	check(not w.is_airborne() and absf(w.actor.position.y-w.FLOOR_Y)<3,"jump lands on actual floor")
	w.walk_timer=100
	var taps:=0
	while taps<6:
		tap(ui.art,w.head_pos(),Vector2(440,400));taps+=1
	check(w.balance.state=="sway","rapid touches start the actual tumble instead of only anger")
	await frames(195)
	check(w.balance.state in ["rise","angry"],"the Draco gets up and complains")
	# Do not let the autonomous creature leave its idle position while
	# the test is waiting specifically for irritation to expire.
	w.walk_timer=100.0
	await frames(180)
	check(w.irritation_left<=0,"irritation decays instead of permanent punishment")
	tap(ui.art,Vector2(412,160),Vector2(440,400))
	check(w.scene_state.has("lamp") and not w.scene_state.lamp,"lamp tap switches illustrated room light")
	# Choose a real unoccupied floor location, not a fixed point that
	# could overlap the current animated body or a movable object.
	var destination:=Vector2.ZERO
	var available_distance:=-1.0
	for x in range(64,377,12):
		var candidate:=Vector2(x,300)
		var distance:float=w.visual_feet().distance_to(candidate)
		if not w.body_near(candidate) and not w.prop_near(candidate) and RoomObjects.at(0,candidate).is_empty() and distance>available_distance:
			destination=candidate;available_distance=distance
	check(destination!=Vector2.ZERO,"unoccupied floor target available")
	tap(ui.art,destination,Vector2(440,400))
	check(w.target_depth>.40,"touch on unoccupied floor requests depth movement")
	await frames(130)
	check(w.depth>.40 and w.visual_feet().y<w.actor.position.y-10 and w.visual_scale()<1.0,"tap-to-walk projects Draco onto room depth using uniform scale")
	# Bed interaction and room request must wake first, not transport sleep.
	tap(ui.art,Vector2(90,151),Vector2(440,400))
	await frames(370)
	check(ui.pet.sleeping and w.rest_progress>.90 and ui.room==0,"tapping actual bed approaches and settles")
	ui.change_room(1)
	check(ui.room==0 and not ui.pet.sleeping and ui.next_room_request==1,"leaving bedroom wakes before room switch")
	await frames(220)
	check(ui.room==1 and not ui.pet.sleeping and not ui.art.world.resting and ui.art.world.rest_progress==0,"next room is entered awake")
	w=ui.art.world
	ui.pet.needs[0]=50.0;ui.refresh_stats()
	tap(ui.art,Vector2(381,241),Vector2(440,400));await frames(40)
	check(w.pantry_open>.5 and w.serve_kind=="fruit","tapping the pantry opens its doors and serves the fruit")
	await frames(320)
	check(w.prop_kind=="fruit" and w.menu_index>0 and ui.pet.needs[0]>50.0,"pantry fruit travels to the Draco, is eaten and the menu advances")
	ui.change_room(2);w=ui.art.world
	tap(ui.art,Vector2(402,181),Vector2(440,400))
	check(w.scene_state.get("faucet",false),"faucet toggles persistent water effect")
	ui.change_room(0);check(not ui.art.world.scene_state.get("lamp",true),"room switches preserve furniture state")
	ui.change_room(2);check(ui.art.world.scene_state.get("faucet",false),"water state survives navigation")
	var old_coins:int=ui.pet.coins
	tap(ui.art,Vector2(63,174),Vector2(440,400));await frames(200)
	check(ui.art.world.scene_pulses.has("tub") and ui.pet.coins==old_coins,"tub activates and selects soap without inventing free rewards")
	check(ui.art.world.perch_progress>.85 and ui.art.world.visual_feet().y<240,"Draco hops into the bathtub and is drawn behind its rim")
	tap(ui.art,Vector2(365,365),Vector2(440,400));await frames(140)
	check(ui.art.world.perch_progress<.02,"Draco hops out and shakes dry before walking on floor")
	# Native controls and physical scoring on all original new games.
	var g=start(ui,"islands",2)
	tap(g,Vector2(225,380))
	check(g.started and g.velocity.y<0 and not g.grounded,"island touch starts a physical leap")
	g.objects.assign([{"id":0,"x":214.0,"base":214.0,"y":405.0,"w":124.0,"phase":0.0},{"id":1,"x":214.0,"base":214.0,"y":330.0,"w":124.0,"phase":0.0}])
	g.actor=Vector2(214,325);g.target.x=214;g.velocity=Vector2(0,90);advance(g,.12)
	check(g.score==1 and g.best_platform==1 and g.velocity.y<0,"island score needs descending collision and bounces once")
	ui.pause_game();check(not g.is_processing() and g.pointer.finger==-1,"pause releases native action gestures")
	ui.resume_game();ui.finish_game()
	g=start(ui,"wings",3);tap(g,Vector2(125,230))
	check(g.started and g.velocity.y<0,"native flap controls flight")
	g.objects.assign([{"x":g.actor.x+1,"y":230.0,"base":230.0,"gap":130.0,"phase":0.0,"done":false}])
	g.actor.y=230;g.velocity.y=0;advance(g,.04)
	check(g.score==1,"passing through aperture scores without touching gate")
	g.objects.assign([{"x":g.actor.x+1,"y":310.0,"base":310.0,"gap":90.0,"phase":0.0,"done":false}]);g.actor.y=115;g.invulnerable=0
	advance(g,.04);check(g.lives==2,"missing aperture hits once")
	ui.finish_game()
	g=start(ui,"hurdles",3);tap(g,Vector2(150,250))
	check(not g.grounded and g.velocity.y<0,"hurdle touch launches jump")
	g.objects.assign([{"x":g.actor.x+1,"h":49.,"w":47.,"kind":1,"done":false,"hit":false}])
	g.actor.y=g.FLOOR-80;g.velocity.y=0;advance(g,.33)
	check(g.score==1 and g.lives==3,"cleared obstacle scores only after passage")
	g.objects.assign([{"x":g.actor.x+1,"h":49.,"w":47.,"kind":1,"done":false,"hit":false}])
	g.actor.y=g.FLOOR;g.grounded=true;g.velocity.y=0;advance(g,.12)
	check(g.lives==2,"ground obstacle collision costs a life")
	ui.finish_game()
	var styles:Dictionary={}
	for spec in range(6):
		ui.pet.start(spec,Pet.SPECIES[spec].name,ui.now())
		g=start(ui,"blasts",2)
		styles[Board.ELEMENTS[spec][4]]=true
		g.objects.assign([{"kind":"target","id":100,"p":Vector2(214,157),"base":Vector2(214,157),"phase":0.,"r":28.,"decoy":false,"dead":false,"lane":1,"age":0.}])
		tap(g,Vector2(214,157))
		check(g.projectiles.size()==1 and g.score==0,"element %d release launches actual projectile, not instant score"%spec)
		advance(g,1.0)
		check(g.score>=1,"element %d projectile intersects the moving target"%spec)
		ui.finish_game()
	check(styles.size()==6,"all six elements have distinct attack profiles")
	g=start(ui,"lanterns",3);tap(g,Vector2(214,255))
	# Explore many random seeds rather than relying on the spawn happening
	# to land outside the actor's collection radius.
	var safe_spawns:=true
	for seed_id in range(256):
		g.rng.seed=seed_id
		g.objects.clear();g.actor=Vector2(214,355);g.target=g.actor;g.cargo=0
		g.objects.assign([{"kind":"lantern","p":g.actor,"phase":0.0}]);advance(g,.05)
		if g.cargo!=1 or g.score!=0 or g.objects.size()!=1 or g.actor.distance_to(g.objects[0].p)<58.0:
			safe_spawns=false;break
	check(safe_spawns,"festival reinforcements spawn safely across 256 seeds")
	check(g.cargo==1 and g.score==0,"festival collects but does not score until deposit")
	g.actor=g.shrine;g.target=g.shrine;advance(g,.05)
	check(g.cargo==0 and g.score==1 and g.bank==1,"festival delivers lantern to actual altar")
	ui.finish_game()
	ui.pet.reward_game(12,"islands",12)
	var raw:=Archive.pack(ui.pet)
	check(not raw.is_empty() and Archive.parse_archive(raw).pet.records.get("islands")==12,"new record is compatible with the local/cloud archive schema")
	var restored:=Pet.new();restored.save_path=ui.pet.save_path;ui.pet.save()
	check(restored.load_save(ui.now()) and restored.records.get("islands")==12,"new game records survive save/reload")
	check(Games.ORDER.size()==17 and Games.FEATURED.size()==9 and Games.PAGES[2].size()==2 and Games.PAGES[4].is_empty(),"old records preserved and curated stations grouped by actual gameplay")
	for key in ["annoyed","waking","wing","landing","bolt","burst","object","footstep"]:
		check(ui.GAME_FOLEY[key].get_length()>.3,"new original cue "+key)
	var path:String=ui.pet.save_path
	root.remove_child(ui);ui.queue_free();await process_frame
	for suffix in ["",".bak",".egg",".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("LIVING ROOMS AND ACTION TESTS: %d failures"%failures)
	quit(1 if failures else 0)
