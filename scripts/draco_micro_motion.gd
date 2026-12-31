extends RefCounted
# Small locally articulated gestures: anticipation, a distinct accent, then
# follow-through. Unlike fixed sinusoids, the intervals and holds vary.
# This is animation only; no care, input, collision or save state is changed.
const REST_INTERVALS:=[Vector2(1.8,3.2),Vector2(2.7,4.8),Vector2(3.2,5.4),Vector2(1.5,3.1),Vector2(2.0,4.0),Vector2(4.2,6.7)]
const GLANCE_TIME:=[.64,.95,1.16,.57,.80,1.38]
const TELL_DURATION:=[.61,.98,1.10,.58,.80,1.30]
var rng:=RandomNumberGenerator.new()
var wait:=0.0
var duration:=1.0
var age:=0.0
var direction:=1.0
var glance:=Vector2.ZERO
var phase:="wait"
var species:=0
var stage:=1
var serial:=0
var breathing_phase:=0.0
var breathing_variation:=1.0
var next_breath_variation:=1.0
func reset(s:int,a:int,seed_value:int=-1)->void:
	species=clampi(s,0,5);stage=clampi(a,0,4)
	if seed_value>=0:rng.seed=seed_value
	else:rng.randomize()
	wait=rng.randf_range(.7,1.8);age=0;duration=1.0;phase="wait";serial=0
	glance=Vector2.ZERO;direction=1.0;breathing_phase=0;breathing_variation=1.0;next_breath_variation=1.0
func pause_length()->float:
	var limits:Vector2=REST_INTERVALS[species]
	return rng.randf_range(limits.x,limits.y)*[1.18,.87,1.03,1.19,1.61][stage]
func start_event(mood:String)->void:
	serial+=1;age=0
	direction=-1.0 if rng.randf()<.5 else 1.0
	var subdued:=mood in ["tired","sick","cry"]
	if serial%3==0 and not subdued:
		phase="tell";duration=float(TELL_DURATION[species])*[1.12,.94,1.,1.12,1.38][stage]
	else:
		phase="glance";duration=float(GLANCE_TIME[species])*rng.randf_range(.83,1.2)*[1.12,.92,1.,1.13,1.46][stage]
		glance=Vector2(direction*rng.randf_range(.26,.63),rng.randf_range(-.40,.19))
		if subdued: glance*=.45;glance.y=.20
func advance(dt:float,mood:String,rest:bool,occupied:bool,pace:float)->Dictionary:
	dt=clampf(dt,0,.10)
	var settled:=rest or mood in ["tired","sick"]
	var before:=breathing_phase
	breathing_variation=lerpf(breathing_variation,next_breath_variation,1.0-exp(-dt*.55))
	breathing_phase=fposmod(breathing_phase+dt*pace*(.53 if rest else .76 if settled else 1.0)*breathing_variation,TAU)
	if breathing_phase<before:next_breath_variation=rng.randf_range(.84,1.12)
	# Inhale relatively quickly and exhale more slowly, rather than linear
	# repeated body pumping. The cycle is continuous across an expression.
	var b:=breathing_phase/TAU
	var breath:=lerpf(-1.0,1.0,smoothstep(0,.38,b)) if b<.38 else lerpf(1.0,-1.0,smoothstep(.38,1.0,b))
	if rest or occupied:
		# Withdraw idle poses immediately when the player is interacting.
		phase="wait";age=0;wait=maxf(wait,.45)
		return {"look":Vector2.ZERO,"head_roll":0.0,"eye_bias":0.0,"a":0.0,"b":0.0,"tail":0.0,"breath":breath}
	if phase=="wait":
		wait-=dt
		if wait<=0:start_event(mood)
	else:
		age+=dt
		if age>=duration:
			phase="wait";wait=pause_length();age=0
	var u:=clampf(age/maxf(.01,duration),0,1)
	var rise:=smoothstep(0,.22,u)*(1.0-smoothstep(.66,1.0,u))
	var out:Dictionary={"look":Vector2.ZERO,"head_roll":0.0,"eye_bias":0.0,"a":0.0,"b":0.0,"tail":0.0,"breath":breath}
	if phase=="glance":
		out.look=glance*rise
		# Eyes lead, shoulder/head follows with a small lag.
		out.head_roll=direction*.065*smoothstep(.12,.43,u)*(1.0-smoothstep(.74,1.0,u))
		out.eye_bias=direction*.14*rise
	elif phase=="tell":
		var accent:=sin(PI*u)
		match species:
			0: # twin flame-wing flicks, quick tail answer
				out.a=pow(absf(sin(u*TAU*1.5)),2)*accent*.85
				out.b=pow(absf(sin(u*TAU*1.5-.7)),2)*accent*.65
				out.tail=-sin(u*TAU+.2)*accent*.65
			1: # the fins roll one after the other like a wave
				out.a=sin(u*TAU)*accent*.85
				out.b=sin(u*TAU-1.4)*accent*.85
				out.tail=sin(u*TAU-2.5)*accent*.90
			2: # leaf-tip twitch after the head dips
				out.head_roll=-.075*accent
				out.a=.56*sin(u*TAU*2)*accent
				out.b=.38*sin(u*TAU*2-1.1)*accent
				out.tail=-.35*accent
			3: # feathery wingbeats, quick and coordinated
				out.a=sin(u*TAU*2)*accent
				out.b=sin(u*TAU*2+.55)*accent
				out.tail=.48*accent
			4: # crest lifts, settles, tiny follow-through
				out.a=.80*accent;out.b=.66*accent
				out.head_roll=.058*accent
				out.tail=sin(u*TAU)*accent*.48
			5: # thoughtful dip, languid tail sweep
				out.head_roll=-.062*accent
				out.a=-.22*accent;out.b=.18*accent
				out.tail=direction*accent*.90
	return out
