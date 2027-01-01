extends SceneTree
# The old permanent-loss tests are replaced by reversible care and absence tests.
const Pet=preload("res://scripts/pet_state.gd")
const Scene=preload("res://main.tscn")
const H:=3600.0
var failures:=0
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else:
		failures+=1
		printerr("FAIL: "+msg)
func _initialize()->void: call_deferred("run")
func clean(path:String)->void:
	for suffix in ["",".bak",".tmp",".egg"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
func run()->void:
	var p=Pet.new()
	p.save_path="user://encantics_neglect_test.json"
	clean(p.save_path)
	for spec in range(6):
		p.start(spec,"Draco "+str(spec),100)
		p.bond=70
		p.advance(100+8*H)
		check(p.born and p.needs[0]<80 and p.needs[1]<85 and p.needs[4]>=99,"element %d needs decay during care" % spec)
		p.advance(100+96*H)
		check(p.born and p.needs[0]<15 and p.needs[4]==Pet.HEALTH_FLOOR and p.current_mood()=="sick","element %d can feel unwell but never die" % spec)
		check(p.bond==70 and p.owned_count()==1 and p.legacy.is_empty() and p.pending_loss.is_empty(),"element %d retains trust, identity and collection" % spec)
		check(not p.can_play(),"element %d refuses intense play while unwell" % spec)
		p.coins=0
		check(p.food_cost()==0 and p.potion_cost()==0 and p.care(0,60,0) and p.care(1,70,0) and p.care(4,55,0),"element %d can recover without paying" % spec)
		p.sleeping=true
		p.advance(100+99*H)
		check(p.born and p.needs[4]>=75 and p.diagnosis()=="healthy","element %d sleep and care restore health" % spec)
		p.advance(100+800*H,true)
		check(p.born and p.needs[4]>=80 and p.diagnosis()=="healthy" and p.legacy.is_empty(),"element %d returns safely after long absence" % spec)
	p.start(1,"Mare",100)
	p.coins=300
	check(p.adopt_extra(2,"Broto",100),"second resident adopted")
	p.collection["0"].needs=[0.0,0.0,0.0,0.0,1.0,0.0]
	p.needs=[0.0,0.0,0.0,0.0,0.0,0.0]
	p.advance(100+4*H)
	check(p.born and p.pet_name=="Broto" and p.owned_count()==2 and p.collection["0"].needs[4]>=80 and p.needs[4]==Pet.HEALTH_FLOOR,"inactive guardian protects other resident, active health has safety floor")
	check(p.save(),"save remains possible")
	var q=Pet.new()
	q.save_path=p.save_path
	check(q.load_save(100+100*H) and q.born and q.owned_count()==2 and q.needs[4]>=80 and q.pending_loss.is_empty(),"reload preserves residents and guardian care")
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_neglect_ui_test.json"
	clean(ui.pet.save_path)
	root.add_child(ui)
	ui.pet.start(0,"Flama",ui.now())
	ui.pet.needs=[5.0,5.0,12.0,25.0,45.0,10.0]
	ui.screen="house";ui.redraw()
	check(ui.warning_button.visible and ui.art.mood=="sick" and ui.art.hygiene==5,"visible warning, sick mood and dirt in home")
	ui.warning_button.pressed.emit()
	check(ui.room==1,"warning directs player to priority care")
	ui.pet.coins=0
	ui.refresh_stats()
	check(ui.fruit_button.text.contains("grátis"),"free food displayed in kitchen")
	ui.on_world_interaction("fruit")
	check(ui.pet.needs[0]>20 and ui.pet.coins==0,"free ration feeds Draco")
	ui.pet.needs[4]=0
	ui.room=2;ui.redraw()
	ui.on_world_interaction("potion")
	check(ui.pet.born and ui.pet.needs[4]>=Pet.HEALTH_FLOOR and ui.pet.coins==0,"zero-health legacy value becomes recoverable without loss")
	ui.pet.needs[4]=Pet.HEALTH_FLOOR
	ui.start_game("runner")
	check(ui.screen=="game" and ui.game_projection and ui.pet.born,"unwell Draco rests while player uses arcade projection")
	ui.pet.needs=[80.0,85.0,80.0,80.0,100.0,40.0]
	ui.pet.condition="healthy"
	ui.start_game("stars")
	check(ui.screen=="game","healthy Draco can play")
	ui.pet.needs[4]=0
	ui.pet.advance(ui.now()+10)
	ui._process(.1)
	check(ui.pet.born and ui.pet.needs[4]>=Pet.HEALTH_FLOOR and ui.pet.pending_loss.is_empty(),"existing game never causes a death screen")
	ui.finish_game()
	check(ui.screen=="result" and ui.pet.born,"game can conclude normally")
	ui.queue_free()
	await process_frame
	clean(p.save_path);clean("user://encantics_neglect_ui_test.json")
	print("REVERSIBLE CARE TESTS: %d failures" % failures)
	quit(1 if failures else 0)
