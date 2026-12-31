extends SceneTree
const Scene=preload("res://main.tscn")
const Plaza=preload("res://scripts/social_plaza.gd")
const Cup=preload("res://scripts/competition_cup.gd")
const Journal=preload("res://scripts/cup_journal.gd")
const Pet=preload("res://scripts/pet_state.gd")
const Archive=preload("res://scripts/cloud_archive.gd")
var failures:=0
var actions:Array[String]=[]
func _initialize()->void: call_deferred("run")
func check(ok:bool,message:String)->void:
	if ok: print("PASS: "+message)
	else: failures+=1;printerr("FAIL: "+message)
func touch(g:Control,p:Vector2,down:bool,index:=0)->void:
	var e:=InputEventScreenTouch.new();e.pressed=down;e.index=index;e.position=p*g.size/Vector2(Plaza.W,Plaza.H);g._gui_input(e)
func tap(g:Control,p:Vector2)->void:
	touch(g,p,true);touch(g,p,false)
func sim(g,seconds:float)->void:
	for i in range(ceili(seconds*50)): g.advance(.02)
func still(g)->void:
	for a in g.actors: a.target=a.p;a.v=Vector2.ZERO;a.ai=200.0
func healthy(p:Pet)->void:
	p.needs=[96.,96.,98.,70.,100.,70.];p.sleeping=false;p.condition="healthy"
func run()->void:
	var ui=Scene.instantiate()
	var path:="user://encantics_plaza44_test.json"
	ui.pet.save_path=path
	for suffix in ["",".bak",".egg",".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	root.add_child(ui);await process_frame
	ui.pet.start(1,"Maré",ui.now());healthy(ui.pet);ui.room=3;ui.screen="house";ui.redraw()
	var visitors:=Plaza.roster(ui.pet)
	check(visitors.size()==4 and visitors[0].resident and not visitors[1].resident,"three offline visitors with a single resident")
	# One additional real resident at a distinct life stage.
	var stored:Dictionary=ui.pet.snapshot();stored.species=3;stored.name="Brisa";stored.growth_seconds=110000.0
	ui.pet.collection["1"]=stored
	var resting:Dictionary=stored.duplicate(true);resting.name="Sono";resting.species=4;resting.sleeping=true
	ui.pet.collection["2"]=resting
	visitors=Plaza.roster(ui.pet)
	check(visitors[1].resident and visitors[1].name=="Brisa" and visitors[1].stage>visitors[0].stage and visitors.all(func(v):return v.name!="Sono"),"resident roster respects actual name, species, age and sleeping state")
	ui.open_plaza()
	var g=ui.plaza;g.set_process(false);g.rng.seed=44;g.interaction.connect(func(k,_n,_s):actions.append(k))
	check(ui.screen=="plaza" and g.actors.size()==4,"plaza accessible from the house")
	var old:Vector2=g.actors[0].p;var rival:Vector2=g.actors[2].p
	touch(g,Vector2(340,365),true);touch(g,Vector2(100,210),true,1);touch(g,Vector2(100,210),false,1);touch(g,Vector2(340,365),false)
	check(g.actors[0].target==Vector2(340,365) and old==g.actors[0].p,"single native touch chooses a destination without teleporting")
	var energy:float=ui.pet.needs[2]
	sim(g,1.0)
	check(g.actors[0].p.distance_to(old)>40 and g.actors[0].p.distance_to(old)<150 and ui.pet.needs[2]<energy,"continuous walk charges actual distance")
	sim(g,5.0)
	check(g.actors[2].p.distance_to(rival)>15,"visitors choose their own destinations")
	still(g)
	var who:Dictionary=g.actors[1]
	var prior_coins:int=ui.pet.coins
	tap(g,who.p-Vector2(0,g.actor_height(who)*.48))
	check(g.pending=="greet" and actions.is_empty(),"greeting first requires physically approaching visitor")
	for i in range(350):
		g.advance(.02)
		if "greet" in actions: break
	check(actions==["greet"] and g.actors[0].p.distance_to(who.p)<60 and ui.pet.coins==prior_coins,"both Dracos meet without monetary reward")
	var joy:float=ui.pet.needs[3]
	tap(g,who.p-Vector2(0,g.actor_height(who)*.48));sim(g,2)
	check(ui.pet.needs[3]==joy,"repeated meeting has a care cooldown")
	still(g);tap(g,Vector2(220,100));sim(g,5)
	check("fountain" in actions and g.actors[0].p.distance_to(Plaza.SPOTS.fountain)<15,"fountain hotspot requires genuine approach")
	still(g);g.actors[0].p=Vector2(285,428);g.actors[0].target=g.actors[0].p
	g.actors[1].p=Vector2(180,425);g.actors[1].target=g.actors[1].p
	g.actors[2].p=Vector2(120,235);g.actors[2].target=g.actors[2].p
	g.actors[3].p=Vector2(330,230);g.actors[3].target=g.actors[3].p
	g.ball=Vector2(318,421);g.ball_v=Vector2.ZERO
	tap(g,g.ball);sim(g,.45)
	check(not g.ball_phase.is_empty() and g.ball_v.length()>30 and not "pass" in actions,"pass starts a physical ball instead of an instant success")
	sim(g,3)
	check("pass" in actions and g.ball_phase.is_empty(),"visitor returns the physical ball to player")
	ui.pet.needs[2]=20;ui.refresh_plaza()
	var stopped:Vector2=g.actors[0].p
	tap(g,Vector2(88,170));sim(g,1)
	check(not g.enabled and g.actors[0].p==stopped,"exhausted resident refuses further recreation")
	healthy(ui.pet);ui.refresh_plaza()
	check(g.enabled,"restored health permits interaction")
	ui._notification(NOTIFICATION_APPLICATION_PAUSED)
	check(not g.is_processing() and g.pointer.finger==-1,"plaza suspends and releases touch on background")
	ui._notification(NOTIFICATION_APPLICATION_RESUMED)
	ui.leave_plaza();check(ui.screen=="house" and ui.room==3,"return preserves garden location")
	healthy(ui.pet)
	# A completed round and its regular reward are already saved. The cup
	# reconstructs only placements and progression, never reruns rewards.
	var cup:=Cup.new()
	cup.begin(ui.pet.species,ui.pet.generation,ui.pet.slot_id,1)
	Journal.persist(ui.pet.cup_book,cup)
	cup.record_round(cup.next_key(),{"complete":true,"scores":[20,10,4,1]})
	Journal.persist(ui.pet.cup_book,cup)
	check(ui.pet.save(),"partial cup saved atomically with care")
	var loaded:=Pet.new();loaded.save_path=path
	check(loaded.load_save(ui.now()),"restart loads resident and associated journal")
	var restored:=Journal.restore(loaded.cup_book,loaded.species,loaded.generation,loaded.slot_id)
	check(restored.running and restored.cursor==1 and restored.totals==[5,3,2,1] and restored.next_key()==cup.next_key(),"restart restores exact order, round and standings")
	check(not Journal.restore(loaded.cup_book,3,loaded.generation,1).running and not Journal.restore(loaded.cup_book,loaded.species,loaded.generation+1,loaded.slot_id).running,"different resident or successor cannot inherit an unfinished cup")
	for i in range(2):
		restored.record_round(restored.next_key(),{"complete":true,"scores":[22,11,6,2]})
		Journal.persist(loaded.cup_book,restored,restored.done())
	Journal.persist(loaded.cup_book,restored,true)
	var stat:=Journal.current(loaded.cup_book,loaded.species,loaded.generation,loaded.slot_id)
	check(stat.played==1 and stat.wins==1 and stat.best==15 and stat.last_rank==1,"completed cup tallied once even if finalization is retried")
	check(loaded.save() and loaded.load_save(ui.now()) and Journal.restore(loaded.cup_book,loaded.species,loaded.generation,loaded.slot_id).done(),"final standings remain available after restart")
	var bad:=stat.duplicate(true);bad.active.order=["rune_claim","rune_claim","storm_circle"];bad.wins=20
	var clean:=Journal.sanitize({"0":bad,"unknown":bad})
	check(clean.size()==1 and clean["0"].active.is_empty() and clean["0"].wins==1,"malformed cup state is discarded; independent valid history retained")
	var before:=loaded.export_snapshot();before.erase("cup_book")
	var f:=FileAccess.open(path,FileAccess.WRITE);f.store_string(JSON.stringify(before));f.close()
	check(loaded.load_save(ui.now()) and loaded.cup_book.is_empty(),"existing saves without cup journal load unchanged")
	root.remove_child(ui);ui.queue_free();await process_frame
	for suffix in ["",".bak",".egg",".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("PLAZA & JOURNAL TESTS: %d failures"%failures)
	quit(failures)
