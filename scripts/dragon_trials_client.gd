extends Node
# Private, ephemeral room codes. No account credentials, personal data,
# chat, client-supplied scores, or rewards travel through this protocol.
signal changed
signal game_started
signal snapshot_received(view:Dictionary)
const TRIALS_CONFIG:="encantics/trials_url"
var ws:=WebSocketPeer.new()
var endpoint:=""
var status:="idle"
var notice:=""
var room_code:=""
var mode:="mountain"
var slot:=0
var species:Array=[]
var is_host:=false
var view:Dictionary={}
var pending:Dictionary={}
var seq:=0
var timer:=0.0
var ping_timer:=0.0
var input_due:=0.0
var desired:=Vector2.ZERO
var action_pending:=""
# Medicao (teste/capacidade): bytes e pacotes trocados, RTT do ping.
var bytes_in:=0
var bytes_out:=0
var packets_in:=0
var snapshots_in:=0
var rtt_ms:=-1.0
func _ready()->void:
	endpoint=str(ProjectSettings.get_setting(TRIALS_CONFIG,"")).strip_edges()
	# Teste local sem recompilar: --trials-url=ws://127.0.0.1:8791 (apos --)
	# ou variavel ENCANTICS_TRIALS_URL. No Android nenhum dos dois existe e
	# vale so o project.godot. Nunca aponte ws:// publico: sem TLS, sem jogo.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--trials-url="):endpoint=arg.substr(13).strip_edges()
	var env_url:=OS.get_environment("ENCANTICS_TRIALS_URL").strip_edges()
	if env_url!="":endpoint=env_url
	set_process(false)
func is_loopback()->bool:return endpoint.begins_with("ws://127.0.0.1:") or endpoint.begins_with("ws://localhost:")
# ws:// sem TLS so em rede privada (teste no mesmo Wi-Fi, build de teste com
# o IP do PC no project.godot). IP/host publico sem TLS continua recusado.
func is_private_lan()->bool:
	if not endpoint.begins_with("ws://"):return false
	var host:=endpoint.substr(5).split(":")[0].split("/")[0]
	var parts:=host.split(".")
	if parts.size()!=4:return false
	for part in parts:
		if not part.is_valid_int() or int(part)<0 or int(part)>255:return false
	var a:=int(parts[0]);var b:=int(parts[1])
	return a==10 or (a==172 and b>=16 and b<=31) or (a==192 and b==168)
func configured()->bool:return (endpoint.begins_with("wss://") and endpoint.length()>8) or is_loopback() or is_private_lan()
func connect_room(which:String,spec:int,code:="",test_mode:=false,stage:=1)->bool:
	close_room()
	if not configured() and not (test_mode and (is_loopback() or is_private_lan())):
		notice="Servidor de arenas ainda não configurado.";status="offline";changed.emit();return false
	ws=WebSocketPeer.new();ws.inbound_buffer_size=262144;ws.outbound_buffer_size=8192
	pending={"op":"create","mode":which,"species":spec,"stage":clampi(stage,0,4)} if code=="" else {"op":"join","code":code.to_upper(),"species":spec,"stage":clampi(stage,0,4)}
	status="connecting";notice="Conectando à arena…";timer=0.0;seq=0;ping_timer=0.0
	if ws.connect_to_url(endpoint)!=OK:
		status="offline";notice="Não foi possível conectar.";changed.emit();return false
	set_process(true);changed.emit();return true
func _process(dt:float)->void:
	ws.poll();timer+=dt
	var state:=ws.get_ready_state()
	if state==WebSocketPeer.STATE_CLOSED or (status=="connecting" and timer>10.0):
		set_process(false);status="offline";notice="Conexão encerrada.";changed.emit();return
	if state!=WebSocketPeer.STATE_OPEN:return
	if not pending.is_empty():
		send(pending);pending.clear()
	ping_timer+=dt
	if ping_timer>=3.0:ping_timer=0;send({"op":"ping","t":Time.get_ticks_msec()})
	while ws.get_available_packet_count()>0:
		var packet:=ws.get_packet()
		bytes_in+=packet.size();packets_in+=1
		if packet.size()>180000:continue
		var msg=bytes_to_var(packet)
		if not msg is Dictionary:continue
		match str(msg.get("type","")):
			"lobby":
				room_code=str(msg.code);mode=str(msg.mode);slot=int(msg.slot);species=msg.species;is_host=bool(msg.host);status="lobby";notice="";changed.emit()
			"start":
				mode=str(msg.mode);slot=int(msg.slot);status="playing";notice="";game_started.emit()
			"snapshot":
				snapshots_in+=1
				if msg.view is Dictionary:view=msg.view;snapshot_received.emit(view)
			"pong":
				rtt_ms=float(Time.get_ticks_msec()-int(msg.get("t",Time.get_ticks_msec())))
			"error":
				notice=str(msg.get("message","Erro da sala"));status="error";changed.emit()
	if status=="playing":
		input_due-=dt
		if input_due<=0:
			input_due=.065;seq+=1
			send({"op":"input","seq":seq,"x":desired.x,"y":desired.y,"action":action_pending});action_pending=""
func send(m:Dictionary)->void:
	if ws.get_ready_state()==WebSocketPeer.STATE_OPEN:
		var text:=JSON.stringify(m);bytes_out+=text.to_utf8_buffer().size();ws.send_text(text)
func start_room()->void:
	if is_host and status=="lobby" and species.size()>=2:send({"op":"start"})
func input_action(direction:Vector2,action:="")->void:
	desired=direction.limit_length(1.0)
	if action!="":action_pending=action;input_due=0
func close_room()->void:
	if ws.get_ready_state()==WebSocketPeer.STATE_OPEN:send({"op":"leave"});ws.close(1000,"leave")
	set_process(false);status="idle";view={};room_code="";notice="";species=[];pending={};is_host=false;desired=Vector2.ZERO;action_pending=""
