extends SceneTree
const Scene=preload("res://main.tscn")
const Pet=preload("res://scripts/pet_state.gd")
const Emotion=preload("res://scripts/draco_emotion.gd")
const Face=preload("res://scripts/draco_expression.gd")
const Voice=preload("res://scripts/draco_voice.gd")
const PATH="user://encantics_emotion_test.json"
var failures:=0
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else: failures+=1;printerr("FAIL: "+msg)
func _initialize()->void: call_deferred("run")
func frames(n:int)->void:
	for i in range(n): await physics_frame
	await process_frame
func clean()->void:
	for suffix in ["",".bak",".egg",".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH+suffix))
func run()->void:
	for spec in range(6):
		for stage in range(5):
			for kind in Emotion.DURATIONS:
				var a:=Emotion.sample(kind,0,spec,stage,70)
				var z:=Emotion.sample(kind,1,spec,stage,70)
				var bounded:bool=a.body.scale.is_equal_approx(Vector2.ONE) and z.body.scale.is_equal_approx(Vector2.ONE) and a.look_mix==0 and z.look_mix==0 and a.open==0 and z.open==0
				for i in range(1,20):
					var f:=Emotion.sample(kind,i/20.0,spec,stage,70)
					bounded=bounded and f.body.scale.x>=.85 and f.body.scale.x<=1.16 and f.body.scale.y>=.85 and f.body.scale.y<=1.16 and absf(f.body.tilt)<=.13 and absf(f.body.bob)<=7 and f.open>=0 and f.open<=1 and f.eyes>=0 and f.eyes<=1
				check(bounded,"element %d stage %d %s eases, preserves silhouette and returns to neutral"%[spec,stage,kind])
		check(Emotion.duration("request_company",spec,4)>Emotion.duration("request_company",spec,1),"element %d adult requests slower"%spec)
		check(Emotion.voice("request_company",4,90)=="call_soft" and Emotion.voice("request_company",1,80)=="attention","element %d adult uses quieter social voice"%spec)
		var hashes:Dictionary={}
		for key in ["hungry","full","huff","taste_bad","call_soft"]:
			var wav:=Voice.voice(key,spec,1,0)
			hashes[hash(wav.data)]=true
			check(wav.get_length()>.1,"element %d %s has original non-musical voice"%[spec,key])
		check(hashes.size()==5,"element %d five different sounds"%spec)
	var food:=Emotion.sample("request_food",.2,0,1,60)
	var call:=Emotion.sample("request_food",.38,0,1,60)
	var full:=Emotion.sample("refuse_full",.4,0,1,60,1,1)
	var tired:=Emotion.sample("refuse_tired",.5,0,1,60)
	var sick:=Emotion.sample("refuse_sick",.5,0,1,60)
	check(food.look.y>0 and call.open>.35 and call.look.y<food.look.y,"hunger looks down before opening mouth to call")
	check(full.open==0 and full.look.x<-.8 and full.body.tilt<0,"full Draco closes mouth and looks away")
	check(tired.eyes>.8 and tired.body.scale.y<1 and sick.quiet>.8,"tired droops and sick has subdued posture")
	check(Emotion.sample("request_company",.4,0,4,80).open<Emotion.sample("request_company",.4,0,1,80).open and Emotion.sample("request_sad",.45,0,1,80,.3).eyes<Emotion.sample("request_sad",.45,0,1,80,1).eyes,"age and actual severity change expressive amplitude")
	clean()
	var ui=Scene.instantiate()
	ui.pet.save_path=PATH
	root.add_child(ui)
	ui.pet.start(0,"Brasa",ui.now())
	ui.pet.growth_seconds=Pet.GROWTH_THRESHOLDS[1]
	ui.pet.bond=80
	ui.pet.needs=[8.,85.,85.,75.,100.,40.]
	ui.screen="house";ui.room=1;ui.redraw()
	await frames(4)
	var w=ui.art.world
	w.walk_timer=90;w.target_x=w.actor.position.x;w.actor.velocity=Vector2.ZERO
	var sounds:Array[String]=[]
	var stopped:Array[int]=[]
	w.expression_sound.connect(func(kind:String): sounds.append(kind))
	w.performance_stopped.connect(func(): stopped.append(1))
	var coins:int=ui.pet.coins;var xp:int=ui.pet.xp
	ui.voice_next=0;ui.update_mood()
	check(w.expression_kind=="request_food" and ui.art.mood=="cry" and ui.art.sprite_selection().source=="growth","real hungry Draco performs on its own illustrated rig")
	await frames(20)
	check(not "hungry" in sounds,"voice waits for preparation")
	await frames(25)
	check(sounds.count("hungry")==1 and ui.art.life.mouth_open>.12 and ui.art.life.gaze.length()>.05,"mouth, gaze and hunger voice share one live cue")
	ui.pet.needs[0]=80;ui.refresh_stats()
	check(w.expression_kind=="" and stopped.size()==1 and ui.pet.coins==coins and ui.pet.xp==xp,"recovery interrupts obsolete request without care rewards")
	await frames(45)
	check(sounds.count("hungry")==1,"cancelled need never repeats its stale cue")
	ui.pet.needs[0]=100;ui.refresh_stats()
	ui.choose_object("banquet")
	check(w.refusal_reason=="full" and w.refusal_left>0 and not w.meal_active(),"real full refusal")
	await frames(38)
	check(w.refusal_left>0 and w.refusal_frame().open==0 and ui.art.life.mouth_open<.06 and sounds.count("full")==1,"mouth stays closed on timed full snort")
	var before:float=w.refusal_left
	ui.choose_object("banquet")
	check(w.refusal_left<=before+.01 and sounds.count("full")==1,"repeated refuse taps do not restart vocal performance")
	ui.pet.needs[0]=45;ui.refresh_stats()
	ui.choose_object("banquet")
	check(w.serve_kind=="banquet" and w.refusal_left==0 and not w.begin_request(),"accepted care overrides refusal, request cannot interrupt pantry serving")
	await frames(320)
	check(not w.meal_active() and w.expression_kind=="satisfied","meal keeps normal chewing and satisfaction")
	w.cancel_expression()
	ui.pet.needs=[80.,85.,12.,75.,100.,40.];ui.refresh_stats()
	w.start_care("ball")
	await frames(42)
	check(w.refusal_reason=="tired" and w.refusal_frame().eyes>.55 and sounds.count("tired")==1 and w.chase_left==0,"tired refusal uses droop and timed breath, no play")
	ui.pet.needs=[80.,85.,80.,75.,50.,40.];ui.pet.condition="weakness";ui.refresh_stats()
	w.start_care("ball")
	await frames(40)
	check(w.refusal_reason=="sick" and w.refusal_frame().quiet>.5 and sounds.count("sick")==1,"illness refusal has its own subdued voice and posture")
	ui.pet.needs=[80.,85.,80.,75.,100.,40.];ui.pet.condition="healthy";ui.refresh_stats()
	w.clear_refusal();w.cancel_expression();w.target_x=w.actor.position.x
	ui.pet.needs[1]=50
	ui.care(1,32,0,"Limpinho!")
	check(w.expression_kind=="clean","successful bath produces its own facial performance")
	w.cancel_expression()
	ui.pet.needs[4]=60
	ui.care(4,25,0,"Melhor!")
	check(w.expression_kind=="relief","treatment produces relief instead of generic bounce")
	w.cancel_expression()
	ui.pet.needs[5]=20;ui.refresh_stats()
	ui.care(5,24,0,"Magia!")
	check(w.expression_kind=="wonder","magic lifts eyes in wonder")
	w.cancel_expression()
	ui.pet.sleeping=true;ui.refresh_stats()
	ui.toggle_sleep()
	check(not ui.pet.sleeping and w.expression_kind=="wake_up","waking has its own coordinated stretch")
	w.cancel_expression();w.walk_timer=90
	ui.pet.growth_seconds=Pet.GROWTH_THRESHOLDS[3];ui.refresh_stats()
	w.actor.position=Vector2(220,w.FLOOR_Y);w.actor.velocity=Vector2.ZERO;w.target_x=220
	w.manual_orders=2;w.order_cooldown=0
	w.walk_to(300)
	var destination:float=w.target_x
	check(w.stubborn_hold>0 and destination>250,"adolescent hesitation preserves requested location")
	await frames(34)
	check(w.stubborn_hold>0 and not w.expression_frame().is_empty() and is_equal_approx(w.target_x,destination) and sounds.count("huff")==1,"hesitation has gaze and timed huff without taking control")
	await frames(170)
	check(w.actor.position.x>240 and w.stubborn_hold==0,"Draco follows the original request after hesitation")
	ui.pet.needs[0]=8;ui.refresh_stats()
	w.target_x=w.actor.position.x;w.actor.velocity=Vector2.ZERO;w.active_move=false;w.walk_timer=100
	ui.voice_next=0;ui.update_mood()
	ui._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	check(not w.foreground and w.expression_kind=="" and w.refusal_left==0,"pause cancels pending emotional performance")
	ui._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	ui.queue_free();await process_frame
	clean()
	print("EMOTION TESTS: %d failures"%failures)
	quit(1 if failures else 0)
