extends SceneTree
const World=preload("res://scripts/pet_world.gd")
const Care=preload("res://scripts/draco_care_motion.gd")
const Scene=preload("res://main.tscn")
const Meal=preload("res://scripts/draco_meal.gd")
const Foley=preload("res://scripts/draco_meal_sound.gd")
const Mosaic=preload("res://scripts/arcade_expanded.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else: failures+=1;printerr("FAIL: "+msg)
func _initialize()->void: call_deferred("run")
func frames(n:int)->void:
	for i in range(n): await physics_frame
	await process_frame
func run()->void:
	for species in range(6):
		for age in range(5):
			var a:=Care.touch_pose("wash",Vector2(-.25,.63),.8,species,age,75)
			var b:=Care.touch_pose("wash",Vector2(.25,.63),.8,species,age,75)
			var f:=Care.touch_pose("feather",Vector2(.25,.6),.8,species,age,75,.2)
			check(a.body.tilt<0 and b.body.tilt>0 and f.body.tilt<0 and a.open<f.open,"element %d age %d wash leans into touch, feather reacts away"%[species,age])
		var w=World.new()
		w.species=species;w.room=2;w.temperament_stage=species%5;w.bond=75
		root.add_child(w);await frames(4)
		w.walk_timer=90
		var used:Array[String]=[]
		var sound:Array[String]=[]
		w.interaction.connect(func(kind:String): used.append(kind))
		w.care_sound.connect(func(kind:String,_material:String): sound.append(kind))
		var home:Vector2=w.prop.position
		w.pointer_down(home+Vector2(8,4))
		check(w.prop.position==home,"element %d grabbing an edge does not snap the object"%species)
		w.pointer_move(Vector2(28,40));w.pointer_move(Vector2(402,55))
		check(w.scrub==0 and used.is_empty(),"element %d rubbing empty air cannot clean"%species)
		var p1:Vector2=w.coat_world(Vector2(-.25,.60))
		var p2:Vector2=w.coat_world(Vector2(.25,.60))
		w.pointer_move(p1+Vector2(8,4));await frames(2)
		w.pointer_move(p2+Vector2(8,4));await frames(12)
		var scrub:float=w.scrub
		check(scrub>0 and scrub<Care.SCRUB_GOAL and w.wash_zones[1]>0 and w.wash_zones[2]==0 and w.touch_strength>0,"element %d contact only builds foam where touched"%species)
		for i in range(8): w.pointer_move(p2+Vector2(8,4))
		check(w.scrub==scrub,"element %d stationary finger cannot farm cleaning"%species)
		var release:Vector2=w.prop.position
		w.pointer_up(p2+Vector2(8,4))
		check(w.prop_return_duration>0 and w.prop.position.distance_to(release)<.1,"element %d released soap begins a continuous return"%species)
		await frames(35)
		check(w.prop.position.distance_to(w.prop_home)<.1 and w.scrub==scrub and used.is_empty(),"element %d partial wash persists, no reward yet"%species)
		w.pointer_down(w.prop.position)
		for y in [.60,.84]:
			for i in range(14):
				w.pointer_move(w.coat_world(Vector2(-.25 if i%2==0 else .25,y)))
				await frames(2)
		check(w.wash_ready() and used.is_empty(),"four coat zones ready for manual rinse")
		w.pointer_up(w.prop.position);w.begin_manual_rinse()
		check(w.wash_manual_finish and w.care_kind=="soap" and used.is_empty(),"element %d full scrub starts a visible rinse"%species)
		await frames(170)
		check(used.count("bath")==1 and w.care_kind=="" and w.scrub==0 and sound.count("scrub")>=1 and sound.count("rinse")==1,"element %d one bath, actual scrub and rinse sounds"%species)
		w.start_care("soap")
		await frames(46)
		check(w.scrub>0 and w.care_kind=="soap","element %d automatic bath uses real strokes"%species)
		w.suspend_interaction();w.resume_interaction();await frames(240)
		check(used.count("bath")==1 and w.care_kind=="" and w.scrub==0,"element %d pause discards unfinished bath"%species)
		w.select_prop("feather");w.walk_timer=100
		w.pointer_down(w.prop.position)
		w.pointer_move(w.coat_world(Vector2(-.23,.65)));w.pointer_move(w.coat_world(Vector2(.23,.65)))
		check(used.count("tickle")==1 and w.touch_kind=="feather","element %d real feather stroke earns one reaction"%species)
		for i in range(8): w.pointer_move(w.coat_world(Vector2(-.23 if i%2==0 else .23,.65)))
		check(used.count("tickle")==1,"element %d feather cannot farm laughs every frame"%species)
		w.pointer_up(w.prop.position);await frames(35)
		w.play_refusal="tired";w.feather_cooldown=0
		w.pointer_down(w.prop.position);w.pointer_move(w.coat_world(Vector2(-.23,.65)));w.pointer_move(w.coat_world(Vector2(.23,.65)))
		check(w.refusal_reason=="tired" and used.count("tickle")==1,"element %d tired Draco refuses physical tickling"%species)
		root.remove_child(w);w.queue_free();await process_frame
	# Lip geometry is physically aligned and liquid has four states.
	for form in ["bottle","bowl"]:
		for side in [-1.,1.]:
			var mouth:=Vector2(200,200)
			var pose:=Care.drink_pose(mouth,side,1.0,form,1.0)
			var lip:=Vector2(-side*16,-7) if form=="bowl" else Vector2(0,-21)
			check((pose.position+lip.rotated(pose.rotation)).distance_to(mouth)<5,"container %s side %s touches actual lip, not center"%[form,side])
	var before:=0
	var monotonic:=true
	for i in range(141):
		var m:=Meal.sample(i/60.0,true)
		monotonic=monotonic and int(m.liquid_level)>=before
		before=int(m.liquid_level)
	check(monotonic,"liquid level does not refill during serving")
	check(before==3 and Meal.events_between(0,Meal.duration(true),true).count("sip")==2,"liquid empties through two sips")
	for kind in ["scrub","rinse","rustle"]:
		var f:=Foley.sound(kind,"soap",1)
		check(f.get_length()>.1 and f.data.size()>4000,"original care Foley "+kind)
	# Use actual stock through the UI, pause before commit, then complete once.
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_tactile40_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	root.add_child(ui);await process_frame
	ui.pet.start(1,"Maré",ui.now())
	ui.pet.needs=[42.,40.,80.,60.,80.,40.]
	ui.pet.inventory["root_soup"]=2
	# Check real font metrics and width of every compact care control.
	ui.screen="house"
	for room_id in range(5):
		ui.room=room_id;ui.redraw();await frames(2)
		for control in ui.content.get_children():
			if not control is Button or not control.has_meta("icon_font_size"): continue
			var sb:StyleBox=control.get_theme_stylebox("normal")
			var font:Font=control.get_theme_font("font")
			var fs:int=control.get_theme_font_size("font_size")
			var text_width:float=font.get_string_size(control.text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
			check(text_width<=control.size.x-sb.get_margin(SIDE_LEFT)-sb.get_margin(SIDE_RIGHT)+.1,"care room %d label fits: %s"%[room_id,control.text])
			if control.position.y==720 and room_id in [1,2,3,4]:
				check(control.size.x<=140 and control.size.y<=67,"care room %d button stays inside its column"%room_id)
	ui.market_use("root_soup");await frames(4)
	var bowl=ui.art.world
	bowl.pointer_down(bowl.prop.position);bowl.pointer_move(bowl.mouth_pos());bowl.pointer_up(bowl.mouth_pos())
	check(bowl.meal_active() and bowl.liquid_form=="bowl" and ui.pet.quantity("root_soup")==2,"stock soup uses actual bowl and waits for completion")
	check(not ui.warning_button.visible and "caldo" in ui.status_label.text.to_lower(),"stock-specific instruction is not covered by warning")
	await frames(55)
	bowl.suspend_interaction();bowl.resume_interaction();await frames(160)
	check(ui.pet.quantity("root_soup")==2 and not bowl.meal_active(),"interrupting a stock drink uses no item")
	bowl.walk_timer=100
	bowl.pointer_down(bowl.prop.position);bowl.pointer_move(bowl.mouth_pos());bowl.pointer_up(bowl.mouth_pos())
	await frames(165)
	check(ui.pet.quantity("root_soup")==1 and ui.pet.needs[0]>70,"completed stock drink consumes exactly one bowl")
	ui.pet.needs[1]=99.9;ui.refresh_stats();ui.choose_object("soap")
	check(ui.art.world.refusal_reason=="clean" and ui.art.world.care_kind=="","clean Draco does not perform pointless bath")
	# Real mosaic dragging previews a target; cancelling a gesture is free.
	var board=Mosaic.new();board.mode="mosaic";board.species=1
	root.add_child(board);await process_frame
	board.pieces[0]={"shape":[Vector2i.ZERO,Vector2i(1,0)],"color":1}
	var source:Vector2=board.piece_rect(0).get_center()
	var dest:Vector2=board.grid_cell(0,6,55,52).get_center()+Vector2(0,22)
	board.mosaic_drag_begin(source);board.mosaic_drag_move(dest)
	check(board.mosaic_drag_anchor==0 and board.moves==0,"mosaic ghosts a legal destination without spending moves")
	board.clear_gesture();board.mosaic_drag_end(dest)
	check(board.moves==0,"pause cancels held mosaic piece")
	board.mosaic_drag_begin(source);board.mosaic_drag_end(dest)
	check(board.moves==1 and board.mosaic[0]>=0 and board.mosaic[1]>=0,"mosaic accepts one real drag placement")
	board.queue_free()
	var path:String=ui.pet.save_path
	ui.queue_free();await process_frame
	for suffix in ["",".bak",".tmp",".egg"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("TACTILE TESTS: %d failures"%failures)
	quit(1 if failures else 0)
