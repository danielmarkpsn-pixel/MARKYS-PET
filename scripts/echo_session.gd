extends Node
# Godot 4.8 direct input API, no microphone monitoring, no file writes.
const DSP=preload("res://scripts/echo_dsp.gd")
const MIC_PERMISSION:="android.permission.RECORD_AUDIO"
signal changed
signal clip_ready
var state:="idle"
var message:="Toque em gravar e diga algo divertido!"
var style:="draco"
var source:=PackedFloat32Array()
var rate:=0
var species:=0
var stage:=0
var recording_started:=0
var input_active:=false
var level:=0.0
var recorded_seconds:=0.0
var clip:AudioStreamWAV
var player:AudioStreamPlayer
var permission_wait:=false
var enabled:=false
# The permission dialog may pause Android's activity and restart its audio driver.
# This handoff holds no recording and expires; it is not a background mic grant.
const PERMISSION_TIMEOUT_MS:=90000
const AUDIO_SETTLE_MS:=450
const OPEN_ATTEMPTS:=3
var permission_started:=-1
var permission_settle_until:=-1
var permission_suspended:=false
var permission_resume_by:=-1
var opening_attempts:=0
var opening_next:=0
var opening_probe_until:=0
var opening_stream:=false

# Small native boundary, overridden by a fake device in automated tests.
func clock_ms()->int: return Time.get_ticks_msec()
func mic_available()->bool: return DisplayServer.get_name()!="headless" and AudioServer.get_driver_name()!="Dummy"
func android_mic()->bool: return OS.get_name()=="Android"
func mic_granted()->bool: return MIC_PERMISSION in OS.get_granted_permissions()
func request_mic()->bool: return OS.request_permission(MIC_PERMISSION)
func activate_mic(value:bool)->int: return AudioServer.set_input_device_active(value)
func mic_rate()->int: return roundi(AudioServer.get_input_mix_rate())
func mic_frames()->int: return AudioServer.get_input_frames_available()
func read_mic(count:int)->PackedVector2Array: return AudioServer.get_input_frames(count)

func permission_handoff()->bool:
	if not enabled or input_active: return false
	var now:=clock_ms()
	return permission_started>=0 and now-permission_started<=PERMISSION_TIMEOUT_MS and (permission_wait or permission_suspended or now<=permission_settle_until)

func resume_permission()->void:
	if not permission_handoff(): return
	permission_suspended=false
	if permission_wait:
		permission_resume_by=clock_ms()+1800
		if android_mic() and mic_granted(): _permission_result(MIC_PERMISSION,true)
	else:
		permission_settle_until=clock_ms()+AUDIO_SETTLE_MS


func _ready()->void:
	player=AudioStreamPlayer.new()
	player.volume_db=-7
	add_child(player)
	player.finished.connect(_play_finished)
	if get_tree().has_signal("on_request_permissions_result"):
		get_tree().on_request_permissions_result.connect(_permission_result)

func enter(which:int,age:int)->void:
	clear()
	enabled=true
	species=clampi(which,0,5)
	stage=clampi(age,0,4)
	style="draco"
	message="Toque em gravar e diga algo divertido!"
	changed.emit()

func _permission_result(permission:String,granted:bool)->void:
	if permission!=MIC_PERMISSION or not permission_wait: return
	permission_wait=false
	permission_resume_by=-1
	if not enabled: return
	state="idle"
	permission_settle_until=clock_ms()+AUDIO_SETTLE_MS
	message="Microfone liberado! Toque em gravar." if granted else "Microfone negado. Libere-o nos ajustes se quiser."
	changed.emit()

func begin()->bool:
	if not enabled or state in ["recording","playing","permission","opening"] or not is_instance_valid(player) or permission_suspended: return false
	var settle:=permission_settle_until
	clear(true)
	if not mic_available():
		message="Microfone indisponível neste dispositivo."
		changed.emit()
		return false
	if android_mic() and not mic_granted():
		permission_started=clock_ms()
		permission_wait=true
		state="permission"
		message="Permita o microfone para gravar."
		changed.emit()
		# true means ALREADY granted, not that the new request finished.
		# Never start recording in the permission callback or in this branch.
		if request_mic(): _permission_result(MIC_PERMISSION,true)
		return false
	# This is a NEW explicit record gesture. A driver can take a moment to
	# reinitialise after permission, so probe/retry rather than require restart.
	state="opening"
	opening_attempts=0
	opening_next=maxi(clock_ms(),settle)
	opening_stream=false
	message="Preparando o microfone..."
	changed.emit()
	return true

func retry_opening()->void:
	stop_input()
	opening_stream=false
	if opening_attempts>=OPEN_ATTEMPTS:
		state="idle"
		message="Não consegui iniciar o microfone. Tente gravar novamente."
		changed.emit()
		return
	opening_next=clock_ms()+250*opening_attempts
	message="Reconectando o microfone..."
	changed.emit()

func step_opening()->void:
	if not enabled or state!="opening": return
	var now:=clock_ms()
	if android_mic() and not mic_granted():
		stop_input()
		state="idle"
		message="O microfone precisa de permissão. Toque em gravar."
		changed.emit()
		return
	if not opening_stream and now>=opening_next:
		opening_attempts+=1
		# Reset the inactive stream after an Android driver/permission change.
		activate_mic(false)
		var err:=activate_mic(true)
		if err!=OK:
			retry_opening()
			return
		input_active=true
		rate=mic_rate()
		if rate<8000 or rate>192000:
			retry_opening()
			return
		opening_stream=true
		opening_probe_until=now+1000
	if not opening_stream: return
	# Do not announce recording until the backend actually produces samples.
	var pending:=mic_frames()
	if pending>0:
		var frames:=read_mic(mini(pending,4096))
		if not frames.is_empty():
			source=PackedFloat32Array()
			recorded_seconds=0
			level=0
			recording_started=now
			state="recording"
			opening_stream=false
			message="Estou ouvindo! Até 30 segundos."
			accept_frames(frames)
			changed.emit()
			return
	if now>=opening_probe_until: retry_opening()

func stop_input()->void:
	if input_active:
		activate_mic(false)
		input_active=false
		# After stopping the driver, discard the short native input buffer.
		var pending:=mic_frames()
		if pending>0: read_mic(pending)

func accept_frames(frames:PackedVector2Array)->void:
	if rate<=0: return
	var remaining:=maxi(0,int(rate*DSP.MAX_SECONDS)-source.size())
	var count:=mini(frames.size(),remaining)
	if count<=0: return
	var start:=source.size()
	source.resize(start+count)
	var squares:=0.0
	for i in range(count):
		var pair:=frames[i]
		var x:=clampf((pair.x+pair.y)*.5,-1,1)
		if not is_finite(x): x=0
		source[start+i]=x
		squares+=x*x
	level=clampf(sqrt(squares/maxi(1,count))*4,0,1)
	recorded_seconds=float(source.size())/rate

func drain_input()->void:
	if not input_active: return
	var available:=mic_frames()
	if available>0:
		# Drain the complete bounded backlog even on slower devices.
		for i in range(8):
			available=mic_frames()
			if available<=0 or source.size()>=int(rate*DSP.MAX_SECONDS): break
			var chunk:=read_mic(mini(available,8192))
			if chunk.is_empty(): break
			accept_frames(chunk)

func _process(_delta:float)->void:
	if not enabled or permission_suspended: return
	if state=="permission" and permission_wait:
		if android_mic() and permission_resume_by>=0 and mic_granted(): _permission_result(MIC_PERMISSION,true)
		elif (permission_resume_by>=0 and clock_ms()>=permission_resume_by) or (permission_started>=0 and clock_ms()-permission_started>PERMISSION_TIMEOUT_MS):
			_permission_result(MIC_PERMISSION,false)
		return
	if state=="opening":
		step_opening()
		return
	if state!="recording": return
	drain_input()
	if recorded_seconds>=DSP.MAX_SECONDS or clock_ms()-recording_started>=int(DSP.MAX_SECONDS*1000):
		finish_recording()

func finish_recording(autoplay:bool=true)->bool:
	if state!="recording": return false
	drain_input()
	stop_input()
	clip=DSP.render(source,rate,species,stage,style)
	level=0
	if clip==null:
		source=PackedFloat32Array()
		recorded_seconds=0
		rate=0
		state="idle"
		message="Não ouvi uma voz. Fale mais perto e tente de novo."
		changed.emit()
		return false
	state="ready"
	message="Eco pronto! Experimente as outras vozes."
	clip_ready.emit()
	changed.emit()
	if autoplay: play()
	return true

func select_style(key:String)->bool:
	if not enabled or not key in DSP.STYLES or state in ["recording","permission","opening"]: return false
	if state=="playing": stop_play()
	style=key
	if not source.is_empty():
		clip=DSP.render(source,rate,species,stage,style)
		state="ready" if clip!=null else "idle"
		if clip==null:
			source=PackedFloat32Array()
			rate=0
			recorded_seconds=0
		message="Voz modificada! Toque para ouvir." if clip!=null else "Grave uma nova fala."
	changed.emit()
	return true

func play()->bool:
	if not enabled or state!="ready" or clip==null or not is_instance_valid(player): return false
	if DisplayServer.get_name()=="headless" or AudioServer.get_driver_name()=="Dummy":
		message="Eco pronto. Áudio indisponível neste ambiente."
		changed.emit()
		return false
	player.stream=clip
	player.play()
	state="playing"
	message="Olha só como eu falo!"
	changed.emit()
	return true

func playback_level()->float:
	if state=="playing" and is_instance_valid(player): return DSP.level_at(clip,player.get_playback_position())
	return level if state=="recording" else 0.0

func stop_play()->void:
	if is_instance_valid(player):
		player.stop()
		player.stream=null
	if state=="playing":
		state="ready"
		message="Eco pronto! Você pode ouvir novamente."
		changed.emit()

func _play_finished()->void:
	if state=="playing": stop_play()

func suspend(preserve_permission:bool=true)->void:
	# Only a bounded system handoff can survive suspension. Real pauses,
	# opening/recording/playing and stale grants erase every sample.
	if preserve_permission and (permission_handoff() or (state=="permission" and permission_wait and permission_started<0)):
		stop_input()
		permission_suspended=true
		return
	clear(true)

func clear(keep_enabled:bool=false)->void:
	stop_input()
	if is_instance_valid(player):
		player.stop()
		player.stream=null
	source=PackedFloat32Array()
	clip=null
	rate=0
	level=0
	recorded_seconds=0
	permission_wait=false
	permission_started=-1
	permission_settle_until=-1
	permission_suspended=false
	permission_resume_by=-1
	opening_attempts=0
	opening_next=0
	opening_probe_until=0
	opening_stream=false
	state="idle"
	if not keep_enabled: enabled=false
	message="Gravação apagada. Toque em gravar."
	changed.emit()

func _exit_tree()->void:
	stop_input()
	source=PackedFloat32Array()
	clip=null
