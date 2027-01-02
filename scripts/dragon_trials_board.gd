extends Control
# Real-time touch board shared by CPU and server snapshots. Draws original art
# with perspective, physical shadows, telegraphs, particles and local poses.
signal completed(view:Dictionary)
signal cue(kind:String)
const ExpeditionArt=preload("res://scripts/expedition_art.gd")
const Campaign=preload("res://scripts/trial_campaign.gd")
const Rules=preload("res://scripts/dragon_trials_state.gd")
const Art=preload("res://scripts/dragon_trials_art.gd")
const ArenaPose=preload("res://scripts/felidraco_arena_pose.gd")
const Runner=preload("res://scripts/runner_art.gd")
const Frames=preload("res://scripts/draco_motion_frames.gd")
const Gems=preload("res://scripts/arcade_prop_art.gd")
const ControlArt=preload("res://scripts/control_art.gd")
const FONT=preload("res://fonts/Nunito_700Bold.ttf")
const TITLE=preload("res://fonts/Nunito_700Bold.ttf")
const W:=428.0
const H:=680.0
const FIELD:=Rect2(0,72,W,486)
const INK:=Color("#161b2fee")
const CREAM:=Color("#fff0cf")
const AQUA:=Color("#a7ffdf")
const GOLD:=Color("#ffd888")
const MOVE_RECT:=Rect2(13,566,284,105)
const JUMP_RECT:=Rect2(300,566,115,105)
const DUCK_RECT:=Rect2(12,566,197,105)
const SKY_JUMP:=Rect2(219,566,197,105)
const WALK_NAMES:=["flamy","aqualy","leafy","sky","lumy","shadow"]
const JUMP_NAMES:=["fire_water","nature_air","light_shadow"]
var mode:="mountain"
var species:=0
var stage:=1
var difficulty:=1
var client
var local_id:=0
var sim=Rules.new()
var online:=false
var countdown:=5.0
var snapshot:Dictionary={}
var last_events:=0
var clock:=0.0
var accumulator:=0.0
var render_camera:=0.0
var render_positions:Dictionary={}
var move_finger:=-1
var action_fingers:Dictionary={}
var anchor:=Vector2.ZERO
var thumb:=Vector2.ZERO
var direction:=Vector2.ZERO
var last_notice:=""
var notice_time:=0.0
var shakes:=0.0
var sparks:Array[Dictionary]=[]
var resources:Dictionary={}
var actor_poses:Dictionary={}
var displayed_phase:=1
var last_phase:=1
var phase_mix:=1.0
var finished:=false
var paused:=false
var fixed_seed:=-1
var mission_level:=0
var mission:Dictionary={}
var last_input:=""
func _ready()->void:
	clip_contents=true;mouse_filter=MOUSE_FILTER_STOP
	if online:
		local_id=client.slot;client.snapshot_received.connect(receive_snapshot)
		if not client.view.is_empty():receive_snapshot(client.view)
	else:
		mission=Campaign.stage(mode,mission_level)
		if mission.is_empty():
			sim.setup(mode,[species,(species+2)%6,(species+3)%6,(species+5)%6],[1,2,3],difficulty,fixed_seed if fixed_seed>=0 else randi(),[stage,stage,stage,stage])
		else:
			sim.setup(mode,[species],[],1,int(mission.seed),[stage],mission_level)
		snapshot=sim.snapshot()
	queue_redraw()
func _exit_tree()->void:
	release_controls()
	if is_instance_valid(client) and client.snapshot_received.is_connected(receive_snapshot):client.snapshot_received.disconnect(receive_snapshot)
func receive_snapshot(view:Dictionary)->void:
	if view.is_empty():return
	snapshot=view;countdown=float(view.get("countdown",0.0));consume_events()
	if bool(view.get("complete",false)) and not finished:
		finished=true;release_controls();completed.emit(view.duplicate(true))
func consume_events()->void:
	for e in snapshot.get("events",[]):
		if int(e.id)<=last_events:continue
		last_events=int(e.id)
		var who:int=e.who;var kind:String=e.kind
		if who==local_id:
			match kind:
				"rock_hit":set_notice("Cuidado! A pedra te empurrou!",Color("#ffc6a2"));shakes=.28;cue.emit("trial_rock_hit")
				"chain_hit":set_notice("−%d cristais"%int(e.value) if mode=="vault" and int(e.value)>0 else "A corrente te atingiu!" if mode=="vault" else "Você perdeu uma vida!",Color("#ffad87"));shakes=.25;cue.emit("trial_chain")
				"eliminate":set_notice("Eliminado · acompanhe os outros!",Color("#ffad87"));shakes=.35;cue.emit("drop")
				"collect":cue.emit("crystal")
				"double":set_notice("Cristais em dobro · 8 s",GOLD);cue.emit("confirm")
				"armor":set_notice("Armadura · 7 s",AQUA);cue.emit("trial_armor")
				"evade":cue.emit("confirm")
				"jump":cue.emit("wing")
				"land":cue.emit("landing")
				"duck":cue.emit("flutter")
		elif who<0:
			match kind:
				"wake":set_notice("O guardião está acordando!",GOLD);cue.emit("trial_wake")
				"sweep":cue.emit("trial_chain")
				"approach":cue.emit("trial_sky_chain")
				"rock_warning":cue.emit("trial_rock_roll")
				"phase":set_notice("Fase %d: %s"%[int(e.value),Rules.PHASE_TITLES[mode][clampi(int(e.value),1,3)-1]],GOLD);cue.emit("confirm")
		if kind in ["collect","rock_hit","chain_hit","eliminate","double","armor","land","evade"]:
			var col:=Color("#f0d18b") if kind=="collect" else Color("#d4f6ff") if kind in ["armor","evade"] else Color("#ffaf83")
			for i in range(7):
				if sparks.size()>=100:sparks.pop_front()
				sparks.append({"p":e.p,"offset":Vector2.ZERO,"v":Vector2.from_angle(i*TAU/7+clock)*randf_range(30,84),"life":randf_range(.28,.55),"col":col})
var notice_color:=CREAM
func set_notice(msg:String,col:Color)->void:last_notice=msg;notice_time=1.65;notice_color=col
func set_paused(value:bool)->void:
	paused=value;release_controls()
func release_controls()->void:
	move_finger=-1;action_fingers.clear();direction=Vector2.ZERO;thumb=Vector2.ZERO
	dispatch("")
func dispatch(action:String)->void:
	var m:=Vector2(direction.x,-direction.y) if mode=="mountain" else direction
	if online:
		if is_instance_valid(client):client.input_action(m,action)
	else:sim.command(0,m,action)
func control_down(id:int,p:Vector2)->void:
	if paused or finished:return
	if mode=="sky":
		if DUCK_RECT.has_point(p) or FIELD.has_point(p) and p.x<W*.5:action_fingers[id]="duck";dispatch("duck")
		elif SKY_JUMP.has_point(p) or FIELD.has_point(p):action_fingers[id]="jump";dispatch("jump")
	elif mode=="vault" and JUMP_RECT.has_point(p):
		action_fingers[id]="jump";dispatch("jump")
	elif move_finger==-1 and (FIELD.has_point(p) or MOVE_RECT.has_point(p) or mode=="mountain" and Rect2(13,566,402,105).has_point(p)):
		move_finger=id;anchor=p;thumb=p
		# Immediate directional response on the fixed pad, or freely drag on the field.
		if p.y>=566:
			anchor=Vector2(MOVE_RECT.get_center().x,618) if mode=="vault" else Vector2(214,618)
			update_move(p)
		elif not snapshot.is_empty() and local_id<snapshot.players.size():
			var player:Dictionary=snapshot.players[local_id]
			var hero:=project_point(render_positions.get(local_id,player.p))
			var impulse:Vector2=(p-hero).limit_length(26.0)
			anchor=p-impulse
			update_move(p)
func update_move(p:Vector2)->void:
	thumb=p
	var drag:=thumb-anchor
	var magnitude:=minf(drag.length()/26.0,1.0)
	# Full speed at 26 px of drag; response curve so a half drag
	# already gives about two thirds of the speed, not half.
	direction=Vector2.ZERO if magnitude<.08 else drag.normalized()*pow(magnitude,.75)
	dispatch("")
func control_up(id:int)->void:
	if id==move_finger:move_finger=-1;direction=Vector2.ZERO;dispatch("")
	action_fingers.erase(id)
func _gui_input(e:InputEvent)->void:
	if size.x<=0:return
	var scale_by:=Vector2(W,H)/size
	if e is InputEventScreenTouch:
		if e.pressed and not e.canceled:control_down(e.index,e.position*scale_by)
		else:control_up(e.index)
	elif e is InputEventScreenDrag:
		if e.index==move_finger:update_move(e.position*scale_by)
	elif e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.device!=InputEvent.DEVICE_ID_EMULATION:
		if e.pressed:control_down(-2,e.position*scale_by)
		else:control_up(-2)
	elif e is InputEventMouseMotion and move_finger==-2:update_move(e.position*scale_by)
	else:return
	accept_event()
func _process(delta:float)->void:
	if paused:return
	var dt:=minf(delta,.10);clock+=dt
	if not online and not finished:
		if countdown>0:
			countdown=maxf(0,countdown-dt)
			if countdown<=0:sim.begin();dispatch("")
		else:
			accumulator+=dt
			while accumulator>=Rules.STEP:
				accumulator-=Rules.STEP;sim.tick()
			snapshot=sim.snapshot();consume_events()
			if sim.complete:finished=true;release_controls();completed.emit(snapshot.duplicate(true))
	if not snapshot.is_empty():
		var ps:Array=snapshot.players
		if mode=="mountain" and local_id<ps.size():
			var target:float=ps[local_id].p.y
			render_camera=lerpf(render_camera,target+clampf(float(ps[local_id].v.y)*.30,-29,34),1-exp(-dt*5.5))
		var phase_now:=clampi(int(snapshot.get("phase",1)),1,3)
		if phase_now!=displayed_phase:
			last_phase=displayed_phase;displayed_phase=phase_now;phase_mix=0
		phase_mix=minf(1,phase_mix+dt/.85)
		for a in ps:
			if not actor_poses.has(a.id):actor_poses[a.id]=ArenaPose.new()
			actor_poses[a.id].advance(dt,a.v,a.face)
			var old:Vector2=render_positions.get(a.id,a.p)
			render_positions[a.id]=old.lerp(a.p,1-exp(-dt*(17 if online else 50)))
	for i in range(sparks.size()-1,-1,-1):
		sparks[i].life-=dt;sparks[i].offset+=sparks[i].v*dt
		if sparks[i].life<=0:sparks.remove_at(i)
	notice_time=maxf(0,notice_time-dt);shakes=maxf(0,shakes-dt)
	queue_redraw()
func text_at(s:String,p:Vector2,fs:=14,col:=CREAM,width:=-1.0,align:=HORIZONTAL_ALIGNMENT_LEFT)->void:
	draw_string(FONT,p,s,align,width,fs,col)
func text_center(s:String,y:float,fs:=18,col:=CREAM)->void:text_at(s,Vector2(0,y),fs,col,W,HORIZONTAL_ALIGNMENT_CENTER)
func color_of(i:int)->Color:return AQUA if i==local_id else Color(Rules.SLOT_COLORS[i])
func projected(p:Vector2)->Vector3:
	if mode=="sky":
		var d:=clampf((p.y-99.0)/251.0,0,1)
		var depth:=lerpf(.30,1.0,pow(d,.82)) if p.y<350.0 else 1.0+clampf((p.y-350.0)/216.0,0,1)*.33
		var y:=99.0+251.0*pow(d,1.40) if p.y<350.0 else p.y
		var x:=214+(p.x-214)*depth
		var offset:=flight_offset(x)
		return Vector3(x+offset.x,y+offset.y,depth)
	if mode!="mountain":return Vector3(p.x,p.y,1.0)
	var depth:=(p.y-render_camera)/420.0
	var perspective:=lerpf(1.0,.47,clampf(depth,0,1))
	return Vector3(214+(p.x-214)*perspective,450-depth*342,perspective)
func flight_offset(x:float)->Vector2:
	return Vector2(sin(clock*.92)*13.0,sin(clock*2.2)*10.0+sin(clock*.92)*(x-214)*.085)
func project_point(p:Vector2)->Vector2:
	var v:=projected(p);return Vector2(v.x,v.y)
func button_face(rect:Rect2,title:String,sub:String,pressed:bool,color:Color)->void:
	draw_style_box(style_box(Color("#233c47") if pressed else Color("#182536"),color if pressed else color.darkened(.48),16,2),rect)
	var cx:=rect.get_center().x
	text_at(title,Vector2(rect.position.x,rect.position.y+43),22,color,rect.size.x,HORIZONTAL_ALIGNMENT_CENTER)
	text_at(sub,Vector2(rect.position.x,rect.position.y+67),13,CREAM,rect.size.x,HORIZONTAL_ALIGNMENT_CENTER)
func style_box(fill:Color,border:Color,r:int,b:int)->StyleBoxFlat:
	var s:=StyleBoxFlat.new();s.bg_color=fill;s.border_color=border;s.set_corner_radius_all(r);s.set_border_width_all(b);return s
func control_species()->int:
	var ps:Array=snapshot.get("players",[])
	return int(ps[local_id].get("species",species)) if local_id<ps.size() else species
func pad_button(rect:Rect2,title:String,direction_mark:Vector2,pressed:bool,color:Color)->void:
	draw_style_box(style_box(Color("#233c47") if pressed else Color("#231d3d"),color if pressed else Color("#9a7434"),22,2),rect)
	var c:=Vector2(rect.get_center().x,rect.position.y+42)
	ControlArt.medallion(self,c,33,control_species(),pressed)
	ControlArt.chevron(self,c+direction_mark*37,direction_mark,10)
	text_at(title,Vector2(rect.position.x,rect.position.y+101),16,CREAM,rect.size.x,HORIZONTAL_ALIGNMENT_CENTER)
func draw_controls()->void:
	draw_rect(Rect2(0,558,W,122),Color("#171230"))
	draw_line(Vector2(0,559),Vector2(W,559),Color("#9a7434"),2)
	if mode=="sky":
		pad_button(DUCK_RECT,"Abaixar",Vector2.DOWN,"duck" in action_fingers.values(),Color("#ffd75d"))
		pad_button(SKY_JUMP,"Pular",Vector2.UP,"jump" in action_fingers.values(),Color("#ff756f"))
	else:
		var rect:=MOVE_RECT if mode=="vault" else Rect2(13,566,402,105)
		draw_style_box(style_box(Color("#231d3d"),Color("#9a7434"),22,2),rect)
		var ctr:=Vector2(rect.get_center().x,618)
		ControlArt.medallion(self,ctr,36,control_species(),false,false)
		ControlArt.arrows(self,ctr,36,[Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN],direction)
		Gems.crystal(self,ctr+direction*22,18,control_species())
		text_at("Mover",Vector2(rect.position.x+14,624),16,CREAM,70,HORIZONTAL_ALIGNMENT_CENTER)
		if mode=="vault": pad_button(JUMP_RECT,"Pular",Vector2.UP,"jump" in action_fingers.values(),AQUA)
		if move_finger!=-1 and FIELD.has_point(anchor):
			ControlArt.medallion(self,anchor,35,control_species(),false,false)
			Gems.crystal(self,anchor+direction*25,14,control_species())
func draw_chain(a:Vector2,b:Vector2,col:Color,width:=7.0)->void:
	var delta:=b-a;var dist:=delta.length()
	if dist<1:return
	var along:=delta/dist;var normal:=along.orthogonal()
	draw_line(a+Vector2(0,4),b+Vector2(0,4),Color(.02,.02,.04,.6),width+4,true)
	draw_line(a,b,Color("#343146"),width,true)
	var n:=ceili(dist/11.0)
	for i in range(n+1):
		var p:=a+along*minf(dist,i*11.0)
		var radius:=width*.55
		var pts:=PackedVector2Array()
		for j in range(13):
			var t:=TAU*j/12
			pts.append(p+along*cos(t)*6.3+normal*sin(t)*(radius if i%2==0 else radius*.54))
		draw_polyline(pts,col.darkened(.26),2.8,true)
		draw_polyline(pts,col.lightened(.16),1.0,true)
func pose_resources(spec:int,form:int)->Dictionary:
	var key:=spec*5+form
	if resources.has(key):return resources[key]
	var stand:Texture2D=load("res://assets/pets.webp")
	var index:=spec;var rows:=2
	if form==4:stand=load("res://assets/guardians.webp")
	elif form in [0,2,3]:
		stand=load("res://assets/growth.webp");rows=6;index+=0 if form==0 else 6 if form==2 else 12
	var tile:=Vector2i(stand.get_size()/Vector2(3,rows));var region:=Rect2i(Vector2i(index%3,index/3)*tile,tile)
	var used:=stand.get_image().get_region(region).get_used_rect()
	if used.has_area():region=Rect2i(region.position+used.position,used.size)
	var walk_path:String="res://assets/motion_walk_"+WALK_NAMES[spec]+".webp"
	var jump_path:String="res://assets/motion_jump_"+JUMP_NAMES[spec/2]+".webp"
	var r:={"stand":stand,"region":Rect2(region),"walk":load(walk_path),"walk_frames":Frames.for_path(walk_path),"jump":load(jump_path),"jump_frames":Frames.for_path(jump_path)}
	resources[key]=r;return r
func actor_draw(a:Dictionary)->void:
	if not a.alive and (mode!="sky" or float(snapshot.elapsed)-float(a.last_hit)>.8):return
	var coord:Vector2=render_positions.get(a.id,a.p)
	var foot3:=projected(coord);var foot:=Vector2(foot3.x,foot3.y);var depth:=foot3.z
	if not FIELD.grow(55).has_point(foot):return
	var z:=float(a.z)*depth
	var bounce:=0.0
	if mode!="sky" and Vector2(a.v).length()>18:bounce=sin(float(a.gait)*TAU)*1.4
	var form:int=int(a.get("stage",stage))
	var col:=color_of(a.id);var h:= (58.0+form*2.2)*depth
	if mode=="sky":h=Rules.RIDER_HEIGHT*depth
	draw_circle(foot+Vector2(0,5),17*depth,Color(.02,.03,.07,.51))
	draw_arc(foot+Vector2(0,4),17*depth,0,TAU,36,col,2.2,true)
	var tilt:=0.0
	if a.stun>0:tilt=sin(clock*15)*.28+signf(a.v.x)*.25
	if not a.alive:
		var u:=minf(1,float(snapshot.elapsed-a.last_hit)/.8)
		foot+=Vector2(90 if a.id%2==1 else -90,110)*u;tilt=u*(2 if a.id%2==1 else -2)
	var alpha:=.78 if a.safe>0 and int(clock*11)%2==0 else 1.0
	if not a.alive:alpha=clampf(1.0-float(snapshot.elapsed-a.last_hit),0,1)
	var ratio:=size/Vector2(W,H)
	draw_set_transform((foot-Vector2(0,z-bounce))*ratio,tilt,ratio)
	if mode in ["mountain","sky"]:
		var action:="jump" if z>0 else "slide" if a.duck>0 else "idle" if mode=="sky" or Vector2(a.v).length()<10 else "run"
		var gait:float=float(a.gait) if mode=="mountain" else clock*.85+float(a.id)*.16
		if mode=="sky" and action=="slide":
			var frame:=Runner.frame_info(int(a.species),h,gait,action)
			if not frame.is_empty():
				var rect:Rect2=frame.rect
				var factor:=Rules.DUCK_HEIGHT*depth/maxf(1.0,rect.size.y)
				rect.position.y*=factor;rect.size.y*=factor
				draw_texture_rect_region(frame.tex,rect,frame.region,Color(1,1,1,alpha))
		else:
			if mode=="sky" and action=="jump":
				var progress:=1.0-float(a.jump)/Rules.JUMP_TIME
				if progress>.28 and progress<.72:action="apex"
			Runner.rear(self,Vector2.ZERO,int(a.species),h,gait,alpha,action)
	else:
		var r:=pose_resources(a.species,form)
		if not actor_poses.has(a.id):actor_poses[a.id]=ArenaPose.new()
		var pose=actor_poses[a.id]
		draw_set_transform((foot-Vector2(0,z-bounce))*ratio,tilt,ratio*Vector2(pose.width_sign(),1))
		pose.paint(self,r,a.species,form,h,a.gait,float(a.jump)/Rules.JUMP_TIME,Color(1,1,1,alpha))
	draw_set_transform(Vector2.ZERO,0,ratio)
	if a.armor>0:
		draw_circle(foot-Vector2(0,h*.45+z),h*.55,Color(.44,.94,1,.15))
		draw_arc(foot-Vector2(0,h*.45+z),h*.58,0,TAU,42,Color("#9cecff"),2.0,true)
	if a.stun>0:
		for j in range(3):
			var q:=foot-Vector2(0,h+z)+Vector2.from_angle(j*TAU/3+clock*5)*13
			draw_circle(q,2.7,GOLD)
	if a.id==local_id:
		var top:=foot-Vector2(0,h+z+8)
		draw_colored_polygon(PackedVector2Array([top+Vector2(-5,-5),top+Vector2(5,-5),top+Vector2(0,2)]),AQUA)
	text_at("VOCÊ" if a.id==local_id else Rules.rival_name(a,local_id),foot+Vector2(-34,22),11,col,68,HORIZONTAL_ALIGNMENT_CENTER)
func stage_background(index:int,vertical:float)->void:
	if mission_level>0:
		Art.background_region(self,index,FIELD,vertical,mission_level)
		return
	if phase_mix<1:Art.background_region(self,index,FIELD,vertical,last_phase)
	Art.background_region(self,index,FIELD,vertical,displayed_phase,smoothstep(0,1,phase_mix))

func mountain_scene()->void:
	stage_background(0,1.0-clampf(render_camera/maxf(1,float(snapshot.get("summit",Rules.SUMMIT))),0,1))
	var phase:=clampi(int(snapshot.get("phase",1)),1,3)
	draw_rect(FIELD,[Color(.02,.07,.12,.17),Color(.39,.22,.10,.13),Color(.08,.20,.38,.20)][phase-1])
	# World-space altitude checkpoints scroll independently of the painted peaks.
	var summit:=int(snapshot.get("summit",Rules.SUMMIT))
	for altitude in range(0,summit+1,200):
		var start:=project_point(Vector2(31,altitude));var end:=project_point(Vector2(397,altitude))
		if start.y<84 or start.y>550:continue
		var c:=GOLD if altitude==summit else Color(.56,.89,.83,.52)
		draw_line(start,end,c,2.4 if altitude==summit else 1.3,true)
		for j in [0,1]:
			var q:=start.lerp(end,j)
			draw_circle(q,4,c);draw_line(q,q-Vector2(0,18),c,2,true)
		text_at("CUME" if altitude==summit else "%dm"%altitude,Vector2(start.x+5,start.y-6),12,c)
		if altitude==summit:
			var gate:=projected(Vector2(214,altitude))
			ExpeditionArt.paint(self,5,Rect2(Vector2(gate.x-85*gate.z,gate.y-108*gate.z),Vector2(170,112)*gate.z))
	# Sort all physical objects by projected ground to respect occlusion.
	var order:=[]
	for a in snapshot.players:order.append({"type":"actor","obj":a,"y":project_point(a.p).y})
	for r in snapshot.rocks:order.append({"type":"rock","obj":r,"y":project_point(r.p).y})
	order.sort_custom(func(a,b):return a.y<b.y)
	for item in order:
		if item.type=="actor":actor_draw(item.obj);continue
		var r:Dictionary=item.obj;var p3:=projected(r.p);var p:=Vector2(p3.x,p3.y);var s:float=float(r.r)*p3.z
		if not FIELD.grow(48).has_point(p):continue
		draw_circle(p+Vector2(4,6),s*.91,Color(.06,.06,.09,.45))
		for j in range(4):
			draw_circle(p-Vector2(0,s*.8+j*8),maxf(1,s*.20-j),Color(.76,.65,.47,.17))
		var ratio:=size/Vector2(W,H)
		draw_set_transform((p-Vector2(0,s*.55))*ratio,-float(r.roll),ratio)
		ExpeditionArt.paint(self,mini(2,(mission_level-1)/2) if mission_level>0 else phase-1,Rect2(-s*1.28,-s*1.28,s*2.56,s*2.56));draw_set_transform(Vector2.ZERO,0,ratio)
	# Altitude strip tracks each competitor even when their sprite is off camera.
	draw_rect(Rect2(403,108,19,401),Color("#151c31d9"));draw_line(Vector2(413,121),Vector2(413,494),Color("#d6c18d"),2)
	for a in snapshot.players:
		var y:=lerpf(494,121,clampf(a.p.y/float(summit),0,1));draw_circle(Vector2(413,y),5,color_of(a.id))
func vault_scene()->void:
	stage_background(1,.50)
	var phase:=clampi(int(snapshot.get("phase",1)),1,3)
	draw_rect(FIELD,[Color(0,0,0,0),Color(.28,.10,.24,.12),Color(.33,.08,.07,.19)][phase-1])
	draw_circle(Rules.CENTER,Rules.RADIUS,Color(.07,.06,.14,.19));draw_arc(Rules.CENTER,Rules.RADIUS,0,TAU,72,Color("#c699f2"),2.2,true)
	var endpoint:=Rules.CENTER+Vector2.from_angle(float(snapshot.angle))*(Rules.RADIUS-26.0)
	var wake:String=snapshot.wake_phase
	if wake!="sleep":
		draw_arc(Rules.CENTER,Rules.RADIUS+9,0,TAU,64,Color("#ffb178") if wake=="sweep" else GOLD,4,true)
		if wake=="warning":
			var p:=Rules.CENTER+Vector2.from_angle(float(snapshot.angle))*Rules.RADIUS
			draw_line(Rules.CENTER,p,Color(1,.77,.42,.42+sin(clock*12)*.22),18,true)
	for item in snapshot.items:
		var p:Vector2=item.p
		var lift:=sin(clock*3+float(item.id)) * 2.4
		draw_circle(p+Vector2(0,5),10,Color(.07,.04,.12,.48))
		if item.kind=="gem":Gems.crystal(self,p-Vector2(0,8+lift),12,item.gem)
		else:
			var c:=GOLD if item.kind=="double" else AQUA
			var center:=p-Vector2(0,12+lift)
			draw_circle(center,20,Color(c.r,c.g,c.b,.21))
			ExpeditionArt.paint(self,3 if item.kind=="double" else 4,Rect2(center-Vector2.ONE*23,Vector2.ONE*46))
			draw_arc(center,23,-PI*.5,-PI*.5+TAU*clampf(float(item.ttl)/14.0,0,1),40,c,2.0,true)
			if item.kind=="double":text_at("×2",center+Vector2(-18,27),12,GOLD,36,HORIZONTAL_ALIGNMENT_CENTER)

	draw_circle(Rules.CENTER,16,Color("#2c2348"));draw_arc(Rules.CENTER,15,0,TAU,32,GOLD,3,true)
	draw_chain(Rules.CENTER,endpoint,Color("#ff806e") if wake!="sweep" else Color("#ffcc87"),9)
	var dragon:=endpoint
	draw_circle(dragon+Vector2(0,13),39,Color(.04,.03,.07,.45))
	var bob:=sin(clock*8)*2.5 if wake=="sweep" else sin(clock*2.1)*1.9
	var face:=1.0 if cos(float(snapshot.angle)+PI*.5)>=0 else -1.0
	var ratio:=size/Vector2(W,H)
	draw_set_transform((dragon+Vector2(0,bob))*ratio,0,ratio*Vector2(face,1))
	Art.guardian(self,0 if wake=="sleep" else 1,Rect2(-66,-82,132,116),clock,wake)
	draw_set_transform(Vector2.ZERO,0,ratio)
	if wake=="sleep":text_at("zZz",dragon-Vector2(22,76+sin(clock*2)*3),19,Color("#b2d6fa"))
	var order:Array=snapshot.players.duplicate()
	order.sort_custom(func(a,b):return a.p.y<b.p.y)
	for a in order:actor_draw(a)
func sky_scene()->void:
	var phase:=clampi(int(snapshot.get("phase",1)),1,3)
	var travel:float=float(snapshot.elapsed)
	stage_background(2,.40+sin(clock*.42)*.28)
	draw_rect(FIELD,[Color(0,0,0,0),Color(.16,.35,.52,.10),Color(.70,.39,.14,.15)][phase-1])
	# Perspective stream: distant air flows slowly at the horizon; nearby
	# wisps accelerate outwards. Independent of the dragon's wingbeat.
	for i in range(22):
		var ratio:=fposmod(i*.137+travel*(.22+phase*.035),1.0)
		var depth:=ratio*ratio
		var offset:=float((i*79+22)%427)-214.0
		var p:=Vector2(214+offset*(.25+depth),83+depth*467)+flight_offset(214)
		var length:=5.0+depth*36.0
		draw_line(p,p+Vector2(offset*.07*ratio,length),Color(1,.98,.91,.09+depth*.26),1.0+depth*2.0,true)
	# A separate original mother sprite: not a stretched player character.
	Art.mother(self,Rect2(Vector2(3,218)+flight_offset(214),Vector2(422,407)),clock)
	var order:=[]
	for a in snapshot.players:order.append({"type":"actor","obj":a,"y":a.p.y})
	for c in snapshot.chains:order.append({"type":"chain","obj":c,"y":c.y})
	order.sort_custom(func(a,b):return a.y<b.y)
	for item in order:
		if item.type=="actor":actor_draw(item.obj);continue
		var c:Dictionary=item.obj;var high:bool=c.kind=="high"
		var y:float=c.y
		var color:=Color("#ffd75d") if high else Color("#ff6b68")
		var height:=Rules.chain_height(str(c.kind))
		var left3:=projected(Vector2(-8,y))
		var right3:=projected(Vector2(W+8,y))
		var left:=Vector2(left3.x,left3.y)
		var right:=Vector2(right3.x,right3.y)
		height*=left3.z
		draw_line(left+Vector2(0,4),right+Vector2(0,4),Color(.04,.04,.10,.35),5,true)
		draw_chain(left-Vector2(0,height),right-Vector2(0,height),color,8*left3.z)

func draw_hud()->void:
	draw_rect(Rect2(0,0,W,72),INK)
	if mission_level>0 and not mission.is_empty():
		var p:Dictionary=snapshot.players[0]
		var score:=Campaign.metric(mode,p)
		var target:=int(mission.goal)
		text_at("%s   %d / %d"%[Campaign.unit(mode),score,target],Vector2(12,24),18,GOLD)
		text_at("Impactos: %d / %d"%[int(p.hits),int(mission.hits)],Vector2(250,24),14,AQUA if int(p.hits)<=int(mission.hits) else Color("#ffad87"),166,HORIZONTAL_ALIGNMENT_RIGHT)
		draw_style_box(style_box(Color("#322848"),Color("#826438"),6,1),Rect2(12,32,404,11))
		if score>0:draw_style_box(style_box(Color("#7ae2b6"),GOLD,5,1),Rect2(12,32,404*clampf(float(score)/target,0,1),11))
		var remain:=maxi(0,ceili(float(mission.par)-float(snapshot.elapsed)))
		var status:="Meta de tempo: %ds"%remain if remain>0 else "Meta de tempo encerrada"
		if mode=="sky":status="Vidas: %d / 3  ·  "%int(p.lives)+status
		if mode=="vault" and float(snapshot.elapsed)<float(mission.get("hold",0)):status="Proteja o tesouro por %ds"%ceili(float(mission.hold)-float(snapshot.elapsed))
		text_at(status,Vector2(12,62),13,CREAM,404,HORIZONTAL_ALIGNMENT_CENTER)
		return
	var count:int=snapshot.players.size()
	for a in snapshot.players:
		var width:=W/count;var x:=int(a.id)*width;var c:=color_of(a.id)
		draw_style_box(style_box(Color("#254652") if a.id==local_id else Color("#252c43"),c.darkened(.45),9,1),Rect2(x+3,3,width-6,63))
		text_at("VOCÊ" if a.id==local_id else Rules.rival_name(a,local_id),Vector2(x,22),12,c,width,HORIZONTAL_ALIGNMENT_CENTER)
		if mode=="sky":
			for i in range(3):
				var p:=Vector2(x+width*.5+(i-1)*20,39)
				draw_circle(p,6,c if i<int(a.lives) else Color("#4c4858"))
			text_at("VOANDO" if a.alive else "FORA",Vector2(x,59),10,CREAM,width,HORIZONTAL_ALIGNMENT_CENTER)
		else:
			var n:=str(roundi(a.p.y))+"m" if mode=="mountain" else str(a.crystals)
			text_at(n,Vector2(x,45),22,CREAM,width,HORIZONTAL_ALIGNMENT_CENTER)
			var status:="EM DOBRO" if a.double>0 else "ARMADURA" if a.armor>0 else "CRISTAIS" if mode=="vault" else str(roundi(a.p.y/Rules.SUMMIT*100))+"%"
			if a.double>0 and a.armor>0:status="×2 %ds · A %ds"%[ceili(a.double),ceili(a.armor)]
			elif a.double>0:status="×2 · %ds"%ceili(a.double)
			elif a.armor>0:status="ARMADURA %ds"%ceili(a.armor)
			text_at(status,Vector2(x,60),10,GOLD if a.double>0 else AQUA,width,HORIZONTAL_ALIGNMENT_CENTER)
func _draw()->void:
	if size.x<=0:return
	draw_set_transform(Vector2.ZERO,0,size/Vector2(W,H))
	draw_rect(Rect2(0,0,W,H),INK)
	if snapshot.is_empty():
		text_center("Aguardando o servidor…",320,19,AQUA);return
	match mode:
		"mountain":mountain_scene()
		"vault":vault_scene()
		"sky":sky_scene()
	for s in sparks:
		var q:Vector2=project_point(s.p)+s.offset
		draw_circle(q,2.6,Color(s.col.r,s.col.g,s.col.b,clampf(s.life*2,0,1)))
	# Keep field decorations behind the HUD and control surfaces.
	draw_hud();draw_controls()
	if shakes>0:
		draw_rect(FIELD,Color(1,.38,.13,shakes*.78),false,3+shakes*10)
	var stage_no:=clampi(int(snapshot.get("phase",1)),1,3)
	if mode=="mountain":
		draw_style_box(style_box(INK,GOLD,10,1),Rect2(94,76,240,28))
		text_at("Fase %d · %s"%[stage_no,Rules.PHASE_TITLES[mode][stage_no-1]],Vector2(94,96),13,GOLD,240,HORIZONTAL_ALIGNMENT_CENTER)
	if mode=="vault":
		var phase:String=snapshot.wake_phase
		draw_style_box(style_box(INK,GOLD if phase!="sleep" else Color("#6b80a2"),10,1),Rect2(92,76,244,28))
		text_at("Fase %d · "%stage_no+("DORMINDO" if phase=="sleep" else "VAI ACORDAR!" if phase=="warning" else "CORRENTE GIRANDO"),Vector2(92,96),13,GOLD if phase!="sleep" else CREAM,244,HORIZONTAL_ALIGNMENT_CENTER)
	if mode=="sky":
		draw_style_box(style_box(INK,Color("#91c5dc"),10,1),Rect2(133,76,162,28))
		text_at("Fase %d · "%stage_no+"Voo %d%%"%roundi((1.0+minf(198.,float(snapshot.elapsed)*2.65)/107.0)*100),Vector2(133,96),13,AQUA,162,HORIZONTAL_ALIGNMENT_CENTER)
	if notice_time>0:
		draw_style_box(style_box(INK,notice_color,10,1),Rect2(27,517,374,35))
		text_at(last_notice,Vector2(30,540),14,notice_color,368,HORIZONTAL_ALIGNMENT_CENTER)
	if countdown>0 or paused:
		draw_rect(FIELD,Color(.04,.06,.13,.57))
		draw_style_box(style_box(INK,GOLD,19,2),Rect2(45,228,338,125))
		text_center("PAUSADO" if paused else str(ceili(countdown)),282,42,GOLD)
		if mission_level>0 and not paused:text_center(str(mission.name),250,17,GOLD)
		text_center("Vermelha: pule  •  Amarela: abaixe" if mode=="sky" and not paused else "Prepare seu Felidraco!" if not paused else "Continue quando quiser",322,15,CREAM)
