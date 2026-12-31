extends RefCounted
# Continuous, visual-only performance. No changes to movement physics,
# exhaustion, care rewards, growth, or the save format.
const Profiles=preload("res://scripts/draco_rig_profiles.gd")
const Mouth=preload("res://scripts/draco_mouth_motion.gd")
const Micro=preload("res://scripts/draco_micro_motion.gd")
const CHANNELS:=12
var micro:=Micro.new()
var head_roll:=0.0
var eye_bias:=0.0
const BLINK_PERIOD:=[3.3,4.6,4.1,2.9,3.7,5.3]
const FLEX_RATE:=[4.0,2.6,1.8,3.8,2.9,1.65]
const FLEX_STRENGTH:=[.8,1.0,.78,1.15,.88,.65]
var rng:=RandomNumberGenerator.new()
var clock:=0.0
var blink_wait:=0.8
var blink_time:=-1.0
var blink_duration:=.18
var double_pending:=false
var blink:=0.0
var eyes:=0.0
var gaze:=Vector2.ZERO
var jaw:=0.0
var meal_strength:=0.0
var mouth_open:=0.0
var mouth_profile:Dictionary={}
var breath:=0.0
var head:=Vector2.ZERO
var tip_a:=0.0
var tip_b:=0.0
var tail:=0.0
var identity:=""
var geometry_key:=""
var landmarks:Array[Vector4]=[]
var points:=PackedVector2Array()
var uvs:=PackedVector2Array()
var indices:=PackedInt32Array()
var weights:Array[PackedVector2Array]=[]
var mesh:=ArrayMesh.new()
var frame:=PackedVector2Array()

func _init()->void:
	rng.randomize()
	for i in range(CHANNELS): weights.append(PackedVector2Array())

func reset(species:int,stage:int)->void:
	identity="%d:%d"%[species,stage]
	micro.reset(species,stage)
	head_roll=0;eye_bias=0
	clock=0
	blink_wait=rng.randf_range(.65,2.1)
	blink_time=-1
	double_pending=false
	blink=0
	eyes=0
	gaze=Vector2.ZERO
	jaw=0
	meal_strength=0
	mouth_open=0
	head=Vector2.ZERO
	tip_a=0
	tip_b=0
	tail=0
	breath=0

static func approach(current:float,target:float,delta:float,rate:float)->float:
	return lerpf(current,target,1.0-exp(-maxf(0,delta)*rate))

static func blink_curve(u:float)->float:
	# Quick close, brief contact, a slower opening with eased endpoints.
	if u<.38: return smoothstep(0.0,.38,u)
	if u<.48: return 1.0
	return 1.0-smoothstep(.48,1.0,u)

func step(delta:float,species:int,stage:int,mood:String,rest:bool,look:Vector2,activity:float,care:String,progress:float,gesture:float,breath_rate:float,meal:Dictionary={},refusal:float=0.0,expression:Dictionary={},tracking:=false)->void:
	if identity!="%d:%d"%[species,stage]: reset(species,stage)
	var dt:=clampf(delta,0,.10)
	var pace_factor:=.65 if mood in ["tired","sick"] else 1.0
	clock+=dt*pace_factor
	var age:float=[.90,1.0,.90,.76,.55][stage]
	var sleepy:=mood=="tired" or mood=="sick"
	var occupied:=tracking or look.length_squared()>.001 or activity>.20 or care!="" or not meal.is_empty() or not expression.is_empty() or refusal>0.0
	var subtle:=micro.advance(dt,mood,rest,occupied,breath_rate)
	var asym_target:float=0.0 if rest or blink>.2 else float(subtle.eye_bias)
	if mood=="angry" and not occupied: asym_target=.13
	eye_bias=approach(eye_bias,asym_target,dt,14.0)
	head_roll=approach(head_roll,float(subtle.head_roll)*age,dt,7.0)

	if rest:
		blink_time=-1
		blink=0
		double_pending=false
		blink_wait=.35
	else:
		if blink_time<0:
			blink_wait-=dt
			if blink_wait<=0:
				blink_time=0
				blink_duration=rng.randf_range(.17,.24)*(1.22 if sleepy else 1.0)
				if not double_pending: double_pending=rng.randf()<.19
				else: double_pending=false
		if blink_time>=0:
			blink=blink_curve(blink_time/blink_duration)
			blink_time+=dt
			if blink_time>=blink_duration:
				blink_time=-1
				blink=0
				blink_wait=.13 if double_pending else BLINK_PERIOD[species]*rng.randf_range(.72,1.35)*(1.2 if stage==4 else 1.0)
	var squint:=.34 if sleepy else .30 if mood=="angry" else .0
	if mood in ["cuddle","laugh","cry"]: squint=.44 if mood=="cuddle" else .52
	if refusal>0: squint=maxf(squint,.65*refusal)
	if not meal.is_empty(): squint=maxf(squint,.24*float(meal.get("chew",0)))
	if not expression.is_empty():
		squint=lerpf(squint,0.0,clampf(float(expression.get("focus",0.0)),0,1))
		squint=maxf(squint,float(expression.get("eyes",0.0)))
	if expression.is_empty() and care in ["soap","stock_wash","feather"]: squint=maxf(squint,.28)
	squint=maxf(squint,absf(asym_target)*.72)
	# Follow the blink curve closely enough for short blinks to make
	# actual eyelid contact, while keeping the slower emotional reopening.
	eyes=approach(eyes,1.0 if rest else maxf(blink,squint),dt,48 if blink>.1 else 17)
	var bias_limit:=minf(eyes,1.0-eyes)
	eye_bias=clampf(eye_bias,-bias_limit,bias_limit)
	var wanted:=look.limit_length(1.0) if not rest else Vector2.ZERO
	if not occupied and not rest: wanted=subtle.look
	if not expression.is_empty() and not rest:
		wanted=wanted.lerp(expression.get("look",Vector2.ZERO),clampf(float(expression.get("look_mix",0.0)),0,1))
	gaze=gaze.lerp(wanted,1.0-exp(-dt*13))
	head=head.lerp(wanted,1.0-exp(-dt*(5.0 if stage==4 else 8.0)))
	var mouth_target:=0.0
	if not meal.is_empty():
		mouth_target=float(meal.jaw)
	elif refusal>0:
		mouth_target=-.9*refusal
	elif not expression.is_empty():
		mouth_target=lerpf(-.75,.62,float(expression.get("open",0.0)))
	elif mood=="laugh" or care=="feather":
		mouth_target=.30+.30*pow(absf(sin(clock*7.5)),2)
	elif mood=="attention": mouth_target=.25+.20*sin(clock*5)
	elif mood=="tired": mouth_target=.15*pow(maxf(0.0,sin(clock*1.7)),5)
	jaw=approach(jaw,mouth_target,dt,38 if not meal.is_empty() else 19)
	# One aperture channel controls only the existing lip and lower jaw.
	# Refusals close the mouth; tiny chewing motions never trigger a full bite.
	var meal_target:=1.0 if not meal.is_empty() else maxf(refusal,float(expression.get("oral",0.0)))
	var aperture:=float(meal.get("open",0.0)) if not meal.is_empty() else float(expression.get("open",0.0))
	meal_strength=approach(meal_strength,meal_target,dt,38 if meal_target>meal_strength else 15)
	mouth_open=approach(mouth_open,aperture,dt,48 if not meal.is_empty() else 22)
	var quiet:=clampf(float(expression.get("quiet",0.0)),0,1)
	breath=float(subtle.breath)*(.75 if rest else 1.0)*(1.0-quiet*.45)
	# Phase offsets and exponential lag give the tips their own inertia.
	# No rigid translation of ears/horns, and the adult moves more slowly.
	var pace:float=FLEX_RATE[species]*lerpf(.75,1.0,age)
	var strength:float=FLEX_STRENGTH[species]*age*(.27 if rest else 1.0)*(1.0-quiet*.67)
	var excitement:=clampf(activity*.7+gesture*.8,0,1)
	var pulse:=sin(clock*pace)*(.12+.44*excitement)+float(subtle.a)*.70
	var flick:=sin(clock*pace*.84-1.05)*(.12+.44*excitement)+float(subtle.b)*.70
	tip_a=approach(tip_a,clampf((pulse+head.x*.22)*strength,-1.0,1.0),dt,10)
	tip_b=approach(tip_b,clampf((flick-head.x*.22)*strength,-1.0,1.0),dt,8)
	tail=approach(tail,clampf((sin(clock*pace*.72-2.1)*(.16+.40*excitement)+float(subtle.tail)*.68-head.x*.32)*strength,-1.0,1.0),dt,5)

static func rel(p:Vector2,l:Vector4)->Vector2:
	return (p-Vector2(l.x,l.y))/Vector2(maxf(.001,l.z),maxf(.001,l.w))

static func weight(p:Vector2,l:Vector4,inner:=.55,outer:=1.65)->float:
	return 1.0-smoothstep(inner,outer,rel(p,l).length())

func influences(p:Vector2)->Array[Vector2]:
	# Chest respiration, head lag, two independently flexing eyes, jaw,
	# two flexible extremities, and tail. Smooth radial falloffs keep the
	# neighboring scales connected. All weights vanish at the planted feet.
	var ground:=1.0-smoothstep(.76,.99,p.y)
	var e1:=landmarks[0]; var e2:=landmarks[1]
	var displacement:=Vector2.ZERO
	var eyelid:=Vector2.ZERO
	var pupil:=Vector2.ZERO
	var eyelid_bias:=Vector2.ZERO
	var eye_index:=0
	for eye in [e1,e2]:
		var d:=rel(p,eye)
		# The entire painted eye compresses into a narrow line, keeping the
		# original art's pigmentation instead of drawing replacement eyes.
		var lid_delta:float=-d.y*eye.w*.72*weight(p,eye,.83,1.65)
		eyelid.y+=lid_delta
		eyelid_bias.y+=lid_delta*(1.0 if eye_index==0 else -1.0)
		eye_index+=1
		pupil+=Vector2(eye.z*.16,eye.w*.12)*weight(p,eye,.40,1.25)
	var muzzle:=landmarks[2]
	var m:=rel(p,muzzle)
	var jaw_weight:=weight(p,muzzle,.55,1.65)
	var mouth_deform:=Vector2(m.x*muzzle.z*.12,m.y*muzzle.w*.44+.007)*jaw_weight
	var torso:=landmarks[4]
	var c:=rel(p,torso)
	var chest:=Vector2(c.x*.013,-.013+c.y*.006)*weight(p,torso,.45,1.50)*ground
	var head_weight:=weight(p,landmarks[3],.55,1.45)*ground
	# Two simple axes can flex the illustration without shifting the neck.
	displacement=Vector2(.018,.014)*head_weight
	var a:=landmarks[5]; var b:=landmarks[6]; var t:=landmarks[7]
	var fa:=Vector2(-minf(.027,a.z*.25),minf(.040,a.w*.25))*weight(p,a,.35,1.30)*ground
	var fb:=Vector2(minf(.027,b.z*.25),minf(.039,b.w*.25))*weight(p,b,.35,1.30)*ground
	var ft:=Vector2(minf(.043,t.z*.27),-minf(.029,t.w*.27))*weight(p,t,.35,1.36)*ground
	var oral:Array[Vector2]=[Vector2.ZERO,Vector2.ZERO]
	if not mouth_profile.is_empty(): oral=Mouth.displacement(p,mouth_profile)
	var pivot:=Vector2(landmarks[3].x,landmarks[3].y)
	var roll_weight:Vector2=(p-pivot).orthogonal()*head_weight*.68
	return [chest,displacement,eyelid,pupil,mouth_deform,fa,fb,ft,oral[0],oral[1],eyelid_bias,roll_weight]

func deformed(p:Vector2,w:Array[Vector2])->Vector2:
	return p+w[0]*breath+w[1]*head+w[2]*eyes+w[3]*gaze*(1.0-eyes*.85)+w[4]*jaw*(1.0-meal_strength)+w[5]*tip_a+w[6]*tip_b+w[7]*tail+(w[8]*(1.0-mouth_open)+w[9]*mouth_open)*meal_strength+w[10]*eye_bias+w[11]*head_roll

func mouth_uv()->Vector2:
	if landmarks.size()!=8: return Vector2(.5,.47)
	var p:=Vector2(landmarks[2].x,landmarks[2].y)
	if not mouth_profile.is_empty():
		var lip:Vector2=mouth_profile.center
		var mid:=lip+Vector2(0,float(mouth_profile.depth)*.55)
		p=p.lerp(mid,meal_strength)
	return deformed(p,influences(p))

func prepare(species:int,stage:int,region:Rect2,texture_size:Vector2)->void:
	var key:="%d:%d:%s:%s"%[species,stage,region,texture_size]
	if key==geometry_key: return
	geometry_key=key
	landmarks=Profiles.landmarks(species,stage,region,texture_size.x)
	mouth_profile=Mouth.profile(species,stage,region,texture_size.x)
	# Add sample lines around the eyes and muzzle for eyelid and jaw detail.
	# Shared vertices + single atlas sample: no ghosting, seams or overdraw.
	var xs:Array[float]=[]; var ys:Array[float]=[]
	for i in range(25):
		xs.append(i/24.0); ys.append(i/24.0)
	for k in range(3):
		var l:=landmarks[k]
		for n in [-1.5,-1.0,-.5,0.0,.5,1.0,1.5]:
			xs.append(clampf(l.x+l.z*n,0,1))
			ys.append(clampf(l.y+l.w*n,0,1))
	var lip:Vector2=mouth_profile.center
	var radius:float=mouth_profile.radius
	var depth:float=mouth_profile.depth
	for n in [-1.0,0.0,1.0]:
		xs.append(clampf(lip.x+radius*n,0,1))
		ys.append(clampf(lip.y+radius*n*float(mouth_profile.slope),0,1))
		ys.append(clampf(lip.y+radius*n*float(mouth_profile.slope)+depth,0,1))
	ys.append(clampf(lip.y+depth+float(mouth_profile.support),0,1))
	xs.sort(); ys.sort()
	var unique_x:Array[float]=[]; var unique_y:Array[float]=[]
	for x in xs:
		if unique_x.is_empty() or x-unique_x[-1]>.002: unique_x.append(x)
	for y in ys:
		if unique_y.is_empty() or y-unique_y[-1]>.002: unique_y.append(y)
	points.clear(); uvs.clear(); indices.clear()
	for i in range(CHANNELS): weights[i].clear()
	for y in unique_y:
		for x in unique_x:
			var p:=Vector2(x,y)
			points.append(p)
			uvs.append((region.position+Vector2(.5,.5)+p*(region.size-Vector2.ONE))/texture_size)
			var ws:=influences(p)
			for i in range(CHANNELS): weights[i].append(ws[i])
	var columns:=unique_x.size()
	for y in range(unique_y.size()-1):
		for x in range(columns-1):
			var a:=y*columns+x
			indices.append_array(PackedInt32Array([a,a+1,a+columns,a+1,a+columns+1,a+columns]))
	frame=points.duplicate()
	var arrays:Array=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=frame
	arrays[Mesh.ARRAY_TEX_UV]=uvs
	arrays[Mesh.ARRAY_INDEX]=indices
	mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},Mesh.ARRAY_FLAG_USE_DYNAMIC_UPDATE)

func update_mesh()->ArrayMesh:
	# Reuse UVs, index buffer and GPU mesh; one vertex upload per visual frame.
	# 2D vertices consist of two float32 components (8 bytes per vertex).
	for i in range(points.size()):
		frame[i]=points[i]+weights[0][i]*breath+weights[1][i]*head+weights[2][i]*eyes+weights[3][i]*gaze*(1.0-eyes*.85)+weights[4][i]*jaw*(1.0-meal_strength)+weights[5][i]*tip_a+weights[6][i]*tip_b+weights[7][i]*tail+(weights[8][i]*(1.0-mouth_open)+weights[9][i]*mouth_open)*meal_strength+weights[10][i]*eye_bias+weights[11][i]*head_roll
	if mesh.get_surface_count()>0: mesh.surface_update_vertex_region(0,0,frame.to_byte_array())
	return mesh
