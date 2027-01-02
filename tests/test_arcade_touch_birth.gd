extends SceneTree
const Scene=preload("res://main.tscn")
const Games=preload("res://scripts/game_catalog.gd")
const Birth=preload("res://scripts/draco_birth_motion.gd")
const Match=preload("res://scripts/crystal_match_state.gd")
const Pet=preload("res://scripts/pet_state.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else: failures+=1;printerr("FAIL: "+msg)
func _initialize()->void: call_deferred("run")
func touch(control:Control,p:Vector2,down:bool,index:int=0,canceled:bool=false)->void:
	var e:=InputEventScreenTouch.new()
	e.index=index;e.position=p;e.pressed=down;e.canceled=canceled
	control._gui_input(e)
func drag(control:Control,p:Vector2,index:int=0)->void:
	var e:=InputEventScreenDrag.new();e.index=index;e.position=p
	control._gui_input(e)
func tap(control:Control,p:Vector2)->void:
	touch(control,p,true);touch(control,p,false)
func scaled(g:Control,p:Vector2,logical:=Vector2(428,470))->Vector2: return p*g.size/logical
func healthy(ui)->void:
	ui.pet.needs=[95.,95.,95.,75.,100.,50.];ui.pet.sleeping=false
func start(ui,key:String,level:int=1):
	healthy(ui);ui.start_game(key,level);return ui.arcade
func run()->void:
	check(Games.ORDER.size()==17 and not "runes" in Games.ORDER and not "fusion" in Games.ORDER and not "runner" in Games.ORDER,"only seventeen distinct stations visible")
	for key in Games.ORDER:
		var skins:Dictionary={}
		for level in range(1,4): skins[Games.realm(key,level)]=true
		check(skins.size()==3,"each level of "+key+" has a distinct illustrated arena")
	check(Games.max_level(0)==1 and Games.max_level(5)==2 and Games.max_level(12)==3 and Games.mastery_goal(3)==Games.FEATURED.size()+Games.COMPETITIONS.size(),"level and mastery unlocks based on actual records")
	for spec in range(6):
		var first:=Birth.sample(0,spec)
		var peek:=Birth.sample(2.85,spec)
		var flight:=Birth.sample((Birth.JUMP_AT+Birth.LAND_AT)*.5,spec)
		var end:=Birth.sample(Birth.DURATION,spec)
		check(first.split==0 and first.baby_alpha==0 and first.cracks==0 and Birth.sample(1.6,spec).cracks==3 and flight.baby_feet.y<Birth.NEST.y-40 and peek.peek>.95 and peek.leap==0 and peek.split>.95 and end.baby_feet.y==Birth.NEST.y+8 and end.baby_feet.x>Birth.NEST.x and end.shell_alpha==1.0,"element %d staged cracks, shell halves, peek, hop, landing and retained shells"%spec)
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_arcade41_test.json"
	for suffix in ["",".bak",".egg",".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+suffix))
	root.add_child(ui);await process_frame
	ui.selected=2;ui.start_incubation()
	ui.hatch();ui.hatch()
	check(is_equal_approx(ui.incubation_elapsed,3.0) and ui.warm_button.disabled,"egg and button share one warming cooldown")
	ui.advance_incubation(10)
	var egg_elapsed:float=ui.incubation_elapsed
	ui.save_incubation()
	ui.incubation_elapsed=0
	ui.load_incubation()
	check(is_equal_approx(ui.incubation_elapsed,egg_elapsed) and ui.screen=="hatch","partly warmed egg resumes from disk")
	ui.advance_incubation(60)
	check(ui.screen=="birth" and ui.art.mode=="birth" and not ui.pet.born,"birth begins only after incubation without premature adoption")
	ui.advance_birth(1.0)
	ui.app_active=false;ui.advance_birth(5)
	check(ui.screen=="birth" and ui.birth_elapsed==1.0,"birth animation freezes in background")
	ui.app_active=true;ui.advance_birth(Birth.DURATION)
	check(ui.screen=="name" and ui.art.mode=="newborn","landing reveals name form in the same nest")
	ui.name_field.text="Broto";ui.adopt()
	var adopted:Dictionary=ui.pet.export_snapshot()
	ui.adopt()
	check(ui.pet.export_snapshot()==adopted and ui.first_visit_hint,"adoption is recorded once and first visit is offered")
	healthy(ui)
	ui.open_arcade();ui.open_station("match");ui.choose_level(3)
	check(ui.screen=="arcade_detail" and ui.arcade_level==1,"locked stage cannot be selected")
	ui.pet.reward_game(12,"match",8)
	healthy(ui);ui.open_station("match");ui.choose_level(3)
	check(ui.arcade_level==3,"silver unlocks third stage")
	start(ui,"stars")
	var target:Vector2=scaled(ui.star_board,ui.star_board.cell_rect(ui.game_target).get_center())
	await process_frame
	var global_target:Vector2=ui.star_board.get_global_transform_with_canvas()*target
	for down in [true,false]:
		var native:=InputEventScreenTouch.new()
		native.position=global_target;native.pressed=down;native.index=0
		root.push_input(native,true)
		await process_frame
	check(ui.game_hits==1,"native star socket tap reaches GUI through actual viewport exactly once")
	ui.finish_game()
	var g=start(ui,"match",3)
	check(g.state.goal==84 and g.state.moves==16 and g.arena_skin==Games.realm("match",3),"level three match changes target and move budget")
	var pair:Vector2i=g.state.legal_pair()
	var a:Vector2=scaled(g,g.center(pair.x));var b:Vector2=scaled(g,g.center(pair.y))
	touch(g,a,true);touch(g,b,true,1);drag(g,b*2-a,1) # second finger is ignored
	drag(g,b*2-a);touch(g,b*2-a,false);touch(g,b,false,1)
	check(g.state.phase=="swap" and g.state.first==pair.x and g.state.second==pair.y,"native long swipe makes exactly one adjacent crystal swap")
	ui.pause_game();ui.resume_game();check(g.pointer.finger==-1,"pause releases held touch")
	ui.finish_game()
	g=start(ui,"catch")
	touch(g,scaled(g,Vector2(122,405)),true);drag(g,scaled(g,Vector2(330,405)));touch(g,scaled(g,Vector2(330,405)),false)
	check(is_equal_approx(g.next_x,330),"native catch follows dragged finger")
	ui.finish_game()
	g=start(ui,"memory")
	var card:=scaled(g,g.card_rect(0).get_center())
	touch(g,card,true)
	var emulated:=InputEventMouseButton.new();emulated.device=InputEvent.DEVICE_ID_EMULATION;emulated.button_index=MOUSE_BUTTON_LEFT;emulated.pressed=true;emulated.position=card
	g._gui_input(emulated);touch(g,card,false)
	check(g.open_cards.size()==1,"emulated mouse cannot duplicate a native tap")
	ui.finish_game()
	g=start(ui,"rhythm");g.playing_sequence=false;g.melody.assign([0,0]);g.melody_pos=0
	tap(g,scaled(g,g.pad_rect(0).get_center()))
	check(g.melody_pos==1,"rhythm pad accepts native tap")
	ui.finish_game()
	g=start(ui,"alchemy")
	g.vessels=[[0,0,1,1],[1,1,0,0],[2,2,3,3],[3,3,2,2],[],[]]
	a=scaled(g,g.vessel_rect(0).get_center());b=scaled(g,g.vessel_rect(4).get_center())
	touch(g,a,true);drag(g,b);touch(g,b,false)
	check(g.moves==1 and g.vessels[4]==[1,1],"native flask drag pours matching essence")
	ui.finish_game()
	g=start(ui,"mosaic");g.pieces[0]={"shape":[Vector2i.ZERO,Vector2i(1,0)],"color":2}
	a=scaled(g,g.piece_rect(0).get_center());b=scaled(g,g.grid_cell(0,6,55,52).get_center()+Vector2(0,22))
	touch(g,a,true);drag(g,b);check(g.mosaic_drag_anchor==0 and g.moves==0,"native mosaic drag previews placement")
	touch(g,b,false);check(g.moves==1 and g.mosaic[1]==2,"native mosaic release places one piece")
	ui.finish_game()
	g=start(ui,"portals")
	g.portal_phase=.65;tap(g,scaled(g,g.portal_pos(g.portal_target)))
	check(g.score==2,"native portal timing scores")
	ui.finish_game()
	g=start(ui,"dash");g.run.countdown=0
	var center:=scaled(g,Vector2(218,450),Vector2(436,650))
	touch(g,center,true);drag(g,center+Vector2(-85,0));touch(g,center+Vector2(-85,0),false)
	check(g.run.lane==0,"native swipe changes dash lane once")
	tap(g,center);check(g.run.jump_age>=0,"native dash tap jumps without buttons")
	g.run.jump_age=-1
	touch(g,center,true);drag(g,center+Vector2(0,85));touch(g,center+Vector2(0,85),false)
	check(g.run.slide_left>0,"native downward swipe ducks")
	ui.finish_game()
	# Direct artwork touch actual contact: draggable soap remains under finger.
	healthy(ui);ui.pet.needs[1]=50;ui.screen="house";ui.room=2;ui.redraw()
	var w=ui.art.world
	touch(ui.art,scaled(ui.art,w.prop.position,Vector2(440,400)),true)
	var coat:Vector2=w.coat_world(Vector2(.15,.60))
	drag(ui.art,scaled(ui.art,coat,Vector2(440,400)))
	check(w.pressed and w.prop.position.distance_to(coat)<2,"native touch drives actual Draco care objects")
	touch(ui.art,scaled(ui.art,coat,Vector2(440,400)),false,0,true)
	check(not w.pressed,"cancelled touch ends care without spending")
	# Historical scores still round-trip, but they do not feed active medal count.
	ui.pet.records["runes"]=20
	ui.pet.element_records["2"]["runes"]=20
	ui.pet.save()
	var restored:=Pet.new();restored.save_path=ui.pet.save_path
	check(restored.load_save(ui.now()) and restored.records.get("runes")==20 and restored.element_record(2,"runes")==20,"retired game records preserved")
	check(Games.RETIRED.get("fusion")=="match" and Games.RETIRED.get("runner")=="dash","old shortcuts resolve to single active game")
	for k in ui.GAME_FOLEY:
		var fx:AudioStream=ui.GAME_FOLEY[k]
		check(fx.get_length()>.3,"recorded distinct Foley "+k)
	var path:String=ui.pet.save_path
	root.remove_child(ui);ui.queue_free();await process_frame
	for suffix in ["",".bak",".egg",".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("TOUCH AND BIRTH TESTS: %d failures"%failures)
	quit(1 if failures else 0)
