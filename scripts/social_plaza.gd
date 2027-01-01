extends Control
const Design=preload("res://scripts/draco_design.gd")
# A quiet shared space; no competition, currency or automatic care farming.
signal interaction(kind:String,who:String,species:int)
signal walked(distance:float)
const Pet=preload("res://scripts/pet_state.gd")
const Pointer=preload("res://scripts/touch_pointer.gd")
const Frames=preload("res://scripts/draco_motion_frames.gd")
const FONT=preload("res://fonts/Nunito_700Bold.ttf")
const BG=preload("res://assets/social_plaza.webp")
const W:=440.0
const H:=550.0
const FIELD:=Rect2(73,163,294,353)
const WALK_NAMES:=["flamy","aqualy","leafy","sky","lumy","shadow"]
const SPOTS:={"fountain":Vector2(221,180),"flowers":Vector2(98,319),"chime":Vector2(342,249),"bench":Vector2(121,441)}
const HIT:={"fountain":Rect2(135,42,174,132),"flowers":Rect2(0,223,81,103),"chime":Rect2(352,116,88,130),"bench":Rect2(0,363,93,92)}
const PROP_TITLES:={"fountain":"Fonte","flowers":"Flores","chime":"Sinos","bench":"Banco"}
const TEAL:=Color("#a4ffe0")
var members:Array[Dictionary]=[]
var actors:Array[Dictionary]=[]
var pointer:=Pointer.new()
var rng:=RandomNumberGenerator.new()
var fixed_seed:=-1
var clock:=0.0
var enabled:=true
var origin:=Vector2.ZERO
var dragging:=false
var pending:=""
var partner:=-1
var ball:=Vector2(318,421)
var ball_v:=Vector2.ZERO
var ball_phase:=""
var ball_until:=0.0
var ball_receiver:=-1
var distance_buffer:=0.0
var notices:Array[Dictionary]=[]
var player_style:=StyleBoxFlat.new()
var visitor_style:=StyleBoxFlat.new()

static func roster(pet:Pet)->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	if not pet.born: return result
	result.append({"name":pet.pet_name,"spec":pet.species,"stage":pet.growth_stage(),"resident":true,"pace":pet.movement_factor()})
	pet.sync_current()
	var used:Array=[pet.species]
	for i in range(Pet.COLLECTION_LIMIT):
		if i==pet.slot_id or not pet.collection.has(str(i)): continue
		var entry:Dictionary=pet.collection[str(i)]
		if entry.sleeping or float(entry.needs[4])<60 or float(entry.needs[2])<30 or float(entry.needs[0])<18 or entry.get("condition","healthy")!="healthy": continue
		result.append({"name":str(entry.name),"spec":int(entry.species),"stage":pet.growth_stage_for(float(entry.growth_seconds)),"resident":true,"pace":clampf(float(entry.needs[2])/90.0,.45,1.0)})
		used.append(int(entry.species))
		if result.size()==4: return result
	var names:=["Nimbo","Faísca","Lótus","Aurora","Musgo"]
	for i in range(1,6):
		var spec:int=(pet.species+[0,2,3,5,1,4][i])%6
		if spec in used: continue
		result.append({"name":names[i-1],"spec":spec,"stage":[1,2,3,4,2][i-1],"resident":false,"pace":1.0})
		if result.size()==4: break
	return result

func _ready()->void:
	mouse_filter=MOUSE_FILTER_STOP
	clip_contents=true
	player_style.bg_color=Color("#163b3ce8");player_style.set_corner_radius_all(7)
	visitor_style.bg_color=Color("#29213de0");visitor_style.set_corner_radius_all(7)
	rng.seed=fixed_seed if fixed_seed>=0 else Time.get_ticks_usec()
	var starts:=[Vector2(214,481),Vector2(120,238),Vector2(325,286),Vector2(245,351)]
	for i in range(members.size()):
		var m:Dictionary=members[i]
		var a:Dictionary=m.duplicate()
		a.merge({"id":i,"p":starts[i],"target":starts[i],"v":Vector2.ZERO,"face":1.0 if i!=2 else -1.0,"gait":0.0,"until":0.0,"action":"","ai":1.8+i*.75})
		set_appearance(a,int(m.stage))
		var path:String="res://assets/motion_walk_"+WALK_NAMES[int(m.spec)]+".webp"
		a.walk=load(path);a.frames=Frames.for_path(path)
		actors.append(a)
	queue_redraw()

func set_appearance(a:Dictionary,stage:int)->void:
	var spec:int=a.spec
	var tex:Texture2D=preload("res://assets/pets.webp")
	var index:=spec;var rows:=2
	if stage==4: tex=preload("res://assets/guardians.webp")
	elif stage in [0,2,3]:
		tex=preload("res://assets/growth.webp");rows=6;index+=0 if stage==0 else 6 if stage==2 else 12
	var tile:=Vector2i(tex.get_size()/Vector2(3,rows))
	var cell:=Rect2i(Vector2i(index%3,index/3)*tile,tile)
	var used:=tex.get_image().get_region(cell).get_used_rect()
	a.stage=stage;a.stand=tex
	a.region=Rect2(cell.position+used.position,used.size) if used.has_area() else Rect2(cell)

func clamp_point(p:Vector2)->Vector2:
	return p.clamp(FIELD.position,FIELD.end)

func clear_gesture()->void:
	pointer.reset();dragging=false
	if actors.is_empty(): return
	cancel_task()
	actors[0].target=actors[0].p
	actors[0].v=Vector2.ZERO

func cancel_task()->void:
	pending="";partner=-1
	if ball_phase!="": ball_phase="";ball_receiver=-1
	if not actors.is_empty(): actors[0].action="";actors[0].until=0.0

func actor_height(a:Dictionary)->float:
	return float([64,72,80,91,98][int(a.stage)])*lerpf(.75,1.0,clampf((float(a.p.y)-FIELD.position.y)/FIELD.size.y,0,1))

func _gui_input(event:InputEvent)->void:
	if not enabled or actors.is_empty(): return
	var read:=pointer.read(event,size,Vector2(W,H))
	if read.is_empty(): return
	var p:Vector2=read.position
	match str(read.phase):
		"down": origin=p;dragging=false
		"move":
			if origin.distance_to(p)>15: dragging=true
			if dragging:
				cancel_task();actors[0].target=clamp_point(p)
		"up":
			if not dragging: select(p)
			dragging=false
		"cancel": clear_gesture()
	accept_event()

func select(p:Vector2)->void:
	if actors.is_empty() or not enabled: return
	# Repeated taps during a reaction are ignored rather than restarting it.
	if pending!="" and pending!="greet" and SPOTS.has(pending) and HIT[pending].has_point(p): return
	if clock<float(actors[0].until) and (p.distance_to(actors[0].p-Vector2(0,actor_height(actors[0])*.48))<35): return
	cancel_task()
	var sorted:=actors.duplicate()
	sorted.sort_custom(func(a,b):return a.p.y>b.p.y)
	for a in sorted:
		if p.distance_to(a.p-Vector2(0,actor_height(a)*.48))<maxf(22,actor_height(a)*.44):
			if a.id==0:
				actors[0].target=actors[0].p;react(a,"cuddle",.8)
				return
			partner=int(a.id);pending="greet"
			a.target=a.p
			return
	if p.distance_to(ball)<29:
		pending="ball";return
	for key in HIT:
		if HIT[key].has_point(p):
			pending=key;actors[0].target=SPOTS[key];return
	if FIELD.grow(12).has_point(p): actors[0].target=clamp_point(p)

func react(a:Dictionary,kind:String,seconds:float)->void:
	a.action=kind;a.until=clock+seconds;a.target=a.p
	a.ai=clock+seconds+1.0
func notify(kind:String,who:Dictionary)->void:
	interaction.emit(kind,str(who.name),int(who.spec))
func mark(kind:String,p:Vector2,seconds:float)->void:
	notices.append({"kind":kind,"p":p,"start":clock,"end":clock+seconds})
	if notices.size()>12: notices.pop_front()

func _process(delta:float)->void:
	advance(minf(delta,.08))
	queue_redraw()

func advance(dt:float)->void:
	if not enabled or actors.is_empty() or dt<=0: return
	clock+=dt
	var player:Dictionary=actors[0]
	if pending=="greet" and partner>0 and partner<actors.size():
		var other:Dictionary=actors[partner]
		other.target=other.p
		var offset:Vector2=player.p-other.p
		if offset.length()<.1: offset=Vector2.LEFT
		player.target=clamp_point(other.p+offset.normalized()*43)
	elif pending=="ball":
		var offset:Vector2=player.p-ball
		if offset.length()<.1: offset=Vector2.LEFT
		player.target=clamp_point(ball+offset.normalized()*20)
	for i in range(actors.size()):
		var a:Dictionary=actors[i]
		if clock>=float(a.until): a.action=""
		if i>0 and i!=partner and i!=ball_receiver and clock>=float(a.ai) and a.action=="":
			if a.p.distance_to(a.target)<9:
				var options:=[Vector2(102,319),Vector2(220,185),Vector2(338,250),Vector2(122,438),Vector2(315,379),Vector2(250,470)]
				# Species and age shape the places they choose; older visitors linger.
				a.target=clamp_point(options[(int(a.spec)+rng.randi_range(0,3))%options.size()]+Vector2(rng.randf_range(-18,18),rng.randf_range(-12,12)))
				a.ai=clock+rng.randf_range(4,7)+float(a.stage)*.8
			else: a.ai=clock+1.0
		var goal:Vector2=a.target-a.p
		var pace:float=(139.0 if i==0 else 78.0+float(int(a.spec)%3)*7.0)*float(a.pace)
		if i>0: pace*=lerpf(1.12,.73,float(a.stage)/4)
		var desire:=goal.normalized()*minf(pace,goal.length()*5.2) if goal.length()>2.0 else Vector2.ZERO
		if a.action!="": desire=Vector2.ZERO
		a.v=a.v.lerp(desire,1.0-exp(-dt*10))
		var old:Vector2=a.p
		a.p=clamp_point(a.p+a.v*dt)
		if absf(a.v.x)>9: a.face=signf(a.v.x)
		a.gait+=old.distance_to(a.p)/15.0
		# Small local separation; no warping or sprite stretching.
		for j in range(i):
			var b:Dictionary=actors[j]
			var difference:Vector2=a.p-b.p
			if difference.length()>0.1 and difference.length()<30.0:
				a.p=clamp_point(a.p+difference.normalized()*minf(30.0-difference.length(),dt*45.0))
		if i==0:
			distance_buffer+=old.distance_to(a.p)
			if distance_buffer>=28:
				walked.emit(distance_buffer);distance_buffer=0
	if pending=="greet" and partner>0:
		var other:Dictionary=actors[partner]
		if player.p.distance_to(other.p)<=51:
			player.face=1.0 if other.p.x>=player.p.x else -1.0;other.face=-player.face
			react(player,"greet",1.1);react(other,"greet",1.1)
			mark("greet",(player.p+other.p)*.5-Vector2(0,67),1.3)
			notify("greet",other);pending="";partner=-1
	elif pending=="ball" and player.p.distance_to(ball)<31:
		pending="";start_pass()
	elif SPOTS.has(pending) and player.p.distance_to(SPOTS[pending])<10:
		var kind:=pending;pending=""
		react(player,kind,1.5 if kind!="bench" else 2.8)
		mark(kind,Vector2(220,119) if kind=="fountain" else Vector2(56,273) if kind=="flowers" else Vector2(387,188) if kind=="chime" else player.p-Vector2(0,56),2.0)
		notify(kind,player)
	update_ball(dt)
	for i in range(notices.size()-1,-1,-1):
		if clock>=float(notices[i].end): notices.remove_at(i)

func start_pass()->void:
	if actors.size()<2: return
	var player:Dictionary=actors[0]
	var best:=INF;ball_receiver=-1
	for i in range(1,actors.size()):
		var d:float=actors[i].p.distance_to(ball)
		if d<best: best=d;ball_receiver=i
	if ball_receiver<0: return
	var receiver:Dictionary=actors[ball_receiver]
	receiver.target=receiver.p;receiver.face=-1.0 if receiver.p.x>player.p.x else 1.0
	player.face=-receiver.face
	react(player,"pass",.65)
	ball_phase="out";ball_until=clock+4.0
	ball_v=(receiver.p-ball).normalized()*maxf(210,best*1.85)
	mark("pass",ball,0.55)

func update_ball(dt:float)->void:
	if ball_v.length()>.1:
		ball+=ball_v*dt
		var bounded:=clamp_point(ball)
		if bounded.x!=ball.x: ball_v.x*=-.45
		if bounded.y!=ball.y: ball_v.y*=-.45
		ball=bounded
		ball_v=ball_v.move_toward(Vector2.ZERO,dt*(40 if ball_phase!="" else 140))
	if ball_phase=="" or ball_receiver<=0: return
	var receiver:Dictionary=actors[ball_receiver]
	var player:Dictionary=actors[0]
	if ball_phase=="out" and ball.distance_to(receiver.p)<24:
		react(receiver,"pass",.6);mark("pass",ball,.55)
		ball_phase="back";ball_v=(player.p-ball).normalized()*maxf(205,ball.distance_to(player.p)*1.8)
	elif ball_phase=="back" and ball.distance_to(player.p)<24:
		ball_v*=.15;react(player,"greet",.65);mark("greet",player.p-Vector2(0,62),1.0)
		notify("pass",receiver);ball_phase="";ball_receiver=-1
	elif clock>ball_until or ball_v.length()<12:
		ball_phase="";ball_receiver=-1

func _draw()->void:
	draw_set_transform(Vector2.ZERO,0,size/Vector2(W,H))
	draw_texture_rect(BG,Rect2(0,0,W,H),false)
	# A real continuously flowing fountain blends into the painted stone.
	for i in range(5):
		var t:=fposmod(clock*.48+i*.22,1.0)
		var angle:=TAU*i/5.0
		var p:=Vector2(220+cos(angle)*26*t,111+sin(angle)*9*t+8*t)
		draw_circle(p,1.5,Color(0.82,0.98,1.0,sin(PI*t)*.8))
	for i in range(3):
		var t:=fposmod(clock*.38+i/3.0,1.0)
		draw_arc(Vector2(220,127),9+24*t,0,TAU,30,Color(.72,.96,1,(1-t)*.34),1.1,true)
	if actors.is_empty(): return
	if pending!="" or actors[0].p.distance_to(actors[0].target)>12:
		var p:Vector2=actors[0].target
		draw_arc(p,11,0,TAU,36,Color(.7,1,.87,.65),1.5,true)
		draw_circle(p,3,TEAL)
	var order:=actors.duplicate()
	order.sort_custom(func(a,b):return a.p.y<b.p.y)
	var drawn_ball:=false
	for a in order:
		if not drawn_ball and ball.y<a.p.y: draw_ball();drawn_ball=true
		draw_actor(a)
	if not drawn_ball: draw_ball()
	for n in notices:
		var f:=clampf((clock-float(n.start))/(float(n.end)-float(n.start)),0,1)
		var p:Vector2=n.p
		match str(n.kind):
			"greet":
				draw_string(FONT,p+Vector2(-11,-18*f),"♥",HORIZONTAL_ALIGNMENT_LEFT,-1,25,Color(1,.74,.76,1-f))
			"fountain","chime","pass":
				for i in range(5):
					var angle:=i*TAU/5
					var q:=p+Vector2(cos(angle),sin(angle))*(7+28*f)
					draw_circle(q,2.6*(1-f)+.7,Color(.79,.96,1,1-f))
			"flowers":
				for i in range(4):
					draw_circle(p+Vector2(-14+i*9,-8-f*24+sin(i+clock*2)*6),3,Color(1,.65,.86,1-f))
			"bench": draw_arc(p,9+f*10,0,TAU,24,Color(.99,.87,.59,1-f),1.4,true)
	draw_set_transform(Vector2.ZERO)

func draw_ball()->void:
	var dark:=Color(.13,.15,.21,.28)
	draw_set_transform(Vector2.ZERO,0,size/Vector2(W,H))
	draw_circle(ball+Vector2(1,4),10,dark)
	draw_circle(ball,10,Color("#ca7847"))
	draw_circle(ball-Vector2(2,2),8,Color("#ffb96d"))
	var spin:=clock*ball_v.length()*.036
	draw_arc(ball,7,spin,spin+PI,14,Color("#75415a"),2,true)
	draw_circle(ball+Vector2(-3,-4),2,Color("#fff2c8"))

func draw_actor(a:Dictionary)->void:
	var p:Vector2=a.p
	var h:=actor_height(a)
	var scale_screen:=size/Vector2(W,H)
	# Elliptical shadow; actual pose is a cropped stage-specific sprite.
	draw_set_transform(p*scale_screen,0,scale_screen*Vector2(1,.28))
	draw_circle(Vector2.ZERO,h*.29,Color(.08,.12,.16,.27))
	var info:=Design.form(int(a.spec),int(a.stage))
	var region:Rect2=info.region
	var bob:=0.0
	var tilt:=0.0
	if a.action=="greet" or a.action=="cuddle":
		bob=sin(PI*clampf((float(a.until)-clock)/1.1,0,1))*5.0
	elif a.action=="flowers": tilt=sin((float(a.until)-clock)*3)*.06
	elif a.action=="pass": tilt=sin(PI*clampf((float(a.until)-clock)/.65,0,1))*.11*a.face
	var wh:=region.size*(h/maxf(1,region.size.y))
	draw_set_transform((p-Vector2(0,bob))*scale_screen,tilt,scale_screen*Vector2(a.face,1))
	Design.draw(self,info,Rect2(-wh.x*.5,-wh.y,wh.x,wh.y),clock,float(a.gait),clampf(Vector2(a.v).length()/100.0,0,1),Color.WHITE,0,0,Vector2.ZERO,int(a.spec),int(a.stage))
	draw_set_transform(Vector2.ZERO,0,scale_screen)
	var title:String=str(a.name).substr(0,18)
	var width:=minf(140,FONT.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+14)
	var name_p:=p+Vector2(-width*.5,8)
	draw_style_box(player_style if a.id==0 else visitor_style,Rect2(name_p,Vector2(width,18)))
	draw_string(FONT,name_p+Vector2(7,13),title,HORIZONTAL_ALIGNMENT_LEFT,int(width-12),12,TEAL if a.id==0 else Color("#fff1cf"))
	if a.id==0:
		draw_colored_polygon(PackedVector2Array([p+Vector2(0,-h-12),p+Vector2(-5,-h-20),p+Vector2(5,-h-20)]),TEAL)
