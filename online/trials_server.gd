extends SceneTree
# Dedicated authoritative room server. Default bind is loopback; publish
# only through TLS/WSS reverse proxy after device and load validation.
const Rules=preload("res://scripts/dragon_trials_state.gd")
# Tetos padrao de homologacao. Sobrescreviveis so por argumento de linha de
# comando (--max-peers=/--max-rooms=) para teste de carga; sem argumento,
# o comportamento publicado nao muda.
const DEFAULT_MAX_PEERS:=48
const DEFAULT_MAX_ROOMS:=16
var max_peers:=DEFAULT_MAX_PEERS
var max_rooms:=DEFAULT_MAX_ROOMS
var log_rooms:=false
var stats_every:=0.0
var stats_clock:=0.0
var stat_tick_usec:=0
var stat_tick_max_usec:=0
var stat_ticks:=0
var stat_snapshots:=0
var stat_bytes_out:=0
var stat_bytes_in:=0
var stat_frames:=0
var tcp:=TCPServer.new()
var peers:Dictionary={}
var rooms:Dictionary={}
var next_peer:=1
var rng:=RandomNumberGenerator.new()
var accumulator:=0.0
var next_broadcast:=0.0
var clock:=0.0
func _initialize()->void:call_deferred("launch")
func launch()->void:
	var port:=8791
	var address:="127.0.0.1"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--port="):port=clampi(int(arg.substr(7)),1024,65535)
		elif arg.begins_with("--bind="):address=arg.substr(7)
		elif arg.begins_with("--max-peers="):max_peers=clampi(int(arg.substr(12)),1,100000)
		elif arg.begins_with("--max-rooms="):max_rooms=clampi(int(arg.substr(12)),1,100000)
		elif arg=="--log-rooms":log_rooms=true
		elif arg.begins_with("--stats="):stats_every=maxf(0.0,float(arg.substr(8)))
	rng.randomize()
	if tcp.listen(port,address)!=OK:
		printerr("TRIALS_LISTEN_ERROR");quit(1);return
	print("TRIALS_SERVER_READY %s:%d max_peers=%d max_rooms=%d"%[address,port,max_peers,max_rooms])
func _process(delta:float)->bool:
	if not tcp.is_listening():return false
	stat_frames+=1
	var dt:=minf(delta,.15);clock+=dt
	while tcp.is_connection_available():
		var stream:=tcp.take_connection()
		if peers.size()>=max_peers:stream.disconnect_from_host();continue
		var ws:=WebSocketPeer.new()
		ws.inbound_buffer_size=4096;ws.outbound_buffer_size=131072;ws.max_queued_packets=64
		if ws.accept_stream(stream)!=OK:continue
		var id:=next_peer;next_peer+=1
		peers[id]={"ws":ws,"room":"","slot":-1,"species":0,"stage":1,"born":clock,"seen":clock,"rate":0,"rate_since":clock,"seq":-1,"last_input":clock}
	for id in peers.keys():
		if not peers.has(id):continue
		var p:Dictionary=peers[id];var ws:WebSocketPeer=p.ws
		ws.poll()
		var status:=ws.get_ready_state()
		if status==WebSocketPeer.STATE_CLOSED or (p.room=="" and clock-p.born>15) or clock-p.seen>18:
			remove_peer(id);continue
		if status!=WebSocketPeer.STATE_OPEN:continue
		if clock-p.rate_since>=1.0:p.rate=0;p.rate_since=clock
		while ws.get_available_packet_count()>0:
			var data:=ws.get_packet();p.rate+=1;stat_bytes_in+=data.size()
			if data.size()>512 or p.rate>36 or not ws.was_string_packet():
				ws.close(1008,"protocol");remove_peer(id);break
			var json=JSON.parse_string(data.get_string_from_utf8())
			if not json is Dictionary:
				ws.close(1008,"protocol");remove_peer(id);break
			p.seen=clock
			message(id,json)
			if not peers.has(id):break
	accumulator+=dt
	var tick_start:=Time.get_ticks_usec()
	while accumulator>=Rules.STEP:
		accumulator-=Rules.STEP
		for code in rooms.keys():
			var r:Dictionary=rooms[code]
			if r.state==null:continue
			if r.countdown>0:
				r.countdown=maxf(0,float(r.countdown)-Rules.STEP)
				if r.countdown<=0:r.state.begin()
			else:
				for id in r.ids:
					if peers.has(id) and clock-float(peers[id].last_input)>.45:
						r.state.command(peers[id].slot,Vector2.ZERO)
				r.state.tick()
	var tick_usec:=Time.get_ticks_usec()-tick_start
	stat_tick_usec+=tick_usec;stat_tick_max_usec=maxi(stat_tick_max_usec,tick_usec);stat_ticks+=1
	next_broadcast-=dt
	if next_broadcast<=0:
		next_broadcast=.075
		for code in rooms.keys():
			var r:Dictionary=rooms[code]
			if r.state!=null and (not r.state.complete or not r.finished):
				var view:Dictionary=r.state.snapshot();view.countdown=r.countdown
				# Serializa uma vez por sala: o mesmo snapshot vai pros 4.
				var bytes:=var_to_bytes({"type":"snapshot","view":view})
				for id in r.ids:send_bytes(id,bytes,true)
				if r.state.complete:r.finished=true;r.closed_at=clock
			elif r.state==null and clock-r.created>180:
				for id in r.ids.duplicate():send(id,{"type":"error","message":"Sala expirada"});remove_peer(id)
			elif r.finished and clock-r.closed_at>45:
				for id in r.ids.duplicate():remove_peer(id)
	if stats_every>0:
		stats_clock+=dt
		if stats_clock>=stats_every:
			var playing:=0;var elapsed_sum:=0.0
			for code in rooms.keys():
				if rooms[code].state!=null and not rooms[code].state.complete:playing+=1;elapsed_sum+=rooms[code].state.elapsed
			print("TRIALS_STATS peers=%d rooms=%d playing=%d frames=%d game_elapsed_avg=%.1f tick_avg_ms=%.3f tick_max_ms=%.3f snapshots=%d bytes_out=%d bytes_in=%d"%[peers.size(),rooms.size(),playing,stat_frames,elapsed_sum/maxf(1.0,float(playing)),float(stat_tick_usec)/maxi(1,stat_ticks)/1000.0,float(stat_tick_max_usec)/1000.0,stat_snapshots,stat_bytes_out,stat_bytes_in])
			stats_clock=0;stat_tick_usec=0;stat_tick_max_usec=0;stat_ticks=0;stat_snapshots=0;stat_bytes_out=0;stat_bytes_in=0;stat_frames=0
	return false
func send(id:int,data:Dictionary)->void:
	send_bytes(id,var_to_bytes(data),data.get("type","")=="snapshot")
func send_bytes(id:int,bytes:PackedByteArray,is_snapshot:=false)->void:
	if not peers.has(id):return
	var ws:WebSocketPeer=peers[id].ws
	if ws.get_ready_state()!=WebSocketPeer.STATE_OPEN:return
	# Drop delayed snapshots rather than accumulate latency.
	if ws.get_current_outbound_buffered_amount()>65536 and is_snapshot:return
	if is_snapshot:stat_snapshots+=1
	stat_bytes_out+=bytes.size()
	ws.put_packet(bytes)
func error(id:int,reason:String)->void:send(id,{"type":"error","message":reason})
func room_code()->String:
	for attempt in range(32):
		var code:=Crypto.new().generate_random_bytes(4).hex_encode().to_upper()
		if not rooms.has(code):return code
	return ""
func tell_room(code:String)->void:
	if not rooms.has(code):return
	var r:Dictionary=rooms[code]
	for i in range(r.ids.size()):
		var id:int=r.ids[i]
		if not peers.has(id):continue
		peers[id].slot=i
		var specs:=[]
		for member in r.ids:specs.append(int(peers[member].species))
		send(id,{"type":"lobby","code":code,"mode":r.mode,"slot":i,"species":specs,"host":id==r.host})
func message(id:int,m:Dictionary)->void:
	if not peers.has(id):return
	var p:Dictionary=peers[id];var op:String=str(m.get("op",""))
	if op=="ping":
		if m.has("t"):send(id,{"type":"pong","t":m.t})
		return
	if op in ["create","join"] and p.room=="":
		var spec=m.get("species",-1)
		if not (spec is float or spec is int) or float(spec)!=floorf(float(spec)) or spec<0 or spec>5:
			error(id,"Elemento inválido");return
		p.species=int(spec)
		var stage=m.get("stage",1)
		if not (stage is int or stage is float) or not is_finite(float(stage)) or floorf(float(stage))!=float(stage) or stage<0 or stage>4:error(id,"Forma inválida");return
		p.stage=int(stage)
		if op=="create":
			var mode:String=str(m.get("mode",""))
			if not mode in Rules.MODES or rooms.size()>=max_rooms:error(id,"Sala indisponível");return
			var code:=room_code()
			if code=="":error(id,"Sala indisponível");return
			if log_rooms:print("TRIALS_ROOM ",code," ",mode)
			rooms[code]={"mode":mode,"ids":[id],"host":id,"state":null,"countdown":0.0,"created":clock,"finished":false,"closed_at":0.0}
			p.room=code;tell_room(code)
		else:
			var code:String=str(m.get("code","")).strip_edges().to_upper()
			if code.length()!=8 or not rooms.has(code):error(id,"Código de sala inválido");return
			var r:Dictionary=rooms[code]
			if r.state!=null or r.ids.size()>=4:error(id,"Sala cheia ou em partida");return
			r.ids.append(id);p.room=code;tell_room(code)
		return
	if not rooms.has(p.room):return
	var r:Dictionary=rooms[p.room]
	if op=="start":
		if id!=r.host or r.state!=null or r.ids.size()<2:return
		var specs:=[];var stages:=[]
		for member in r.ids:specs.append(int(peers[member].species));stages.append(int(peers[member].stage))
		r.state=Rules.new();r.state.setup(r.mode,specs,[],1,rng.randi(),stages);r.countdown=3.0
		for member in r.ids:send(member,{"type":"start","slot":peers[member].slot,"mode":r.mode})
		return
	if op=="leave":remove_peer(id);return
	if op!="input" or r.state==null or r.state.complete or r.countdown>0:return
	var seq=m.get("seq",-1);var x=m.get("x",0);var y=m.get("y",0)
	if not (seq is int or seq is float) or not (x is int or x is float) or not (y is int or y is float):return
	if not is_finite(float(seq)) or float(seq)!=floorf(float(seq)) or seq<=p.seq or seq>2147483647 or absf(float(x))>1.0 or absf(float(y))>1.0:return
	var action:String=str(m.get("action",""))
	if action not in ["","jump","duck"]:return
	p.seq=int(seq);p.last_input=clock
	r.state.command(p.slot,Vector2(float(x),float(y)),action)
func remove_peer(id:int)->void:
	if not peers.has(id):return
	var p:Dictionary=peers[id];var code:String=p.room
	if p.ws.get_ready_state()==WebSocketPeer.STATE_OPEN:p.ws.close()
	peers.erase(id)
	if not rooms.has(code):return
	var r:Dictionary=rooms[code];r.ids.erase(id)
	if r.ids.is_empty():rooms.erase(code);return
	if r.state!=null:r.state.drop_player(p.slot)
	else:
		if r.host==id:r.host=r.ids[0]
		tell_room(code)
