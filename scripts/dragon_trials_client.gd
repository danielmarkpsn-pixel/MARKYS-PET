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
func _ready()->void:
	endpoint=str(ProjectSettings.get_setting(TRIALS_CONFIG,"")).strip_edges()
	set_process(false)
func configured()->bool:return endpoint.begins_with("wss://") and endpoint.length()>8
func connect_room(which:String,spec:int,code:="",test_mode:=false,stage:=1)->bool:
	close_room()
	if not configured() and not (test_mode and endpoint.begins_with("ws://127.0.0.1:")):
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
	if ping_timer>=3.0:ping_timer=0;send({"op":"ping"})
	while ws.get_available_packet_count()>0:
		var packet:=ws.get_packet()
		if packet.size()>180000:continue
		var msg=bytes_to_var(packet)
		if not msg is Dictionary:continue
		match str(msg.get("type","")):
			"lobby":
				room_code=str(msg.code);mode=str(msg.mode);slot=int(msg.slot);species=msg.species;is_host=bool(msg.host);status="lobby";notice="";changed.emit()
			"start":
				mode=str(msg.mode);slot=int(msg.slot);status="playing";notice="";game_started.emit()
			"snapshot":
				if msg.view is Dictionary:view=msg.view;snapshot_received.emit(view)
			"error":
				notice=str(msg.get("message","Erro da sala"));status="error";changed.emit()
	if status=="playing":
		input_due-=dt
		if input_due<=0:
			input_due=.065;seq+=1
			send({"op":"input","seq":seq,"x":desired.x,"y":desired.y,"action":action_pending});action_pending=""
func send(m:Dictionary)->void:
	if ws.get_ready_state()==WebSocketPeer.STATE_OPEN:ws.send_text(JSON.stringify(m))
func start_room()->void:
	if is_host and status=="lobby" and species.size()>=2:send({"op":"start"})
func input_action(direction:Vector2,action:="")->void:
	desired=direction.limit_length(1.0)
	if action!="":action_pending=action;input_due=0
func close_room()->void:
	if ws.get_ready_state()==WebSocketPeer.STATE_OPEN:send({"op":"leave"});ws.close(1000,"leave")
	set_process(false);status="idle";view={};room_code="";notice="";species=[];pending={};is_host=false;desired=Vector2.ZERO;action_pending=""
