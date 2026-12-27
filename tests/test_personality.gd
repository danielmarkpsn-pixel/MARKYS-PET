extends SceneTree
const P=preload("res://scripts/draco_personality.gd")
const Pet=preload("res://scripts/pet_state.gd")
const Voice=preload("res://scripts/draco_voice.gd")
const Scene=preload("res://main.tscn")
var failures:=0
func _initialize()->void: call_deferred("run")
func check(ok:bool,message:String)->void:
	if ok: print("PASS: "+message)
	else: failures+=1; printerr("FAIL: "+message)
func frames(count:int)->void:
	for i in range(count): await physics_frame
	await process_frame
func valid_pose(pose:Dictionary)->bool:
	var v:Vector2=pose.scale
	return is_finite(pose.bob) and is_finite(pose.tilt) and absf(pose.bob)<=23 and absf(pose.tilt)<=.16 and v.x>=.85 and v.x<=1.16 and v.y>=.85 and v.y<=1.16
func run()->void:
	var motions:Dictionary={}
	var voice_hashes:Dictionary={}
	var p=Pet.new()
	p.child_mode=false
	for spec in range(6):
		var profile:=P.profile(spec)
		motions[profile.motion]=true
		check(P.stage_hint(spec,0)!=P.stage_hint(spec,4),"element %d has different personal descriptions at birth and adulthood" % spec)
		check(P.idle_seconds(spec,4,40,0,.5)>P.idle_seconds(spec,1,40,0,.5) and P.chase_seconds(spec,4)<P.chase_seconds(spec,1),"element %d adult moves and chases less than child" % spec)
		check(P.attention_seconds(spec,4,50)>P.attention_seconds(spec,1,50) and P.attention_seconds(spec,1,80)<P.attention_seconds(spec,1,0) and P.hesitation(spec,80)<P.hesitation(spec,0),"element %d age and trust alter attention and adolescent hesitation" % spec)
		for stage in range(5):
			for i in range(5):
				var u:=i/4.0
				check(valid_pose(P.gait_pose(spec,stage,u*2)) and valid_pose(P.reaction_pose(spec,stage,profile.motion,u,60)),"element %d stage %d bounded gait and signature at %.2f" % [spec,stage,u])
			for kind in ["food","bath","cuddle","tickle","play","magic","health","wake"]:
				check(valid_pose(P.reaction_pose(spec,stage,kind,.4,85)),"element %d stage %d bounded %s pose" % [spec,stage,kind])
			var sample:=Voice.voice("laugh",spec,stage,0)
			var variant:=Voice.voice("laugh",spec,stage,2)
			check(sample.data!=variant.data and sample.get_length()>.25 and sample.get_length()<2 and sample.data.decode_s16(0)==0 and sample.data.decode_s16(sample.data.size()-2)==0,"element %d stage %d distinct bounded vocal variant" % [spec,stage])
			voice_hashes[hash(sample.data)]=true
		for kind in ["food","dirty","tired","sick","attention","adult_attention","tickle","bath","magic","eat","ball","stubborn","sleep","wake","shy","bond","health","favorite","disliked"]:
			check(not P.text(kind,spec).is_empty(),"element %d personalized %s phrase" % [spec,kind])
		check(Voice.voice("note_0",spec,1,0).data==Voice.voice("note_0",spec,1,2).data,"element %d rhythm game notes unchanged across vocal variants" % spec)
		p.start(spec,"Vida",100)
		var at:=100.0
		var survived:=true
		# Representative 200-hour care cycle, without accelerated stage thresholds,
		# artificial coin grants or direct stat resets.
		for hour in range(200):
			if p.needs[0]<55:
				p.care(0,22 if p.food_cost()>0 else 16,p.food_cost())
			if p.needs[1]<55: p.care(1,32,0)
			if p.needs[4]<75: p.care(4,25 if p.potion_cost()>0 else 18,p.potion_cost())
			p.sleeping=p.needs[2]<45
			if hour%4==0 and p.can_play(): p.reward_game(10,p.profile().favorite,20)
			at+=3600
			p.advance(at)
			p.grow_active(3600)
			if not p.born or p.needs[4]<25 or p.coins<0: survived=false; break
		check(survived and p.ready_to_depart() and p.growth_seconds==Pet.DEPARTURE_SECONDS and p.depart_active() and p.pending_legacy.species!=spec,"element %d cared-for 200h life completes with different inherited egg" % spec)
	check(motions.size()==6 and voice_hashes.size()==30,"six distinctive signatures and thirty species/age vocal timbres")
	check(Voice.cache.size()<=96,"voice cache bounded for mobile")
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_personality_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.add_child(ui)
	ui.pet.child_mode=false
	var distances:Array[float]=[]
	for spec in range(6):
		ui.pet.start(spec,"Draco",ui.now())
		ui.room=int(P.profile(spec).room)
		ui.screen="house"
		ui.emotion_until=0
		ui.attention_elapsed=0
		ui.redraw()
		await frames(3)
		var w=ui.art.world
		w.rng.seed=100+spec
		check(w.species==spec and w.element_profile.motion==P.profile(spec).motion,"element %d actual world receives personal movement profile" % spec)
		var before:Dictionary=ui.pet.snapshot()
		var wallet:int=ui.pet.coins
		w.idle_count=0
		w.choose_idle()
		check(w.gesture_kind==P.profile(spec).motion and w.gesture_left>0 and ui.pet.coins==wallet and ui.pet.xp==before.xp and ui.pet.needs==before.needs,"element %d spontaneous gesture has no economy or care reward" % spec)
		w.gesture_left=w.gesture_duration*.51
		check(valid_pose(ui.art.performance_pose()),"element %d live art consumes distinct gesture pose" % spec)
		w.pointer_down(Vector2(345,180))
		w.pointer_up(Vector2(345,180))
		check(w.gesture_kind=="" and is_equal_approx(w.target_x,w.clamp_destination(345.0)),"element %d player input interrupts autonomous gesture" % spec)
		var start_x:float=w.actor.position.x
		await frames(24)
		distances.append(w.actor.position.x-start_x)
		check(w.actor.position.x>start_x+15 and w.actor.position.x<=365,"element %d real walking advances safely" % spec)
		for stage in range(5):
			ui.pet.growth_seconds=Pet.GROWTH_THRESHOLDS[stage]
			ui.refresh_stats()
			ui.art.mood="cry"
			w.moving=false
			var form:Dictionary=ui.art.form_sprite()
			var selection:Dictionary=ui.art.sprite_selection()
			if stage!=1: check(selection.tex==form.tex and selection.region==form.region,"element %d stage %d keeps own silhouette even when crying" % [spec,stage])
			w.resting=true
			selection=ui.art.sprite_selection()
			if stage==1: check(selection.source=="sleep","element %d filhote uses its actual sleep frame" % spec)
			else: check(selection.source=="sleep" and selection.tex!=ui.art.sleep_atlas,"element %d stage %d uses its own sleep frame" % [spec,stage])
			w.resting=false
		ui.pet.needs[2]=7
		ui.refresh_stats()
		w.interrupt_gesture()
		w.choose_idle()
		check(not w.idle_allowed and w.gesture_kind=="","element %d exhausted Draco cannot initiate play gestures" % spec)
		ui.pet.needs=[80.0,80.0,80.0,75.0,100.0,60.0]
		ui.pet.condition="healthy"
		ui.pet.bond=85
		ui.refresh_stats()
		w.target_x=w.actor.position.x
		w.actor.velocity=Vector2.ZERO
		w.idle_count=0
		w.choose_idle()
		check(w.bond==85 and w.temperament_stage==4,"element %d live actor follows actual age and trust" % spec)
		ui.cuddle_ready=0
		ui.cuddle()
		check(ui.status==P.text("bond",spec),"element %d trusted companion reacts with personalized bond phrase" % spec)
		ui.pet.needs[0]=5
		ui.refresh_stats()
		check(ui.display_mood()=="cry" and ui.mood_phrase("cry")==P.text("food",spec),"element %d urgent hunger supersedes positive reaction" % spec)
		ui.pet.needs[0]=80
		ui.refresh_stats()
		var paused_position:Vector2=w.actor.position
		w.walk_to(90)
		ui._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		await frames(7)
		check(not w.foreground and w.gesture_kind=="" and not w.pressed and w.prop.freeze and w.actor.position.distance_to(paused_position)<.1,"element %d pause cancels gesturing and freezes actual room physics" % spec)
		ui._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
		check(w.foreground and w.is_physics_processing(),"element %d room restores safely on resume" % spec)
	ui.pet.start(3,"Ar",ui.now())
	ui.pet.growth_seconds=Pet.GROWTH_THRESHOLDS[4]
	ui.pet.sleeping=true
	ui.room=0
	ui.status=""
	ui.redraw()
	var bed=ui.art.world
	bed.rest_progress=1.0
	bed.resting=true
	var wings:Dictionary=ui.art.sprite_selection()
	var region:Rect2=wings.region
	var half_width:float=float(wings.height)*region.size.x/region.size.y*ui.art.growth_scale()*bed.visual_scale()*.5*1.04
	check(bed.visual_feet().x-half_width>8 and bed.visual_feet().x+half_width<432,"wide adult wings fit into bed scene without clipping")
	check(ui.status_label.text==P.text("sleep",3),"sleeping visitor receives correct personalized room hint")
	# Actual motion is not merely a visual label. At the same age and energy
	# air/fire travel farther in 24 frames than reserved shadow/leaf.
	check(distances[3]>distances[5]+10 and distances[0]>distances[2]+10,"species have measurably distinct physical movement")
	var path:String=ui.pet.save_path
	root.remove_child(ui); ui.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path+".bak"))
	print("PERSONALITY TESTS: %d failures" % failures)
	quit(1 if failures else 0)
