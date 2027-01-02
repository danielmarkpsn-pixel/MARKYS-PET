extends RefCounted
# Staged hatching, anchored to the straw surface (dan, 2027-01-01):
# illustrated cracks grow in three beats, the top cap lifts and tips aside
# over a light interior, the baby pushes its way up, blinks, looks around,
# yawns and stretches with its first little sound, then hops out of the
# shell and greets the camera. No dark hole, no leap already in pose.
const NEST:=Vector2(219,232)
const DURATION:=6.0
const CRACK_AT:=.35
const CRACK2_AT:=.95
const CRACK3_AT:=1.55
const SPLIT_AT:=1.75
const OPEN_AT:=2.55
const YAWN_AT:=3.25
const FIRST_SOUND_AT:=3.70
const JUMP_AT:=4.55
const LAND_AT:=5.15
# Shared jagged rim for the cap and the lower cup (UV).
const SEAM:=[Vector2(0,.61),Vector2(.15,.59),Vector2(.27,.67),Vector2(.39,.55),Vector2(.51,.64),Vector2(.64,.56),Vector2(.78,.65),Vector2(.89,.57),Vector2(1,.61)]
const Face=preload("res://scripts/draco_expression.gd")

static func sample(seconds:float,species:int)->Dictionary:
	var t:=clampf(seconds,0,DURATION)
	var personality:float=[1.03,.87,.80,1.17,1.0,.75][clampi(species,0,5)]
	var cracks:=0
	if t>=CRACK3_AT: cracks=3
	elif t>=CRACK2_AT: cracks=2
	elif t>=CRACK_AT: cracks=1
	# Rocking grows with each crack beat; push bumps just before the split.
	var rock:=smoothstep(.15,1.55,t)
	var push:=sin(PI*clampf((t-1.35)/.40,0,1))
	var tilt:=sin(t*7.0)*.018*rock*personality+sin(t*16.0)*.030*push*personality
	var split:=smoothstep(SPLIT_AT,OPEN_AT,t)
	# The baby rises while pushing the cap up, then settles sitting
	# inside the open shell.
	var rise:=smoothstep(1.90,OPEN_AT,t)
	var settle:=sin(PI*clampf((t-OPEN_AT)/.45,0,1))
	var crouch:=sin(PI*clampf((t-4.25)/.30,0,1))
	var leap:=clampf((t-JUMP_AT)/(LAND_AT-JUMP_AT),0,1)
	var travel:=smoothstep(0.0,1.0,leap)
	var altitude:=4.0*leap*(1.0-leap)*(46.0+personality*9.0)
	var seated:=NEST+Vector2(0,lerpf(42.0,-17.0,rise)+3.0*settle+4.0*crouch)
	var feet:=seated.lerp(NEST+Vector2(72,8),travel)-Vector2(0,altitude)
	var landing:=sin(PI*clampf((t-LAND_AT)/.30,0,1))
	var yawn:=Face.sample("yawn",clampf((t-YAWN_AT)/1.0,0,1),species,0,1.0)
	var greet:=greeting(t,species)
	var body:Dictionary=yawn.body if t<4.25 else greet.body
	var shape:Vector2=body.scale
	shape*=Vector2(1.0+.05*crouch+.045*landing,1.0-.06*crouch-.055*landing)
	return {"cracks":cracks,"split":split,"tilt":tilt,
		"baby_alpha":smoothstep(1.80,2.05,t),
		"baby_feet":feet+Vector2(0,float(body.bob)),
		"baby_scale":shape,
		"baby_tilt":float(body.tilt)+sin(PI*leap)*.07*personality,
		"shell_alpha":1.0,
		"peek":rise,"leap":leap,"push":push,"ground_contact":1.0-clampf(altitude/52.0,0.0,1.0)}

static func greeting(t:float,species:int)->Dictionary:
	var index:=clampi(species,0,5)
	var phase:=clampf((t-LAND_AT)/.85,0,1)
	var rhythm:float=[.85,1.13,1.30,.72,1.02,1.55][index]
	var pose:=Face.sample("greet",pow(phase,rhythm),index,0,1.0)
	var glance:=sin(PI*phase)
	var sides:=[-.22,.09,-.12,.25,.17,-.05]
	pose.look=Vector2(pose.look)+Vector2(float(sides[index])*glance,-.08*glance)
	return pose

static func face(seconds:float,species:int)->Dictionary:
	# Facial performance for the life rig: effort while pushing, a look
	# around that finds the camera, the yawn/stretch, then the greeting.
	var t:=clampf(seconds,0,DURATION)
	if t<OPEN_AT:
		var effort:=smoothstep(1.80,2.20,t)*(1.0-smoothstep(2.40,OPEN_AT,t))
		return {"oral":effort*.5,"open":effort*.22,"eyes":effort*.85,
			"look":Vector2(0,.35),"look_mix":effort,"quiet":effort*.5,
			"body":{"bob":0.0,"tilt":0.0,"scale":Vector2.ONE}}
	if t<YAWN_AT:
		var scan:=Face.sample("scan",clampf((t-OPEN_AT)/.70,0,1),species,0,1.0)
		var find:=smoothstep(3.00,YAWN_AT,t)
		scan.look=Vector2(scan.look).lerp(Vector2(0,.10),find)
		scan.look_mix=maxf(float(scan.look_mix),find)
		return scan
	if t<4.25:
		return Face.sample("yawn",clampf((t-YAWN_AT)/1.0,0,1),species,0,1.0)
	if t<LAND_AT:
		return {"oral":.4,"open":.18,"eyes":.15,"look":Vector2(.25,.30),
			"look_mix":.7,"quiet":0.0,
			"body":{"bob":0.0,"tilt":0.0,"scale":Vector2.ONE}}
	return greeting(t,species)

static func caption(seconds:float)->String:
	if seconds<CRACK2_AT:return "Algo mágico está acontecendo…"
	if seconds<SPLIT_AT:return "A casquinha está rachando!"
	if seconds<OPEN_AT:return "Ele está empurrando a casca…"
	if seconds<YAWN_AT:return "Olha! Ele está espiando você."
	if seconds<JUMP_AT:return "Um bocejo… e o primeiro sonzinho!"
	if seconds<LAND_AT:return "Um saltinho para o mundo!"
	return "Seu melhor amigo Felidraco chegou!"
