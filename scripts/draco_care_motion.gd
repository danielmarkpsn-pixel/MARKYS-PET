extends RefCounted
# Care uses room positions relative to the actual creature, not screen pixels.
const SCRUB_GOAL:=160.0
const RINSE_SECONDS:=2.45
const WASH_PATH:=[Vector2(-.29,.48),Vector2(.26,.60),Vector2(-.26,.68),Vector2(.30,.72),Vector2(-.18,.88),Vector2(.22,.86),Vector2(0,.53)]
const ZONES:=[Vector2(-.24,.57),Vector2(.24,.57),Vector2(-.21,.84),Vector2(.21,.84)]
const AGE:=[.90,1.0,.93,.76,.60]
const TEMPER:=[1.08,.90,.82,1.16,1.0,.73]

static func ease_unit(u:float)->float: return smoothstep(0.0,1.0,clampf(u,0,1))

static func coat_point(foot:Vector2,w:float,h:float,facing:float,uv:Vector2)->Vector2:
	return foot+Vector2(uv.x*w*facing,-(1.0-uv.y)*h)

static func relative(foot:Vector2,w:float,h:float,facing:float,p:Vector2)->Vector2:
	return Vector2((p.x-foot.x)*facing/maxf(w,1),1.0+(p.y-foot.y)/maxf(h,1))

static func coat_zone(uv:Vector2)->int:
	# Torso and paws; never counts a drag over the sky or empty room.
	var belly:=Vector2(uv.x/.44,(uv.y-.64)/.35).length()
	if belly>1 or uv.y<.36 or uv.y>.99: return -1
	return (1 if uv.x>=0 else 0)+(2 if uv.y>.74 else 0)

static func stroke_distance(a:Vector2,b:Vector2,w:float,h:float)->float:
	# A gesture entering from outside starts contact but cannot grant an
	# entire stroke in one teleport. Cap input contribution per sample.
	if coat_zone(a)<0 or coat_zone(b)<0: return 0.0
	return minf(28.0,Vector2((b.x-a.x)*w,(b.y-a.y)*h).length())

static func wash_uv(progress:float)->Vector2:
	var along:=clampf(progress,0,1)*(WASH_PATH.size()-1)
	var i:=mini(WASH_PATH.size()-2,floori(along))
	return WASH_PATH[i].lerp(WASH_PATH[i+1],ease_unit(along-i))

static func touch_pose(kind:String,local:Vector2,strength:float,species:int,stage:int,bond:float,clock:float=0)->Dictionary:
	var s:=clampf(strength,0,1)
	var energy:float=AGE[stage]*TEMPER[species]
	var side:=clampf(local.x*2.2,-1,1)
	var cozy:=s*lerpf(.55,1.0,clampf(bond/100.0,0,1))
	var r:Dictionary={"oral":0.0,"open":0.0,"eyes":0.0,"look":Vector2(side,.44),"look_mix":s*.75,"quiet":s*.45,"focus":s*.7,"body":{"bob":0.0,"tilt":0.0,"scale":Vector2.ONE}}
	match kind:
		"wash":
			r.eyes=.46*cozy;r.oral=.32*cozy;r.open=.05*cozy
			r.body={"bob":1.3*s,"tilt":side*.055*s*energy,"scale":Vector2(1+.024*s,1-.031*s)}
		"rinse":
			r.eyes=.88*s;r.oral=.34*s;r.open=.16*s;r.look=Vector2(side*.6,-.82)
			r.body={"bob":1.5*s,"tilt":side*.055*s*energy,"scale":Vector2.ONE}
		"feather":
			var giggle:=pow(absf(sin(clock*8.0)),2)*s*energy
			r.eyes=.6*s;r.oral=s;r.open=.72*giggle
			r.body={"bob":-3.3*giggle,"tilt":-side*.075*s*energy,"scale":Vector2(1+.025*giggle,1-.045*giggle)}
		"magic":
			r.look=Vector2(side*.35,-.82);r.eyes=.16*s;r.oral=s*.65;r.open=.25*s
			r.body={"bob":-3.2*s*energy,"tilt":side*.035*s,"scale":Vector2(1-.02*s,1+.045*s)}
	return r

static func drink_pose(mouth:Vector2,side:float,contact:float,form:String,scale_factor:float)->Dictionary:
	# Rotate the container around its actual lip rather than pushing the
	# whole vessel across the face. Mouth is an illustrated rig landmark.
	var k:=clampf(scale_factor,.7,1.18)
	var c:=clampf(contact,0,1)
	var bowl:=form=="bowl"
	var angle:=side*(-.07-.34*c) if bowl else side*(-.20-.90*c)
	var lip:=Vector2(-side*16.0,-7.0)*k if bowl else Vector2(0,-21.0)*k
	var target:=mouth+Vector2(side*lerpf(18,2,c),lerpf(9,2,c))*k
	return {"position":target-lip.rotated(angle),"rotation":angle}

static func item_return(a:Vector2,b:Vector2,u:float)->Vector2:
	var t:=ease_unit(u)
	return a.lerp(b,t)-Vector2(0,sin(t*PI)*minf(20,a.distance_to(b)*.12))
