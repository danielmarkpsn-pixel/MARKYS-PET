extends RefCounted
# Choreography is anchored to the straw surface: break the top, peek, jump, land.
const NEST:=Vector2(219,232)
const DURATION:=4.65
const CRACK_AT:=.38
const SPLIT_AT:=.93
const PEEK_AT:=1.57
const JUMP_AT:=2.85
const LAND_AT:=3.74
# UV cut across the upper third; irregular little branches, not a straight zigzag.
const SEAM:=[Vector2(0,.35),Vector2(.17,.35),Vector2(.23,.40),Vector2(.31,.33),Vector2(.40,.38),Vector2(.49,.30),Vector2(.57,.37),Vector2(.66,.34),Vector2(.74,.41),Vector2(.83,.35),Vector2(1,.36)]
static func sample(seconds:float,species:int)->Dictionary:
	var t:=clampf(seconds,0,DURATION)
	var personality:float=[1.03,.87,.80,1.17,1.0,.75][clampi(species,0,5)]
	var cracks:=clampi(1+floori(t/.29),1,3)
	var split:=smoothstep(SPLIT_AT,1.48,t)
	var peek:=smoothstep(1.38,1.98,t)
	var think:=sin(PI*clampf((t-2.38)/.45,0,1))
	var leap:=clampf((t-JUMP_AT)/(LAND_AT-JUMP_AT),0,1)
	var travel:=smoothstep(0.0,1.0,leap)
	var altitude:=4.0*leap*(1.0-leap)*(92.0+personality*15.0)
	var launch:=NEST+Vector2(0,13-53*peek+9*think)
	var feet:=launch.lerp(NEST+Vector2(79,8),travel)-Vector2(0,altitude)
	var landing:=sin(PI*clampf((t-LAND_AT)/.28,0,1))
	var wobble:=sin(t*21)*smoothstep(0,.24,t)*(1.0-split)*.062*personality
	return {"cracks":cracks,"split":split,"tilt":wobble,"baby_alpha":smoothstep(1.20,1.55,t),
		"baby_feet":feet,"baby_scale":Vector2(1+.035*landing,1-.045*landing-.025*think),
		"baby_tilt":sin(PI*leap)*.09*personality,"shell_alpha":1.0-.20*smoothstep(LAND_AT,DURATION,t),
		"peek":peek,"leap":leap}
static func caption(seconds:float)->String:
	if seconds<SPLIT_AT:return "Algo mágico está acontecendo…"
	if seconds<PEEK_AT:return "A casquinha está se abrindo!"
	if seconds<JUMP_AT:return "Olha! Ele está espiando você."
	if seconds<LAND_AT:return "Um saltinho para o mundo!"
	return "Seu melhor amigo Draco chegou!"
