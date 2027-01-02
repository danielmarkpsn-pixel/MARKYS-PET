extends Node2D
class_name PetWorld

# Fixed-size simulated room. The illustrated scenery is separate from the
# simulation: the floor, walls, creature and movable prop have real Godot bodies.
signal interaction(kind: String)
signal instruction(message: String)
signal exertion(amount: float)
signal spontaneous(kind: String)
signal balance_changed(state:String)
signal refused(reason:String)
signal meal_sound(kind:String,food:String)
signal expression_sound(kind:String)
signal ball_impact(power:float)
signal ball_surface_contact(power:float,where:String)
signal performance_stopped
signal care_sound(kind:String,material:String)
const FaceMotion=preload("res://scripts/draco_expression.gd")
const Emotion=preload("res://scripts/draco_emotion.gd")
const Meal=preload("res://scripts/draco_meal.gd")
const CareMotion=preload("res://scripts/draco_care_motion.gd")
const Balance=preload("res://scripts/balance_reaction.gd")
const RoomObjects=preload("res://scripts/room_interaction.gd")
const BathMotion=preload("res://scripts/bath_choreography.gd")
signal scene_action(kind:String)
signal movement_sound(kind:String)
var departing:=false
var depth:=0.0
var target_depth:=0.0
var perch_goal:=0.0
var perch_progress:=0.0
# Staged bath (dan, 2027-01-01): crouch, hop in an arc into the tub with
# a splash, shower over him inside, hop out and shake dry.
var bath_jump_t:=-1.0
var bath_jump_dur:=.85
var bath_jump_from:=Vector2.ZERO
var bath_jump_to:=Vector2.ZERO
var bath_jump_entering:=true
var bath_crouch:=0.0
var bath_exit_target:=-1.0
var splash_t:=-1.0
var splash_strength:=1.0
var bath_water_contact:=false
var bath_wet:=0.0
var bath_from_scale:=1.0
var bath_to_scale:=1.0
var shake_t:=-1.0
const TUB_FEET:=Vector2(128,205)
const TUB_EXIT:=Vector2(255,338)
# Pantry serving (dan, 2027-01-01): food rests on the pantry shelf,
# the doors open and the item travels visibly to the Felidraco's mouth.
var pantry_open:=0.0
var pantry_goal:=0.0
var stock_hidden:=false
var serve_kind:=""
var serve_t:=0.0
const SERVE_SECONDS:=1.30
const PANTRY_SHELF:=Vector2(361,246)
const PANTRY_RECT:=Rect2(302,148,118,186)
var room_focus:=""
var pending_scene:=""
var scene_state:Dictionary={}
var scene_pulses:Dictionary={}
var touch_object:=""
var poke_times:Array[float]=[]
var irritation_left:=0.0
var irritation_duration:=3.6
var gesture_travel:=0.0
var balance=Balance.new()
var swing_x:=0.0
var swing_direction:=0
var swing_count:=0
var swing_at:=-10.0
var swing_start:=0.0
var pending_tumble:=false

const Personality=preload("res://scripts/draco_personality.gd")
const Motion=preload("res://scripts/draco_motion.gd")
const Intent=preload("res://scripts/draco_intent.gd")
const RoomPhysics=preload("res://scripts/room_physics.gd")
const BallPlay=preload("res://scripts/draco_ball_play.gd")

const FLOOR_Y := 338.0
const ROOM_WIDTH := 440.0
const GRAVITY := 940.0
var room := 0
var species:=0
var bond:=0.0
var idle_allowed:=true
var learned_habits:Dictionary={}
var gesture_kind:=""
var expression_kind:=""
var expression_elapsed:=0.0
var expression_duration:=0.0
var expression_voiced:=false
var expression_strength:=1.0
var request_kind:=""
var request_strength:=.85
var yawn_wait:=2.7
var was_drowsy:=false
var art_head_offset:=Vector2.ZERO
var art_head_radii:=Vector2(32,38)
var art_head_valid:=false
var head_touch:=false
var petting_strength:=0.0
var presented_food:=0.0
var stroke_distance:=0.0
var stroke_voice_sent:=false

var gesture_left:=0.0
var gesture_duration:=0.0
var idle_count:=0
var last_intent:=""
var inspection_pending:=false
var inspection_prop:=""
const AUTONOMOUS_EXPRESSIONS:=["sniff","stretch","scan","greet"]
var element_profile:Dictionary={}
var foreground:=true
var resume_prop_frozen:=true
var actor: CharacterBody2D
var prop: RigidBody2D
var prop_shape: CollisionShape2D
var prop_kind := ""
var prop_home := Vector2(354,278)
var target_x := 220.0
var facing := 1.0
var facing_blend := 1.0
var visual_facing:=1.0
var turn_progress:=1.0
var turn_from:=1.0
var turn_to:=1.0
var jump_windup:=0.0
var jump_prepare_duration:=.10
var air_time:=0.0
var land_recovery:=0.0
var land_duration:=.22
var walk_presence:=0.0
var drag_pose_time:=0.0
var jump_queued:=false
var jump_strength:=0.0
var grab_offset:=Vector2.ZERO
var body_width:=150.0
var body_height:=175.0
var room_margin:=76.0
var motion_clock:=0.0
var footsteps:=0
var last_step:=0
var land_pulse := 0.0
var was_airborne := false
var prev_velocity_y := 0.0
var accel_x := 0.0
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
var stubborn_duration:=0.0
var stubborn_voiced:=false
var stubborn_side:=1.0
var order_cooldown := 0.0
var sleep_goal := false
const BED_CONTACT:=Vector2(128,188)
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
var wash_zones:=[0.0,0.0,0.0,0.0]
var wash_contact:=Vector2.ZERO
var touch_strength:=0.0
var touch_kind:=""
var wash_manual_finish:=false
var wash_ready_announced:=false
var tap_side:=1.0
var care_foley_at:=-10.0
var feather_travel:=0.0
var prop_grab_offset:=Vector2.ZERO
var prop_return_t:=0.0
var prop_return_duration:=0.0
var prop_return_from:=Vector2.ZERO
var prop_return_angle:=0.0
var prop_spawn:=1.0
var liquid_form:="bottle"
var rest_time:=0.0
var chase_left := 0.0
var ball_squash := 0.0
var ball_prev_vy := 0.0
var ball_trail: Array[Vector2] = []
var watch_ball := false
# One player throw is one turn: look, approach, plant paws, return, invite.
var ball_phase:=""
var ball_phase_left:=0.0
var ball_return_x:=220.0
var ball_prepare_duration:=.20
var ball_prepare_side:=1.0
var ball_depth:=0.0
var ball_depth_velocity:=0.0
var ball_return_depth:=0.0
var ball_strike_t:=-1.0
var ball_contact_point:=Vector2.ZERO
var ball_contact_age:=-1.0
var ball_surface_age:=-1.0
var ball_surface_point:=Vector2.ZERO
var ball_prev_vx:=0.0
var ball_last_surface:=-10.0
var ball_contacts:=0
var ball_origin_depth:=0.0
var ball_material:=""
var ball_surface_kind:=""
var ball_squash_axis:="vertical"
var kick_stance:=0.0
var care_kind := ""
var food_refusal:=""
var play_refusal:=""
var refusal_reason:=""
var refusal_from:=Vector2.ZERO
var refusal_item:=false
var refusal_left:=0.0
const REFUSAL_DURATION:=1.55
var refusal_duration:=REFUSAL_DURATION
var refusal_voiced:=false
var refusal_side:=1.0
var meal_food:="valley_fruit"
var meal_liquid:=false
var meal_pose:Dictionary={}
var menu_index:=0
var stock_food:="valley_fruit"
var stock_liquid:=false
var stock_form:=""
var meal_side:=1.0
var menu_foods:=["valley_fruit","spring_berry","forest_fruit","cloud_peach","moon_berry","solar_pepper","gold_honey"]
var care_authorizer:Callable

var care_t := 0.0
var care_dur := 0.0
var care_from := Vector2.ZERO
var art_mouth_offset:=Vector2.ZERO
var art_mouth_valid:=false
var exertion_distance := 0.0
var hold_time := 0.0
var held_tickled := false
var feather_cooldown := 0.0
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	balance.changed.connect(on_balance_changed)
	element_profile=Personality.profile(species)
	walk_timer=Personality.idle_seconds(species,temperament_stage,bond,room,rng.randf())
	# Bodies in layer 1 are scenery. Character and props collide with floor/walls.
	make_wall(Vector2(220,FLOOR_Y+20),Vector2(480,40))
	var limits:=RoomPhysics.wall_limits(room)
	make_wall(Vector2(limits.x-12,190),Vector2(24,440))
	make_wall(Vector2(limits.y+12,190),Vector2(24,440))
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
	prop.continuous_cd=RigidBody2D.CCD_MODE_CAST_SHAPE
	prop.contact_monitor=true
	prop.max_contacts_reported=4
	prop.body_entered.connect(on_prop_collision)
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
		1: select_prop("fruit",false)
		2: select_prop("soap")
		3,4: select_prop("ball")
		_: select_prop("")

func make_wall(at: Vector2, extent: Vector2) -> void:
	var wall:=StaticBody2D.new()
	wall.position=at
	wall.set_meta("surface","floor" if at.y>FLOOR_Y else "ceiling" if at.y<0 else "wall")
	wall.collision_layer=1
	wall.collision_mask=0
	var shape:=CollisionShape2D.new()
	var rect:=RectangleShape2D.new()
	rect.size=extent
	shape.shape=rect
	wall.add_child(shape)
	add_child(wall)

func select_prop(kind: String, reveal:=true) -> void:
	presented_food=0.0
	prop_return_t=0
	prop_return_duration=0
	prop_spawn=1.0
	touch_strength=0
	touch_kind=""
	feather_travel=0
	wash_manual_finish=false
	wash_ready_announced=false
	wash_zones=[0.0,0.0,0.0,0.0]
	cancel_ball_round()
	inspection_pending=false
	inspection_prop=""
	prop_kind=kind
	if kind=="fruit": meal_food=menu_foods[menu_index%menu_foods.size()]
	elif kind=="banquet": meal_food=Meal.FOODS[species]
	elif kind in ["stock_food","stock_treatment"]: meal_food=stock_food
	elif kind=="potion": meal_food="potion"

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
		"soap","stock_wash": prop_home=Vector2(198,198)
		"fruit","banquet","stock_food":
			if room==1: prop_home=PANTRY_SHELF
		"ball": prop_home=Vector2(354,FLOOR_Y-RoomPhysics.RADIUS)
		"magic": prop_home=Vector2(366,248)
		"potion","stock_treatment": prop_home=Vector2(366,268)
	prop.position=prop_home
	var mat:=prop.physics_material_override
	mat.bounce=float(RoomPhysics.profile(room).bounce) if kind=="ball" else .24
	mat.friction=float(RoomPhysics.profile(room).friction) if kind=="ball" else .65
	prop.linear_damp=float(RoomPhysics.profile(room).damp) if kind=="ball" else .55
	prop.angular_damp=.25 if kind=="ball" else .75
	prop.mass=.16 if kind=="ball" else .20
	(prop_shape.shape as CircleShape2D).radius=21.0 if kind=="ball" else 17.0
	# Food in the kitchen lives inside the pantry: selecting it opens
	# the doors and shows it on the shelf; restocking after a meal
	# keeps it hidden until the doors have closed over it.
	if room==1 and kind in ["fruit","banquet","stock_food"]:
		if reveal:
			stock_hidden=false
			pantry_goal=1.0
			pantry_open=maxf(pantry_open,.45)
		else:
			stock_hidden=true
			pantry_goal=0.0
	else:
		stock_hidden=false
	ball_trail.clear()
	ball_depth=.95 if kind=="ball" else 0.0;ball_depth_velocity=0.0;ball_strike_t=-1.0;ball_contact_age=-1.0;ball_surface_age=-1.0;ball_prev_vx=0.0;ball_contacts=0;ball_material="";ball_surface_kind="";ball_squash_axis="vertical"
	ball_squash=0.0
	ball_prev_vy=0.0
	if kind=="ball":
		release_prop_physics(Vector2.ZERO,0.0,prop_home)
	if drag=="prop": drag="";pressed=false

func place_held_prop(at:Vector2)->void:
	prop.position=at
	prop.force_update_transform()
	PhysicsServer2D.body_set_state(prop.get_rid(),PhysicsServer2D.BODY_STATE_TRANSFORM,global_transform*prop.transform)

func release_prop_physics(velocity:Vector2,spin:float,at:Vector2=Vector2.INF)->void:
	# Commit the held transform to the physics server before enabling dynamic
	# motion. A frozen body which was resting on the floor otherwise sometimes
	# restores its old contact transform on release instead of the finger pose.
	prop.force_update_transform()
	var released_transform:=prop.global_transform
	if at.is_finite():
		released_transform=global_transform*Transform2D(prop.rotation,at)
		prop.global_transform=released_transform
	prop.freeze=false
	PhysicsServer2D.body_set_state(prop.get_rid(),PhysicsServer2D.BODY_STATE_TRANSFORM,released_transform)
	prop.sleeping=false
	prop.linear_velocity=velocity
	prop.angular_velocity=spin

func cancel_expression(interrupted:bool=true)->void:
	if interrupted and expression_kind!="" and expression_voiced: performance_stopped.emit()
	expression_kind=""
	expression_elapsed=0
	expression_duration=0
	expression_voiced=false

func expression_active()->bool:
	return ball_phase=="prepare" or ball_strike_t>=0.0 or expression_kind!="" or (pressed and head_touch and drag in ["pet_pending","stroke"] and petting_strength>.015) or tactile_active() or (presented_food>.012 and drag=="prop" and food_refusal.is_empty() and not unwell)

func expression_possible(kind:String="")->bool:
	var placed_feather:=kind=="giggle" and drag=="prop" and prop_kind=="feather"
	return foreground and not sleep_goal and not resting and care_kind=="" and serve_kind=="" and shake_t<0.0 and bath_jump_t<0.0 and refusal_left<=0 and not balance.holds_body() and not is_airborne() and not jump_queued and land_pulse<=.18 and chase_left<=0 and (drag not in ["pet","prop","walk"] or placed_feather)

func expression_press_ok(kind:String)->bool:
	return not pressed or (kind=="giggle" and ((drag=="pet_pending" and not head_touch) or (drag=="prop" and prop_kind=="feather")))

func begin_expression(kind:String,strength:float=1.0)->bool:
	if irritation_left>0 or not expression_possible(kind) or not expression_press_ok(kind): return false
	var duration:=FaceMotion.duration(kind,species,temperament_stage)
	if duration<=0: return false
	if kind=="yawn" and (energy>=30 or unwell): return false
	if kind in ["giggle","cheer","wonder","ball_pass","ball_invite"] and not play_refusal.is_empty(): return false
	if kind.begins_with("request_") and kind!=request_kind: return false
	cancel_expression()
	interrupt_gesture()
	expression_kind=kind
	expression_strength=clampf(strength,0,1)
	expression_duration=duration
	expression_elapsed=0.0
	expression_voiced=false
	active_move=false
	target_x=actor.position.x
	walk_timer=maxf(walk_timer,duration+1.1)
	return true

func expression_frame()->Dictionary:
	if ball_phase=="prepare":
		return BallPlay.preparation(1.0-ball_phase_left/maxf(.01,ball_prepare_duration),species,temperament_stage,ball_prepare_side*visual_facing)
	if pressed and head_touch and drag in ["pet_pending","stroke"] and petting_strength>.015:
		var local:Vector2=(pointer-head_pos())/head_radii()
		local.x*=visual_facing
		return FaceMotion.stroking(petting_strength,local,species,temperament_stage,bond)
	if stubborn_hold>0 and stubborn_duration>0 and expression_kind=="":
		return Emotion.sample("disagree",1.0-stubborn_hold/stubborn_duration,species,temperament_stage,bond,.78,stubborn_side)
	if expression_kind=="" or expression_duration<=0:
		if tactile_active():
			return CareMotion.touch_pose(touch_kind,wash_contact,touch_strength,species,temperament_stage,bond,motion_clock)
		# Anticipation is not a meal: no sound, bite or reward before release.
		if presented_food>.012 and pressed and drag=="prop" and food_refusal.is_empty() and not sleep_goal and not unwell:
			var side:=clampf((prop.position.x-mouth_pos().x)*visual_facing/85.0,-1.0,1.0)
			var eagerness:float=presented_food*[.94,1.0,.92,.72,.55][temperament_stage]*[1.,.82,.90,1.10,.96,.75][species]
			return {"oral":eagerness*.72,"open":eagerness*.38,"eyes":0.0,"focus":eagerness,"look_mix":0.0,"quiet":eagerness*.50,"body":{"bob":-2.5*eagerness,"tilt":side*.045*eagerness,"scale":Vector2(1.0-.016*eagerness,1.0+.036*eagerness)}}
		return {}
	return FaceMotion.sample(expression_kind,expression_elapsed/expression_duration,species,temperament_stage,bond,expression_strength)

func configure_request(kind:String,strength:float)->void:
	request_kind=kind
	request_strength=clampf(strength,0,1)
	if expression_kind.begins_with("request_") and expression_kind!=request_kind: cancel_expression()
	if kind in ["request_sick","request_tired","request_food"] and expression_kind in ["giggle","cheer","wonder","greet","ball_pass","ball_invite"]: cancel_expression()

func begin_request()->bool:
	if request_kind.is_empty() or ball_phase!="" or irritation_left>0 or expression_active() or gesture_kind!="" or inspection_pending or stubborn_hold>0 or active_move or not is_instance_valid(actor): return false
	if absf(actor.velocity.x)>12 or absf(actor.position.x-target_x)>9: return false
	return begin_expression(request_kind,request_strength)

func step_expression(delta:float)->void:
	var drowsy:=energy<30 and not unwell and not sleep_goal
	if not drowsy:
		was_drowsy=false
		yawn_wait=2.7
		if expression_kind=="yawn": cancel_expression()
	elif not was_drowsy:
		was_drowsy=true
		yawn_wait=2.2+float(species)*.21
	if expression_kind!="":
		if not expression_possible(expression_kind) or not expression_press_ok(expression_kind) or (expression_kind.begins_with("request_") and expression_kind!=request_kind):
			cancel_expression()
		else:
			# Stretch and wake only once the paws reach the floor.
			if expression_kind!="wake_up" or rest_progress<=.02: expression_elapsed+=delta
			if not expression_voiced and expression_elapsed>=expression_duration*FaceMotion.sound_moment(expression_kind):
				expression_voiced=true
				expression_sound.emit(FaceMotion.sound(expression_kind,bond,temperament_stage))
			if expression_elapsed>=expression_duration: cancel_expression(false)
	var stroking:=pressed and head_touch and drag in ["pet_pending","stroke"]
	var goal:=0.0
	if stroking and irritation_left<=0:
		goal=smoothstep(.12,.65,hold_time)
		if drag=="stroke": goal=maxf(goal,smoothstep(0.0,50.0,stroke_distance))
	petting_strength=lerpf(petting_strength,goal,1.0-exp(-delta*(5.5 if goal>petting_strength else 9.0)))
	if stroking and petting_strength>.58 and not stroke_voice_sent:
		stroke_voice_sent=true
		expression_sound.emit(FaceMotion.sound("pet",bond))
	if drowsy and expression_kind=="" and expression_possible() and not pressed and absf(actor.velocity.x)<10 and absf(actor.position.x-target_x)<8:
		yawn_wait-=delta
		if yawn_wait<=0 and begin_expression("yawn"):
			yawn_wait=(14.0+species*1.8)*[.9,1.0,1.06,1.20,1.45][temperament_stage]

func clear_stubborn()->void:
	if stubborn_hold>0 and stubborn_voiced: performance_stopped.emit()
	stubborn_hold=0.0
	stubborn_duration=0.0
	stubborn_voiced=false

func clear_refusal(interrupted:bool=true)->void:
	if interrupted and refusal_left>0 and refusal_voiced: performance_stopped.emit()
	if refusal_item and is_instance_valid(prop): prop.position=prop_home
	refusal_left=0
	refusal_item=false
	refusal_voiced=false

func refusal_frame()->Dictionary:
	if refusal_left<=0: return {}
	return Emotion.sample(Emotion.refusal(refusal_reason),refusal_pose(),species,temperament_stage,bond,.92,refusal_side)

func reject(reason:String)->void:
	if reason.is_empty(): return
	cancel_ball_round()
	if refusal_left>.25 and refusal_reason==reason: return
	clear_stubborn()
	cancel_expression()
	clear_refusal()
	refusal_reason=reason
	refusal_duration=Emotion.duration(Emotion.refusal(reason),species,temperament_stage)
	refusal_left=refusal_duration
	refusal_side=signf(prop.position.x-mouth_pos().x)*visual_facing if is_instance_valid(prop) else 1.0
	if refusal_side==0: refusal_side=1.0
	cancel_jump()
	interrupt_gesture()
	chase_left=0
	active_move=false
	target_x=actor.position.x
	walk_timer=refusal_duration+1.0
	refused.emit(reason)

func refusal_pose()->float:
	return clampf(1.0-refusal_left/maxf(.01,refusal_duration),0,1)

func meal_active()->bool:
	return care_kind in ["fruit","banquet","potion","stock_food","stock_treatment"]

func configure_appetite(food:String,play:String)->void:
	food_refusal=food
	play_refusal=play

func set_sleeping(value: bool) -> void:
	if value==sleep_goal: return
	sleep_goal=value
	pending_scene="";room_focus="";target_depth=0;perch_goal=0
	irritation_left=0;poke_times.clear()
	cancel_ball_round()
	cancel_expression()
	clear_refusal()
	clear_stubborn()
	petting_strength=0.0
	head_touch=false
	if value:
		cancel_serve()
		shake_t=-1.0
		var was_holding:=drag=="prop"
		pressed=false;drag="";touch_strength=0.0;touch_kind="";presented_food=0.0
		if prop_return_duration>0 or was_holding: select_prop(prop_kind)
		if care_kind!="":
			care_kind=""
			care_t=0
			select_prop(prop_kind)
		cancel_jump()
		cancel_balance()
		interrupt_gesture()
		stubborn_hold=0
		target_x=bed_approach() if room==0 else actor.position.x
		walk_timer=99
		chase_left=0
		active_move=false
	else:
		resting=false
		walk_timer=1.3

func restore_sleeping()->void:
	# The real companion stays in bed when leaving the arcade or reopening the app.
	if room!=0 or not sleep_goal or not is_instance_valid(actor): return
	actor.position=Vector2(bed_approach(),FLOOR_Y)
	actor.velocity=Vector2.ZERO
	target_x=actor.position.x
	resting=true;rest_progress=1.0
	target_depth=0.0;depth=0.0
	visual_facing=1.0;facing=1.0

func configure_life(stage:int, trust:float, allowed:bool) -> void:
	temperament_stage=clampi(stage,0,4)
	room_margin=Motion.margin(temperament_stage,body_width)
	if not sleep_goal: target_x=clamp_destination(target_x)
	bond=clampf(trust,0,100)
	idle_allowed=allowed
	if not idle_allowed:
		if unwell or energy<20 or sleep_goal: cancel_balance()
		if expression_kind in AUTONOMOUS_EXPRESSIONS: cancel_expression()
		interrupt_gesture()
		if not active_move and not sleep_goal and chase_left<=0 and is_instance_valid(actor):
			target_x=actor.position.x

func interrupt_gesture() -> void:
	inspection_pending=false
	inspection_prop=""
	gesture_kind=""
	gesture_left=0
	gesture_duration=0

func gesture_progress() -> float:
	return clampf(1.0-gesture_left/maxf(.001,gesture_duration),0,1)

func suspend_interaction() -> void:
	if not foreground: return
	foreground=false
	pending_scene="";room_focus="";touch_object=""
	presented_food=0.0
	# Do not finish a serving or a bath invisibly after a real app pause.
	cancel_serve()
	if care_kind!="" or drag=="prop" or prop_return_duration>0:
		care_kind="";meal_pose={};care_t=0
		select_prop(prop_kind)
	touch_strength=0.0;touch_kind=""
	cancel_ball_round()
	cancel_expression()
	clear_refusal()
	clear_stubborn()
	petting_strength=0.0
	head_touch=false
	cancel_jump()
	cancel_balance()
	interrupt_gesture()
	pressed=false
	held_tickled=false
	hold_time=0
	if drag=="prop" and is_instance_valid(prop):
		var kind:=prop_kind
		select_prop(kind)
	drag=""
	chase_left=0
	active_move=false
	if is_instance_valid(actor):
		target_x=bed_approach() if sleep_goal and room==0 else actor.position.x
		actor.velocity=Vector2.ZERO
		moving=false
		land_pulse=0
		land_recovery=0
		air_time=0
		walk_presence=0
		drag_pose_time=0
		accel_x=0
	if is_instance_valid(prop):
		resume_prop_frozen=prop.freeze
		prop.linear_velocity=Vector2.ZERO
		prop.angular_velocity=0
		prop.freeze=true
	set_physics_process(false)

func resume_interaction() -> void:
	if foreground: return
	foreground=true
	if is_instance_valid(prop): prop.freeze=resume_prop_frozen
	walk_timer=Personality.idle_seconds(species,temperament_stage,bond,room,.5)
	set_physics_process(true)

func can_inspect()->bool:
	return is_instance_valid(prop) and prop_kind!="" and not prop_kind in ["stock_treatment","potion"] and prop.linear_velocity.length()<30.0 and prop.position.y>=FLOOR_Y-145.0

func idle_possible()->bool:
	return not departing and ball_phase=="" and serve_kind=="" and shake_t<0.0 and bath_jump_t<0.0 and not expression_active() and care_kind=="" and refusal_left<=0 and not balance.holds_body() and foreground and idle_allowed and not sleep_goal and drag=="" and not pressed and chase_left<=0 and is_instance_valid(actor) and not is_airborne() and not jump_queued

func start_idle_intent(kind:String)->bool:
	if not idle_possible() or inspection_pending or gesture_kind!="": return false
	if element_profile.is_empty(): element_profile=Personality.profile(species)
	match kind:
		"element":
			gesture_kind=str(element_profile.motion)
			gesture_duration=float(element_profile.gesture)*lerpf(1.12,.94,bond/100.0)
			gesture_left=gesture_duration
			target_x=actor.position.x
			active_move=false
			spontaneous.emit(gesture_kind)
		"inspect":
			if not can_inspect(): return false
			inspection_pending=true
			inspection_prop=prop_kind
			var side:=signf(prop.position.x-actor.position.x)
			if side==0: side=visual_facing
			var distance:=maxf(43.0,body_width*.33)
			target_x=clamp_destination(prop.position.x-side*distance)
			active_move=false
		"stretch","scan","greet":
			if kind=="greet" and bond<25: return false
			if not begin_expression(kind): return false
			spontaneous.emit(kind)
		"walk":
			var travel:float=float(element_profile.range)*[.78,1.05,1.0,.91,.60][temperament_stage]
			var direction:float=-1.0 if rng.randf()<.5 else 1.0
			if actor.position.x<135: direction=1
			elif actor.position.x>305: direction=-1
			if bond>=70 and rng.randf()<.42 and absf(actor.position.x-220)>28:
				direction=signf(220-actor.position.x)
				travel=minf(travel,absf(actor.position.x-220))
			target_x=clamp_destination(actor.position.x+direction*travel*rng.randf_range(.60,1.0))
			active_move=false
		_: return false
	last_intent=kind
	walk_timer=maxf(walk_timer,Personality.idle_seconds(species,temperament_stage,bond,room,rng.randf())) if kind in ["stretch","scan","greet"] else Personality.idle_seconds(species,temperament_stage,bond,room,rng.randf())
	return true

func choose_idle() -> void:
	if not idle_possible() or inspection_pending or gesture_kind!="": return
	if element_profile.is_empty(): element_profile=Personality.profile(species)
	idle_count+=1
	var favorite:=room==int(element_profile.room)
	# On entry into the favorite room the signature is recognisable. Later
	# behavior uses a contextual distribution, not a fixed repeating loop.
	var action:String="element" if favorite and idle_count==1 else Intent.pick(species,temperament_stage,bond,room,favorite,can_inspect(),last_intent,rng.randf(),learned_habits,meal_food if prop_kind in ["fruit","banquet","stock_food"] else prop_kind)
	if not start_idle_intent(action): walk_timer=1.2

func finish_inspection()->void:
	if not inspection_pending: return
	if not idle_possible() or not can_inspect() or prop_kind!=inspection_prop:
		inspection_pending=false
		inspection_prop=""
		if not departing: target_x=actor.position.x
		return
	if absf(actor.position.x-target_x)>=8 or absf(actor.velocity.x)>=15: return
	if absf(prop.position.x-actor.position.x)>maxf(95.0,body_width*.70):
		inspection_pending=false
		inspection_prop=""
		return
	inspection_pending=false
	inspection_prop=""
	var side:=signf(prop.position.x-actor.position.x)
	if side!=0: facing=side
	if begin_expression("sniff"):
		spontaneous.emit("sniff")

func shower_on()->bool:
	# Water runs over the coat only during the rinse phase.
	# Scrubbing produces localized foam, not an open shower.
	if room!=2 or perch_progress<.55 or bath_jump_t>=0.0: return false
	if care_kind not in ["soap","stock_wash"]: return false
	return wash_rinse_progress()>0.0

func bath_busy()->bool:
	return room==2 and (bath_jump_t>=0.0 or shake_t>=0.0 or perch_progress>.02 and care_kind!="")

func bath_frame()->Dictionary:
	if bath_jump_t<0.0:return {}
	return BathMotion.sample(bath_jump_entering,bath_jump_t/maxf(.01,bath_jump_dur),bath_jump_from,bath_jump_to)

func bath_rim_in_front()->bool:
	if room!=2:return false
	if bath_jump_t>=0.0:return bool(bath_frame().overlap)
	return perch_progress>.95

func bath_approach()->float:
	return clamp_destination(255.0)

func begin_bath_jump(entering:bool)->void:
	if room!=2 or not foreground or sleep_goal or bath_jump_t>=0.0 or shake_t>=0.0 or is_airborne() or not is_instance_valid(actor):return
	if entering and perch_progress>.5 or not entering and perch_progress<.5:return
	bath_jump_entering=entering
	bath_jump_from=visual_feet()
	bath_from_scale=visual_scale()
	bath_jump_to=TUB_FEET if entering else Vector2(bath_approach(),FLOOR_Y)
	bath_to_scale=.74 if entering else 1.0
	bath_jump_t=0.0
	bath_jump_dur=BathMotion.ENTRY_DURATION if entering else BathMotion.EXIT_DURATION
	bath_water_contact=false
	perch_goal=1.0 if entering else 0.0
	facing=signf(bath_jump_to.x-bath_jump_from.x)
	if facing==0:facing=1.0
	cancel_expression()
	interrupt_gesture()
	cancel_jump()
	actor.velocity=Vector2.ZERO
	target_x=actor.position.x
	active_move=false
	moving=false;walk_presence=0.0;land_recovery=0.0
	walk_timer=99.0
	instruction.emit("Preparando para entrar na banheira…" if entering else "Saindo da banheira…")

func bath_splash(strength:float)->void:
	splash_t=0.0;splash_strength=strength
	care_sound.emit("splash",prop_kind)

func update_bath(delta:float)->void:
	if splash_t>=0.0:
		splash_t+=delta
		if splash_t>1.0:splash_t=-1.0
	if shake_t>=0.0:
		shake_t+=delta
		bath_wet=clampf(1.0-shake_t/BathMotion.DRY_DURATION,0,1)
		if shake_t>=BathMotion.DRY_DURATION:
			shake_t=-1.0;bath_wet=0.0
			instruction.emit("Prontinho, patinhas secas!")
			if bath_exit_target>=0.0:
				var dest:=bath_exit_target
				bath_exit_target=-1.0
				walk_to(dest,false)
	if bath_jump_t<0.0:
		bath_crouch=0.0
		return
	var previous:=bath_jump_t/bath_jump_dur
	bath_jump_t=minf(bath_jump_dur,bath_jump_t+delta)
	var u:=bath_jump_t/bath_jump_dur
	var frame:=bath_frame()
	bath_crouch=float(frame.compression)
	perch_progress=float(frame.travel) if bath_jump_entering else 1.0-float(frame.travel)
	if previous<BathMotion.TAKEOFF and u>=BathMotion.TAKEOFF:
		interaction.emit("bath_hop")
		if not bath_jump_entering and not bath_water_contact:
			bath_water_contact=true;bath_splash(.48)
	if bath_jump_entering and u>=BathMotion.LAND and not bath_water_contact:
		bath_water_contact=true;bath_wet=1.0;bath_splash(1.0)
	if u>=1.0:
		var entering:=bath_jump_entering
		bath_jump_t=-1.0;bath_crouch=0.0
		perch_progress=1.0 if entering else 0.0
		actor.position=Vector2(TUB_FEET.x if entering else bath_jump_to.x,FLOOR_Y)
		actor.velocity=Vector2.ZERO
		target_x=actor.position.x
		depth=0.0;target_depth=0.0
		land_pulse=.55
		if entering:
			facing=1.0
			instruction.emit("Esfregue o sabonete nos quatro lados do corpo.")
			if bath_exit_target>=0.0:begin_bath_jump(false)
		else:
			# Paw contact on floor, then shake the water from the coat;
			# never spawn a tub splash on the floor.
			movement_sound.emit("landing")
			shake_t=0.0;bath_wet=1.0
			care_sound.emit("shake",prop_kind)
			instruction.emit("Sacudindo as gotinhas do pelo…")
			expression_sound.emit("bath")

func visual_feet() -> Vector2:
	if not is_instance_valid(actor): return Vector2(220,FLOOR_Y)
	if room==2 and bath_jump_t>=0.0:
		return bath_frame().feet
	if room==2 and perch_progress>0:
		var u:=smoothstep(0,1,perch_progress)
		return (RoomPhysics.project(room,actor.position,depth)).lerp(TUB_FEET,u)
	if room==0 and rest_progress>0:
		# Choreographed climb onto the illustrated bed after walking over.
		var u:=smoothstep(0.0,1.0,rest_progress)
		return (RoomPhysics.project(room,actor.position,depth)).lerp(BED_CONTACT,u)-Vector2(0,sin(PI*u)*16.0)
	return RoomPhysics.project(room,actor.position,depth)

func visual_scale() -> float:
	# Keep broad adult elemental wings within the mattress and scene instead
	# of cutting off a wing at the room boundary.
	var bed_scale:=.64 if temperament_stage>=3 else .70 if temperament_stage==2 else .76
	if room==2 and bath_jump_t>=0.0:return lerpf(bath_from_scale,bath_to_scale,float(bath_frame().travel))
	if room==2 and perch_progress>0:return .74
	return lerpf(RoomPhysics.scale_at(room,depth),bed_scale,rest_progress) if room==0 else RoomPhysics.scale_at(room,depth)

func is_airborne() -> bool:
	return is_instance_valid(actor) and (actor.position.y<FLOOR_Y-2.5)

func clamp_destination(x:float)->float:
	return clampf(x,room_margin,ROOM_WIDTH-room_margin)

func bed_approach()->float:
	return clampf(BED_CONTACT.x,room_margin,ROOM_WIDTH-room_margin)

func set_body_metrics(width:float,height:float)->void:
	body_width=maxf(80,width)
	body_height=maxf(80,height)
	room_margin=Motion.margin(temperament_stage,body_width)
	if sleep_goal and room==0 and not resting: target_x=bed_approach()
	elif not resting: target_x=clamp_destination(target_x)

func cancel_jump()->void:
	jump_windup=0
	jump_queued=false

func movement_state()->String:
	if balance.holds_body(): return "balance"
	if resting: return "rest"
	if irritation_left>0 and not moving: return "irritated"
	if jump_queued: return "crouch"
	if is_airborne(): return "airborne"
	if land_pulse>.18: return "land"
	if moving: return "walk"
	return "idle"

func facing_width()->float:
	return Motion.turn_scale(turn_progress)

func update_turn(delta:float)->void:
	if turn_progress<1.0 and facing!=turn_to:
		# A fresh ball/touch direction reverses the same turn instead of
		# finishing an obsolete turn then snapping back again.
		var old_to:=turn_to
		turn_to=turn_from
		turn_from=old_to
		turn_progress=1.0-turn_progress
	if turn_progress>=1.0 and visual_facing!=facing:
		turn_from=visual_facing
		turn_to=facing
		turn_progress=0.0
	if turn_progress<1.0:
		turn_progress=minf(1.0,turn_progress+delta/([.16,.18,.20,.15,.17,.22][species]))
		visual_facing=turn_to if turn_progress>=.5 else turn_from
	facing_blend=visual_facing*facing_width()

func presentation_grounded(delta:float,grounded:bool)->void:
	# Response is based on real speed, not an independent repeating timer.
	# Remaining gait settles naturally after physical movement stops.
	var target:=smoothstep(0.0,55.0,absf(actor.velocity.x)) if grounded and moving and not resting and not jump_queued and land_recovery<=.15 else 0.0
	walk_presence=move_toward(walk_presence,target,delta*(9.5 if target>walk_presence else 7.5))


func walk_to(x: float, manual := true) -> void:
	if sleep_goal or rest_progress>.02 or not foreground or balance.blocked(): return
	if room==2 and (bath_jump_t>=0.0 or shake_t>=0.0):
		bath_exit_target=clamp_destination(x)
		return
	if room==2 and perch_progress>.5 and bath_jump_t<0.0 and shake_t<0.0:
		if care_kind!="":
			bath_exit_target=clamp_destination(x);return
		# Hop out and shake dry before walking on the floor.
		if manual: pending_scene="";room_focus=""
		bath_exit_target=clamp_destination(x)
		begin_bath_jump(false)
		return
	if manual: pending_scene="";room_focus=""
	if balance.holds_body(): cancel_balance()
	cancel_ball_round()
	cancel_expression()
	clear_refusal()
	interrupt_gesture()
	target_x=clamp_destination(x)
	if manual and temperament_stage==3 and order_cooldown<=0 and absf(target_x-actor.position.x)>24:
		manual_orders+=1
		order_cooldown=2.4
		if manual_orders%3==0:
			stubborn_hold=Personality.hesitation(species,bond)*(.82 if learned_habits.get("contact","")=="cuddle" else 1.0)
			stubborn_duration=stubborn_hold
			stubborn_voiced=false
			stubborn_side=signf(target_x-actor.position.x)*visual_facing
			interaction.emit("stubborn")
	active_move=manual
	walk_timer=3.4

func jump() -> void:
	if sleep_goal or rest_progress>.02 or not foreground or balance.blocked() or not is_instance_valid(actor) or jump_queued or is_airborne() or drag!="": return
	if perch_progress>.02:
		instruction.emit("Toque no chão para sair da banheira.")
		return
	if balance.holds_body(): cancel_balance()
	if not play_refusal.is_empty() or energy<30 or unwell:
		reject(play_refusal if not play_refusal.is_empty() else "tired")
		return
	if actor.is_on_floor() or actor.position.y>FLOOR_Y-3:
		cancel_ball_round()
		clear_stubborn()
		clear_refusal()
		cancel_expression()
		interrupt_gesture()
		# Brief anticipation before take-off, and no extra impulses while airborne.
		jump_queued=true
		jump_prepare_duration=.10 if temperament_stage<=2 else .115
		jump_windup=jump_prepare_duration
		land_recovery=0
		air_time=0
		jump_strength=360.0*[1.04,.88,.84,1.17,1.03,.78][species]*[.90,1.0,.98,.90,.76][temperament_stage]
		walk_timer=3.4
		land_pulse=0.0

func _physics_process(delta: float) -> void:
	if not foreground or not is_instance_valid(actor): return
	motion_clock+=delta
	irritation_left=maxf(0,irritation_left-delta)
	for key in scene_pulses.keys():
		scene_pulses[key]=maxf(0,float(scene_pulses[key])-delta)
	if pending_scene=="" and room_focus!="" and float(scene_pulses.get(room_focus,0))<=0: room_focus=""
	# Depth is eased and from floor movement only, never finger translation.
	var old_depth:=depth
	if not is_airborne() and not sleep_goal and not balance.holds_body():
		depth=move_toward(depth,target_depth,delta*1.8)
	elif sleep_goal: depth=move_toward(depth,0.0,delta*2)
	if pending_scene!="" and not sleep_goal and perch_progress<.02 and absf(actor.position.x-target_x)<9 and absf(actor.velocity.x)<18 and absf(depth-target_depth)<.12:
		var arrived:=pending_scene
		pending_scene=""
		room_focus=arrived
		activate_room(arrived)
	step_prop_return(delta)
	if serve_kind=="": prop_spawn=move_toward(prop_spawn,1.0,delta*4.0)
	pantry_open=move_toward(pantry_open,pantry_goal,delta*2.6)
	if pantry_goal==0.0 and pantry_open<=.02 and room==1 and prop_kind in ["fruit","banquet","stock_food"] and serve_kind=="" and care_kind=="":
		stock_hidden=true
	update_serve(delta)
	update_bath(delta)
	if room==2 and (bath_jump_t>=0.0 or shake_t>=0.0):
		actor.velocity=Vector2.ZERO;moving=false;walk_presence=0.0
		update_turn(delta)
		return
	if touch_kind!="":
		touch_strength=move_toward(touch_strength,0.0,delta*(1.7 if pressed and drag=="prop" else 3.3))
		if touch_strength<=.001: touch_kind=""
	# Smoothly prepare to receive a nearby food item, only when welcome.
	var appetite:=0.0
	if pressed and drag=="prop" and prop_kind in ["fruit","banquet","stock_food","potion","stock_treatment"] and (food_refusal.is_empty() or prop_kind in ["potion","stock_treatment"]) and not sleep_goal and not unwell and not balance.holds_body() and refusal_left<=0:
		appetite=1.0-smoothstep(22.0,108.0,prop.position.distance_to(mouth_pos()))
	presented_food=move_toward(presented_food,appetite,delta*(3.5 if appetite>presented_food else 6.0))
	if refusal_left>0:
		refusal_left=maxf(0,refusal_left-delta)
		if refusal_left<=0 and room==1 and prop_kind in ["fruit","banquet","stock_food"] and serve_kind=="" and care_kind=="":
			pantry_goal=0.0
		if not refusal_voiced and refusal_pose()>=Emotion.cue(Emotion.refusal(refusal_reason)):
			refusal_voiced=true
			expression_sound.emit(Emotion.voice(Emotion.refusal(refusal_reason),temperament_stage,bond))
	if refusal_item:
		prop.position=refusal_from.lerp(prop_home,smoothstep(.12,.70,refusal_pose()))
		if refusal_left<=0: refusal_item=false
	if pending_tumble and not is_airborne() and not pressed and land_pulse<=.18:
		pending_tumble=false
		request_balance_demo()
	balance.step(delta)
	if balance.holds_body():
		cancel_jump()
		moving=false
		land_pulse=0
		land_recovery=0
		walk_presence=0
		air_time=0
		accel_x=0
		actor.velocity.x=move_toward(actor.velocity.x,0,delta*850)
		actor.velocity.y+=GRAVITY*delta
		if actor.is_on_floor() and actor.velocity.y>0: actor.velocity.y=0
		actor.move_and_slide()
		target_x=actor.position.x
		update_turn(delta)
		return
	update_care(delta)
	step_expression(delta)
	gesture_left=maxf(0,gesture_left-delta)
	if gesture_left<=0 and gesture_kind!="": interrupt_gesture()
	if stubborn_hold>0:
		stubborn_hold=maxf(0,stubborn_hold-delta)
		if not stubborn_voiced and stubborn_duration>0 and 1.0-stubborn_hold/stubborn_duration>=Emotion.cue("disagree"):
			stubborn_voiced=true
			expression_sound.emit(Emotion.voice("disagree",temperament_stage,bond))
	order_cooldown=maxf(0,order_cooldown-delta)
	feather_cooldown=maxf(0,feather_cooldown-delta)
	if pressed and drag in ["pet_pending","stroke"]:
		hold_time+=delta
		# A still or stroked head is comfort, not a forced tickle.
		# Belly hold retains the original tickle shortcut.
		if drag=="pet_pending" and not head_touch and not held_tickled and hold_time>.75 and irritation_left<=0:
			held_tickled=true
			if play_refusal.is_empty(): interaction.emit("tickle")
			else: interaction.emit("cuddle")
	if ball_phase!="" and not ball_allowed():
		var was_playing:=ball_phase in ["watch","seek","prepare"]
		cancel_ball_round()
		if was_playing and foreground and not sleep_goal:
			reject(play_refusal if not play_refusal.is_empty() else "sick" if unwell else "tired")
	if sleep_goal and not resting and absf(actor.position.x-target_x)<7 and actor.position.y>=FLOOR_Y-5:
		resting=true
		interaction.emit("settled")
	var rest_rate:float=[1.9,1.7,1.62,1.45,1.30][temperament_stage]
	rest_progress=move_toward(rest_progress,1.0 if resting else 0.0,delta*rest_rate)
	rest_time=rest_time+delta if resting else 0.0
	drag_pose_time=0
	# Ball life: trail, bounce squash and a draco that watches it even at rest.
	if prop_kind=="ball" and is_instance_valid(prop):
		if prop.linear_velocity.length()>90.0:
			ball_trail.push_front(ball_visual_position())
			if ball_trail.size()>14: ball_trail.pop_back()
		elif not ball_trail.is_empty():
			ball_trail.pop_back()
		step_ball_surface(delta)
		if pressed and drag=="prop" and ball_allowed() and absf(prop.position.x-actor.position.x)>65.0:
			facing=signf(prop.position.x-actor.position.x)
		ball_squash=maxf(0.0,ball_squash-delta*5.5)
		watch_ball=ball_allowed() and not pressed and care_kind=="" and (ball_phase!="" or (not expression_active() and prop.linear_velocity.length()>55.0))
		if watch_ball and ball_phase!="prepare" and ball_strike_t<0.0 and absf(prop.position.x-actor.position.x)>24.0 and absf(actor.velocity.x)<12.0 and chase_left<=0 and ball_phase!="invite":
			facing=signf(prop.position.x-actor.position.x)
		step_ball_round(delta)
	else: watch_ball=false
	if inspection_pending: finish_inspection()
	if ball_phase=="" and perch_progress<.02 and serve_kind=="" and shake_t<0.0 and bath_jump_t<0.0 and not inspection_pending and not expression_active() and care_kind=="" and refusal_left<=0 and not sleep_goal and idle_allowed and chase_left<=0 and drag=="" and not pressed and gesture_kind=="" and not is_airborne() and not jump_queued and land_pulse<=.18:
		# Wait only after arrival. Old behavior immediately re-routed mid-step.
		if absf(actor.position.x-target_x)<8 and absf(actor.velocity.x)<15:
			walk_timer-=delta
			if walk_timer<=0: choose_idle()
	# A jump uses an anticipation pose and then one physical impulse.
	if jump_queued:
		jump_windup-=delta
		if sleep_goal or not play_refusal.is_empty() or energy<30 or unwell: cancel_jump()
		elif jump_windup<=0:
			cancel_jump()
			actor.velocity.y=-jump_strength
			interaction.emit("jump")
	var dist:=target_x-actor.position.x
	var desired:=0.0
	var braking:float=float(element_profile.get("accel",480.0))*1.5
	if not expression_active() and not resting and rest_progress<=.02 and perch_progress<=.02 and care_kind=="" and not jump_queued and gesture_kind=="" and stubborn_hold<=0 and absf(dist)>1.5:
		var locomotion:float=float(element_profile.get("speed",1.0))
		var speed:=154.0*speed_scale*locomotion
		if sleep_goal: speed=maxf(speed,30.0)
		if ball_phase=="seek": speed*=BallPlay.run_scale(temperament_stage)
		desired=Motion.desired_speed(dist,speed,braking)
	# A quadruped brakes and plants its feet before reversing. Near standstill,
	# let the body turn past the midpoint before running in the new direction.
	if not is_airborne() and desired!=0 and signf(desired)!=visual_facing:
		if absf(actor.velocity.x)>10 and signf(actor.velocity.x)!=signf(desired):
			desired=0.0
		elif absf(actor.velocity.x)<=10:
			facing=signf(desired)
			desired=0.0
	var prev_vx:=actor.velocity.x
	if is_airborne():
		# Air momentum follows through the jump; do not run in mid-air.
		actor.velocity.x=move_toward(actor.velocity.x,desired,delta*braking*.25)
	else:
		var accel:float=float(element_profile.get("accel",480.0))
		if signf(desired)!=signf(actor.velocity.x) or absf(desired)<absf(actor.velocity.x): accel=braking
		actor.velocity.x=move_toward(actor.velocity.x,desired,delta*accel)
		if desired==0 and absf(actor.velocity.x)<6: actor.velocity.x=0
		# Prevent crossing the destination and immediately reversing.
		if signf(actor.velocity.x)==signf(dist) and absf(actor.velocity.x*delta)>absf(dist):
			actor.velocity.x=dist/maxf(delta,.001)
	accel_x=lerpf(accel_x,(actor.velocity.x-prev_vx)/maxf(delta,.001),1.0-exp(-delta*14.0))
	actor.velocity.y+=GRAVITY*delta
	if actor.is_on_floor() and actor.velocity.y>0: actor.velocity.y=0
	var old:=actor.position.x
	prev_velocity_y=actor.velocity.y
	actor.move_and_slide()
	var grounded:=actor.is_on_floor()
	var airborne_now:=not grounded and (was_airborne or is_airborne() or actor.velocity.y<0)
	# Actual floor contact sets a landing pulse once; no fake landing in air.
	if was_airborne and grounded and prev_velocity_y>95.0:
		land_pulse=clampf(prev_velocity_y/460.0,.35,1)
		land_duration=.16+.09*land_pulse
		land_recovery=1.0
		movement_sound.emit("landing")
		airborne_now=false
		air_time=0.0
	else:
		land_pulse=maxf(0.0,land_pulse-delta*3.8)
		land_recovery=maxf(0.0,land_recovery-delta/maxf(.01,land_duration))
	if airborne_now:
		air_time+=delta
		land_recovery=0
	elif not was_airborne:
		air_time=0
	was_airborne=airborne_now
	var travelled:=absf(actor.position.x-old)
	if (absf(actor.velocity.x)>8 or absf(depth-old_depth)>.012) and not airborne_now and not jump_queued and not resting:
		if absf(actor.velocity.x)>8: facing=signf(actor.velocity.x)
		moving=true
		gait+=(travelled+absf(depth-old_depth)*float(RoomPhysics.profile(room).span))/Motion.stride(float(element_profile.get("stride",18.0)),temperament_stage)
		var step:=floori(gait)
		if step>last_step:
			footsteps+=step-last_step
			last_step=step
			movement_sound.emit("step")
	else: moving=false
	presentation_grounded(delta,grounded)
	update_turn(delta)
	# Ground steps use the existing care cost; autonomous and airborne motion do not farm rewards.
	if active_move and moving and travelled>0:
		exertion_distance+=travelled
		if exertion_distance>=150:
			exertion.emit(exertion_distance)
			exertion_distance=0
	if active_move and not moving and not airborne_now and absf(dist)<2:
		active_move=false
	# After stage growth or a drag, walk back into the drawable room instead of teleporting.
	if not sleep_goal and not pressed and not airborne_now and (actor.position.x<room_margin or actor.position.x>ROOM_WIDTH-room_margin):
		target_x=clamp_destination(target_x)
	if prop_kind!="" and drag!="prop" and (prop.position.y>420 or prop.position.x< -20 or prop.position.x>460):
		select_prop(prop_kind)

func ball_visual_position()->Vector2:
	return RoomPhysics.ball_projection(room,prop.position,ball_depth)

func ball_ground_point()->Vector2:
	return Vector2(prop.position.x,RoomPhysics.plane(room,ball_depth))

func on_prop_collision(body:Node)->void:
	if not foreground or prop_kind!="ball" or not is_instance_valid(prop) or prop.freeze:return
	var where:=str(body.get_meta("surface","wall"))
	var speed:=absf(ball_prev_vy) if where in ["floor","ceiling"] else absf(ball_prev_vx)
	ball_surface_event(speed,where)

func ball_surface_event(speed:float,where:String)->void:
	# A body_entered signal or corroborating rebound velocity is a physical
	# collision. A stationary resting ball does not repeatedly produce Foley.
	if speed<22.0 or motion_clock-ball_last_surface<.09:return
	var power:=clampf(speed/450.0,.08,1)
	ball_last_surface=motion_clock;ball_contacts+=1
	ball_surface_age=0.0
	ball_surface_kind=where
	ball_squash_axis="horizontal" if where=="wall" else "vertical"
	ball_surface_point=ball_ground_point() if where=="floor" else ball_visual_position()
	ball_squash=maxf(ball_squash,power*.65)
	var material:=RoomPhysics.material(room,prop.position.x,ball_depth)
	ball_surface_contact.emit(power*float(material.sound),where)

func step_ball_surface(delta:float)->void:
	if ball_contact_age>=0:
		ball_contact_age+=delta
		if ball_contact_age>.45:ball_contact_age=-1.0
	if ball_surface_age>=0:
		ball_surface_age+=delta
		if ball_surface_age>.36:ball_surface_age=-1.0
	if prop.freeze:
		ball_prev_vy=0.0;ball_prev_vx=0.0
		return
	var depth_motion:=RoomPhysics.advance_depth(ball_depth,ball_depth_velocity,delta,room)
	ball_depth=depth_motion.x;ball_depth_velocity=depth_motion.y
	var ground_mat:=RoomPhysics.material(room,prop.position.x,ball_depth)
	if ball_material!=str(ground_mat.name):
		ball_material=str(ground_mat.name)
		prop.physics_material_override.bounce=float(ground_mat.bounce)
		prop.physics_material_override.friction=float(ground_mat.friction)
		prop.linear_damp=float(ground_mat.damp)
	var v:=prop.linear_velocity
	var grounded:=prop.position.y>=FLOOR_Y-RoomPhysics.RADIUS-3
	var landed:=grounded and ball_prev_vy>82.0 and v.y<35.0
	var limits:=RoomPhysics.wall_limits(room)
	var touched_wall:bool=(prop.position.x<limits.x+RoomPhysics.RADIUS+4 or prop.position.x>limits.y-RoomPhysics.RADIUS-4) and absf(ball_prev_vx)>80.0 and signf(v.x)!=signf(ball_prev_vx)
	if landed or touched_wall:
		ball_surface_event(ball_prev_vy if landed else absf(ball_prev_vx),"floor" if landed else "wall")
	if grounded and absf(v.y)<80.0:
		prop.linear_velocity.x=RoomPhysics.ground_speed(v.x,delta,room,prop.position.x,ball_depth)
		if absf(prop.linear_velocity.x)<4:prop.linear_velocity.x=0.0
		prop.angular_velocity=lerpf(prop.angular_velocity,prop.linear_velocity.x/RoomPhysics.RADIUS,1-exp(-delta*14.0))
	ball_prev_vy=v.y;ball_prev_vx=v.x

func ball_allowed()->bool:
	return foreground and not sleep_goal and perch_progress<.02 and bath_jump_t<0 and shake_t<0 and not unwell and energy>=30 and play_refusal.is_empty() and not balance.holds_body()

func cancel_ball_round()->void:
	# Keep the physical ball where it is. Interrupting a round never pays out.
	if ball_phase in ["watch","seek","prepare"] and is_instance_valid(actor):
		target_x=actor.position.x
		active_move=false
	ball_phase=""
	ball_phase_left=0.0
	ball_strike_t=-1.0
	chase_left=0.0
	watch_ball=false
	if expression_kind in ["ball_pass","ball_invite"]: cancel_expression()

func begin_ball_round(from_x:float)->bool:
	if not ball_allowed() or prop_kind!="ball" or not is_instance_valid(prop) or prop.freeze: return false
	cancel_ball_round()
	cancel_expression()
	interrupt_gesture()
	clear_stubborn()
	ball_return_x=clampf(from_x,24.0,ROOM_WIDTH-24.0)
	ball_return_depth=ball_origin_depth
	ball_phase="watch"
	ball_phase_left=BallPlay.observe_seconds(species,temperament_stage)
	chase_left=BallPlay.round_seconds(species,temperament_stage)
	target_x=actor.position.x
	active_move=false
	walk_timer=4.0
	instruction.emit("Observando a bola..." if temperament_stage>=3 else "Lá vai a bola!")
	return true

func kick_distance()->float:
	# Real painted contact point provided by the visual rig; standalone worlds
	# without an art node use the same original reach calibration.
	return kick_stance*visual_scale() if kick_stance>0 else BallPlay.reach(body_width)*.60

func ball_reachable()->bool:
	var separation:=absf(prop.position.x-actor.position.x)
	return not prop.freeze and not is_airborne() and not jump_queued and prop.position.y>=actor.position.y-48.0 and absf(separation-kick_distance())<24.0 and absf(depth-ball_depth)<.18

func step_ball_round(delta:float)->void:
	if ball_phase=="": return
	if ball_strike_t>=0:
		ball_strike_t+=delta
		if ball_strike_t>=BallPlay.FOLLOW_SECONDS:
			ball_strike_t=-1.0
			if ball_phase=="return": begin_expression("ball_pass")
	ball_phase_left=maxf(0,ball_phase_left-delta)
	if ball_phase in ["watch","seek","prepare"]:
		chase_left=maxf(0,chase_left-delta)
		if chase_left<=0:
			cancel_ball_round()
			walk_timer=2.0
			instruction.emit("A bola escapou. Tente outro passe!")
			return
	match ball_phase:
		"watch":
			if absf(prop.position.x-actor.position.x)>12: facing=signf(prop.position.x-actor.position.x)
			if ball_phase_left<=0: ball_phase="seek"
		"seek":
			var predicted:=clampf(prop.position.x+prop.linear_velocity.x*.23,24.0,ROOM_WIDTH-24.0)
			var side:=signf(BallPlay.return_velocity(predicted,ball_return_x,actor.position.x,species,temperament_stage).x)
			var approach:=clamp_destination(predicted-side*kick_distance())
			# Near a wall, there may be no room on the preferred side. Use
			# the nearest legal stance rather than walking through scenery.
			if absf(approach-predicted)<10 or signf(predicted-approach)!=side or absf(absf(approach-predicted)-kick_distance())>23.0:
				side=signf(predicted-actor.position.x)
				if side==0: side=visual_facing
				approach=clamp_destination(predicted-side*kick_distance())
			target_x=approach
			target_depth=ball_depth
			# Don't fake contact with a fast airborne ball. Plant the feet first.
			if ball_reachable() and prop.linear_velocity.length()<125 and absf(actor.velocity.x)<38 and absf(actor.position.x-approach)<BallPlay.reach(body_width)*.38:
				ball_prepare_side=signf(prop.position.x-actor.position.x)
				if ball_prepare_side==0: ball_prepare_side=visual_facing
				facing=ball_prepare_side
				target_x=actor.position.x
				ball_prepare_duration=BallPlay.prepare_seconds(species,temperament_stage)
				ball_phase_left=ball_prepare_duration
				ball_phase="prepare"
				actor.velocity.x=0.0
		"prepare":
			if not ball_reachable() or prop.linear_velocity.length()>150:
				ball_phase="seek"
				return
			if ball_phase_left<=0:
				var velocity:=BallPlay.return_velocity(prop.position.x,ball_return_x,actor.position.x,species,temperament_stage)
				if signf(velocity.x)!=ball_prepare_side:velocity.x=ball_prepare_side*absf(velocity.x)
				prop.apply_central_impulse((velocity-prop.linear_velocity)*prop.mass)
				prop.angular_velocity=velocity.x/RoomPhysics.RADIUS
				ball_depth_velocity=clampf((ball_return_depth-ball_depth)*1.35,-.7,.7)
				ball_contact_point=ball_visual_position()
				ball_contact_age=0.0
				ball_strike_t=0.0
				ball_squash=.65
				ball_squash_axis="kick"
				ball_phase="return"
				ball_phase_left=BallPlay.return_seconds(temperament_stage)
				chase_left=0.0
				target_x=actor.position.x
				walk_timer=4.0
				# Mark the turn finished BEFORE notifying care code: exactly one
				# reward even if refreshing needs interrupts this round.
				ball_impact.emit(clampf(absf(velocity.x)/235.0,0,1))
				interaction.emit("ball_hit")

		"return":
			if ball_phase_left<=0 and not expression_active():
				ball_phase="invite"
				ball_phase_left=BallPlay.invite_seconds(temperament_stage)
				begin_expression("ball_invite",.85)
				instruction.emit("Sua vez! Pegue a bola e devolva.")
		"invite":
			if ball_phase_left<=0 and not expression_active():
				cancel_ball_round()
				walk_timer=Personality.idle_seconds(species,temperament_stage,bond,room,.5)

func prop_near(p: Vector2) -> bool:
	if stock_hidden: return false
	if prop_kind=="" or not is_instance_valid(prop):return false
	if prop_kind=="ball":
		if ball_depth>depth+.08 and body_near(p):return false
		return p.distance_to(ball_visual_position())<RoomPhysics.RADIUS*RoomPhysics.scale_at(room,ball_depth)+10.0
	return p.distance_to(prop.position)<37

func body_near(p: Vector2) -> bool:
	var foot:=visual_feet()
	var k:=visual_scale()
	var w:=body_width*k
	var h:=body_height*k
	return Rect2(foot-Vector2(w*.5,h),Vector2(w,h+8)).has_point(p)

func set_art_head(offset:Vector2,radii:Vector2,valid:bool)->void:
	art_head_offset=offset
	art_head_radii=radii
	art_head_valid=valid

func head_pos()->Vector2:
	if art_head_valid: return visual_feet()+art_head_offset
	return visual_feet()-Vector2(0,body_height*.80*visual_scale())

func head_radii()->Vector2:
	return art_head_radii.clamp(Vector2(21,23),Vector2(70,76)) if art_head_valid else Vector2(body_width*.27,body_height*.23)*visual_scale()

func head_near(p:Vector2,margin:=1.0)->bool:
	return ((p-head_pos())/(head_radii()*margin)).length()<=1.0

func set_art_mouth_offset(offset:Vector2,valid:bool)->void:
	art_mouth_offset=offset
	art_mouth_valid=valid

func mouth_pos() -> Vector2:
	var foot:=visual_feet()
	if art_mouth_valid: return foot+art_mouth_offset
	var k:=visual_scale()
	var x_offset:=body_width*.13*visual_facing*k if moving or temperament_stage>=2 else 0.0
	return foot+Vector2(x_offset,-body_height*.38*k)

func care_progress() -> float:
	return clampf(care_t/maxf(.001,care_dur),0,1) if care_kind!="" else 0.0

func care_reason(kind:String)->String:
	if care_authorizer.is_valid(): return str(care_authorizer.call(kind))
	if kind in ["fruit","banquet","stock_food"]: return food_refusal
	if kind in ["ball","magic","feather"]: return play_refusal
	return ""

func coat_uv(p:Vector2)->Vector2:
	return CareMotion.relative(visual_feet(),body_width*visual_scale(),body_height*visual_scale(),visual_facing,p)

func coat_world(uv:Vector2)->Vector2:
	return CareMotion.coat_point(visual_feet(),body_width*visual_scale(),body_height*visual_scale(),visual_facing,uv)

func tactile_active()->bool:
	return touch_strength>.015 and touch_kind!="" and not sleep_goal and refusal_left<=0 and not balance.holds_body() and not is_airborne()

func touch_contact(kind:String,uv:Vector2,strength:float)->void:
	touch_kind=kind;wash_contact=uv
	touch_strength=maxf(touch_strength,clampf(strength,0,1))

func foley(kind:String)->void:
	if motion_clock-care_foley_at<.17: return
	care_foley_at=motion_clock
	care_sound.emit(kind,prop_kind)

func return_prop()->void:
	if not is_instance_valid(prop): return
	prop.freeze=true;prop.linear_velocity=Vector2.ZERO;prop.angular_velocity=0
	prop_return_from=prop.position;prop_return_angle=prop.rotation
	prop_return_t=0;prop_return_duration=clampf(prop.position.distance_to(prop_home)/490.0,.18,.48)

func step_prop_return(delta:float)->void:
	if prop_return_duration<=0 or not is_instance_valid(prop): return
	prop_return_t=minf(prop_return_duration,prop_return_t+delta)
	var u:=prop_return_t/prop_return_duration
	prop.position=CareMotion.item_return(prop_return_from,prop_home,u)
	prop.rotation=lerpf(prop_return_angle,0.0,CareMotion.ease_unit(u))
	if u>=1.0: prop_return_duration=0;prop.position=prop_home;prop.rotation=0

func begin_serve(kind:String)->void:
	# Doors open, the item slides forward on the shelf, out of the
	# pantry and across to the mouth. Nothing appears from nowhere.
	serve_kind=kind
	serve_t=0.0
	pantry_goal=1.0
	stock_hidden=true
	prop.freeze=true
	prop.linear_velocity=Vector2.ZERO
	prop.angular_velocity=0
	prop.rotation=0
	prop.position=PANTRY_SHELF+Vector2(0,-8)
	prop_spawn=.55
	meal_side=signf(PANTRY_SHELF.x-mouth_pos().x)
	if meal_side==0: meal_side=1.0
	facing=meal_side
	target_x=actor.position.x
	active_move=false
	chase_left=0
	walk_timer=SERVE_SECONDS+6.0
	care_sound.emit("rustle",kind)

func update_serve(delta:float)->void:
	if serve_kind=="": return
	serve_t+=delta
	var t:=serve_t
	if t<.50:
		# Slide forward from the back of the shelf as the doors part.
		stock_hidden=t<.18
		var u:=smoothstep(.18,.50,t)
		prop.position=PANTRY_SHELF+Vector2(0,-8.0*(1.0-u))
		prop_spawn=lerpf(.55,1.0,u)
	elif t<.72:
		var u:=smoothstep(.50,.72,t)
		prop.position=PANTRY_SHELF.lerp(PANTRY_SHELF+Vector2(-58,2),u)+Vector2(0,sin(u*PI)*4.0)
		prop_spawn=1.0
	elif t<SERVE_SECONDS:
		var u:=smoothstep(.72,SERVE_SECONDS,t)
		var k:=clampf(visual_scale(),.7,1.25)
		var held:=mouth_pos()+Vector2(meal_side*27.0*k,4.0)
		prop.position=(PANTRY_SHELF+Vector2(-58,2)).lerp(held,u)-Vector2(0,sin(u*PI)*30.0)
		prop.rotation=meal_side*sin(u*PI)*.22
	else:
		var kind:=serve_kind
		serve_kind=""
		stock_hidden=false
		prop.rotation=0
		start_care(kind,true)

func cancel_serve()->void:
	if serve_kind=="": return
	serve_kind=""
	serve_t=0.0
	select_prop(prop_kind,false)

func start_care(kind:String,from_drag:=false)->bool:
	if sleep_goal or rest_progress>.02 or not foreground or balance.holds_body() or shake_t>=0.0 or bath_jump_t>=0.0 or care_kind==kind and care_kind!="": return false
	if serve_kind!="":
		if kind==serve_kind: return true
		cancel_serve()
	if is_airborne():
		instruction.emit("Espere o Felidraco apoiar as patas.")
		if from_drag: return_prop()
		return false
	cancel_ball_round()
	cancel_expression()
	if care_kind!="":
		care_kind="";meal_pose={};care_t=0
	var presented:=prop.position
	if not from_drag: select_prop(kind)
	prop_return_duration=0
	if not from_drag: pressed=false;drag=""
	var reason:=care_reason(kind)
	if not reason.is_empty():
		select_prop(kind,not (room==1 and kind in ["fruit","banquet","stock_food"] and not from_drag))
		reject(reason)
		if reason=="full" and kind in ["fruit","banquet","stock_food"]:
			refusal_item=true
			refusal_from=presented if from_drag else prop.position
			prop.position=refusal_from
			if room==1 and not from_drag:
				# The pantry opens, he turns the food down, it closes.
				stock_hidden=false
				pantry_goal=1.0
		return false
	if not from_drag and room==1 and kind in ["fruit","banquet","stock_food"]:
		clear_refusal()
		clear_stubborn()
		begin_serve(kind)
		return true
	clear_refusal()
	clear_stubborn()
	if kind=="ball": return true
	if kind not in ["fruit","banquet","potion","stock_food","stock_treatment","soap","stock_wash","feather","magic"]: return false
	refusal_left=0
	interrupt_gesture()
	cancel_jump()
	care_kind=kind
	care_t=0.0
	wash_manual_finish=false
	touch_strength=0;touch_kind=""
	meal_liquid=kind=="potion" or (kind in ["stock_food","stock_treatment"] and stock_liquid)
	liquid_form=stock_form if kind in ["stock_food","stock_treatment"] and stock_form in ["bottle","bowl"] else "bottle"
	meal_pose=Meal.sample(0,meal_liquid) if meal_active() else {}
	care_dur=Meal.duration(meal_liquid) if meal_active() else 3.5 if kind in ["soap","stock_wash"] else 1.85 if kind=="feather" else 2.0
	care_from=presented if from_drag else prop.position
	meal_side=signf(care_from.x-mouth_pos().x)
	if meal_side==0: meal_side=visual_facing
	prop.freeze=true
	prop.linear_velocity=Vector2.ZERO;prop.angular_velocity=0
	target_x=actor.position.x
	active_move=false
	chase_left=0
	walk_timer=care_dur+1.5
	return true

func wash_stroke(a:Vector2,b:Vector2)->void:
	var a_uv:=coat_uv(a)
	var uv:=coat_uv(b)
	var zone:=CareMotion.coat_zone(uv)
	if zone<0: return
	var distance:=CareMotion.stroke_distance(a_uv,uv,body_width*visual_scale(),body_height*visual_scale())
	if distance<1.0: return
	# Split a short stroke over both contacted zones, never reward motion in air.
	var from_zone:=CareMotion.coat_zone(a_uv)
	if from_zone==zone: wash_zones[zone]=minf(1.0,float(wash_zones[zone])+distance/44.0)
	else:
		wash_zones[zone]=minf(1.0,float(wash_zones[zone])+distance/88.0)
		wash_zones[from_zone]=minf(1.0,float(wash_zones[from_zone])+distance/88.0)
	scrub=0.0
	for value in wash_zones: scrub+=float(value)*CareMotion.SCRUB_GOAL/4.0
	touch_contact("wash",uv,minf(.95,.30+distance/35))
	foley("scrub")
	if wash_ready() and not wash_ready_announced:
		wash_ready_announced=true
		instruction.emit("Espuma completa! Toque em Enxaguar.")
		expression_sound.emit("bath")

func wash_ready()->bool:
	if prop_kind not in ["soap","stock_wash"] or care_kind!="" or sleep_goal: return false
	for value in wash_zones:
		if float(value)<.76: return false
	return true

func begin_manual_rinse()->bool:
	if not wash_ready() or not foreground or balance.holds_body() or is_airborne(): return false
	var reason:=care_reason(prop_kind)
	if not reason.is_empty(): reject(reason);select_prop(prop_kind);return false
	cancel_expression();interrupt_gesture()
	care_kind=prop_kind;care_t=0;care_dur=CareMotion.RINSE_SECONDS
	care_from=prop.position;wash_manual_finish=true
	pressed=false;drag="";prop.freeze=true;target_x=actor.position.x
	active_move=false;chase_left=0;walk_timer=care_dur+1.5
	instruction.emit("Enxaguando a espuma...");care_sound.emit("rinse",prop_kind)
	return true

func wash_rinse_progress()->float:
	if care_kind not in ["soap","stock_wash"]: return 0.0
	return care_progress() if wash_manual_finish else clampf((care_progress()-.76)/.24,0,1)

func update_care(delta: float) -> void:
	if care_kind=="": return
	# Stop when conditions change before the real action completes. Never
	# debit twice or continue play while illness/energy now forbids it.
	var reason:=care_reason(care_kind)
	if not reason.is_empty():
		care_kind="";care_t=0;meal_pose={};touch_strength=0;touch_kind=""
		scrub=0;wash_zones=[0.,0.,0.,0.]
		reject(reason);return_prop();return
	var previous:=care_t
	care_t+=delta
	var u:float=care_progress()
	var foot:=visual_feet()
	var k:=visual_scale()
	match care_kind:
		"fruit","banquet","potion","stock_food","stock_treatment":
			meal_pose=Meal.sample(care_t,meal_liquid)
			for sound in Meal.events_between(previous,care_t,meal_liquid): meal_sound.emit(sound,meal_food)
			var mouth:=mouth_pos()
			var f:float=meal_pose.approach
			if meal_liquid:
				var vessel:=CareMotion.drink_pose(mouth,meal_side,float(meal_pose.contact),liquid_form,k)
				prop.position=care_from.lerp(vessel.position,f)-Vector2(0,sin(f*PI)*18)
				prop.rotation=lerpf(0,float(vessel.rotation),f)
				var retreat:float=meal_pose.get("retreat",0.0)
				prop.position=CareMotion.item_return(prop.position,prop_home,retreat)
				prop.rotation*=1.0-retreat
			else:
				var away:=lerpf(27.0,8.0,float(meal_pose.contact))*clampf(k,.7,1.25)
				var held:=mouth+Vector2(meal_side*away,4.0-4.0*float(meal_pose.contact))
				prop.position=care_from.lerp(held,f)+Vector2(0,-sin(f*PI)*22.0)
				prop.rotation=meal_side*(-.10+.18*float(meal_pose.contact))
		"soap","stock_wash":
			var rinse:=wash_rinse_progress()
			if rinse>0 or wash_manual_finish:
				var from:=care_from if wash_manual_finish else coat_world(CareMotion.WASH_PATH.back())
				prop.position=CareMotion.item_return(from,prop_home,rinse)
				prop.rotation=lerpf(prop.rotation,0.0,delta*12.0)
				touch_contact("rinse",Vector2(sin(rinse*PI*2)*.26,.60),sin(PI*rinse)*.9)
				if not wash_manual_finish and rinse>.03 and previous/care_dur<=.77: care_sound.emit("rinse",prop_kind)
			else:
				var scrub_u:=clampf((u-.10)/.66,0,1)
				var uv:=CareMotion.wash_uv(scrub_u)
				var target:=coat_world(uv)
				var old:=prop.position
				prop.position=CareMotion.item_return(care_from,target,u/.10) if u<.10 else target
				prop.rotation=clampf((prop.position.x-old.x)*.12,-.36,.36)
				if u>=.10:
					scrub=CareMotion.SCRUB_GOAL*scrub_u
					var zone:=CareMotion.coat_zone(uv)
					if zone>=0: wash_zones[zone]=minf(1,float(wash_zones[zone])+delta*2.0)
					touch_contact("wash",uv,.68)
					if old.distance_to(prop.position)>.55: foley("scrub")
		"feather":
			# Short approach, two soft brushes over the flank, then withdraw.
			var uv:=Vector2(.26*meal_side*visual_facing,.52+.14*sin(clampf((u-.18)/.60,0,1)*TAU*2.0))
			var target:=coat_world(uv)
			if u<.18: prop.position=CareMotion.item_return(care_from,target,u/.18)
			elif u<.78:
				prop.position=target;touch_contact("feather",uv,.83)
				if absf(sin(u*TAU*4.0))>.88: foley("rustle")
			else: prop.position=CareMotion.item_return(coat_world(Vector2(uv.x,.52)),prop_home,(u-.78)/.22)
			prop.rotation=.42*sin(u*TAU*3.0)*sin(PI*u)
		"magic":
			var top:=foot+Vector2(0,-body_height*1.04*k)
			var f:=CareMotion.ease_unit(u/.38)
			var target:=top+Vector2(sin(u*TAU)*6.0,-5.0*sin(PI*u))
			prop.position=CareMotion.item_return(care_from,target,f) if u<.38 else target if u<.81 else CareMotion.item_return(top,prop_home,(u-.81)/.19)
			prop.rotation=sin(u*TAU)*.19
			touch_contact("magic",Vector2(0,.24),sin(PI*u)*.86)
	if u>=1.0:
		var done:=care_kind
		var end_pos:=prop.position
		var leave_tub:=done in ["soap","stock_wash"] and room==2 and perch_progress>.5
		care_kind="";meal_pose={};touch_strength=0;touch_kind=""
		if done=="fruit": menu_index+=1
		care_t=0.0
		if done in ["soap","stock_wash"] and not leave_tub: care_sound.emit("shake",prop_kind)
		interaction.emit("bath" if done=="soap" else "tickle" if done=="feather" else done)
		if leave_tub: begin_bath_jump(false)
		if prop_kind==done:
			if room==1 and done in ["fruit","banquet","stock_food"]:
				# Empty shelf, doors close; the next item is revealed
				# inside next time the pantry opens.
				select_prop(done,false)
			else:
				select_prop(done)
				if done in ["potion","stock_treatment"]: prop_spawn=.12
				elif end_pos.distance_to(prop_home)>3.0: prop.position=end_pos;return_prop()

func mouth_near(p: Vector2) -> bool:
	return p.distance_to(mouth_pos())<clampf(head_radii().x*.82+18.0,43.0,60.0)

func activate_room(key:String)->void:
	if key.is_empty(): return
	scene_pulses[key]=2.2
	match key:
		"lamp","hearth","faucet","window":
			if key=="faucet" and wash_ready(): begin_manual_rinse();return
			scene_state[key]=not bool(scene_state.get(key,key in ["lamp","hearth"]))
		"pantry":
			# Tap the pantry: doors open and the item comes out to him.
			if prop_kind not in ["fruit","banquet","stock_food"]: select_prop("fruit",false)
			start_care(prop_kind)
		"tub":
			if prop_kind not in ["soap","stock_wash"]: select_prop("soap")
			if perch_progress>.5 and wash_ready():
				begin_manual_rinse()
			elif perch_progress<.5:
				begin_bath_jump(true)
		"toys": select_prop("ball")
	scene_action.emit(key)

func request_room_object(key:String)->void:
	if key.is_empty() or sleep_goal: return
	if key.begins_with("plot_") and room==3:
		scene_action.emit(key);return
	if key=="tub":
		if bath_jump_t>=0.0 or shake_t>=0.0:return
		if perch_progress>.5:
			activate_room(key);return
		if pending_scene=="tub":return
		var approach:=bath_approach()
		walk_to(approach,false);target_depth=.48;pending_scene="tub";walk_timer=6.0
		instruction.emit("O Felidraco vai até a borda da banheira…");return
	if key=="pantry":
		activate_room(key)
		return
	if key in ["lamp","window","hearth","faucet"]:
		activate_room(key)
		return
	var aim:=RoomObjects.approach(room,key)
	walk_to(aim.x,false)
	target_depth=RoomPhysics.touch_depth(room,aim.y)
	pending_scene=key
	walk_timer=6.0
	instruction.emit("O Felidraco vai até o objeto...")

func poke()->bool:
	# Short taps build irritation. At the threshold, a physical tumble is
	# played once and the creature recovers. No reward or damage is granted.
	if balance.holds_body() or balance.cooldown>0: return false
	while not poke_times.is_empty() and motion_clock-poke_times[0]>2.0: poke_times.pop_front()
	poke_times.append(motion_clock)
	var threshold:int=[6,6,6,5,7][temperament_stage]
	if poke_times.size()>=threshold:
		poke_times.clear()
		if balance_allowed() and care_kind=="":
			balance.request_touch(tap_side)
		else:
			irritation_duration=2.2;irritation_left=irritation_duration
			scene_action.emit("annoyed")
		return false
	if poke_times.size()==3:
		irritation_duration=.65;irritation_left=irritation_duration
		scene_action.emit("annoyed")
		return false
	return poke_times.size()==1

func extra_tap(p:Vector2)->void:
	# A second finger may count only as a body tap, never as a second drag.
	if not foreground or sleep_goal or care_kind!="" or not body_near(p) or is_airborne() or balance.holds_body() or drag!="pet_pending": return
	tap_side=1.0 if p.x>=visual_feet().x else -1.0
	if poke_times.size()>=([6,6,6,5,7][temperament_stage]-1):
		pressed=false;drag="";head_touch=false
	poke()

func upward_swipe(p:Vector2)->bool:
	var travel:=p-origin_pointer
	return travel.y<=-38.0 and -travel.y>absf(travel.x)*1.15

func pointer_down(p: Vector2) -> void:
	if departing or pressed or care_kind!="" or serve_kind!="" or shake_t>=0.0 or bath_jump_t>=0.0 or not foreground or not is_instance_valid(actor) or balance.holds_body() or (rest_progress>.02 and not sleep_goal) or jump_queued or is_airborne(): return
	cancel_ball_round()
	if balance.holds_body(): cancel_balance()
	cancel_jump()
	cancel_expression()
	clear_refusal()
	clear_stubborn()
	petting_strength=0.0
	head_touch=false
	stroke_distance=0.0
	stroke_voice_sent=false
	gesture_travel=0.0
	touch_object=""
	pending_scene="";room_focus=""
	swing_x=p.x; swing_direction=0; swing_count=0; swing_at=-10; swing_start=0
	pending_tumble=false
	interrupt_gesture()
	pressed=true
	hold_time=0.0
	held_tickled=false
	pointer=p
	origin_pointer=p
	last_pointer=p
	last_motion_time=Time.get_ticks_msec()/1000.0
	throw_velocity=Vector2.ZERO
	if sleep_goal:
		drag="wake" if body_near(p) or RoomObjects.at(room,p)=="bed" else ""
		return
	care_kind=""
	if prop_near(p):
		drag="prop"
		prop_grab_offset=(ball_visual_position() if prop_kind=="ball" else prop.position)-p
		if prop_kind=="ball":
			ball_origin_depth=ball_depth
			ball_depth_velocity=0.0
		prop_return_duration=0;prop_spawn=1.0
		feather_travel=0
		# A presented fruit, soap or crystal captures attention instead of
		# making the little creature wander away while being cared for.
		target_x=actor.position.x
		active_move=false
		chase_left=0
		walk_timer=2.8
		prop.freeze=true
		place_held_prop(prop.position)
		prop.linear_velocity=Vector2.ZERO
		prop.angular_velocity=0
		if prop_kind in ["soap","stock_wash"]: instruction.emit("Esfregue o sabonete no corpo do Felidraco.")
		elif prop_kind in ["fruit","banquet","potion","stock_food","stock_treatment"]: instruction.emit("Leve o item até a boca do Felidraco.")
		elif prop_kind=="ball": instruction.emit("Arraste e solte para arremessar a bola.")
		elif prop_kind=="feather": instruction.emit("Passe a pluma para fazer cócegas!")
		else: instruction.emit("Toque o Felidraco com o cristal.")
	elif body_near(p):
		grab_offset=actor.position-p
		drag="pet_pending"
		head_touch=head_near(p) and not is_airborne()
		active_move=false
		chase_left=0
		target_x=actor.position.x
		walk_timer=2.8
	else:
		touch_object=RoomObjects.at(room,p)
		drag="scene" if touch_object!="" else "walk"
		# Floor taps issue a destination on release; upward swipes never
		# become a walk or lift command in the meantime.

func pointer_move(p: Vector2) -> void:
	if not pressed: return
	var clock:=Time.get_ticks_msec()/1000.0
	var dt:=clampf(clock-last_motion_time,.012,.16)
	throw_velocity=throw_velocity.lerp((p-last_pointer)/dt,.60).limit_length(650)
	var distance:=last_pointer.distance_to(p)
	pointer=p
	last_pointer=p
	last_motion_time=clock
	gesture_travel+=distance
	if drag in ["pet_pending","stroke"]:
		var gesture_delta:=p-origin_pointer
		if head_touch and absf(gesture_delta.y)<24.0 and head_near(p,1.34) and (drag=="stroke" or absf(gesture_delta.x)>7.5):
			drag="stroke"
			stroke_distance+=minf(distance,18.0)
		elif gesture_delta.length()>24.0:
			drag="pet_gesture"
			head_touch=false
			petting_strength=0.0
	elif drag=="pet_gesture":
		# The player may signal, but never attach a body to the finger.
		pass
	elif drag=="prop":
		var old:=prop.position
		var aim:=p+prop_grab_offset
		if prop_kind=="ball":
			ball_depth=RoomPhysics.ball_drag_depth(room,aim,ball_depth)
			var physical:=RoomPhysics.ball_unproject(room,aim,ball_depth)
			var limits:=RoomPhysics.wall_limits(room)
			place_held_prop(Vector2(clampf(physical.x,limits.x+RoomPhysics.RADIUS,limits.y-RoomPhysics.RADIUS),clampf(physical.y,20,FLOOR_Y-RoomPhysics.RADIUS)))
		else:
			place_held_prop(Vector2(clampf(aim.x,19,421),clampf(aim.y,20,FLOOR_Y-15)))
		# Inertia follows the actual drag rather than a looping wobble.
		prop.rotation=lerpf(prop.rotation,clampf(throw_velocity.x/1800.0,-.32,.32),.32)
		if prop_kind in ["soap","stock_wash"]: wash_stroke(old,prop.position)
		elif prop_kind=="feather":
			var uv:=coat_uv(prop.position)
			var zone:=CareMotion.coat_zone(uv)
			var travel:=CareMotion.stroke_distance(coat_uv(old),uv,body_width*visual_scale(),body_height*visual_scale())
			if zone>=0 and travel>1:
				feather_travel+=travel
				if play_refusal.is_empty():
					touch_contact("feather",uv,minf(.98,.27+travel/30))
					foley("rustle")
					if feather_travel>=26 and feather_cooldown<=0:
						feather_cooldown=2.8;feather_travel=0
						interaction.emit("tickle")
				else:
					feather_travel=0
					if feather_cooldown<=0:
						feather_cooldown=2.8;reject(play_refusal)
			else: feather_travel=0
		elif prop_kind=="magic" and body_near(prop.position) and play_refusal.is_empty():
			touch_contact("magic",coat_uv(prop.position),.55)
func pointer_up(p: Vector2) -> void:
	if not pressed: return
	if p.distance_to(pointer)>.5: pointer_move(p)
	if not pressed: return
	pressed=false
	var held:=drag
	drag=""
	head_touch=false
	if held=="wake":
		interaction.emit("wake")
	elif held in ["pet_pending","stroke","pet_gesture","walk","scene"] and upward_swipe(p):
		# One grounded impulse only after the finger is released.
		jump()
	elif held in ["pet_pending","stroke"]:
		if not held_tickled:
			if held=="stroke" and stroke_distance>=12:
				poke_times.clear()
				if irritation_left<=0: interaction.emit("cuddle")
			elif gesture_travel<17 and hold_time<.7:
				tap_side=1.0 if p.x>=visual_feet().x else -1.0
				if poke(): interaction.emit("cuddle")
	elif held=="pet_gesture":
		if irritation_left<=0: instruction.emit("Deslize para cima para saltar; toque no chão para caminhar.")
	elif held=="scene":
		if gesture_travel<30 and RoomObjects.at(room,p)==touch_object: request_room_object(touch_object)
	elif held=="prop":
		var kind:=prop_kind
		if kind in ["fruit","banquet","potion","stock_food","stock_treatment"] and mouth_near(prop.position):
			start_care(kind,true)
		elif kind=="magic" and body_near(prop.position):
			start_care(kind,true)
		elif kind=="feather":
			return_prop()
		elif kind in ["soap","stock_wash"]:
			if not wash_ready():
				instruction.emit("Esfregue todos os quatro lados; a espuma mostra onde falta.")
			else: instruction.emit("Espuma completa! Toque em Enxaguar.")
			return_prop()
		else:
			var release_age:=maxf(0,Time.get_ticks_msec()/1000.0-last_motion_time)
			var release_velocity:=throw_velocity*exp(-release_age*12.0)
			release_prop_physics(release_velocity.limit_length(550),release_velocity.x/24,prop.position)
			if kind=="ball":
				ball_depth_velocity=clampf(-release_velocity.y/1100.0,-.55,.55)
				ball_prev_vy=prop.linear_velocity.y;ball_prev_vx=prop.linear_velocity.x
				if not ball_allowed(): reject(play_refusal if not play_refusal.is_empty() else "sick" if unwell else "tired")
				else: begin_ball_round(origin_pointer.x)
			else: instruction.emit("O objeto caiu. Pegue-o novamente.")
	elif held=="walk":
		target_depth=RoomPhysics.touch_depth(room,p.y)
		walk_to(p.x)

# Repeated side-to-side drag reversals, rather than a single ordinary lift.
func track_touch_swing(x:float,clock:float)->void:
	if absf(x-swing_x)<30: return
	var side:=1 if x>swing_x else -1
	if clock-swing_at>.60 or clock-swing_start>1.4:
		swing_count=1; swing_start=clock; swing_direction=side; swing_at=clock
	elif side!=swing_direction and clock-swing_at>=.085:
		swing_direction=side; swing_count+=1; swing_at=clock
		if swing_count==3: instruction.emit("O Felidraco está perdendo o equilíbrio...")
	swing_x=x

func balance_allowed()->bool:
	return foreground and not sleep_goal and perch_progress<=.02 and not unwell and energy>=20 and is_instance_valid(actor) and not pressed and drag=="" and not is_airborne() and not jump_queued and land_pulse<=.18

func motion_sample(_sample:Dictionary)->void:
	# Device sensors are deliberately disconnected.
	pass

func request_balance_demo()->bool:
	if not balance_allowed(): return false
	return balance.request_demo()

func cancel_balance()->void:
	pending_tumble=false
	balance.cancel()

func on_balance_changed(state:String)->void:
	if state=="sway" or state=="fall":
		cancel_ball_round()
		cancel_expression()
		clear_refusal()
		clear_stubborn()
		cancel_jump()
		interrupt_gesture()
		chase_left=0; active_move=false; stubborn_hold=0; moving=false
		if is_instance_valid(actor): target_x=actor.position.x
	if state=="idle":
		walk_timer=2.5
	balance_changed.emit(state)
