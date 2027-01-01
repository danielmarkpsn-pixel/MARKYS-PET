extends SceneTree
const Pet=preload("res://scripts/pet_state.gd")
const C=preload("res://scripts/care_catalog.gd")
const Scene=preload("res://main.tscn")
var failures:=0
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else:
		failures+=1
		printerr("FAIL: "+msg)
func _initialize()->void: call_deferred("run")
func healthy(p)->void:
	p.needs=[45.0,45.0,45.0,45.0,85.0,45.0]
	p.condition="healthy"
	p.sleeping=false
func run()->void:
	var p=Pet.new()

	p.save_path="user://encantics_care_system_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.save_path+".bak"))
	p.start(0,"Brasa",100)
	check(p.quantity("valley_fruit")==2 and p.quantity("flower_soap")==1 and p.coins==100,"starter supplies and wallet")
	check(not p.buy_item("missing") and not p.buy_item("valley_fruit",0) and not p.buy_item("valley_fruit",100),"unknown products and invalid quantities rejected")
	var bal:int=p.coins
	check(p.buy_item("valley_fruit",3) and p.quantity("valley_fruit")==5 and p.coins==bal-12,"buying inventory charges exactly once")
	healthy(p)
	bal=p.coins
	var result:Dictionary=p.use_item("valley_fruit")
	check(not result.is_empty() and p.quantity("valley_fruit")==4 and p.coins==bal and p.needs[0]==67 and p.bond>0,"using stock consumes one unit with no extra charge and builds bond")
	p.needs[0]=100
	check(p.use_item("valley_fruit").is_empty() and p.quantity("valley_fruit")==4,"full need does not waste stock")
	p.sleeping=true
	check(p.use_item("flower_soap").is_empty() and p.quantity("flower_soap")==1,"sleeping pet cannot consume inventory")
	p.sleeping=false
	p.coins=0
	check(not p.buy_item("vital_elixir") and p.food_cost()==0 and p.potion_cost()==0,"basic emergency actions remain free when wallet empty")
	p.coins=1000
	for spec in range(6):
		p.start(spec,"Draco",100)
		p.coins=1000
		healthy(p)
		var own:Dictionary={}
		var opposite:Dictionary={}
		for d in C.ITEMS:
			if d.element==spec: own=d
			elif d.element==C.OPPOSITES[spec]: opposite=d
		check(not own.is_empty() and C.taste(own,spec)==1 and C.taste(opposite,spec)==-1,"element %d has favorite and disliked food" % spec)
		p.buy_item(own.key);p.buy_item(opposite.key)
		var f:Dictionary=p.use_item(own.key)
		var food:float=p.needs[0]
		check(f.taste==1 and food==83 and p.needs[3]==57,"element %d favorite gives bonus nourishment and joy" % spec)
		healthy(p)
		var unfavorable:Dictionary=p.use_item(opposite.key)
		check(unfavorable.taste==-1 and p.needs[0]==65 and p.needs[3]==42,"element %d disliked food has less benefit" % spec)
	p.start(0,"Brasa",100)
	p.coins=500
	for scenario in [
		{"needs":[5.0,95.0,95.0,80.0,50.0,30.0],"condition":"malnutrition","item":"nourishing_broth"},
		{"needs":[95.0,5.0,95.0,80.0,50.0,30.0],"condition":"grime_fever","item":"forest_balm"},
		{"needs":[95.0,95.0,5.0,80.0,50.0,30.0],"condition":"exhaustion","item":"rest_infusion"},
		{"needs":[95.0,95.0,95.0,80.0,50.0,30.0],"condition":"weakness","item":"vital_elixir"}
	]:
		p.needs=scenario.needs.duplicate()
		p.condition="healthy"
		check(p.diagnosis()==scenario.condition,"correct diagnosis: "+scenario.condition)
		p.condition=p.diagnosis()
		p.buy_item(scenario.item)
		var used:Dictionary=p.use_item(scenario.item)
		check(used.get("targeted",false) and p.needs[4]>65 and p.quantity(scenario.item)==0,"specific treatment applies bonus: "+scenario.item)
		p.care(0,100,0);p.care(1,100,0);p.care(2,100,0);p.care(4,100,0)
		check(p.diagnosis()=="healthy","care and recovery clear "+scenario.condition)
	p.start(0,"Brasa",100)
	p.coins=400
	p.add_bond(60)
	check(p.bond_name()=="Amizade verdadeira" and p.claim_achievement("bond") and not p.claim_achievement("bond"),"bond milestone reward claimed once")
	p.add_bond(-30)
	check(p.achievement_progress("bond")>=60,"achievement keeps highest bond even after loss of trust")
	var wallet:int=p.coins
	check(p.equip_decor("fireflies") and p.room_decor=="fireflies" and p.coins==wallet-80,"buy decor and equip it")
	wallet=p.coins
	check(p.equip_decor("classic") and p.equip_decor("fireflies") and p.coins==wallet,"owned decor is reusable without another charge")
	p.buy_item("root_soup",2)
	var inv:int=p.quantity("root_soup")
	check(p.adopt_extra(1,"Maré",100) and p.bond==0 and p.room_decor=="classic" and p.quantity("root_soup")==inv,"new Draco has independent bond and decor, shared inventory")
	p.add_bond(3.5)
	check(p.switch_to(0,100) and is_equal_approx(p.bond,30.0) and p.room_decor=="fireflies","per-individual home and bond restored on switching")
	p.save()
	var q=Pet.new()

	q.save_path=p.save_path
	check(q.load_save(100) and q.quantity("root_soup")==inv and q.room_decor=="fireflies" and p.achievement_claimed==q.achievement_claimed,"inventory, decor and achievements persist after reload")
	check(q.switch_to(1,100) and is_equal_approx(q.bond,3.5) and q.room_decor=="classic","other resident's own bond and decor persist")
	q.needs=[0.0,0.0,0.0,0.0,50.0,0.0]
	q.critical_hours=3
	q.advance(100+3600)
	check(is_equal_approx(q.bond,3.5) and q.diagnosis()=="malnutrition" and q.born,"unwell companion preserves trust and diagnosis")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.save_path+".bak"))
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_care_ui_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.add_child(ui)

	ui.pet.start(2,"Broto",ui.now())
	ui.pet.coins=500
	ui.pet.needs=[40.0,20.0,85.0,75.0,100.0,40.0]
	ui.screen="house"
	ui.room=1
	ui.redraw()
	ui.open_market("food")
	check(ui.screen=="market" and ui.market_entries().size()==10,"food market has common and elemental recipes")
	ui.market_move(1)
	check(ui.market_page==1,"market page navigation")
	ui.market_buy("forest_fruit")
	check(ui.pet.quantity("forest_fruit")==1 and ui.pet.coins==490,"purchase from market UI")
	ui.market_use("forest_fruit")
	check(ui.screen=="house" and ui.room==1 and ui.art.world.prop_kind=="stock_food" and ui.stock_selected=="forest_fruit","select inventory food for physical feeding")
	var w=ui.art.world
	var mouth:Vector2=w.mouth_pos()
	w.pointer_down(w.prop.position)
	w.pointer_move(mouth)
	w.pointer_up(mouth)
	check(w.meal_active() and ui.pet.quantity("forest_fruit")==1,"stock remains intact until eating finishes")
	for i in range(240): await physics_frame
	check(ui.pet.quantity("forest_fruit")==0 and ui.pet.needs[0]>75 and ui.art.world.prop_kind=="fruit","drag to mouth uses one item and returns empty stock to regular food")
	ui.open_market("care")
	ui.market_use("flower_soap")
	w=ui.art.world
	check(ui.room==2 and w.prop_kind=="stock_wash","inventory soap opens bathroom")
	w.pointer_down(w.prop.position)
	for y in [.60,.84]:
		for i in range(14):
			w.pointer_move(w.coat_world(Vector2(-.28 if i%2==0 else .28,y)))
	w.pointer_up(w.prop.position)
	w.begin_manual_rinse()
	check(w.wash_manual_finish and ui.pet.quantity("flower_soap")==1,"stock soap stays in inventory until rinse finishes")
	for i in range(170): await physics_frame
	check(ui.pet.quantity("flower_soap")==0 and ui.pet.needs[1]>65 and w.prop_kind=="soap","scrubbing stock soap consumes exactly one and cleans")
	ui.pet.needs=[5.0,80.0,80.0,80.0,45.0,30.0]
	ui.open_clinic()
	check(ui.screen=="clinic" and ui.pet.diagnosis()=="malnutrition","clinic shows illness and care plan")
	ui.open_market("care","clinic")
	ui.market_buy("nourishing_broth")
	ui.market_back()
	check(ui.screen=="clinic" and ui.pet.quantity("nourishing_broth")==1,"pharmacy access returns to clinic")
	ui.open_decor()
	ui.choose_decor("moonlight")
	check(ui.pet.room_decor=="moonlight","room decoration selected in atelier")
	ui.home()
	check(ui.art.room_decor=="moonlight" and ui.art.day_phase in ["day","sunset","night"],"room displays selected decor and local time phase")
	ui.open_achievements()
	ui.pet.lifetime_care=20
	wallet=ui.pet.coins
	ui.claim_achievement("care")
	ui.claim_achievement("care")
	check(ui.screen=="achievements" and ui.pet.coins==wallet+25,"achievement UI only pays once")
	var path:String=ui.pet.save_path
	root.remove_child(ui);ui.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path+".bak"))
	print("CARE SYSTEM TESTS: %d failures" % failures)
	quit(1 if failures else 0)
