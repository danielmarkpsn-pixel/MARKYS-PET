extends SceneTree
const Scene=preload("res://main.tscn")
const Bath=preload("res://scripts/bath_choreography.gd")
const Garden=preload("res://scripts/garden_catalog.gd")
const Visual=preload("res://scripts/garden_visual.gd")
const Rooms=preload("res://scripts/room_interaction.gd")
var failures:=0
func _initialize()->void:call_deferred("run")
func check(ok:bool,msg:String)->void:
	if ok:print("PASS: "+msg)
	else:failures+=1;printerr("FAIL: "+msg)
func frames(n:int)->void:
	for i in range(n):await physics_frame
	await process_frame
func run()->void:
	var start:=Vector2(255,322)
	var finish:=Vector2(128,205)
	for entering in [true,false]:
		var a:=start if entering else finish
		var b:=finish if entering else start
		check(Bath.sample(entering,0,a,b).feet==a and Bath.sample(entering,1,a,b).feet.distance_to(b)<.01,"bath trajectory closes its exact contact points")
		check(Bath.sample(entering,.55,a,b).lift>60 and Bath.sample(entering,.1,a,b).phase=="prepare","bath has anticipation and rim clearance")
	var stamp:=1000.0
	for spec in range(6):
		var plot:=Garden.new_plot("elemental",spec,stamp)
		check(Visual.ITEMS.has(plot.item) and Visual.stage(plot,stamp)==0 and Visual.stage(plot,stamp+100)==0 and Visual.stage(plot,stamp+200)==1,"element %d seed and sprout follow elapsed time"%spec)
		check(Visual.stage(plot,stamp+10000)==1,"unwatered plant never flowers")
		plot.watered=stamp+1000
		check(Visual.stage(plot,stamp+1001)==2 and Visual.stage(plot,stamp+2200)==3,"flowers precede fruit")
	check(ResourceLoader.exists("res://assets/garden_props_60.webp"),"illustrated pot, seed pouch, watering can and basket are imported")
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_detail_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	root.add_child(ui);await process_frame
	ui.pet.start(1,"Maré",ui.now());ui.pet.needs=[95.,60.,95.,85.,100.,70.]
	ui.room=2;ui.screen="house";ui.redraw()
	var w=ui.art.world
	w.walk_timer=100
	w.actor.position=Vector2(w.bath_approach(),w.FLOOR_Y)
	w.target_x=w.actor.position.x
	var sounds:Array=[]
	w.care_sound.connect(func(kind,_prop):sounds.append(kind))
	w.request_room_object("tub")
	await frames(42)
	check(w.bath_jump_t>=0 and w.bath_frame().phase=="airborne" and not sounds.has("splash"),"entry uses airborne phase before water contact")
	var plan:Dictionary=ui.art.motion_plan()
	check(not plan.is_empty() and int(plan.pose) in [5,6],"entry uses real painted crouch and jump poses")
	await frames(45)
	check(w.perch_progress>.99 and sounds.count("splash")==1 and w.bath_rim_in_front(),"entry contacts water exactly once behind the bath rim")
	w.request_room_object("tub");await frames(8)
	check(w.perch_progress>.99 and w.bath_jump_t<0 and not w.shower_on(),"tapping the occupied tub does not send the pet away or start the shower")
	ui.change_room(3);await frames(30)
	check(ui.room==2 and w.bath_jump_t>=0 and sounds.count("splash")==2,"room transition waits through exit takeoff")
	await frames(50)
	check(ui.room==2 and w.shake_t>=0 and sounds.count("splash")==2 and sounds.count("shake")==1,"landing is followed by one dry shake, not a floor splash")
	await frames(100)
	check(ui.room==3 and ui.screen=="house","next room only opens after drying")
	ui.pet.plant_crop(0,"valley",ui.now()-100)
	ui.refresh_stats()
	check(ui.art.garden_plots[0].item=="valley_fruit","living garden mirrors planted crop")
	check(Rooms.at(3,Vector2(130,230))=="plot_0","garden physical pot is tappable")
	ui.art.world.request_room_object("plot_0");await process_frame;await process_frame
	check(ui.screen=="garden" and ui.garden_focus==0 and ui.garden_icons[0].plot.item=="valley_fruit","physical pot opens the matching plot")
	ui.queue_free();await process_frame
	print("BATH / GARDEN DETAIL: %d failures"%failures)
	quit(1 if failures else 0)
