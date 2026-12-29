extends SceneTree
const Pet=preload("res://scripts/pet_state.gd")
const Habits=preload("res://scripts/draco_habits.gd")
const Intent=preload("res://scripts/draco_intent.gd")
const Archive=preload("res://scripts/cloud_archive.gd")
const Scene=preload("res://main.tscn")
const PATH="user://encantics_habits_test.json"
var failures:=0
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else: failures+=1; printerr("FAIL: "+msg)
func _initialize()->void: call_deferred("run")
func clean()->void:
	for suffix in ["",".bak",".egg",".tmp",".import.tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH+suffix))
func find_label(node:Node,phrase:String)->bool:
	if node is Label and phrase in node.text: return true
	for child in node.get_children():
		if find_label(child,phrase): return true
	return false
func run()->void:
	clean()
	var now:=Time.get_unix_time_from_system()
	var memory:Dictionary={}
	for i in range(4): Habits.observe(memory,"food","forest_fruit")
	check(Habits.preference(memory,"food")=="","no preference after only four experiences")
	Habits.observe(memory,"food","forest_fruit")
	check(Habits.preference(memory,"food")=="forest_fruit","gradual preference after five consistent accepted meals")
	for i in range(5): Habits.observe(memory,"food","cloud_peach")
	check(Habits.preference(memory,"food")=="","tie does not invent a favorite")
	for i in range(70): Habits.observe(memory,"food","cloud_peach")
	check(Habits.preference(memory,"food")=="cloud_peach" and Habits.total(memory.food)<=Habits.WINDOW,"preferences evolve, bounded memory")
	check(Habits.sanitize({"food":{"fake":99,"forest_fruit":"oops"},"private":"voice"}).is_empty(),"invalid and arbitrary data ignored")
	var cleaned:=Habits.sanitize({"room":{"1":1000,"2":1000,"3":1000}})
	check(Habits.total(cleaned.room)<=Habits.WINDOW and not Habits.observe(memory,"contact","unknown"),"import is bounded and keys allowlisted")
	var p=Pet.new()
	p.save_path=PATH
	p.start(2,"Folhinha",now)
	for i in range(5):
		p.needs[0]=50
		p.inventory["forest_fruit"]=1
		check(not p.use_item("forest_fruit").is_empty(),"successful inventory meal learned %d"%i)
	check(p.learned_preference("food")=="forest_fruit","real stock meal learns actual fruit")
	var before:Dictionary=p.habits.duplicate(true)
	p.needs[0]=100;p.inventory["forest_fruit"]=1
	check(p.use_item("forest_fruit").is_empty() and p.habits==before,"full refusal does not train")
	p.needs[0]=50;p.inventory["cloud_peach"]=1
	p.use_item("cloud_peach")
	# Leafy dislikes Sky according to the element matrix.
	check(p.habits==before,"disliked flavor does not become favorite")
	p.needs[0]=50
	for i in range(5):
		p.needs[0]=50
		p.care(0,20,0,12,"rune_cookie")
	check(int(p.habits.food.rune_cookie)==5,"basic/animated care records selected food key, not next menu fruit")
	p.habits.erase("game")
	p.reward_game(5,"stars",0.2);p.reward_game(0,"stars",30)
	check(p.learned_preference("game")=="" and not p.habits.has("game"),"abandoned and empty game do not train")
	for i in range(5): p.reward_game(5,"memory",20)
	check(p.learned_preference("game")=="memory","real completed games learn favorite")
	for i in range(5): p.reward_dash(10,70)
	check(p.learned_preference("game")=="","runner uses same reversible preference")
	p.needs=[80.,85.,85.,85.,100.,40.]
	for i in range(5):
		p.learn_experience("contact","cuddle")
		p.learn_experience("room","3")
	var profile:Dictionary=Habits.tendencies(p.habits)
	var normal:=Intent.weights(2,1,70,3,true,true,"")
	var familiar:=Intent.weights(2,1,70,3,true,true,"",profile,"ball")
	check(familiar.greet>normal.greet and familiar.stretch>normal.stretch,"learned contact and room modify live movement weights")
	var stranger:=Intent.weights(2,1,0,3,true,true,"",profile,"ball")
	check(stranger.greet==0,"learned habit never overrides trust")
	var food:=Intent.weights(2,1,70,3,true,true,"",{"food":"forest_fruit"},"forest_fruit")
	check(food.inspect>normal.inspect and Intent.weights(2,1,70,3,true,false,"",{"food":"forest_fruit"},"forest_fruit").inspect==0,"favorite flavor increases inspection, not imaginary prop")
	p.sleeping=true
	check(not p.learn_experience("contact","ball") and not p.learn_experience("room","1"),"sleep blocks learning")
	p.sleeping=false
	var saved:Dictionary=p.habits.duplicate(true)
	p.coins=300
	p.growth_seconds=54000
	check(p.adopt_extra(3,"Nuvem",now) and p.habits.is_empty(),"another resident starts with its own empty memory")
	p.learn_experience("contact","ball")
	check(p.switch_to(2,now) and p.habits==saved,"switch restores the first Draco memory without sharing")
	p.save()
	var loaded=Pet.new();loaded.save_path=PATH
	check(loaded.load_save(now) and loaded.habits==saved and loaded.growth_seconds==54000,"local save preserves personal memory and age")
	loaded.advance(now+86400,true)
	check(loaded.habits==saved,"absence never trains or removes habits")
	var raw:=Archive.pack(loaded)
	check(not raw.is_empty() and Habits.sanitize(Archive.parse_archive(raw).pet.habits)==saved,"optional cloud archive captures habits with consent pathway")
	var archive:=Archive.parse_archive(raw)
	archive.pet.erase("habits")
	check(not Archive.valid_archive(archive),"mismatching optional active memory rejected")
	var v10:Dictionary=loaded.export_snapshot()
	v10.erase("habits")
	for resident in v10.collection.values(): resident.erase("habits")
	var file:=FileAccess.open(PATH,FileAccess.WRITE)
	file.store_string(JSON.stringify(v10));file.close()
	var old=Pet.new();old.save_path=PATH
	check(old.load_save(now+86400) and old.habits.is_empty() and old.growth_seconds==54000,"old v10 save compatible, no growth reset")
	loaded.growth_seconds=Pet.DEPARTURE_SECONDS
	check(loaded.depart_active() and loaded.legacy[-1].habits==saved,"travel archives habits")
	check(loaded.adopt_legacy("Proxima",now+86400) and loaded.habits.is_empty(),"new egg does not inherit learned tastes")

	# Real home, diary, positive interaction and foreground room visit.
	var app=Scene.instantiate()
	app.pet.save_path=PATH
	clean()
	root.add_child(app)
	app.pet.start(4,"Luz",app.now())
	app.pet.bond=80
	app.screen="house";app.room=3;app.redraw()
	await process_frame
	app.habit_room_key="";app.habit_room_time=0;app.habit_room_recorded=false
	for i in range(35): app.tick_habit_room(1)
	check(app.pet.habits.get("room",{}).get("3",0)==1,"the actual room learns only after a meaningful 35s visit")
	for i in range(80): app.tick_habit_room(1)
	check(app.pet.habits.room["3"]==1,"continuous idle never farms room familiarity")
	app.app_active=false
	app.tick_habit_room(1000)
	check(app.pet.habits.room["3"]==1 and app.habit_room_time==0,"background resets incomplete visit without granting evidence")
	app.app_active=true
	app.pet.needs=[80.,85.,85.,70.,100.,40.]
	for i in range(5):
		app.elapsed+=13
		app.cuddle()
		check(app.pet.habits.contact.cuddle==i+1,"real accepted touch learns %d"%(i+1))
		app.cuddle()
		check(app.pet.habits.contact.cuddle==i+1,"rapid repeated contact ignored")
	check(app.art.world.learned_habits.get("contact","")=="cuddle","real world receives learned tendencies")
	app.open_habits()
	await process_frame
	check(app.screen=="habits" and find_label(app,"Carinho na cabeça") and find_label(app,"Ainda descobrindo"),"diary renders actual preference and undiscovered groups")
	app.home()
	await process_frame
	check(app.screen=="house" and app.art.world.learned_habits.get("contact","")=="cuddle","return home retains personal behavior")
	app.queue_free()
	await process_frame
	clean()
	print("HABIT TESTS: %d failures"%failures)
	quit(1 if failures else 0)
