extends Control
const RearArt=preload("res://scripts/runner_art.gd")
const Props=preload("res://scripts/arcade_prop_art.gd")
# Original Encantics action stations. Simulation is frame-rate independent and
# the player touches the scene, not an overlay of directional buttons.
signal scored(points:int)
signal cue(kind:String)
signal completed
const Pointer=preload("res://scripts/touch_pointer.gd")
const A=preload("res://scripts/arcade_art.gd")
const Games=preload("res://scripts/game_catalog.gd")
const Pet=preload("res://scripts/pet_state.gd")
const Frames=preload("res://scripts/draco_motion_frames.gd")
const FONT=preload("res://fonts/Nunito_700Bold.ttf")
const DISPLAY=preload("res://fonts/Fraunces_700Bold.ttf")
const W:=428.0
const H:=470.0
const FLOOR:=405.0
const CREAM:=Color("#fff4d9")
const GOLD:=Color("#ffda8a")
const WALK_NAMES:=["flamy","aqualy","leafy","sky","lumy","shadow"]
const JUMP_NAMES:=["fire_water","nature_air","light_shadow"]
# Speed, collision radius, arc acceleration and additional hits.
const ELEMENTS:=[
	[515.,17.,0.,1,"Brasa concentrada"],
	[410.,25.,95.,1,"Jato de maré"],
	[380.,23.,-32.,1,"Semente espiral"],
	[640.,12.,0.,2,"Lâmina de vento"],
	[760.,13.,0.,1,"Raio luminoso"],
	[365.,29.,-48.,1,"Pulso lunar"]]
var pointer:=Pointer.new()
var mode:="islands"
var species:=0
var growth_stage:=0
var difficulty:=1
var arena_skin:=0
const RealmBlend=preload("res://scripts/arena_realm_blend.gd")
var realm_blend:=RealmBlend.new()
func set_arena_level(level:int)->void:
	if realm_blend.target<0:realm_blend.reset(arena_skin)
	arena_skin=Games.realm(mode,level)
	realm_blend.change(arena_skin)
	queue_redraw()

var fixed_seed:=-1
var active:=true
var score:=0
var lives:=3
var elapsed:=0.0
var start_delay:=.7
var jump_buffer:=0.0
var flap_buffer:=0.0
var wing_grace:=0.0
var clock:=0.0
var rng:=RandomNumberGenerator.new()
var actor:=Vector2(214,FLOOR)
var velocity:=Vector2.ZERO
var target:=Vector2(214,FLOOR)
var facing:=1.0
var grounded:=true
var started:=false
var cooldown:=0.0
var invulnerable:=0.0
var stream_distance:=0.0
var gait:=0.0
var camera_y:=0.0
var best_platform:=0
var next_platform:=1
var spawn_clock:=0.0
var objects:Array[Dictionary]=[]
var projectiles:Array[Dictionary]=[]
var particles:Array[Dictionary]=[]
var notices:Array[Dictionary]=[]
var held:=false
var aim:=Vector2.ZERO
var drag_anchor:=Vector2.ZERO
var drag_from:=Vector2.ZERO
var blast_buffer:=0.0
var blast_buffer_aim:=Vector2.ZERO
var cargo:=0
var bank:=0
var shrine:=Vector2(214,110)
var flash:=0.0
var walk_tex:Texture2D
var jump_tex:Texture2D
var walk_regions:Array[Rect2]=[]
var jump_regions:Array[Rect2]=[]
var standing_tex:Texture2D
var standing_region:Rect2
var accent:=Color.WHITE
var last_hit:=Vector2.ZERO
var ground_pos:=Vector2(0,FLOOR)
var target_serial:=0

func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_STOP
	clip_contents=true
	accent=Color(Pet.SPECIES[species].color)
	var wp:String="res://assets/motion_walk_"+WALK_NAMES[species]+".webp"
	var jp:String="res://assets/motion_jump_"+JUMP_NAMES[species/2]+".webp"
	walk_tex=load(wp);jump_tex=load(jp)
	walk_regions=Frames.for_path(wp);jump_regions=Frames.for_path(jp)
	var index:=species
	var rows:=2
	standing_tex=preload("res://assets/pets.webp")
	if growth_stage==4: standing_tex=preload("res://assets/guardians.webp")
	elif growth_stage in [0,2,3]:
		standing_tex=preload("res://assets/growth.webp");rows=6
		index+=0 if growth_stage==0 else 6 if growth_stage==2 else 12
	var tile:=Vector2i(standing_tex.get_size()/Vector2(3,rows))
	var cell:=Rect2i(Vector2i(index%3,index/3)*tile,tile)
	var used:=standing_tex.get_image().get_region(cell).get_used_rect()
	standing_region=Rect2(cell.position+used.position,used.size) if used.has_area() else Rect2(cell)
	rng.seed=fixed_seed if fixed_seed>=0 else int(Time.get_ticks_usec())+randi()
	reset_round()
	queue_redraw()

func reset_round()->void:
	objects.clear()
	match mode:
		"islands":
			actor=Vector2(214,405);target=actor;grounded=true;camera_y=0;next_platform=1;best_platform=0
			objects.append({"id":0,"x":214.0,"base":214.0,"y":405.0,"w":124.0,"phase":0.0})
			for i in range(8): spawn_platform()
		"wings":
			actor=Vector2(93,230);target=actor;grounded=false;velocity=Vector2.ZERO
			for i in range(3): spawn_gate(455+i*240)
		"hurdles":
			actor=Vector2(94,FLOOR);target=actor;grounded=true
			for i in range(3): spawn_hurdle(445+i*245)
		"blasts":
			actor=Vector2(214,416);target=actor;grounded=true
			for i in range(4): spawn_target(i)
		"lanterns":
			actor=Vector2(214,355);target=actor;grounded=true;cargo=0
			for i in range(8): spawn_lantern()
			for i in range(difficulty+1): objects.append({"kind":"wisp","p":Vector2(68+i*117,210+i*27),"base":Vector2(68+i*117,210+i*27),"phase":rng.randf()*TAU})
	velocity=Vector2.ZERO

func clear_gesture()->void:
	pointer.reset();held=false;aim=Vector2.ZERO;blast_buffer=0

func _gui_input(event:InputEvent)->void:
	if not active or not is_processing(): return
	var ev:=pointer.read(event,size,Vector2(W,H))
	if ev.is_empty(): return
	var p:Vector2=ev.position.clamp(Vector2(12,45),Vector2(W-12,H-28))
	match ev.phase:
		"down":
			held=true;started=true;aim=p
			match mode:
				"islands":
					target.x=clampf(p.x,27,W-27)
					if grounded: jump_island()
				"wings": flap()
				"hurdles": hurdle_jump()
				"lanterns":
					# Toque longe manda o Draco pra lá; perto dele vira
					# arrasto relativo, sem o dedo cobrindo o Draco.
					drag_anchor=p
					if p.distance_to(actor)>80: target=p
					drag_from=target
		"move":
			aim=p
			if mode=="islands": target.x=clampf(p.x,27,W-27)
			elif mode=="lanterns": target=drag_from+(p-drag_anchor)*1.15
		"up":
			if mode=="blasts" and held: fire(p)
			held=false
		"cancel": clear_gesture()
	accept_event()

func _process(delta:float)->void:
	advance(delta)
	queue_redraw()

func advance(delta:float)->void:
	if not active or not is_finite(delta) or delta<=0: return
	realm_blend.advance(delta)
	var remaining:=minf(delta,.12)
	while remaining>0.0001 and active:
		var step:=minf(remaining,1.0/100.0)
		tick(step)
		remaining-=step

func tick(dt:float)->void:
	clock+=dt
	flash=maxf(0,flash-dt)
	invulnerable=maxf(0,invulnerable-dt)
	cooldown=maxf(0,cooldown-dt)
	jump_buffer=maxf(0,jump_buffer-dt)
	flap_buffer=maxf(0,flap_buffer-dt)
	for i in range(particles.size()-1,-1,-1):
		var p:=particles[i]
		p.life-=dt;p.p+=p.v*dt;p.v.y+=80*dt
		if p.life<=0: particles.remove_at(i)
	for i in range(notices.size()-1,-1,-1):
		notices[i].left-=dt
		if notices[i].left<=0: notices.remove_at(i)
	if not started: return
	elapsed+=dt
	match mode:
		"islands": step_islands(dt)
		"wings": step_wings(dt)
		"hurdles": step_hurdles(dt)
		"blasts": step_blasts(dt)
		"lanterns": step_lanterns(dt)

func gain(n:int,p:Vector2)->void:
	if not active: return
	score=mini(20,score+n)
	scored.emit(score);cue.emit("burst" if mode=="blasts" else "win")
	burst(p,accent,9)
	notices.append({"p":p,"left":.7,"text":"+"+str(n)})
	if score>=20: finish()

func fail(p:Vector2)->void:
	if invulnerable>0 or not active: return
	lives-=1;invulnerable=1.0;flash=.35;last_hit=p;cue.emit("miss")
	burst(p,Color("#ffab8e"),8)
	if lives<=0: finish()

func finish()->void:
	if not active: return
	active=false;clear_gesture();completed.emit()

func burst(p:Vector2,color:Color,count:int)->void:
	for i in range(count):
		particles.append({"p":p,"v":Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(32,110),"life":rng.randf_range(.28,.65),"color":color})
	while particles.size()>95: particles.pop_front()

# Floating islands: a real landing is the only event that advances the score.
func spawn_platform()->void:
	var prev:Dictionary=objects.back()
	var x:=clampf(float(prev.base)+rng.randf_range(-76-difficulty*5,76+difficulty*5),59,W-59)
	objects.append({"id":next_platform,"x":x,"base":x,"y":float(prev.y)-rng.randf_range(57+3*difficulty,70+4*difficulty),"w":117.0-difficulty*14,"phase":rng.randf()*TAU})
	next_platform+=1

func jump_island()->void:
	grounded=false;velocity.y=-390.0;cue.emit("wing")

func island_screen(p:Vector2)->Vector2:
	return p-Vector2(0,camera_y)

func step_islands(dt:float)->void:
	var old_y:=actor.y
	velocity.x=move_toward(velocity.x,clampf((target.x-actor.x)*5.3,-255,255),dt*940)
	actor.x=clampf(actor.x+velocity.x*dt,24,W-24)
	if absf(velocity.x)>9: facing=signf(velocity.x)
	velocity.y+=620*dt;actor.y+=velocity.y*dt
	for platform in objects:
		platform.x=clampf(float(platform.base)+sin(clock*(.75+.3*difficulty)+float(platform.phase))*float(difficulty-1)*9,53,W-53)
		if velocity.y>=0 and old_y<=float(platform.y) and actor.y>=float(platform.y) and absf(actor.x-float(platform.x))<float(platform.w)*.5+16:
			actor.y=platform.y
			if int(platform.id)>best_platform:
				best_platform=int(platform.id);gain(1,island_screen(actor)-Vector2(0,20))
			velocity.y=-390.0;cue.emit("wing")
			break
	if actor.y-camera_y<182:
		camera_y=lerpf(camera_y,actor.y-182,1.0-exp(-dt*8))
	while objects.size()>1 and float(objects[0].y)-camera_y>H+85: objects.pop_front()
	while float(objects.back().y)-camera_y>-140: spawn_platform()
	if actor.y-camera_y>H+55:
		fail(Vector2(actor.x,H-25))
		if active:
			var p:Dictionary=objects[0]
			for entry in objects:
				if int(entry.id)==best_platform: p=entry;break
			actor=Vector2(float(p.x),float(p.y)-1);target.x=actor.x
			velocity=Vector2(0,-350)

# Wind gates: pass through a moving circular gate in free flight, not a pipe.
func spawn_gate(at:float)->void:
	var previous:=float(objects.back().get("y",235)) if not objects.is_empty() else 235.0
	var y:=clampf(previous+rng.randf_range(-81,81),145,320)
	objects.append({"x":at,"y":y,"base":y,"gap":178.0-(difficulty-1)*18.0,"phase":rng.randf()*TAU,"done":false})

func flap()->void:
	# Toque durante o cooldown não se perde: fica guardado e bate assim que libera.
	if cooldown>0: flap_buffer=.16;return
	velocity.y=-245.0;cooldown=.115;cue.emit("wing")

func step_wings(dt:float)->void:
	if flap_buffer>0 and cooldown<=0: flap_buffer=0;flap()
	velocity.y=minf(velocity.y+(370.0 if held else 465.0)*dt,247)
	actor.y+=velocity.y*dt
	var speed:=112.0+difficulty*15+score*2.0
	stream_distance+=speed*dt
	for gate in objects:
		gate.x-=speed*dt
		gate.y=float(gate.base)+sin(clock*.95+float(gate.phase))*float(difficulty-1)*13
		if not gate.done and float(gate.x)<=actor.x:
			gate.done=true
			if absf(actor.y-float(gate.y))<=float(gate.gap)*.5-8: gain(1,actor)
			else: fail(actor);actor.y=float(gate.y);velocity.y=-80
	while not objects.is_empty() and float(objects[0].x)<-100: objects.pop_front()
	if objects.is_empty() or float(objects.back().x)<W+50: spawn_gate((float(objects.back().x) if not objects.is_empty() else W)+240)
	if actor.y<55 or actor.y>H-27:
		fail(actor);actor.y=clampf(actor.y,80,H-55);velocity.y=100 if actor.y<100 else -190

# Ground obstacle course: single physical jump, actual hit region and pacing.
func spawn_hurdle(at:float)->void:
	var kind:=rng.randi_range(0,2 if difficulty>1 else 1)
	var h:float=[32.,49.,65.][kind]
	objects.append({"x":at,"h":h,"w":40.0+kind*7,"kind":kind,"done":false,"hit":false})

func hurdle_jump()->void:
	if not grounded:
		jump_buffer=.18;return
	velocity.y=-385.0;grounded=false;cue.emit("wing")

func step_hurdles(dt:float)->void:
	var speed:=151.0+difficulty*24+score*2.1
	stream_distance+=speed*dt;gait+=speed*dt/26.0
	velocity.y+=790*dt;actor.y+=velocity.y*dt
	if actor.y>=FLOOR:
		if not grounded: cue.emit("landing")
		actor.y=FLOOR;velocity.y=0;grounded=true
		if jump_buffer>0: jump_buffer=0;hurdle_jump()
	for rock in objects:
		rock.x-=speed*dt
		if not rock.done and not rock.hit and absf(float(rock.x)-actor.x)<(float(rock.w)*.5+12) and actor.y>FLOOR-float(rock.h)+10:
			if invulnerable<=0: fail(actor)
			rock.hit=true
		if not rock.done and float(rock.x)<actor.x-float(rock.w)*.5-24:
			rock.done=true
			if not rock.hit: gain(1,Vector2(actor.x,FLOOR-72))
	while not objects.is_empty() and float(objects[0].x)<-100: objects.pop_front()
	if objects.is_empty() or float(objects.back().x)<W+65:
		spawn_hurdle((float(objects.back().x) if not objects.is_empty() else W)+maxf(215.0,speed*1.16)+rng.randf_range(0,55))

# Elemental target range. Projectiles travel and collide geometrically.
func spawn_target(lane:int)->void:
	target_serial+=1
	var p:=Vector2(79+float(lane%4)*90,rng.randf_range(115,231))
	objects.append({"kind":"target","id":target_serial,"p":p,"base":p,"phase":rng.randf()*TAU,"r":26.0-(difficulty-1)*3,"decoy":difficulty>=2 and rng.randf()<.15,"dead":false,"lane":lane%4,"age":0.0})

# A mira fica acima do dedo pra criança enxergar onde vai soltar, e
# gruda no alvo válido mais perto (nunca no decoy).
func aim_point(p:Vector2)->Vector2:
	return p-Vector2(0,54)

func snapped_aim(p:Vector2)->Vector2:
	var best:=p
	var best_d:=66.0
	for o in objects:
		if o.dead: continue
		var d:=p.distance_to(o.p)
		if o.decoy:
			if d<34: return p
		elif d<best_d: best_d=d;best=o.p
	return best

func fire(p:Vector2)->void:
	if not active: return
	var goal:=snapped_aim(aim_point(p))
	# Arrastar o dedo até a faixa do Draco e soltar cancela o tiro.
	if p.y>actor.y-6 or goal.y>actor.y-37: return
	var profile:Array=ELEMENTS[species]
	var source:=actor-Vector2(0,44)
	var toward:=(goal-source).normalized()
	if toward.y>=-.10: return
	# Soltou durante o cooldown: o tiro fica guardado e sai sozinho,
	# em vez de sumir sem resposta.
	if cooldown>0: blast_buffer=.18;blast_buffer_aim=p;return
	# Water and shadow have visible arcs; novice aim compensation targets
	# the chosen point while preserving ballistic flight.
	var flight:=source.distance_to(goal)/float(profile[0])
	var compensated:=(goal-source-Vector2(0,.5*float(profile[2])*flight*flight)).normalized()
	projectiles.append({"p":source,"prev":source,"v":compensated*float(profile[0]),"life":1.25,"r":float(profile[1]),"hits":int(profile[3]),"hit_ids":[]})
	cooldown=.26 if species==4 or species==3 else .32;cue.emit("bolt")
	facing=signf(toward.x) if absf(toward.x)>.1 else facing
	burst(source,accent,4)

func step_blasts(dt:float)->void:
	if blast_buffer>0:
		blast_buffer-=dt
		if cooldown<=0:
			var buffered:=blast_buffer_aim
			blast_buffer=0
			fire(buffered)
	for o in objects:
		o.age+=dt
		var lane_center:Vector2=o.base
		var tempo:=.8+.36*difficulty
		o.p=lane_center+Vector2(sin(clock*tempo+float(o.phase))*float(difficulty)*8,sin(clock*.8+float(o.phase))*18)
	for i in range(projectiles.size()-1,-1,-1):
		var bolt:=projectiles[i]
		bolt.prev=bolt.p;bolt.v.y+=float(ELEMENTS[species][2])*dt
		bolt.p+=bolt.v*dt;bolt.life-=dt
		for o in objects:
			if o.dead or int(o.id) in bolt.hit_ids or bolt.hits<=0: continue
			var near:=Geometry2D.get_closest_point_to_segment(o.p,bolt.prev,bolt.p)
			# Alvo válido com folga; decoy com hitbox menor que o desenho,
			# raspar nele não custa vida.
			var reach:=float(o.r)*(.72 if o.decoy else 1.0)+float(bolt.r)*(.38 if o.decoy else .62)
			if near.distance_to(o.p)<reach:
				bolt.hit_ids.append(o.id);bolt.hits-=1;o.dead=true
				if o.decoy: fail(o.p)
				else: gain(1,o.p)
		if bolt.life<=0 or bolt.hits<=0 or not Rect2(-70,-80,W+140,H+150).has_point(bolt.p): projectiles.remove_at(i)
	for i in range(objects.size()-1,-1,-1):
		if objects[i].dead:
			var lane:int=objects[i].lane
			objects.remove_at(i)
			spawn_target(lane)
	# Ensure at least two valid targets remain for every seed.
	var safe:=0
	for o in objects:
		if not o.decoy: safe+=1
	if safe<2:
		for o in objects:
			if o.decoy: o.decoy=false;break

# Festival: gather individual lanterns, return to the sanctuary to bank
# points. Touch directs the Draco; moving wisps scatter unbanked lanterns.
func lantern_clearance(p:Vector2)->float:
	# Collecting a lantern must not generate another beneath the player's
	# feet, within instant deposit distance, or on an existing lantern.
	var gap:=minf(p.distance_to(actor)-58.0,p.distance_to(shrine)-65.0)
	for o in objects:
		if o.kind=="lantern": gap=minf(gap,p.distance_to(o.p)-36.0)
		elif o.kind=="wisp": gap=minf(gap,p.distance_to(o.p)-35.0)
	return gap

func spawn_lantern()->void:
	var p:=Vector2(44,180)
	var best:=-INF
	for attempt in range(48):
		var candidate:=Vector2(rng.randf_range(44,W-44),rng.randf_range(180,H-69))
		var gap:=lantern_clearance(candidate)
		if gap>best: p=candidate;best=gap
		if gap>=0: break
	# Guaranteed bounded fallback on a dense board, without changing the
	# number of lanterns or introducing an unbounded random retry.
	if best<0:
		for y in range(180,402,18):
			for x in range(44,385,18):
				var candidate:=Vector2(x,y)
				var gap:=lantern_clearance(candidate)
				if gap>best: p=candidate;best=gap
	objects.append({"kind":"lantern","p":p,"phase":rng.randf()*TAU})

func step_lanterns(dt:float)->void:
	var before:=actor
	actor=actor.move_toward(target.clamp(Vector2(29,96),Vector2(W-29,H-34)),dt*(182.0-difficulty*4))
	var move:=actor-before
	if absf(move.x)>1: facing=signf(move.x)
	gait+=move.length()/20.0
	for i in range(objects.size()-1,-1,-1):
		var o:=objects[i]
		if o.kind=="wisp":
			var base:Vector2=o.base
			o.p=base+Vector2(sin(clock*(1.0+difficulty*.16)+float(o.phase))*67,cos(clock*.9+float(o.phase))*47)
			# Hitbox da chama menor que o desenho; encostar nela derruba
			# só uma lanterna, não a carga inteira.
			if actor.distance_to(o.p)<26 and invulnerable<=0:
				if cargo>0: cargo-=1;cue.emit("miss");invulnerable=1.2;burst(actor,Color("#ffb2ad"),10)
				else: fail(actor)
		elif cargo<3 and actor.distance_to(o.p)<38:
			cargo+=1;cue.emit("lantern_pick");burst(o.p,GOLD,7);objects.remove_at(i);spawn_lantern()
	if cargo>0 and actor.distance_to(shrine)<58:
		bank+=cargo;gain(cargo,shrine);cargo=0;cue.emit("altar_bank")

func text_at(message:String,at:Vector2,color:=CREAM,fs:=16)->void:
	draw_string(FONT,at,message,HORIZONTAL_ALIGNMENT_CENTER,W-20,fs,color)

func hero(foot:Vector2,h:float,flight:bool=false,walking:bool=false)->void:
	var tex:=standing_tex
	var region:=standing_region
	if flight and jump_regions.size()==20:
		tex=jump_tex;region=jump_regions[growth_stage*4+(species%2)*2+1]
	elif walking and walk_regions.size()==20:
		tex=walk_tex;region=walk_regions[growth_stage*4+posmod(floori(gait*2.0),4)]
	var wh:=Vector2(h*region.size.x/region.size.y,h)
	var alpha:=.48 if invulnerable>0 and fposmod(clock,.12)<.052 else 1.0
	draw_set_transform(foot*size/Vector2(W,H),clampf(velocity.y/1700,-.11,.12) if flight else 0,size/Vector2(W,H)*Vector2(facing,1))
	draw_texture_rect_region(tex,Rect2(-wh.x*.5,-wh.y,wh.x,wh.y),region,Color(1,1,1,alpha))
	draw_set_transform(Vector2.ZERO,0,size/Vector2(W,H))

func polygon(points:Array,c:Color)->void:
	draw_colored_polygon(PackedVector2Array(points),c)

func island(p:Vector2,w:float,index:int)->void:
	# The grassy surface stays at the physics platform's exact Y coordinate.
	var tint:=Color.WHITE
	if arena_skin in [2,5]:tint=Color(1.0,.83,.91)
	elif arena_skin in [0,3]:tint=Color(.86,.93,1.0)
	var h:=w*Props.PROP_REGIONS[Props.ISLAND].size.y/Props.PROP_REGIONS[Props.ISLAND].size.x
	Props.prop(self,Rect2(p-Vector2(w*.5,7),Vector2(w,h)),Props.ISLAND,tint)
	if index>best_platform:A.gem(self,p-Vector2(0,17),8,(species+index)%6,0,.9)

func draw_gates()->void:
	for gate in objects:
		var p:=Vector2(gate.x,gate.y);var r:=float(gate.gap)*.5
		# Golden curved fins and suspended crystal rings, not rectangular tubes.
		for segment in [-1,1]:
			var q:=p+Vector2(0,segment*(r+17))
			polygon([q+Vector2(-22,-segment*9),q+Vector2(0,-segment*19),q+Vector2(26,segment*8),q+Vector2(12,segment*46),q+Vector2(-12,segment*43)],accent.darkened(.35))
			A.gem(self,q+Vector2(0,segment*11),14,(species+2)%6,1)
			draw_line(q+Vector2(0,segment*45),q+Vector2(0,segment*95),Color(.9,.83,.68,.5),2,true)
		var c:=Color(1,.87,.54,.68)
		for i in range(3):
			var q:=PackedVector2Array()
			for j in range(49):
				var ang:=float(j)*TAU/48
				q.append(p+Vector2(cos(ang)*(15+i*4),sin(ang)*(r+i*3)))
			draw_polyline(q,Color(c.r,c.g,c.b,c.a-float(i)*.16),2.0,true)
		A.gem(self,p,7,(species+4)%6,0,.65)
	hero(actor+Vector2(0,22),54,true)

func hurdle_depth(distance:float)->float:
	return pow(clampf(1.0-distance/475.0,0.0,1.16),1.7)

func hurdle_project(lane:float,distance:float)->Vector2:
	var d:=hurdle_depth(distance)
	return Vector2(W*.5+lane*(14.0+152.0*d),lerpf(83.0,FLOOR,d))

func hurdle_strip_visible(far_z:float,near_z:float)->bool:
	return far_z>near_z and hurdle_project(0,near_z).y-hurdle_project(0,far_z).y>=.25

func draw_ground()->void:
	# Same collision simulation, now presented as a forward-running trail.
	var old_palette:=Color("#986052") if realm_blend.from in [2,4] else Color("#576b85")
	var new_palette:=Color("#986052") if arena_skin in [2,4] else Color("#576b85")
	var palette:=old_palette.lerp(new_palette,realm_blend.mix_value())
	var far:=475.0
	polygon([hurdle_project(-1,far),hurdle_project(1,far),hurdle_project(1,-30),hurdle_project(-1,-30)],palette.darkened(.48))
	var stripe:=30.0
	var first:=floori((stream_distance-30)/stripe)
	var last:=ceili((stream_distance+far)/stripe)
	for n in range(last,first-1,-1):
		var z0:=clampf(n*stripe-stream_distance,-30,far)
		var z1:=clampf((n+1)*stripe-stream_distance,-30,far)
		if not hurdle_strip_visible(z1,z0): continue
		var left:=hurdle_project(-.95,z1)
		var right:=hurdle_project(.95,z1)
		var lr:=hurdle_project(.95,z0)
		var ll:=hurdle_project(-.95,z0)
		var col:=palette.lerp(Color("#2b304a"),(1.0-hurdle_depth(z0))*.45).darkened(.10 if n%2==0 else .18)
		polygon([left,right,lr,ll],col)
		draw_line(left,right,col.lightened(.24),maxf(.7,hurdle_depth(z0)*1.8),true)
		draw_line(ll,lr,col.darkened(.38),maxf(1,hurdle_depth(z0)*2.3),true)
		draw_line(left.lerp(right,.5),ll.lerp(lr,.5),Color(.15,.10,.20,.28),maxf(.7,hurdle_depth(z0)*1.2),true)
		if n%3==0:
			for side in [-1.08,1.08]:
				var p:=hurdle_project(side,z0);var d:=.12+.88*hurdle_depth(z0)
				if not RearArt.prop(self,p,5,36*d): A.gem(self,p,7*d,species)
	for side in [-.98,.98]: draw_line(hurdle_project(side,far),hurdle_project(side,-30),Color("#e9bf79"),2.3,true)
	# Far objects first. Their sizes, collision plane and shadow all agree.
	var visible:=objects.duplicate()
	visible.sort_custom(func(a,b):return float(a.x)>float(b.x))
	for o in visible:
		var z:float=float(o.x)-actor.x
		if z>far or z< -55: continue
		var d:=.12+hurdle_depth(z)*.88
		var p:=hurdle_project(0,z)
		var h:=float(o.h)*d
		var id:int=[0,2,1][int(o.kind)]
		if not RearArt.prop(self,p,id,h*1.30):
			A.gem(self,p-Vector2(0,h*.45),h*.60,(species+id)%6)
		if int(o.kind)==2: draw_circle(p-Vector2(0,h*.45),h*.51,Color(1,.45,.18,.11))
	var foot:=Vector2(W*.5,FLOOR)
	var lift:=FLOOR-actor.y
	draw_set_transform(foot*size/Vector2(W,H),0,Vector2(1,.23)*size/Vector2(W,H))
	draw_circle(Vector2.ZERO,32.0*(1-clampf(lift/150,0,.45)),Color(.07,.05,.10,.46))
	draw_set_transform(Vector2.ZERO,0,size/Vector2(W,H))
	var height:float=[72.,82.,90.,99.,108.][growth_stage]
	RearArt.rear(self,foot-Vector2(0,lift),species,height,gait,.48 if invulnerable>0 and fposmod(clock,.12)<.052 else 1.0,"run" if grounded else "jump")

func draw_targets()->void:
	var p:=actor-Vector2(0,13)
	draw_circle(p,63,Color(.11,.07,.20,.68))
	draw_arc(p,59,PI,TAU,40,GOLD,2.0,true)
	for o in objects:
		var q:Vector2=o.p;var r:=float(o.r)
		draw_line(Vector2(q.x,52),q-Vector2(0,r),Color(.86,.79,.57,.38),1.3,true)
		draw_circle(q+Vector2(0,4),r+5,Color(.03,.03,.13,.45))
		Props.prop(self,Rect2(q-Vector2.ONE*(r+5),Vector2.ONE*(r+5)*2),Props.MEDALLION,Color(1,.60,.65) if o.decoy else Color.WHITE)
		A.gem(self,q,r*.65,(species+int(o.id))%6,1 if o.decoy else 0)
		if o.decoy:
			draw_line(q-Vector2(12,12),q+Vector2(12,12),Color("#ffb5a7"),3,true)
			draw_line(q+Vector2(-12,12),q+Vector2(12,-12),Color("#ffb5a7"),3,true)
	for bolt in projectiles:
		var q:Vector2=bolt.p;var v:Vector2=bolt.v.normalized()
		draw_line(q-v*27,q,Color(accent.r,accent.g,accent.b,.34),float(bolt.r)*.72,true)
		if species==3:
			polygon([q+v*12,q-v*10+v.orthogonal()*7,q-v*3,q-v*10-v.orthogonal()*7],accent.lightened(.45))
		elif species==4: draw_line(q-v*24,q+v*6,CREAM,4,true)
		else:
			draw_circle(q,float(bolt.r)*.53,Color(accent.r,accent.g,accent.b,.7))
			draw_circle(q,float(bolt.r)*.24,accent.lightened(.65))
	var goal:=snapped_aim(aim_point(aim))
	if held and aim.y<=actor.y-6 and goal.y<actor.y-37:
		var source:=actor-Vector2(0,44)
		for i in range(1,7): draw_circle(source.lerp(goal,float(i)/8),2.1,Color(1,.95,.75,.44))
		draw_arc(goal,18,0,TAU,36,CREAM,1.5,true)
	hero(actor,89)
	draw_string(FONT,Vector2(10,H-13),ELEMENTS[species][4],HORIZONTAL_ALIGNMENT_CENTER,W-20,15,CREAM)

func draw_festival()->void:
	draw_circle(shrine,47,Color("#294c5870"))
	Props.prop(self,Rect2(shrine-Vector2(55,45),Vector2(110,85)),Props.ALTAR)
	draw_arc(shrine,47,0,TAU,48,Color("#a4e3cc99"),1.6,true)
	for i in range(cargo):A.gem(self,shrine+Vector2((i-1)*11,-13),6,species+i,0,.8)
	for o in objects:
		var p:Vector2=o.p
		if o.kind=="lantern":
			draw_circle(p,19,Color(1,.81,.29,.12))
			if not RearArt.prop(self,p+Vector2(0,10+sin(clock*2+float(o.phase))*3),5,32): A.gem(self,p+Vector2(0,sin(clock*2+float(o.phase))*3),13,(species+2)%6,1)
		else:
			draw_circle(p,16,Color(.52,.20,.47,.66))
			draw_arc(p,20,clock*2,clock*2+TAU*.75,28,Color("#f5a5d6"),2.6,true)
			draw_circle(p+Vector2(-5,-2),3,CREAM);draw_circle(p+Vector2(5,-2),3,CREAM)
	hero(actor+Vector2(0,18),69,false,actor.distance_to(target)>6)
	for i in range(cargo):
		A.gem(self,actor+Vector2((i-1)*14,-65),7,i+species)
	draw_string(FONT,Vector2(10,H-12),"Carregando %d/3 · leve ao altar"%cargo,HORIZONTAL_ALIGNMENT_CENTER,W-20,15,CREAM)

func _draw()->void:
	if size.x<=0 or size.y<=0 or standing_tex==null: return
	draw_set_transform(Vector2.ZERO,0,size/Vector2(W,H))
	realm_blend.draw(self,Rect2(0,0,W,H),arena_skin)
	draw_rect(Rect2(0,0,W,H),Color(.05,.07,.13,.18))
	# Light depth on the board. Direction of drifting scenery depends on
	# actual scrolling distance, independent from decorative UI.
	if mode in ["wings","hurdles"]:
		for i in range(11):
			var x:=fposmod(i*69-stream_distance*.25,570)-65
			var y:=90+float(i%5)*48
			draw_line(Vector2(x,y),Vector2(x+17,y-3),Color(1,.94,.73,.17),1.5,true)
	if mode=="islands":
		for o in objects: island(island_screen(Vector2(o.x,o.y)),float(o.w),int(o.id))
		hero(island_screen(actor),62,not grounded)
	elif mode=="wings": draw_gates()
	elif mode=="hurdles": draw_ground()
	elif mode=="blasts": draw_targets()
	elif mode=="lanterns": draw_festival()
	for p in particles:
		var a:=clampf(float(p.life)*2,0,1)
		draw_circle(p.p,2.3,Color(p.color.r,p.color.g,p.color.b,a))
	for n in notices:
		draw_string(FONT,n.p+Vector2(-18,-18*(1-float(n.left))),n.text,HORIZONTAL_ALIGNMENT_CENTER,50,19,GOLD)
	draw_rect(Rect2(0,0,W,40),Color("#211a3eea"))
	for i in range(3):
		var c:=Color("#ffc7b6") if i<lives else Color("#634d6b")
		draw_circle(Vector2(24+i*22,19),7,c)
		draw_circle(Vector2(24+i*22,17),3,c.lightened(.25))
	draw_string(FONT,Vector2(112,25),"%02d / 20"%score,HORIZONTAL_ALIGNMENT_CENTER,112,17,GOLD)
	draw_string(FONT,Vector2(242,25),Games.level_name(difficulty),HORIZONTAL_ALIGNMENT_RIGHT,167,13,CREAM)
	if flash>0: draw_rect(Rect2(0,40,W,H-40),Color(1,.28,.18,.16*flash/.35))
	if not started:
		draw_rect(Rect2(38,185,W-76,88),Color("#211a3eea"))
		draw_rect(Rect2(38,185,W-76,88),GOLD,false,1.5)
		draw_string(DISPLAY,Vector2(48,218),"Toque para começar",HORIZONTAL_ALIGNMENT_CENTER,W-96,22,CREAM)
		draw_string(FONT,Vector2(48,246),"Seu Draco está pronto!",HORIZONTAL_ALIGNMENT_CENTER,W-96,14,GOLD)
