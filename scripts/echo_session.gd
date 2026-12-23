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
	if not enabled: return
	state="idle"
	message="Permissão liberada. Toque em gravar." if granted else "Microfone negado. Libere-o nos ajustes se quiser."
	changed.emit()

func begin()->bool:
	if not enabled or state in ["recording","playing","permission"] or not is_instance_valid(player): return false
	clear(true)
	if DisplayServer.get_name()=="headless" or AudioServer.get_driver_name()=="Dummy":
		message="Microfone indisponível neste dispositivo."
		changed.emit()
		return false
	# A pending system permission never starts recording automatically.
	if OS.get_name()=="Android" and MIC_PERMISSION not in OS.get_granted_permissions():
		permission_wait=true
		state="permission"
		message="Permita o microfone para gravar."
		changed.emit()
		if not OS.request_permission(MIC_PERMISSION): return false
		permission_wait=false
		state="idle"
	var err:=AudioServer.set_input_device_active(true)
	if err!=OK:
		AudioServer.set_input_device_active(false)
		message="Não consegui abrir o microfone. Confira as permissões."
		changed.emit()
		return false
	input_active=true
	rate=roundi(AudioServer.get_input_mix_rate())
	if rate<8000 or rate>192000:
		stop_input()
		message="Microfone incompatível."
		changed.emit()
		return false
	# Discard anything left in the engine's short input buffer before collecting.
	var pending:=AudioServer.get_input_frames_available()
	if pending>0: AudioServer.get_input_frames(pending)
	source=PackedFloat32Array()
	recorded_seconds=0
	level=0
	recording_started=Time.get_ticks_msec()
	state="recording"
	message="Estou ouvindo! Fale agora..."
	changed.emit()
	return true

func stop_input()->void:
	if input_active:
		AudioServer.set_input_device_active(false)
		input_active=false
		var pending:=AudioServer.get_input_frames_available()
		if pending>0: AudioServer.get_input_frames(pending)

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
	var available:=AudioServer.get_input_frames_available()
	if available>0:
		accept_frames(AudioServer.get_input_frames(available))

func _process(_delta:float)->void:
	if state!="recording": return
	drain_input()
	if recorded_seconds>=DSP.MAX_SECONDS or Time.get_ticks_msec()-recording_started>=int(DSP.MAX_SECONDS*1000):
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
	if not enabled or not key in DSP.STYLES or state in ["recording","permission"]: return false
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

func suspend()->void:
	# A system permission dialog may temporarily remove focus. There is no audio
	# in this state, so wait for the OS response without starting capture.
	if state=="permission" and permission_wait:
		stop_input()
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
	state="idle"
	if not keep_enabled: enabled=false
	message="Gravação apagada. Toque em gravar."
	changed.emit()

func _exit_tree()->void:
	stop_input()
	source=PackedFloat32Array()
	clip=null
