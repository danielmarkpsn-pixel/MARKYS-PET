extends SceneTree
const Scene=preload("res://main.tscn")
const Pet=preload("res://scripts/pet_state.gd")
const Meal=preload("res://scripts/draco_meal.gd")
const Foley=preload("res://scripts/draco_meal_sound.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else: failures+=1; printerr("FAIL: "+msg)
func _initialize()->void: call_deferred("run")
func frames(n:int)->void:
	for i in range(n): await physics_frame
	await process_frame

func run()->void:
	for liquid in [false,true]:
		var all:=Meal.events_between(0,Meal.duration(liquid),liquid)
		var incremental:Array[String]=[]
		var old:=0.0
		for i in range(1,350):
			var time:=float(i)*.013
			incremental.append_array(Meal.events_between(old,time,liquid))
			old=time
		check(all==incremental and all.count("swallow")==1,"audio events are frame-rate independent (liquid=%s)"%liquid)
		check(all.count("sip")==2 if liquid else all.count("bite")==3 and all.count("chew")==6,"correct distinct eating sound sequence")
		check(not Meal.sample(Meal.duration(liquid)-.05,liquid).visible,"last swallow happens after serving disappears")
	var open:Dictionary=Meal.sample(Meal.APPROACH+Meal.CYCLE*.22,false)
	var close:Dictionary=Meal.sample(Meal.APPROACH+Meal.CYCLE*.40,false)
	check(open.open>.9 and close.open<.05 and close.bites==1,"open jaw precedes the actual bite/closure")
	var crunchy:=Foley.sound("bite","solar_pepper",0)
	var juicy:=Foley.sound("bite","spring_berry",0)
	check(crunchy.data.size()>5000 and crunchy.data!=juicy.data and crunchy.get_length()>.12,"different nonmusical crunchy and juicy bite PCM")
	for kind in ["bite","chew","sip","swallow"]:
		var f:=Foley.sound(kind,"valley_fruit",1)
		var peak:=0
		for i in range(f.data.size()/2): peak=maxi(peak,absi(f.data.decode_s16(i*2)))
		check(peak>100 and peak<32767 and f.mix_rate==22050,"audible bounded PCM for "+kind)

	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_natural_care_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.add_child(ui)

	for species in range(6):
		ui.pet.start(species,Pet.SPECIES[species].name,ui.now())
		ui.pet.needs=[55.0,95.0,90.0,60.0,100.0,50.0]
		ui.pet.growth_seconds=Pet.GROWTH_THRESHOLDS[species%5]
		ui.screen="house"; ui.room=1; ui.redraw()
		await frames(3)
		var w=ui.art.world
		w.walk_timer=100
		var wallet:int=ui.pet.coins
		var xp:int=ui.pet.xp
		var sounds:Array[String]=[]
		w.meal_sound.connect(func(kind:String,_food:String): sounds.append(kind))
		ui.choose_object("banquet")
		check(w.serve_kind=="banquet" and w.meal_food==Meal.FOODS[species],"species %d pantry serves its distinct elemental food"%species)
		await frames(90)
		check(w.meal_active(),"species %d meal starts after the item travels from the pantry"%species)
		check(ui.pet.coins==wallet and ui.pet.xp==xp,"species %d no premature purchase"%species)
		var opens:=false
		var clenches:=false
		for i in range(230):
			await physics_frame
			if w.meal_active():
				opens=opens or float(w.meal_pose.get("open",0))>.85
				clenches=clenches or ui.art.life.jaw<-.5
		check(opens and clenches and sounds.count("bite")==3 and sounds.count("chew")==6 and sounds.count("swallow")==1,"species %d visibly opens/closes with synced Foley"%species)
		check(not w.meal_active() and ui.pet.coins==wallet-12 and ui.pet.xp==xp+12,"species %d exactly one completed meal"%species)
		ui.pet.needs[0]=99
		ui.refresh_stats()
		wallet=ui.pet.coins; xp=ui.pet.xp
		ui.choose_object("fruit")
		check(w.refusal_reason=="full" and w.refusal_left>0 and not w.meal_active(),"species %d turns down full meal"%species)
		await frames(110)
		check(ui.pet.coins==wallet and ui.pet.xp==xp and sounds.count("bite")==3,"species %d refusal consumes nothing"%species)
		ui.pet.needs[0]=60
		ui.refresh_stats()
		ui.choose_object("fruit")
		await frames(10)
		w.set_sleeping(true)
		check(not w.meal_active() and ui.pet.coins==wallet,"species %d canceled meal never charges"%species)
		w.set_sleeping(false)

	ui.pet.start(0,"Flamy",ui.now())
	ui.pet.needs=[48.0,95.0,90.0,60.0,100.0,50.0]
	ui.screen="house"; ui.room=1; ui.redraw()
	await frames(3)
	var present=ui.art.world
	present.walk_timer=100
	present.select_prop("fruit")
	var pre_xp:int=ui.pet.xp
	present.pointer_down(present.prop.position)
	present.pointer_move(present.mouth_pos())
	await frames(20)
	check(present.presented_food>.55 and present.expression_frame().get("open",0.0)>.12 and not present.meal_active() and ui.pet.xp==pre_xp,"nearby food prepares mouth without consuming or rewarding")
	ui.pet.needs[0]=99;ui.refresh_stats()
	await frames(3)
	check(present.expression_frame().get("open",0.0)==0.0 and not present.meal_active(),"satiated Draco does not anticipate a bite")
	present.suspend_interaction()
	check(present.presented_food==0.0,"pausing resets food anticipation")
	ui.pet.start(1,"Aqualy",ui.now())
	ui.pet.needs=[98.0,90.0,80.0,55.0,100.0,50.0]
	ui.screen="house"; ui.room=1; ui.redraw()
	ui.market_use("valley_fruit")
	var w=ui.art.world
	var stock:int=ui.pet.quantity("valley_fruit")
	await frames(4)
	var target:Vector2=w.mouth_pos()
	w.pointer_down(w.prop.position); w.pointer_move(target); w.pointer_up(target)
	check(w.refusal_reason=="full" and not w.meal_active() and ui.pet.quantity("valley_fruit")==stock,"full Draco refuses dragged inventory food")
	ui.pet.needs=[65.0,95.0,70.0,55.0,45.0,50.0]
	ui.pet.condition="weakness"
	ui.room=3; ui.redraw()
	w=ui.art.world
	check(ui.pet.play_refusal()=="sick" and not ui.pet.can_play(),"illness blocks strenuous play before rewards")
	ui.choose_object("ball")
	check(w.refusal_reason=="sick" and w.chase_left==0,"sick pet refuses the ball")
	ui.start_game("stars")
	check(ui.screen=="game" and ui.game_projection,"ill companion rests while arcade remains available")
	ui.home()
	ui.pet.needs=[65.0,95.0,14.0,55.0,100.0,50.0]
	ui.pet.condition="healthy"
	ui.room=3; ui.redraw()
	w=ui.art.world
	var tired_speed:float=w.speed_scale
	check(tired_speed<.4 and ui.pet.play_refusal()=="tired","sleepy speed substantially lower and play denied")
	w.jump()
	check(not w.jump_queued and w.refusal_reason=="tired","tired Draco refuses jump")
	ui.choose_object("feather")
	check(not w.meal_active() and w.care_kind=="" and w.refusal_reason=="tired","tired pet refuses tickle play")
	ui.pet.needs[2]=90
	ui.refresh_stats()
	check(w.speed_scale>.95 and ui.pet.can_play(),"after recovery normal speed and play return")
	ui.pet.needs[0]=65
	ui.refresh_stats()
	ui.room=1; ui.redraw()
	w=ui.art.world
	var first:String=w.meal_food
	ui.choose_object("fruit")
	await frames(330)
	check(w.meal_food!=first,"next standard meal serves a different food")
	ui.room=2; ui.redraw(); ui.room=1; ui.redraw()
	check(ui.art.world.meal_food!=first,"food variety survives room navigation in this session")
	root.remove_child(ui); ui.queue_free()
	await process_frame
	print("NATURAL CARE TESTS: %d failures"%failures)
	quit(1 if failures else 0)
