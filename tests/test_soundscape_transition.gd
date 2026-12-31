extends SceneTree
const Scene=preload("res://main.tscn")
const Soundscape=preload("res://scripts/soundscape.gd")
const SoundBank=preload("res://scripts/sound_bank.gd")
var failures:=0
func _initialize()->void: call_deferred("run")
func check(ok:bool,description:String)->void:
	if ok: print("PASS: "+description)
	else: failures+=1;printerr("FAIL: "+description)
func wait_for(seconds:float)->void:
	await create_timer(seconds).timeout
	await process_frame
func run()->void:
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_v45_test.json"
	ui.preferences_path="user://encantics_v45_preferences.cfg"
	ui.motion_path="user://encantics_v45_motion.cfg"
	for p in [ui.pet.save_path,ui.pet.save_path+".bak",ui.pet.save_path+".egg",ui.preferences_path,ui.motion_path]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	root.add_child(ui)
	await process_frame
	ui.motion_focused=true
	ui.pet.start(1,"Maré",ui.now())
	ui.pet.needs=[95.,95.,95.,85.,100.,70.]
	ui.pet.sound=true
	ui.screen="house";ui.room=0;ui.redraw()
	check(ui.soundscape.desired=="home","home selects original track")
	for key in Soundscape.TRACKS:
		var track=Soundscape.TRACKS[key]
		check(track is AudioStreamOggVorbis and track.loop and track.get_length()>25,"looping Ogg soundtrack: "+key)
	for bus in ["Music","Effects","Creature"]:
		check(AudioServer.get_bus_index(bus)>=0,"separate audio bus: "+bus)
	var changes:int=ui.soundscape.changes
	ui.redraw()
	check(ui.soundscape.changes==changes and not ui.portal_busy,"same-screen redraw neither restarts music nor animates a location transition")
	check(ui.is_location_change("house",0,"house",1) and ui.is_location_change("house",3,"plaza",3) and not ui.is_location_change("garden",3,"garden",3),"crossfade limited to real geographic changes")
	ui.do_room_transition(1)
	check(ui.room==1 and ui.soundscape.changes==changes,"new room does not restart music")
	if DisplayServer.get_name()!="headless":
		check(ui.portal_busy and is_instance_valid(ui.outgoing_content) and is_instance_valid(ui.portal_overlay),"retained whole previous scene and touch shield")
		await wait_for(.5)
		check(not ui.portal_busy and not is_instance_valid(ui.outgoing_content) and not is_instance_valid(ui.portal_overlay),"transition releases previous scene and shield")
		check(ui.art.world.actor.position.x>ui.art.world.room_margin,"Draco walks inward after arrival")
	ui.screen="plaza";ui.redraw()
	check(ui.soundscape.desired=="home" and ui.soundscape.changes==changes,"plaza preserves soundtrack position")
	await wait_for(.42)
	ui.screen="arcade_menu";ui.redraw()
	check(ui.soundscape.desired=="arcade","arcade uses separate track")
	await wait_for(.42)
	ui.screen="house";ui.room=0;ui.pet.sleeping=true;ui.redraw()
	check(ui.soundscape.desired=="night","bedtime uses quieter night soundtrack")
	await wait_for(.42)
	ui.screen="echo";ui.redraw()
	check(ui.soundscape.desired=="" and ui.soundscape.active_deck==-1,"microphone room instantly silences music")
	for deck in ui.soundscape.decks: check(not deck.playing,"microphone scene has no active music deck")
	ui.screen="settings";ui.redraw()
	ui.toggle_music()
	check(not ui.music_enabled and ui.soundscape.desired=="","music can be muted independently")
	ui.load_music_preference()
	check(not ui.music_enabled and ui.pet.sound,"music preference persists without muting effects")
	ui.toggle_music()
	check(ui.soundscape.desired=="night","reenabling music restores context")
	ui._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	check(ui.soundscape.desired=="","backgrounding immediately silences music")
	var rng:=RandomNumberGenerator.new();rng.seed=45
	var bank=SoundBank.new()
	var count:=0
	for kind in SoundBank.VARIANTS:
		var last:AudioStream=null
		var pool:Array=SoundBank.VARIANTS[kind]
		count+=pool.size()
		for i in range(14):
			var clip:AudioStream=bank.choose(kind,null,rng)
			if clip==null or clip.get_length()<=0 or (pool.size()>1 and clip==last):
				check(false,"invalid or consecutively repeated sample: "+kind)
			last=clip
	check(count>=20,"independent variation pools cover at least 20 samples")
	ui.release_presentation_audio()
	await create_timer(.35).timeout
	root.remove_child(ui);ui.queue_free();ui=null;await process_frame
	await create_timer(.25).timeout;await process_frame
	print("SOUNDSCAPE AND LOCATION TESTS: %d failures"%failures)
	quit(1 if failures else 0)
