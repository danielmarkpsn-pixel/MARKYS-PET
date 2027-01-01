extends SceneTree
const DSP=preload("res://scripts/echo_dsp.gd")
const Session=preload("res://scripts/echo_session.gd")
const Scene=preload("res://main.tscn")
const RATE:=24000
var failures:=0
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else: failures+=1; printerr("FAIL: "+msg)
func _initialize()->void: call_deferred("run")

func fixture(rate:int,seconds:float=1.0)->PackedFloat32Array:
	var samples:=PackedFloat32Array()
	samples.resize(int(seconds*rate))
	for i in range(samples.size()):
		var t:=float(i)/rate
		var env:=minf(1.0,minf(t*18,(seconds-t)*18))
		# Original voiced fixture with three harmonics and a changing amplitude.
		samples[i]=env*(.30+.09*sin(TAU*3*t))*(.75*sin(TAU*(185*t+20*t*t))+.16*sin(TAU*413*t)+.07*sin(TAU*580*t))
	return samples

func stereo(samples:PackedFloat32Array)->PackedVector2Array:
	var frames:=PackedVector2Array()
	frames.resize(samples.size())
	for i in range(samples.size()): frames[i]=Vector2(samples[i],samples[i])
	return frames

func run()->void:
	var sound:=fixture(RATE)
	var hashes:Dictionary={}
	for species in range(6):
		for style in DSP.STYLES:
			var clip:=DSP.render(sound,RATE,species,1,style)
			var valid:=clip!=null and clip.mix_rate==DSP.RATE and clip.format==AudioStreamWAV.FORMAT_16_BITS and not clip.stereo
			check(valid,"element %d style %s produces mono 24kHz PCM" % [species,style])
			if not valid: continue
			var peak:=0
			var nonzero:=0
			var data:=clip.data
			for i in range(0,data.size(),2):
				var v:=absi(data.decode_s16(i))
				peak=maxi(peak,v)
				if v>0: nonzero+=1
			check(peak>1000 and peak<=roundi(.88*32767) and nonzero>data.size()/5 and data.decode_s16(0)==0 and data.decode_s16(data.size()-2)==0,"element %d style %s has audible bounded signal and fades" % [species,style])
			hashes[hash(data)]=true
		var baby:=DSP.render(sound,RATE,species,0)
		var adult:=DSP.render(sound,RATE,species,4)
		check(baby!=null and adult!=null and baby.data!=adult.data and baby.get_length()<adult.get_length(),"element %d vocal age changes tone and duration" % species)
	check(hashes.size()==18,"all eighteen element/style outputs are distinct")
	var silence:=PackedFloat32Array()
	silence.resize(RATE)
	check(DSP.render(silence,RATE,0,1)==null,"silence and denied microphone input are rejected")
	silence.fill(.1)
	check(DSP.render(silence,RATE,0,1)==null,"constant DC input is rejected")
	check(DSP.render(sound,0,0,1)==null and DSP.render(sound,RATE,0,1,"bad")==null,"invalid rates and styles rejected")
	var short:=sound.slice(0,int(RATE*.08))
	check(DSP.render(short,RATE,0,1)==null,"too-short capture rejected")
	var long:=fixture(8000,32)
	long[30]=NAN
	var limited:=DSP.render(long,8000,5,4,"draco")
	check(limited!=null and limited.get_length()>30 and limited.get_length()<=60 and limited.data.size()<=60*DSP.RATE*2,"long input and invalid samples are bounded")
	var session=Session.new()
	root.add_child(session)
	session.enter(3,1)
	check(session.enabled and not session.input_active and session.source.is_empty() and session.begin()==false,"headless mode never accesses microphone")
	session.state="recording"
	session.rate=RATE
	session.accept_frames(stereo(sound))
	check(session.source.size()==sound.size() and is_equal_approx(session.recorded_seconds,1.0) and session.level>0,"capture accepts real stereo PCM and measures level")
	check(session.finish_recording(false) and session.clip!=null and session.state=="ready" and not session.input_active,"finishing creates local replay without live mic")
	var base:PackedByteArray=session.clip.data.duplicate()
	check(session.select_style("robot") and session.clip.data!=base and session.source.size()==sound.size(),"changing voice regenerates clip from temporary PCM")
	session.clear(true)
	check(session.enabled and session.source.is_empty() and session.clip==null and session.player.stream==null and not session.input_active,"erase destroys all session references and stops input")
	session.state="permission"
	session.permission_wait=true
	session.suspend()
	check(session.state=="permission" and not session.input_active,"permission dialog focus loss never opens input")
	session._permission_result(Session.MIC_PERMISSION,true)
	check(session.state=="idle" and not session.input_active and session.source.is_empty(),"permission grant never starts recording automatically")
	session.state="permission"
	session.permission_wait=true
	session._permission_result(Session.MIC_PERMISSION,false)
	check(session.state=="idle" and not session.input_active,"permission denial leaves all recording off")
	session.rate=RATE
	session.state="recording"
	session.accept_frames(stereo(fixture(RATE,31)))
	check(session.source.size()==RATE*30 and session.recorded_seconds==30,"capture cannot exceed thirty seconds")
	session.clear()
	session.queue_free()
	await process_frame
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_echo_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	root.add_child(ui)
	ui.parent_unlocked=true
	await process_frame
	ui.pet.start(2,"Broto",ui.now())
	ui.room=4
	ui.redraw()
	ui.open_echo()
	check(ui.screen=="echo" and ui.echo_session.enabled and ui.echo_styles.size()==3 and not ui.echo_session.input_active,"voice activity is accessible with three styles but no automatic mic")
	ui.pet.sound=false
	ui.refresh_echo()
	ui.echo_record()
	check(ui.pet.sound and ui.echo_session.state=="idle" and not ui.echo_session.input_active,"muted audio requires explicit enable, not automatic recording")
	var joy:float=ui.pet.needs[3]
	var coins:int=ui.pet.coins
	var age:float=ui.pet.growth_seconds
	ui.echo_session.state="recording"
	ui.echo_session.rate=RATE
	ui.echo_session.accept_frames(stereo(sound))
	ui.echo_session.finish_recording(false)
	check(ui.pet.needs[3]>joy and ui.pet.coins==coins and ui.pet.growth_seconds==age,"successful recreation improves joy without money or age inflation")
	check(ui.echo_replay_button.disabled==false and ui.echo_record_button.text=="Gravar outra fala","recorded clip updates replay and record buttons")
	var after:float=ui.pet.needs[3]
	ui.echo_style("fairy")
	check(ui.pet.needs[3]==after and ui.echo_session.style=="fairy","voice variation does not grant duplicate joy")
	ui._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(ui.echo_session.clip==null and ui.echo_session.source.is_empty() and not ui.echo_session.input_active,"focus loss deletes audio and stops microphone")
	ui.echo_session.state="recording"
	ui.echo_session.rate=RATE
	ui.echo_session.accept_frames(stereo(sound))
	ui.echo_session.finish_recording(false)
	check(ui.pet.needs[3]==after,"short repeat recordings do not farm care")
	ui.home()
	check(ui.screen=="house" and not ui.echo_session.enabled and ui.echo_session.clip==null and ui.echo_session.source.is_empty(),"leaving activity clears all audio")
	ui.pet.save()
	var saved:=FileAccess.get_file_as_string(ui.pet.save_path)
	check(not saved.contains("echo_session") and not saved.contains("recorded_seconds") and not saved.contains("speaker_pcm"),"save contains gameplay only, not private audio")
	ui.pet.sleeping=true
	ui.parent_unlocked=true
	ui.open_echo()
	check(ui.screen=="echo" and ui.echo_session.enabled and ui.pet.sleeping,"voice recreation stays available without waking the pet")
	var path:String=ui.pet.save_path
	root.remove_child(ui);ui.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path+".bak"))
	print("ECHO TESTS: %d failures" % failures)
	quit(1 if failures else 0)
