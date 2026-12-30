extends RefCounted
# Small, interruptible facial performances, sampled by the real room clock.
# These curves never change needs, currency, sleep or any saved data.
const Emotion=preload("res://scripts/draco_emotion.gd")
const BASE_DURATIONS:={"satisfied":1.55,"yawn":2.05,"pet":1.38,"giggle":1.15,"sniff":1.50,"stretch":2.15,"scan":1.75,"greet":1.45}
const CHARACTER:=[1.0,1.12,1.16,.88,.96,1.24]
const AGE:=[.92,1.0,1.02,1.10,1.21]

static func duration(kind:String,species:int,stage:int)->float:
	if Emotion.has_clip(kind): return Emotion.duration(kind,species,stage)
	return float(BASE_DURATIONS.get(kind,0))*CHARACTER[clampi(species,0,5)]*AGE[clampi(stage,0,4)]

static func pulse(u:float,start:float,peak:float,hold:float,finish:float)->float:
	return smoothstep(start,peak,u)*(1.0-smoothstep(hold,finish,u))

static func sample(kind:String,u:float,species:int,stage:int,bond:float,strength:float=1.0,side:float=0.0)->Dictionary:
	if Emotion.has_clip(kind): return Emotion.sample(kind,u,species,stage,bond,strength,side)
	u=clampf(u,0,1)
	var env:=pulse(u,0,.18,.73,1)
	var age:float=[.88,1.0,.89,.72,.58][stage]
	var trust:=clampf(bond/100.0,0,1)
	var direction:float=[-.8,.75,-.6,1.,-.9,.45][species]
	var result:Dictionary={"oral":0.0,"open":0.0,"eyes":0.0,"look":Vector2.ZERO,"look_mix":0.0,"quiet":0.0,"body":{"bob":0.0,"tilt":0.0,"scale":Vector2.ONE}}
	match kind:
		"satisfied":
			# A little smack, then the chin rises and the eyes soften on a
			# long contented exhale. Never start a second fake chewing cycle.
			var savor:=pulse(u,.14,.33,.67,.98)
			var smack:=pulse(u,.03,.11,.14,.22)
			var sigh:=pulse(u,.37,.51,.76,.97)
			result.oral=env
			result.open=smack*.17+sigh*.25
			result.eyes=savor*.88
			result.look=Vector2(direction*.26,-.50)*savor
			result.look_mix=env
			result.quiet=savor*.62
			result.body={"bob":-2.5*sigh*age,"tilt":direction*.035*savor,"scale":Vector2(1.0+.022*sigh*age,1.0-.027*savor*age)}
		"yawn":
			# Slow inhale, wide jaw, held stretch, exhale and drooping lids.
			var opening:=pulse(u,.14,.43,.57,.86)
			var eyelids:=pulse(u,.04,.30,.79,1.0)
			var stretch:=pulse(u,.12,.47,.61,.92)
			result.oral=env
			result.open=opening
			result.eyes=eyelids*.97
			result.look=Vector2(direction*.14,-.78)*stretch
			result.look_mix=env
			result.quiet=eyelids*.76
			result.body={"bob":-3.2*stretch*age,"tilt":direction*.04*stretch,"scale":Vector2(1.0-.035*stretch*age,1.0+.075*stretch*age)}
		"pet":
			var comfort:=env*lerpf(.55,1.0,trust)
			result.oral=comfort*.86
			result.open=pulse(u,.24,.43,.61,.92)*.15
			result.eyes=comfort*.94
			result.look=Vector2(direction*.62,-.24)*comfort
			result.look_mix=comfort
			result.quiet=comfort*.72
			result.body={"bob":1.7*comfort*age,"tilt":direction*.06*comfort*age,"scale":Vector2(1.0+.027*comfort*age,1.0-.038*comfort*age)}
		"giggle":
			var laugh:=pow(absf(sin(u*TAU*(2.5 if stage<3 else 1.5))),1.4)*env
			result.oral=env
			result.open=laugh*.76
			result.eyes=env*.72
			result.look=Vector2(direction*.33,-.20)*env
			result.look_mix=env
			result.quiet=env*.16
			result.body={"bob":-4.5*age*laugh,"tilt":direction*.045*env*sin(u*TAU*2),"scale":Vector2(1.0+.021*laugh,1.0-.024*laugh)}
		"sniff":
			# Two quick little sniffs, then an inquisitive, relaxed head tilt.
			var sniff:float=pow(absf(sin(u*TAU*2.0)),3)*pulse(u,.04,.18,.58,.82)
			var investigate:=pulse(u,0,.22,.68,1)
			result.eyes=sniff*.55
			result.look=Vector2(.80,.38+.16*sniff)
			result.look_mix=investigate
			result.quiet=investigate*.38
			result.body={"bob":1.7*sniff*age,"tilt":.065*investigate+.023*sniff,"scale":Vector2(1.0+.018*sniff,1.0-.025*sniff)}
		"stretch":
			# Settle down onto the planted feet, stretch up and slowly relax.
			var crouch:=pulse(u,0,.15,.28,.48)
			var raise:=pulse(u,.25,.5,.7,1)
			result.eyes=env*.75
			result.look=Vector2(direction*.18,-.64)*raise
			result.look_mix=env
			result.quiet=env*.48
			result.body={"bob":2.5*crouch-3.0*raise*age,"tilt":direction*.032*raise,"scale":Vector2(1.0+.06*crouch-.04*raise,1.0-.055*crouch+.085*raise)}
		"scan":
			# Eyes lead the head across two distinct points, rather than random shaking.
			var sweep:=lerpf(-.82,.82,smoothstep(.26,.72,u))*direction
			result.look=Vector2(sweep,-.18-.30*sin(PI*u))
			result.look_mix=env
			result.eyes=.24*pulse(u,.38,.46,.48,.57)
			result.body={"bob":0.0,"tilt":sweep*.055*env,"scale":Vector2.ONE}
		"greet":
			var nod:float=sin(u*TAU*1.5)*env
			var smile:=pulse(u,.12,.30,.65,.97)*lerpf(.55,1.,trust)
			result.oral=smile*.8
			result.open=smile*.30
			result.eyes=smile*.48
			result.look=Vector2(.12*direction,-.42)*env
			result.look_mix=env
			result.body={"bob":2.0*nod*age,"tilt":direction*.04*smile,"scale":Vector2(1.0+.025*smile,1.0-.028*smile)}

	return result

static func stroking(intensity:float,local_finger:Vector2,species:int,stage:int,bond:float)->Dictionary:
	# The hand leads the tilt: shy individuals warm up, close friends relax.
	var trust:=clampf(bond/100.0,0,1)
	var pleasure:=clampf(intensity,0,1)*lerpf(.46,1.0,trust)
	var age:float=[.88,1.0,.89,.72,.58][stage]
	var side:=clampf(local_finger.x,-1.0,1.0)
	var reach:=Vector2(side*.88,-.24+local_finger.y*.28)
	var affection:float=[.94,.85,.96,.9,1.,.83][species]
	return {"oral":pleasure*.90,"open":.06*pleasure,"eyes":pleasure*.97*affection,
		"look":reach,"look_mix":pleasure,"quiet":pleasure*.85,
		"body":{"bob":1.8*pleasure*age,"tilt":side*.075*pleasure*age,"scale":Vector2(1.0+.035*pleasure*age,1.0-.041*pleasure*age)}}

static func sound(kind:String,bond:float,stage:int=1)->String:
	if Emotion.has_clip(kind): return Emotion.voice(kind,stage,bond)
	match kind:
		"satisfied": return "satisfied"
		"yawn": return "yawn"
		"pet": return "purr" if bond>=50 else "cuddle"
		"giggle": return "laugh"
		"greet": return "purr" if bond>=65 else "curious"
		"sniff": return "curious"
	return ""

static func sound_moment(kind:String)->float:
	if Emotion.has_clip(kind): return Emotion.cue(kind)
	return .27 if kind=="yawn" else .31 if kind=="satisfied" else .14
