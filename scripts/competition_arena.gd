extends Control
const Design=preload("res://scripts/draco_design.gd")
# Three original real-time games, one shared physical arena and four Dracos.
signal scored(points:int)
signal cue(kind:String)
signal completed
const Pointer=preload("res://scripts/touch_pointer.gd")
const Games=preload("res://scripts/game_catalog.gd")
const Cup=preload("res://scripts/competition_cup.gd")
const Pet=preload("res://scripts/pet_state.gd")
const Frames=preload("res://scripts/draco_motion_frames.gd")
const Art=preload("res://scripts/arcade_art.gd")
const ArenaArt=preload("res://scripts/competition_art.gd")
const FONT=preload("res://fonts/Nunito_700Bold.ttf")
const W:=428.0
const H:=590.0
const FIELD:=Rect2(16,76,396,475)
const TOP:=76.0
const BOTTOM:=551.0
const GOAL_X:=Vector2(151,277)
const CREAM:=Color("#fff2cd")
const PLAYER:=Color("#79f0ca")
const TEAM_B:=Color("#fdb678")
const WALK_NAMES:=["flamy","aqualy","leafy","sky","lumy","shadow"]
const JUMP_NAMES:=["fire_water","nature_air","light_shadow"]
const RIVAL_NAMES:=["Você","Nimbo","Faísca","Lótus"]
var pointer:=Pointer.new()
var mode:="rune_claim"
var species:=0
var growth_stage:=0
var difficulty:=1
var arena_skin:=0
var fixed_seed:=-1
var player_name:="Draco"
var active:=true
var started:=false
var complete:=false
var elapsed:=0.0
var duration:=40.0
var clock:=0.0
var score:=0
var actors:Array[Dictionary]=[]
var zones:Array[Dictionary]=[]
var hazards:Array[Dictionary]=[]
var particles:Array[Dictionary]=[]
var notices:Array[Dictionary]=[]
var rng:=RandomNumberGenerator.new()
var held:=false
var kick_candidate:=false
var touch_origin:=Vector2.ZERO
var aim:=Vector2.ZERO
var ball:=Vector2(214,313)
var ball_v:=Vector2.ZERO
var last_touch:=-1
var ball_contact_grace:=0.0
var ball_striker:=-1
var ball_stall:=0.0
var team_scores:Array[int]=[0,0]
var goal_scorer:=-1
var player_goals:=0
var player_assists:=0
var last_player_setup:=false
var player_kicks:=0
var player_distance:=0.0
var orb_medals:=0
var goal_pause:=0.0
var storm_spawn:=.45
var last_update_score:=0.0
var backdrop:Texture2D
var finish_emitted:=false

func _ready()->void:
	mouse_filter=MOUSE_FILTER_STOP
	clip_contents=true
	rng.seed=fixed_seed if fixed_seed>=0 else int(Time.get_ticks_usec())+randi()
	duration=Games.duration(mode,difficulty)
	backdrop=ArenaArt.preview(arena_skin)
	setup_round()
	queue_redraw()

static func lineup(spec:int)->Array[int]:
	return [spec,(spec+2)%6,(spec+3)%6,(spec+5)%6]

func setup_round()->void:
	actors.clear();zones.clear();hazards.clear();particles.clear();notices.clear()
	var lineup_ids:=lineup(species)
	var starts:Array[Vector2]=[Vector2(214,479),Vector2(98,197),Vector2(330,197),Vector2(214,136)]
	if mode=="orb_match": starts.assign([Vector2(128,424),Vector2(300,459),Vector2(130,201),Vector2(300,167)])
	for i in range(4):
		var spec:int=lineup_ids[i]
		var stand:Texture2D=preload("res://assets/pets.webp")
		var index:=spec;var rows:=2
		if growth_stage==4: stand=preload("res://assets/guardians.webp")
		elif growth_stage in [0,2,3]:
			stand=preload("res://assets/growth.webp");rows=6;index+=0 if growth_stage==0 else 6 if growth_stage==2 else 12
		var tile:=Vector2i(stand.get_size()/Vector2(3,rows))
		var cell:=Rect2i(Vector2i(index%3,index/3)*tile,tile)
		var used:=stand.get_image().get_region(cell).get_used_rect()
		var region:=Rect2(cell.position+used.position,used.size) if used.has_area() else Rect2(cell)
		var path:String="res://assets/motion_walk_"+WALK_NAMES[spec]+".webp"
		var walk:Texture2D=load(path)
		actors.append({"id":i,"spec":spec,"p":starts[i],"home":starts[i],"v":Vector2.ZERO,"target":starts[i],"face":1.0,"gait":0.0,"ai":0.2+i*.12,"avoid_zone":-1,"avoid_until":0.0,"kick":0.0,"stun":0.0,"shield":3,"points":0,"safe":0.0,"stand":stand,"region":region,"walk":walk,"frames":Frames.for_path(path)})
	if mode=="rune_claim":
		var layouts:Array=[ [Vector2(105,237),Vector2(323,237),Vector2(214,447)], [Vector2(214,168),Vector2(107,402),Vector2(321,402)], [Vector2(106,174),Vector2(320,313),Vector2(106,450)] ]
		for p in layouts[difficulty-1]: zones.append({"p":p,"owner":-1,"candidate":-1,"hold":0.0,"tick":0.0,"contested":false,"contest_age":0.0})
	ball=Vector2(214,313);ball_v=Vector2.ZERO
	reset_gesture()

func reset_gesture()->void:
	pointer.reset();held=false;kick_candidate=false;aim=Vector2.ZERO
func clear_gesture()->void:
	reset_gesture()
	if not actors.is_empty(): actors[0].target=actors[0].p

func _gui_input(event:InputEvent)->void:
	if not active: return
	var action:=pointer.read(event,size,Vector2(W,H))
	if action.is_empty(): return
	var p:Vector2=action.position
	match str(action.phase):
		"down":
			if not FIELD.grow(10).has_point(p): pointer.reset();return
			started=true;held=true;touch_origin=p;aim=p
			kick_candidate=mode=="orb_match" and goal_pause<=0 and actors[0].p.distance_to(ball)<48 and p.distance_to(actors[0].p)<68
			if kick_candidate: actors[0].target=actors[0].p
			else: actors[0].target=clamp_field(p)
		"move":
			if held:
				aim=p
				if not kick_candidate: actors[0].target=clamp_field(p)
		"up":
			if held and kick_candidate:
				if touch_origin.distance_to(p)>=21 and actors[0].p.distance_to(ball)<=51:
					kick_ball(0,(p-touch_origin).normalized(),470)
				else: actors[0].target=clamp_field(p)
			held=false;kick_candidate=false
		"cancel": clear_gesture()
	accept_event();queue_redraw()

func clamp_field(p:Vector2)->Vector2:
	return p.clamp(FIELD.position+Vector2(17,17),FIELD.end-Vector2(17,17))
func _process(dt:float)->void:
	clock+=minf(dt,.1)
	if started and active:
		var left:=minf(dt,.10)
		while left>0.00001 and active:
			var step:=minf(left,1.0/90.0)
			advance(step);left-=step
		queue_redraw()
	elif active: queue_redraw()
func advance(dt:float)->void:
	if not started or not active or dt<=0: return
	dt=minf(dt,.05)
	elapsed=minf(duration,elapsed+dt)
	for i in range(actors.size()):
		var a:=actors[i]
		a.kick=maxf(0,float(a.kick)-dt)
		a.stun=maxf(0,float(a.stun)-dt)
	if goal_pause>0:
		goal_pause=maxf(0,goal_pause-dt)
		if goal_pause<=0: reset_kickoff()
	else:
		update_ai(dt)
		move_actors(dt)
		match mode:
			"rune_claim": step_zones(dt)
			"orb_match": step_orb(dt)
			"storm_circle": step_storm(dt)
	for i in range(particles.size()-1,-1,-1):
		var p:=particles[i];p.life=float(p.life)-dt;p.p+=Vector2(p.v)*dt
		if p.life<=0: particles.remove_at(i)
	for i in range(notices.size()-1,-1,-1):
		notices[i].life=float(notices[i].life)-dt
		if notices[i].life<=0: notices.remove_at(i)
	refresh_score()
	if elapsed>=duration-.00001:
		elapsed=duration
		finish_round()

func refresh_score()->void:
	var next:=0
	match mode:
		"rune_claim": next=floori(float(actors[0].points)/2.0)
		"orb_match": next=orb_medals
		"storm_circle": next=floori(float(actors[0].points)/2.0)
	next=clampi(next,0,20)
	if next!=score:
		score=next;scored.emit(score)

func finish_round()->void:
	if finish_emitted: return
	complete=true;active=false;finish_emitted=true
	clear_gesture();completed.emit()

func result()->Dictionary:
	var values:Array[int]=[]
	for i in range(4):
		values.append(team_scores[i/2] if mode=="orb_match" else int(actors[i].points))
	return {"scores":values,"ranks":Cup.placements(values),"complete":complete,"started":started,"medals":score,"team":team_scores.duplicate(),"goals":player_goals,"assists":player_assists}

func update_ai(dt:float)->void:
	for i in range(1,4):
		var a:=actors[i]
		a.ai=float(a.ai)-dt
		if a.ai>0: continue
		a.ai=[.54,.35,.19][difficulty-1]+rng.randf_range(.03,.16)
		match mode:
			"rune_claim":
				var best:=-INF
				var dest:Vector2=a.p
				for zi in range(zones.size()):
					var z:=zones[zi]
					if z.contested and float(z.get("contest_age",0.0))>1.25 and a.target.distance_to(z.p)<45:
						a.avoid_zone=zi;a.avoid_until=elapsed+3.5+i*.25
					var dist:float=a.p.distance_to(z.p)
					var value:float=105-dist*.43
					if z.owner==i: value-=40 if i!=1 else 12
					if z.owner<0: value+=25
					if z.owner>=0 and z.owner!=i: value+=8
					if a.avoid_zone==zi and elapsed<float(a.avoid_until): value-=160
					for j in range(1,4):
						if j!=i and actors[j].target.distance_to(z.p)<45: value-=24
					if z.contested: value-=12+minf(85,float(z.get("contest_age",0))*25)
					value+=rng.randf_range(-14,14)
					if value>best: best=value;dest=z.p+Vector2.from_angle(i*TAU/3)*17
				a.target=clamp_field(dest)
			"orb_match":
				var team:=i/2
				var partner:=i^1
				var predicted:=clamp_field(ball+ball_v*.24)
				var attack_y:=TOP if team==0 else BOTTOM
				var defend_y:=BOTTOM if team==0 else TOP
				var goal:=Vector2(214+rng.randf_range(-35,35),attack_y)
				var my_dist:float=a.p.distance_to(ball)
				var partner_dist:float=actors[partner].p.distance_to(ball)
				var nearer:bool=my_dist<partner_dist-3 or (absf(my_dist-partner_dist)<=3 and i<partner)
				if a.p.distance_to(ball)<39 and a.kick<=0:
					var direction:Vector2=(goal-ball).normalized()
					if ball_stall>1.0 or absf(ball.x-214)>158:
						direction=(Vector2(214,lerpf(ball.y,float(attack_y),.52))-ball).normalized()
					# Dracos who face their own net take a safer sideways clearance.
					if absf(ball.y-defend_y)<95 and absf(direction.x)<.26: direction=(goal+Vector2(70 if ball.x<214 else -70,0)-ball).normalized()
					kick_ball(i,direction,[350.,395.,445.][difficulty-1])
				if nearer:
					a.target=predicted-(goal-predicted).normalized()*17
				else:
					var defend_x:=clampf(ball.x,GOAL_X.x+9,GOAL_X.y-9)
					a.target=Vector2(defend_x,lerpf(float(defend_y),ball.y,.22))
			"storm_circle":
				# Reaction time and imperfect sampling differ by difficulty.
				var best:=-INF
				var dest:Vector2=a.p
				for j in range(11):
					var p:Vector2=a.p if j==0 else clamp_field(a.p+Vector2.from_angle(j*TAU/10)*rng.randf_range(65,116))
					var utility:float=-p.distance_to(a.p)*.095+rng.randf_range(-8,8)
					for h in hazards:
						var due:float=h.warn-h.age
						var awareness:float=[.66,.82,1.12][difficulty-1] + float(i-2)*.10
						if due<awareness and h.age<h.warn+.6:
							utility-=maxf(0,float(h.r)+38-p.distance_to(h.p))*2.8
					for other in actors:
						if other.id!=i: utility-=maxf(0,43-p.distance_to(other.p))*.38
					if utility>best: best=utility;dest=p
				a.target=dest

func move_actors(dt:float)->void:
	for i in range(4):
		var a:=actors[i]
		var p:Vector2=a.p
		var vec:Vector2=a.target-p
		var pace:float=154 if i==0 else [108.,128.,146.][difficulty-1]
		if a.stun>0: pace*=.28
		var desired:=vec.normalized()*minf(vec.length()*7,pace) if vec.length()>2 else Vector2.ZERO
		a.v=Vector2(a.v).move_toward(desired,dt*590)
		a.p=clamp_field(p+Vector2(a.v)*dt)
		var travel:Vector2=a.p-p
		if i==0: player_distance+=travel.length()
		a.gait=float(a.gait)+travel.length()/24
		if absf(travel.x)>0.15: a.face=signf(travel.x)
	# Gentle body contacts: no teleporting or attacking other Dracos.
	for i in range(4):
		for j in range(i+1,4):
			var d:Vector2=actors[j].p-actors[i].p
			var dist:=d.length()
			if dist<28:
				var n:=d/dist if dist>.01 else Vector2.from_angle((i+j)*1.9)
				var push:=n*(28-dist)*.46
				actors[i].p=clamp_field(Vector2(actors[i].p)-push)
				actors[j].p=clamp_field(Vector2(actors[j].p)+push)

func step_zones(dt:float)->void:
	for z in zones:
		var present:Array[int]=[]
		for i in range(4):
			if actors[i].p.distance_to(z.p)<=42: present.append(i)
		z.contested=present.size()>1
		z.contest_age=float(z.get("contest_age",0.0))+dt if z.contested else 0.0
		if present.size()==1 and z.owner!=present[0]:
			if z.candidate!=present[0]: z.candidate=present[0];z.hold=0.0
			z.hold=float(z.hold)+dt
			if z.hold>=[.75,.90,1.05][difficulty-1]:
				z.owner=z.candidate;z.hold=0.0;z.tick=0.0
				actors[z.owner].points=int(actors[z.owner].points)+2
				sparks(z.p,actor_color(int(z.owner)),14)
				notice(z.p-Vector2(0,18),"Conquistada! +2",actor_color(int(z.owner)))
				if z.owner==0: cue.emit("capture")
		else: z.hold=0.0;z.candidate=-1
		if z.owner>=0 and not z.contested:
			z.tick=float(z.tick)+dt
			if z.tick>=1.4:
				z.tick=float(z.tick)-1.4
				actors[z.owner].points=int(actors[z.owner].points)+1
		else: z.tick=0.0

func kick_ball(i:int,direction:Vector2,speed:float)->void:
	if goal_pause>0 or direction.length_squared()<.25 or actors[i].kick>0 or actors[i].p.distance_to(ball)>51: return
	ball_v=direction.normalized()*speed
	last_touch=i
	ball_striker=i;ball_contact_grace=.17;ball_stall=0
	if i==0: last_player_setup=true
	elif i>=2: last_player_setup=false
	actors[i].kick=.70
	sparks(ball,actor_color(i),8)
	if i==0: player_kicks+=1;cue.emit("kick")
	elif i==1: cue.emit("bump")

func step_orb(dt:float)->void:
	var before:=ball
	ball_contact_grace=maxf(0.0,ball_contact_grace-dt)
	ball_stall=ball_stall+dt if ball_v.length()<20 else 0.0
	ball+=ball_v*dt
	ball_v=ball_v.move_toward(Vector2.ZERO,dt*165)
	# Wide goal mouths are the only openings. Side walls reflect momentum.
	if ball.x<29 or ball.x>W-29:
		ball.x=clampf(ball.x,29,W-29);ball_v.x*=-.72
	if ball.y<TOP+8 or ball.y>BOTTOM-8:
		if ball.x>GOAL_X.x and ball.x<GOAL_X.y:
			add_goal(0 if ball.y<TOP+8 else 1)
			return
		ball.y=clampf(ball.y,TOP+8,BOTTOM-8);ball_v.y*=-.68
	# Body dribbles use real contact impulse, not a proximity goal.
	for i in range(4):
		if i==ball_striker and ball_contact_grace>0: continue
		var a:=actors[i];var d:Vector2=ball-a.p;var dist:=d.length()
		if dist<27:
			var normal:=d/dist if dist>.01 else (ball-before).normalized()
			if normal==Vector2.ZERO: normal=Vector2(0,-1 if i/2==0 else 1)
			ball=a.p+normal*27
			var impulse:=maxf(32,Vector2(a.v).dot(normal)*1.32)
			if ball_v.dot(normal)<impulse:
				ball_v=ball_v.slide(normal)+normal*impulse
				if impulse>45:
					last_touch=i
					if i>=2: last_player_setup=false
	# A stalled ball against a wall or a crowd is released toward the middle
	# with a modest impulse, never placed directly in a goal.
	if ball_stall>1.75:
		var trapped:=ball.x<49 or ball.x>W-49 or ball.y<TOP+30 or ball.y>BOTTOM-30
		var crowded:=0
		for a in actors:
			if a.p.distance_to(ball)<38: crowded+=1
		if trapped or crowded>=2:
			var outward:=Vector2(214,313)-ball
			if outward.length()<35: outward=Vector2(90 if ball.x<214 else -90,50)
			ball_v=outward.normalized()*155;ball_stall=0.0
	ball_v=ball_v.limit_length(520)

func add_goal(team:int)->void:
	if goal_pause>0: return
	team_scores[team]+=1;goal_scorer=last_touch
	if team==0:
		if last_touch==0:
			player_goals+=1;orb_medals+=8
		elif last_player_setup and player_kicks>0:
			player_assists+=1;orb_medals+=4
		elif player_distance>=210 and last_touch==1: orb_medals+=2
		cue.emit("goal")
	else: cue.emit("miss")
	ball_v=Vector2.ZERO;goal_pause=1.65
	sparks(ball,PLAYER if team==0 else TEAM_B,24)
	notice(Vector2(214,315),"GOL DA SUA DUPLA!" if team==0 else "GOL DOS RIVAIS",PLAYER if team==0 else TEAM_B,1.55)

func reset_kickoff()->void:
	ball=Vector2(214,313);ball_v=Vector2.ZERO;last_touch=-1;last_player_setup=false;ball_contact_grace=0;ball_stall=0;ball_striker=-1
	for a in actors:
		a.p=a.home;a.target=a.home;a.v=Vector2.ZERO;a.kick=.25
	kick_candidate=false;held=false

func spawn_storm()->void:
	var p:=Vector2(rng.randf_range(68,W-68),rng.randf_range(138,490))
	if rng.randf()<.59:
		var a:=actors[rng.randi_range(0,3)]
		p=Vector2(a.p)+Vector2(rng.randf_range(-45,45),rng.randf_range(-45,45))
	p=p.clamp(Vector2(62,128),Vector2(W-62,BOTTOM-42))
	var radius:=rng.randf_range(37,55)+float(difficulty-1)*8
	var threatened:Array[int]=[]
	for a in actors:
		if a.p.distance_to(p)<radius+8: threatened.append(int(a.id))
	hazards.append({"p":p,"r":radius,"age":0.0,"warn":[1.35,1.06,.86][difficulty-1],"hit":[],"threatened":threatened,"resolved":false})
	if p.distance_to(actors[0].p)<145: cue.emit("warning")

func step_storm(dt:float)->void:
	storm_spawn-=dt
	if storm_spawn<=0:
		storm_spawn=[1.12,.83,.59][difficulty-1]
		spawn_storm()
	for a in actors:
		if a.stun<=0:
			a.safe=float(a.safe)+dt
			if a.safe>=1:
				a.safe=float(a.safe)-1.0;a.points=int(a.points)+1
	for i in range(hazards.size()-1,-1,-1):
		var h:=hazards[i]
		h.age=float(h.age)+dt
		if h.age>=h.warn and h.age<=h.warn+.40:
			if not bool(h.get("resolved",false)):
				h.resolved=true
				for id in h.get("threatened",[]):
					if actors[id].p.distance_to(h.p)>h.r+8 and actors[id].stun<=0:
						actors[id].points=int(actors[id].points)+2
						if id==0:
							sparks(actors[id].p,PLAYER,8);notice(actors[id].p-Vector2(0,18),"+2 Desvio!",PLAYER);cue.emit("capture")
			for a in actors:
				if a.id in h.hit or a.p.distance_to(h.p)>h.r: continue
				h.hit.append(a.id)
				if a.stun>0: continue
				a.shield=int(a.shield)-1
				a.points=maxi(0,int(a.points)-3)
				a.stun=1.5 if a.shield<=0 else .62
				if a.shield<=0: a.shield=3
				sparks(a.p,Color("#cfb8ff"),12)
				if a.id==0: cue.emit("shield");notice(a.p-Vector2(0,18),"Bolha de proteção!",PLAYER)
		if h.age>h.warn+.60: hazards.remove_at(i)

func actor_color(i:int)->Color:
	if mode=="orb_match": return PLAYER if i<2 else TEAM_B
	if i==0: return PLAYER
	return [PLAYER,Color("#ffad84"),Color("#d5b0ff"),Color("#f9d773")][i]
func sparks(p:Vector2,c:Color,count:int)->void:
	for i in range(count):
		if particles.size()>=120: particles.pop_front()
		particles.append({"p":p,"v":Vector2.from_angle(rng.randf_range(0,TAU))*rng.randf_range(30,95),"life":rng.randf_range(.25,.68),"c":c})
func notice(p:Vector2,message:String,c:Color,seconds:=.85)->void:
	if notices.size()>=8: notices.pop_front()
	notices.append({"p":p,"text":message,"c":c,"life":seconds})

func text_at(s:String,p:Vector2,fs:int,col:Color=CREAM,width:float=-1.0,align:int=HORIZONTAL_ALIGNMENT_LEFT)->void:
	draw_string(FONT,p,s,align,width,fs,col)
func actor_draw(a:Dictionary)->void:
	var p:Vector2=a.p
	var col:=actor_color(int(a.id))
	draw_circle(p+Vector2(0,5),21,Color(.04,.03,.09,.37))
	draw_circle(p+Vector2(0,4),19,Color(col.r,col.g,col.b,.16))
	draw_arc(p+Vector2(0,4),20,0,TAU,36,col,2.1,true)
	var info:=Design.form(int(a.spec),growth_stage)
	var region:Rect2=info.region
	var h:=56.0+float(growth_stage)*2
	var wh:=Vector2(h*region.size.x/region.size.y,h)
	var bob:float=0.0 if Vector2(a.v).length()<14 else sin(float(a.gait)*TAU)*1.1
	draw_set_transform((p+Vector2(0,8+bob))*size/Vector2(W,H),0,size/Vector2(W,H)*Vector2(a.face,1))
	Design.draw(self,info,Rect2(-wh.x*.5,-wh.y,wh.x,wh.y),clock,float(a.gait),clampf(Vector2(a.v).length()/100.0,0,1),Color(1,1,1,.74 if a.stun>0 else 1.0),0,0,Vector2.ZERO,int(a.spec),growth_stage)
	draw_set_transform(Vector2.ZERO,0,size/Vector2(W,H))
	if a.stun>0: draw_arc(p-Vector2(0,22),32,0,TAU,42,Color(.75,.67,1,.73),2.0,true)
	if a.id==0:
		draw_colored_polygon(PackedVector2Array([p+Vector2(-5,-h-4),p+Vector2(5,-h-4),p+Vector2(0,-h+3)]),PLAYER)
	text_at("VOCÊ" if a.id==0 else RIVAL_NAMES[a.id],p+Vector2(-35,23),11,col,70,HORIZONTAL_ALIGNMENT_CENTER)

func draw_zone(z:Dictionary)->void:
	var p:Vector2=z.p
	var col:=Color("#ded3a2") if z.owner<0 else actor_color(int(z.owner))
	draw_circle(p,43,Color(.09,.10,.18,.61))
	draw_circle(p,37,Color(col.r,col.g,col.b,.16))
	draw_arc(p,43,0,TAU,52,col,3,true)
	draw_arc(p,32,0,TAU,42,col.darkened(.25),1.4,true)
	for i in range(6):
		var q:=p+Vector2.from_angle(i*TAU/6)*37
		Art.gem(self,q,5,i)
	Art.gem(self,p,18,int(z.owner)+species+1,1 if z.owner>=0 else 0,.93)
	if z.owner>=0 and actors[int(z.owner)].p.distance_to(p)>42: text_at("VOCÊ" if z.owner==0 else RIVAL_NAMES[z.owner],p+Vector2(-46,56),12,col,92,HORIZONTAL_ALIGNMENT_CENTER)
	if z.contested:
		draw_arc(p,47,clock*2,clock*2+TAU*.76,48,TEAM_B,4,true)
		text_at("DISPUTA",p+Vector2(-38,-49),12,CREAM,76,HORIZONTAL_ALIGNMENT_CENTER)
	elif z.candidate>=0:
		draw_arc(p,48,-PI*.5,-PI*.5+TAU*clampf(float(z.hold)/[.75,.90,1.05][difficulty-1],0,1),50,actor_color(int(z.candidate)),4,true)

func draw_court()->void:
	draw_rect(FIELD,Color(.13,.30,.25,.16))
	draw_rect(FIELD.grow(-2),Color(.98,.88,.58,.70),false,2)
	var middle:=Vector2(214,313)
	draw_line(Vector2(FIELD.position.x,middle.y),Vector2(FIELD.end.x,middle.y),Color(.91,.84,.64,.55),1.8,true)
	draw_arc(middle,57,0,TAU,48,Color(.94,.87,.67,.55),1.8,true)
	for team in range(2):
		var y:=TOP+3 if team==0 else BOTTOM-3
		var c:=TEAM_B if team==0 else PLAYER
		var sign_y:=1 if team==0 else -1
		draw_rect(Rect2(GOAL_X.x-3,minf(y,y-sign_y*17),GOAL_X.y-GOAL_X.x+6,17),Color(c.r,c.g,c.b,.31))
		for i in range(8):
			var x:=lerpf(GOAL_X.x,GOAL_X.y,float(i)/7)
			draw_line(Vector2(x,y),Vector2(x,y-sign_y*17),Color(c.r,c.g,c.b,.55),1.8)
		draw_line(Vector2(GOAL_X.x,y),Vector2(GOAL_X.y,y),Color("#332a47"),7,true)
		draw_line(Vector2(GOAL_X.x,y),Vector2(GOAL_X.y,y),c,3.8,true)
		draw_circle(Vector2(GOAL_X.x,y),5,c);draw_circle(Vector2(GOAL_X.y,y),5,c)
	draw_circle(ball+Vector2(0,4),13,Color(.04,.04,.08,.44))
	draw_circle(ball,12,Color("#358f91"))
	draw_arc(ball,12,0,TAU,32,CREAM,2,true)
	Art.gem(self,ball,10,species+2,1)
	if kick_candidate and held:
		var a:Vector2=actors[0].p
		var direction:Vector2=(aim-touch_origin).normalized()
		draw_line(ball,ball+direction*74,PLAYER,3,true)
		draw_circle(ball+direction*74,4,PLAYER)
		draw_arc(a,32,0,TAU,36,PLAYER,1.7,true)

func draw_storm()->void:
	for h in hazards:
		var p:Vector2=h.p;var r:float=h.r
		if h.age<h.warn:
			var u:=clampf(float(h.age)/float(h.warn),0,1)
			draw_circle(p,r,Color(.64,.35,.84,.10+.19*u))
			draw_arc(p,r,0,TAU,52,Color("#e4b1ff"),2,true)
			draw_arc(p,r+4,-PI*.5,-PI*.5+TAU*u,48,Color("#ffdf99"),3.5,true)
			draw_line(p-Vector2(7,7),p+Vector2(7,7),CREAM,2,true)
			draw_line(p+Vector2(-7,7),p+Vector2(7,-7),CREAM,2,true)
		else:
			var u:=clampf((float(h.age)-float(h.warn))/.60,0,1)
			draw_circle(p,r*(.55+u*.60),Color(.70,.61,1,.4*(1-u)))
			for i in range(8):
				var q:=p+Vector2.from_angle(i*TAU/8+u)*r*u
				Art.gem(self,q,9*(1-u)+3,(species+i)%6,0,1-u)
			draw_arc(p,r*(.55+u*.60),0,TAU,48,Color(1,.93,.84,1-u),3,true)

func _draw()->void:
	if size.x<=0 or actors.is_empty() or backdrop==null: return
	draw_set_transform(Vector2.ZERO,0,size/Vector2(W,H))
	draw_texture_rect(backdrop,Rect2(0,60,W,H-60),false)
	draw_rect(Rect2(0,60,W,H-60),Color(.03,.03,.10,.16))
	match mode:
		"rune_claim":
			for z in zones: draw_zone(z)
		"orb_match": draw_court()
		"storm_circle": draw_storm()
	if started and not kick_candidate and actors[0].p.distance_to(actors[0].target)>12:
		var dest:Vector2=actors[0].target
		draw_arc(dest,11,0,TAU,32,Color(.62,1,.83,.65),1.7,true)
		draw_circle(dest,3,PLAYER)
	var order:=actors.duplicate()
	order.sort_custom(func(a,b): return a.p.y<b.p.y)
	for a in order: actor_draw(a)
	for spark in particles:
		draw_circle(spark.p,2.7,Color(spark.c.r,spark.c.g,spark.c.b,clampf(float(spark.life)*2,0,1)))
	for n in notices:
		var p:Vector2=n.p+Vector2(0,-15*(1.0-minf(1,float(n.life))))
		draw_string(FONT,p-Vector2(123,0),n.text,HORIZONTAL_ALIGNMENT_CENTER,246,15,n.c)
	draw_rect(Rect2(0,0,W,60),Color("#211b39f5"))
	for i in range(4):
		var x:=float(i)*107
		var col:=actor_color(i)
		draw_rect(Rect2(x+2,3,104,54),Color("#304357") if i==0 else Color("#2d2546"))
		draw_line(Vector2(x+8,54),Vector2(x+99,54),col,2)
		text_at("VOCÊ" if i==0 else RIVAL_NAMES[i],Vector2(x+3,20),12,col,101,HORIZONTAL_ALIGNMENT_CENTER)
		var raw:int=team_scores[i/2] if mode=="orb_match" else int(actors[i].points)
		text_at(str(raw)+" ⚪" if mode=="orb_match" else str(raw),Vector2(x+3,43),20,CREAM,101,HORIZONTAL_ALIGNMENT_CENTER)
		if mode=="storm_circle":
			for j in range(3): draw_circle(Vector2(x+33+j*20,50),2.7,col if j<actors[i].shield else Color("#4b4359"))
	draw_rect(Rect2(0,H-30,W,30),Color("#211b39e8"))
	var message:="Conquiste e mantenha runas" if mode=="rune_claim" else "Sua dupla (verde) ataca para cima" if mode=="orb_match" else "Desvie das áreas sinalizadas · +2 por esquiva"
	text_at(message,Vector2(4,H-10),13,CREAM,W-8,HORIZONTAL_ALIGNMENT_CENTER)
	if not started:
		draw_rect(Rect2(32,248,364,91),Color("#211b39ee"))
		draw_rect(Rect2(32,248,364,91),PLAYER,false,1.4)
		text_at("TOQUE PARA COMEÇAR",Vector2(37,278),19,PLAYER,354,HORIZONTAL_ALIGNMENT_CENTER)
		text_at("Arraste ou toque para guiar o Draco",Vector2(37,308),14,CREAM,354,HORIZONTAL_ALIGNMENT_CENTER)
