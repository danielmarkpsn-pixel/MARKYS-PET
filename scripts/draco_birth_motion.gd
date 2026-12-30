extends RefCounted
# The illustrated nest surface in room atlas tile 5 is at y=234.
const NEST:=Vector2(219,232)
const DURATION:=2.85
const CRACK_AT:=.42
const SPLIT_AT:=.88
const JUMP_AT:=1.04
const LAND_AT:=2.04
static func sample(seconds:float,species:int)->Dictionary:
	var t:=clampf(seconds,0,DURATION)
	var temperament:float=[1.03,.87,.80,1.17,1.0,.75][clampi(species,0,5)]
	var crack:=clampi(1+floori(t/.30),1,3)
	var split:=smoothstep(SPLIT_AT,1.37,t)
	var leap:=clampf((t-JUMP_AT)/(LAND_AT-JUMP_AT),0,1)
	var altitude:=sin(PI*leap)*84.0*temperament
	var appear:=smoothstep(.91,1.17,t)
	var landing:=sin(PI*clampf((t-LAND_AT)/.24,0,1))
	var prep:=sin(PI*clampf((t-.81)/.26,0,1))
	var wobble:=sin(t*24.0)*smoothstep(0,.25,t)*(1.0-split)*.071*temperament
	return {"cracks":crack,"split":split,"tilt":wobble,"baby_alpha":appear,
		"baby_feet":NEST+Vector2(12.0*temperament*leap,-altitude),
		"baby_scale":Vector2(1+.13*landing+.10*prep,1-.16*landing-.10*prep+.09*sin(PI*leap)),
		"baby_tilt":sin(PI*leap)*.12*temperament,"shell_alpha":1.0-smoothstep(2.28,DURATION,t)}
