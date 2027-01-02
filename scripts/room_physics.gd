extends RefCounted
# The visible perspective and physical material are shared by the actor,
# ball, shadows and touch projection. Depth is normalized, height is not.
const FLOOR:=338.0
const RADIUS:=21.0
# Real side blockers follow the room artwork: foliage and rock bases occupy
# slightly more of the visible floor than the walls of the kitchen/playroom.
const WALL_INSETS:=[Vector2(12,6),Vector2(3,3),Vector2(17,9),Vector2(19,19),Vector2(5,5)]
static func wall_limits(room:int)->Vector2:
	var inset:Vector2=WALL_INSETS[clampi(room,0,4)]
	return Vector2(inset.x,440.0-inset.y)
const SURFACES=[
	{"name":"tapete","span":32.0,"shrink":.11,"bounce":.42,"friction":.72,"damp":.53,"roll":2.8,"sound":.42,"step":"soft"},
	{"name":"madeira","span":40.0,"shrink":.13,"bounce":.66,"friction":.30,"damp":.19,"roll":1.18,"sound":.72,"step":"wood"},
	{"name":"cerâmica","span":34.0,"shrink":.12,"bounce":.78,"friction":.20,"damp":.14,"roll":.86,"sound":.88,"step":"tile"},
	{"name":"grama","span":49.0,"shrink":.17,"bounce":.49,"friction":.54,"damp":.33,"roll":1.95,"sound":.53,"step":"grass"},
	{"name":"piso de brincar","span":44.0,"shrink":.15,"bounce":.72,"friction":.27,"damp":.17,"roll":1.04,"sound":.76,"step":"wood"}
]
# Elliptical rugs and garden stone clearing are painted into the room atlas.
# At their edge, the toy actually transitions to wood, tile or grass.
const RUG_CENTER=Vector2(220,307)
const RUG_RADII=Vector2(176,66)
const CENTER_MATERIALS=[
	{"name":"tapete macio","bounce":.42,"friction":.72,"damp":.53,"roll":2.8,"sound":.42,"step":"soft"},
	{"name":"tapete trançado","bounce":.54,"friction":.48,"damp":.31,"roll":1.75,"sound":.56,"step":"soft"},
	{"name":"tapete de banho","bounce":.48,"friction":.62,"damp":.40,"roll":2.30,"sound":.46,"step":"soft"},
	{"name":"pedra do jardim","bounce":.69,"friction":.35,"damp":.23,"roll":1.40,"sound":.78,"step":"stone"},
	{"name":"tapete de brincar","bounce":.58,"friction":.45,"damp":.28,"roll":1.55,"sound":.62,"step":"soft"}
]
static func material(room:int,x:float,depth:float)->Dictionary:
	var p:=Vector2(x,plane(room,depth))
	var ellipse:=(p-RUG_CENTER)/RUG_RADII
	if ellipse.length_squared()<=1.0:return CENTER_MATERIALS[clampi(room,0,4)]
	return SURFACES[clampi(room,0,4)] if room!=0 else SURFACES[1]
static func profile(room:int)->Dictionary:return SURFACES[clampi(room,0,4)]
static func plane(room:int,depth:float)->float:return FLOOR-float(profile(room).span)*clampf(depth,0,1)
static func scale_at(room:int,depth:float)->float:return 1.0-float(profile(room).shrink)*clampf(depth,0,1)
static func project(room:int,p:Vector2,depth:float)->Vector2:
	return p-Vector2(0,FLOOR-plane(room,depth))
static func touch_depth(room:int,y:float)->float:
	return clampf((FLOOR-y)/float(profile(room).span),0,1)
static func ball_projection(room:int,p:Vector2,depth:float)->Vector2:
	# Physical radius remains constant; projection scales both height/radius.
	return Vector2(p.x,plane(room,depth)-(FLOOR-p.y)*scale_at(room,depth))
static func ball_unproject(room:int,p:Vector2,depth:float)->Vector2:
	return Vector2(p.x,FLOOR-(plane(room,depth)-p.y)/scale_at(room,depth))
static func ball_drag_depth(room:int,p:Vector2,previous:float)->float:
	# Low drag selects a spot on the floor; high drag lifts from that lane.
	if p.y<plane(room,1.0)-RADIUS:return previous
	return touch_depth(room,p.y+RADIUS*scale_at(room,previous))
static func ground_speed(v:float,delta:float,room:int,x:float=220,depth:float=0)->float:
	return v*exp(-float(material(room,x,depth).roll)*delta)
static func advance_depth(value:float,velocity:float,delta:float,room:int)->Vector2:
	var next:=value+velocity*delta
	if next<0 or next>1:
		next=clampf(next,0,1)
		velocity=-velocity*float(profile(room).bounce)*.55
	velocity*=exp(-float(profile(room).roll)*delta)
	return Vector2(next,velocity)
