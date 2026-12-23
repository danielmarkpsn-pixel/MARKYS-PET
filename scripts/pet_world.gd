extends Node2D
class_name PetWorld

# Fixed-size simulated room. The illustrated scenery is separate from the
# simulation: the floor, walls, creature and movable prop have real Godot bodies.
signal interaction(kind: String)
signal instruction(message: String)
signal exertion(amount: float)

const FLOOR_Y := 338.0
const ROOM_WIDTH := 440.0
const GRAVITY := 940.0
var room := 0
var actor: CharacterBody2D
var prop: RigidBody2D
var prop_shape: CollisionShape2D
var prop_kind := ""
var prop_home := Vector2(354,278)
var target_x := 220.0
var facing := 1.0
var moving := false
var gait := 0.0
var walk_timer := 1.15
var active_move := false
var speed_scale := 1.0
var energy := 100.0
var unwell := false
var age_scale := 1.0
var temperament_stage := 0
var manual_orders := 0
var stubborn_hold := 0.0
var order_cooldown := 0.0
var sleep_goal := false
var resting := false
var rest_progress := 0.0
var pressed := false
var drag := ""
var pointer := Vector2.ZERO
var origin_pointer := Vector2.ZERO
var last_pointer := Vector2.ZERO
var last_motion_time := 0.0
var throw_velocity := Vector2.ZERO
var scrub := 0.0
var chase_left := 0.0
var kick_cooldown := 0.0
var exertion_distance := 0.0
var hold_time := 0.0
var held_tickled := false
var feather_cooldown := 0.0
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	# Bodies in layer 1 are scenery. Character and props collide with floor/walls.
	make_wall(Vector2(220,FLOOR_Y+20),Vector2(480,40))
	make_wall(Vector2(-12,190),Vector2(24,440))
	make_wall(Vector2(452,190),Vector2(24,440))
	make_wall(Vector2(220,-16),Vector2(480,32))
	actor=CharacterBody2D.new()
	actor.name="Animal"
	actor.collision_layer=2
	actor.collision_mask=1
	actor.position=Vector2(220,FLOOR_Y-1)
	actor.floor_snap_length=6
	var hit:=CollisionShape2D.new()
	var cap:=CapsuleShape2D.new()
	cap.radius=28
	cap.height=68
	hit.shape=cap
	hit.position=Vector2(0,-34)
	actor.add_child(hit)
	add_child(actor)
	prop=RigidBody2D.new()
	prop.name="Objeto"
	prop.collision_layer=4
	prop.collision_mask=1
	prop.mass=.20
	prop.gravity_scale=1.0
	prop.linear_damp=.55
	prop.angular_damp=.75
	var mat:=PhysicsMaterial.new()
	mat.bounce=.72
	mat.friction=.32
	prop.physics_material_override=mat
	prop_shape=CollisionShape2D.new()
	var circle:=CircleShape2D.new()
	circle.radius=17
	prop_shape.shape=circle
	prop.add_child(prop_shape)
	add_child(prop)
	match room:
		1: select_prop("fruit")
		2: select_prop("soap")
		3,4: select_prop("ball")
		_: select_prop("")

func make_wall(at: Vector2, extent: Vector2) -> void:
	var wall:=StaticBody2D.new()
	wall.position=at
	wall.collision_layer=1
	wall.collision_mask=0
	var shape:=CollisionShape2D.new()
	var rect:=RectangleShape2D.new()
	rect.size=extent
	shape.shape=rect
	wall.add_child(shape)
	add_child(wall)

func select_prop(kind: String) -> void:
	prop_kind=kind
	if not is_instance_valid(prop): return
	scrub=0
	chase_left=0
	prop.freeze=true
	prop.linear_velocity=Vector2.ZERO
	prop.angular_velocity=0
	prop.rotation=0
	prop_shape.set_deferred("disabled",kind=="")
	prop_home=Vector2(352,284)
	match kind:
		"soap","stock_wash": prop_home=Vector2(68,276)
		"ball": prop_home=Vector2(354,275)
		"magic": prop_home=Vector2(366,248)
		"potion","stock_treatment": prop_home=Vector2(366,268)
	prop.position=prop_home
	var mat:=prop.physics_material_override
	mat.bounce=.76 if kind=="ball" else .24
	mat.friction=.22 if kind=="ball" else .65
	if kind=="ball":
		prop.freeze=false
		prop.sleeping=false
	if drag=="prop": drag=""

func set_sleeping(value: bool) -> void:
	if value==sleep_goal: return
	sleep_goal=value
	if value:
		stubborn_hold=0
		target_x=98 if room==0 else actor.position.x
		walk_timer=99
		chase_left=0
		active_move=false
	else:
		resting=false
		walk_timer=1.3

func visual_feet() -> Vector2:
	if not is_instance_valid(actor): return Vector2(220,FLOOR_Y)
	if room==0 and rest_progress>0:
		# Choreographed climb onto the illustrated bed after walking over.
		return actor.position.lerp(Vector2(109,227),smoothstep(0.0,1.0,rest_progress))
	return actor.position

func visual_scale() -> float:
	return lerpf(1.0,.76,rest_progress) if room==0 else 1.0

func is_airborne() -> bool:
	return is_instance_valid(actor) and (actor.position.y<FLOOR_Y-7 or drag=="pet")

func walk_to(x: float, manual := true) -> void:
	if sleep_goal: return
	target_x=clampf(x,76,364)
	if manual and temperament_stage==3 and order_cooldown<=0 and absf(target_x-actor.position.x)>24:
		manual_orders+=1
		order_cooldown=2.4
		if manual_orders%3==0:
			stubborn_hold=1.55
			interaction.emit("stubborn")
	active_move=manual
	walk_timer=3.4

func jump() -> void:
	if sleep_goal or not is_instance_valid(actor): return
	if energy<5 or unwell:
		instruction.emit("Seu Draco está cansado. Hora de descansar!")
		return
	if actor.is_on_floor() or actor.position.y>FLOOR_Y-5:
		actor.velocity.y=-360.0
		interaction.emit("jump")

func _physics_process(delta: float) -> void:
	if not is_instance_valid(actor): return
	kick_cooldown=maxf(0,kick_cooldown-delta)
	stubborn_hold=maxf(0,stubborn_hold-delta)
	order_cooldown=maxf(0,order_cooldown-delta)
	feather_cooldown=maxf(0,feather_cooldown-delta)
	if pressed and drag=="pet_pending" and not held_tickled:
		hold_time+=delta
		if hold_time>.75:
			held_tickled=true
			interaction.emit("tickle")
	chase_left=maxf(0,chase_left-delta)
	if (energy<5 or unwell) and chase_left>0:
		chase_left=0
		active_move=false
		target_x=actor.position.x
		instruction.emit("Seu Draco está cansado. Hora de descansar!")
	if sleep_goal and not resting and absf(actor.position.x-target_x)<7 and actor.position.y>=FLOOR_Y-5:
		resting=true
		interaction.emit("settled")
	rest_progress=move_toward(rest_progress,1.0 if resting else 0.0,delta*1.9)
	if drag=="pet":
		moving=false
		actor.velocity=Vector2.ZERO
		return
	if prop_kind=="ball" and not sleep_goal and drag!="prop" and chase_left>0:
		target_x=clampf(prop.position.x,76,364)
		if absf(actor.position.x-prop.position.x)<51 and prop.position.y>actor.position.y-60 and kick_cooldown<=0:
			var kick_dir:=facing
			if absf(prop.position.x-actor.position.x)>5: kick_dir=signf(prop.position.x-actor.position.x)
			prop.apply_central_impulse(Vector2(kick_dir*49,-43))
			prop.apply_torque_impulse(kick_dir*90)
			kick_cooldown=1.1
			interaction.emit("ball_hit")
	if not sleep_goal and chase_left<=0 and drag=="":
		walk_timer-=delta
		if walk_timer<=0 and absf(actor.position.x-target_x)<8:
			var next:=rng.randf_range(84,356)
			if absf(next-actor.position.x)<75: next=clampf(actor.position.x+(-105 if actor.position.x>220 else 105),76,364)
			target_x=next
			walk_timer=rng.randf_range(6.0,10.0) if temperament_stage==4 else rng.randf_range(1.8,3.4) if temperament_stage==1 else rng.randf_range(2.7,4.3)
			active_move=false
	var dist:=target_x-actor.position.x
	var desired:=0.0
	if not resting and stubborn_hold<=0 and absf(dist)>4:
		desired=signf(dist)*minf(154.0*speed_scale,absf(dist)*4.6)
		if chase_left>0 and prop_kind=="ball": desired*=1.24
	actor.velocity.x=move_toward(actor.velocity.x,desired,delta*520.0)
	actor.velocity.y+=GRAVITY*delta
	if actor.is_on_floor() and actor.velocity.y>0: actor.velocity.y=0
	var old:=actor.position.x
	actor.move_and_slide()
	var travelled:=absf(actor.position.x-old)
	if absf(actor.velocity.x)>12:
		facing=signf(actor.velocity.x)
		moving=true
		gait+=travelled/18.0
	else: moving=false
	if active_move and travelled>0:
		exertion_distance+=travelled
		if exertion_distance>=150:
			exertion.emit(exertion_distance)
			exertion_distance=0
	if prop_kind!="" and drag!="prop" and (prop.position.y>420 or prop.position.x< -20 or prop.position.x>460):
		select_prop(prop_kind)

func prop_near(p: Vector2) -> bool:
	return prop_kind!="" and is_instance_valid(prop) and p.distance_to(prop.position)<37

func body_near(p: Vector2) -> bool:
	var foot:=visual_feet()
	var k:=visual_scale()*age_scale
	return Rect2(foot-Vector2(77*k,190.0*k),Vector2(154*k,194.0*k)).has_point(p)

func mouth_near(p: Vector2) -> bool:
	var foot:=visual_feet()
	var k:=visual_scale()*age_scale
	return p.distance_to(foot+Vector2(0,-110.0*k))<71*maxf(.85,k)

func pointer_down(p: Vector2) -> void:
	if pressed or not is_instance_valid(actor): return
	pressed=true
	hold_time=0.0
	held_tickled=false
	pointer=p
	origin_pointer=p
	last_pointer=p
	last_motion_time=Time.get_ticks_msec()/1000.0
	throw_velocity=Vector2.ZERO
	if sleep_goal:
		drag="wake" if body_near(p) else ""
		return
	if prop_near(p):
		drag="prop"
		prop.freeze=true
		prop.linear_velocity=Vector2.ZERO
		prop.angular_velocity=0
		prop.position=p
		if prop_kind in ["soap","stock_wash"]: instruction.emit("Esfregue o sabonete no corpo do Draco.")
		elif prop_kind in ["fruit","banquet","potion","stock_food","stock_treatment"]: instruction.emit("Leve o item até a boca do Draco.")
		elif prop_kind=="ball": instruction.emit("Arraste e solte para arremessar a bola.")
		elif prop_kind=="feather": instruction.emit("Passe a pluma para fazer cócegas!")
		else: instruction.emit("Toque o Draco com o cristal.")
	elif body_near(p):
		drag="pet_pending"
		target_x=actor.position.x
		walk_timer=2.8
	else:
		drag="walk"
		walk_to(p.x)

func pointer_move(p: Vector2) -> void:
	if not pressed: return
	var clock:=Time.get_ticks_msec()/1000.0
	var dt:=clampf(clock-last_motion_time,.012,.16)
	throw_velocity=throw_velocity.lerp((p-last_pointer)/dt,.60).limit_length(650)
	var distance:=last_pointer.distance_to(p)
	pointer=p
	last_pointer=p
	last_motion_time=clock
	if drag=="pet_pending" and p.distance_to(origin_pointer)>16:
		drag="pet"
		instruction.emit("Solte para o Draco cair e aterrissar com suavidade.")
	if drag=="pet":
		actor.position=Vector2(clampf(p.x,75,365),clampf(p.y+70,105,FLOOR_Y-1))
		actor.velocity=Vector2.ZERO
		target_x=actor.position.x
	elif drag=="prop":
		prop.position=Vector2(clampf(p.x,19,421),clampf(p.y,20,FLOOR_Y-15))
		if prop_kind=="feather" and body_near(p) and distance>3 and feather_cooldown<=0:
			feather_cooldown=1.6
			interaction.emit("tickle")
		if prop_kind in ["soap","stock_wash"] and body_near(p):
			scrub=minf(160,scrub+minf(distance,32))
			if scrub>=160:
				var used_kind:=prop_kind
				interaction.emit("bath" if used_kind=="soap" else used_kind)
				if prop_kind==used_kind: select_prop(used_kind)
				pressed=false
	elif drag=="walk":
		walk_to(p.x)

func pointer_up(p: Vector2) -> void:
	if not pressed: return
	pressed=false
	var held:=drag
	drag=""
	if held=="wake":
		interaction.emit("wake")
	elif held=="pet_pending":
		if not held_tickled: interaction.emit("cuddle")
	elif held=="pet":
		actor.velocity=Vector2(throw_velocity.x*.45,clampf(throw_velocity.y*.3,-155,190))
		target_x=clampf(actor.position.x+actor.velocity.x*.26,76,364)
		walk_timer=2.6
		instruction.emit("O Draco acompanha seus movimentos.")
	elif held=="prop":
		var kind:=prop_kind
		if kind in ["fruit","banquet","potion","stock_food","stock_treatment"] and mouth_near(p):
			interaction.emit(kind)
			if prop_kind==kind: select_prop(kind)
		elif kind=="magic" and body_near(p):
			interaction.emit("magic")
			select_prop(kind)
		elif kind=="feather":
			prop.freeze=true
			prop.position=prop_home
		elif kind in ["soap","stock_wash"]:
			if scrub<160:
				instruction.emit("Faltou esfregar! Pegue o sabonete e continue.")
			prop.freeze=true
			prop.position=prop_home
		else:
			prop.freeze=false
			prop.sleeping=false
			prop.linear_velocity=throw_velocity.limit_length(550)
			prop.angular_velocity=throw_velocity.x/24
			if kind=="ball":
				chase_left=3.2 if temperament_stage==4 else 6.0 if temperament_stage==3 else 8.0
				instruction.emit("Seu Draco adulto prefere brincar por menos tempo." if temperament_stage==4 else "Seu Draco vai perseguir e chutar a bola!")
			else: instruction.emit("O objeto caiu. Pegue-o novamente.")
	elif held=="walk":
		walk_to(p.x)
