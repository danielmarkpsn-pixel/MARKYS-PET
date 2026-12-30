extends RefCounted
# Original visual performances. A single eased clock leads gaze, breath,
# expression, posture and one vocal cue. No game mechanics are modified.
const DURATIONS:={"request_food":1.9,"request_bath":1.65,"request_company":1.9,"request_sad":2.25,"request_sick":2.45,"request_tired":2.1,
	"clean":1.65,"relief":2.05,"wonder":1.75,"wake_up":2.2,"cheer":1.45,"taste_bad":1.5,"disagree":1.35,
	"refuse_full":1.55,"refuse_sick":1.95,"refuse_tired":2.0,"refuse_hungry":1.65,"refuse_quiet":1.1,"ball_pass":.82,"ball_invite":1.40}
const VOICES:={"request_food":"hungry","request_bath":"huff","request_company":"attention","request_sad":"cry","request_sick":"sick","request_tired":"tired",
	"clean":"bath","relief":"relief","wonder":"magic","wake_up":"wake","cheer":"laugh","taste_bad":"taste_bad","disagree":"huff",
	"refuse_full":"full","refuse_sick":"sick","refuse_tired":"tired","refuse_hungry":"hungry","ball_pass":"laugh","ball_invite":"curious"}
const START:={"request_food":.26,"request_bath":.30,"request_company":.31,"request_sad":.27,"request_sick":.28,"request_tired":.31,
	"clean":.24,"relief":.31,"wonder":.29,"wake_up":.44,"cheer":.20,"taste_bad":.24,"disagree":.30,
	"refuse_full":.31,"refuse_sick":.28,"refuse_tired":.31,"refuse_hungry":.26,"ball_pass":.12,"ball_invite":.39}
const TEMPO:=[.93,1.12,1.15,.88,.95,1.22]
const AGE:=[.94,1.0,1.06,1.14,1.24]
const VIGOR:=[.88,1.0,.88,.75,.56]
const PERSONAL:=[1.07,.88,.86,1.14,1.05,.78]
const SIDE:=[-.85,.65,-.66,.9,-.82,.45]

static func has_clip(kind:String)->bool:
	return DURATIONS.has(kind)

static func duration(kind:String,species:int,stage:int)->float:
	return float(DURATIONS.get(kind,0))*TEMPO[clampi(species,0,5)]*AGE[clampi(stage,0,4)]

static func request(mood:String,needs:Array)->String:
	match mood:
		"cry": return "request_food" if needs[0]<18 else "request_sad"
		"angry": return "request_food" if needs[0]<36 else "request_bath"
		"attention": return "request_company"
		"sick": return "request_sick"
		"tired": return "request_tired"
	return ""

static func intensity(kind:String,needs:Array,bond:float)->float:
	match kind:
		"request_food": return lerpf(.52,1.0,1.0-clampf(float(needs[0])/36,0,1))
		"request_bath": return lerpf(.45,.95,1.0-clampf(float(needs[1])/30,0,1))
		"request_sad": return lerpf(.45,.86,1.0-clampf(float(needs[3])/40,0,1))
		"request_tired": return lerpf(.48,.95,1.0-clampf(float(needs[2])/30,0,1))
		"request_sick": return lerpf(.55,.94,1.0-clampf((float(needs[4])-45)/35,0,1))
		"request_company": return lerpf(.62,.92,clampf(bond/100,0,1))
	return .85

static func refusal(reason:String)->String:
	return {"full":"refuse_full","sick":"refuse_sick","tired":"refuse_tired","hungry":"refuse_hungry"}.get(reason,"refuse_quiet")

static func voice(kind:String,stage:int,bond:float)->String:
	if kind=="request_company" and (stage>=4 or bond<20): return "call_soft"
	if kind in ["ball_pass","ball_invite"] and stage>=4: return "call_soft"
	return str(VOICES.get(kind,""))

static func cue(kind:String)->float: return float(START.get(kind,.30))

static func pulse(u:float,a:float,b:float,c:float,d:float)->float:
	return smoothstep(a,b,u)*(1.0-smoothstep(c,d,u))

static func sample(kind:String,u:float,species:int,stage:int,bond:float,strength:float=1.0,side:float=0.0)->Dictionary:
	u=clampf(u,0,1);species=clampi(species,0,5);stage=clampi(stage,0,4)
	var trust:=clampf(bond/100.0,0,1)
	var s:=clampf(strength,0,1)
	var age:float=VIGOR[stage]*PERSONAL[species]
	var dir:float=SIDE[species] if is_zero_approx(side) else clampf(side,-1,1)
	var env:=pulse(u,0,.18,.72,1)
	var prep:=pulse(u,.03,.19,.30,.43)
	var phrase:=pulse(u,.24,.36,.61,.84)
	var settle:=pulse(u,.48,.65,.79,1)
	var r:Dictionary={"oral":0.0,"open":0.0,"eyes":0.0,"look":Vector2.ZERO,"look_mix":env,"quiet":0.0,"focus":0.0,
		"body":{"bob":0.0,"tilt":0.0,"scale":Vector2.ONE}}
	var bob:=0.0;var tilt:=0.0;var shape:=Vector2.ZERO
	match kind:
		"request_food","refuse_hungry":
			# Check the belly, look back to the hand, then a little questioning chirp.
			var down:=pulse(u,0,.19,.26,.44)
			var call:=pulse(u,.26,.35,.43,.54)+.55*pulse(u,.52,.60,.65,.76)
			r.look=Vector2(dir*.4*down,.78*down-.45*phrase)
			r.eyes=.45*down+.22*settle;r.focus=phrase*.8
			r.open=call*.57;r.oral=env*.94
			bob=2.6*down-1.5*phrase;tilt=dir*(.055*down-.025*phrase)
			shape=Vector2(.026*down,-.05*down+.024*phrase)
		"request_bath","disagree","taste_bad":
			# One deliberate look away and short huff, rather than permanent trembling.
			var protest:=pulse(u,.10,.28,.58,.96)
			var puff:=pulse(u,.27,.34,.43,.54)
			r.look=Vector2(-dir*.85,.27);r.eyes=.74*protest;r.open=.32*puff;r.oral=env*.94
			r.quiet=.35*settle
			bob=1.8*protest;tilt=-dir*.08*protest+dir*.034*settle
			shape=Vector2(.035*puff,-.027*protest)
		"request_company":
			# Anticipation -> call -> hopeful pause. The adult calls softly.
			var call:=pulse(u,.28,.37,.47,.56)+.64*pulse(u,.55,.64,.68,.78)
			var lift:=pulse(u,.17,.35,.64,.97)
			r.look=Vector2(dir*.16,-.72);r.focus=env*.93;r.eyes=.31*settle
			r.oral=env;r.open=call*lerpf(.39,.93,age);r.quiet=.34*settle
			bob=-4.5*lift*age;tilt=dir*.045*prep
			shape=Vector2(-.035*lift,.075*lift*age)
		"request_sad":
			# Short, soft whimper; no full-body looping shake.
			var whimper:=pow(absf(sin(u*TAU*2.2)),2)*phrase
			r.look=Vector2(dir*.23,.65-.29*phrase);r.eyes=.52*env+.15*whimper
			r.oral=env*.92;r.open=.52*whimper;r.quiet=.61*env
			bob=2.8*env+.9*whimper;tilt=dir*.047*env
			shape=Vector2(.024*env,-.056*env+.016*whimper)
		"request_sick","refuse_sick":
			var wheeze:=pulse(u,.26,.39,.52,.68)
			r.look=Vector2(dir*.30,.49);r.eyes=.76*env;r.oral=.68*env;r.open=.26*wheeze
			r.quiet=.88*env;bob=4.2*env;tilt=dir*.042*env
			shape=Vector2(.029*env,-.081*env+.023*wheeze)
		"request_tired","refuse_tired":
			var droop:=pulse(u,.0,.36,.71,1)
			var sigh:=pulse(u,.31,.44,.59,.79)
			r.look=Vector2(dir*.23,.72);r.eyes=.92*droop;r.oral=.65*env;r.open=.29*sigh
			r.quiet=.92*droop;bob=4.0*droop;tilt=dir*.062*droop
			shape=Vector2(.025*droop,-.077*droop)
		"refuse_full":
			var no:=pulse(u,.10,.27,.64,.94)
			# Closed mouth, backward lean, satisfied little snort. Fruit retreats separately.
			r.look=Vector2(-dir*.96,-.18);r.eyes=.65*no;r.oral=.90*env;r.open=0.;r.quiet=.57*settle
			bob=1.8*no;tilt=-dir*.10*no+dir*.024*sin(u*TAU*1.6)*no
			shape=Vector2(.034*no,-.022*no)
		"refuse_quiet":
			# Inventory and money are interface conditions, not the pet's distress.
			r.look=Vector2(dir*.55,-.24);r.eyes=.22*settle;r.quiet=.35*env
			tilt=dir*.038*env
		"clean":
			var shake:=sin(u*TAU*2.4)*phrase
			r.look=Vector2(dir*.23,-.46);r.eyes=.71*phrase;r.oral=.65*env;r.open=.30*absf(shake)
			r.quiet=.48*settle;bob=-2.5*absf(shake);tilt=.07*shake*dir
			shape=Vector2(.033*absf(shake),-.029*absf(shake))
		"relief":
			var exhale:=pulse(u,.29,.45,.69,.97)
			r.look=Vector2(dir*.14,-.38);r.eyes=.83*exhale;r.oral=.8*env;r.open=.25*exhale
			r.quiet=.84*env;bob=1.6*exhale-2.1*prep;tilt=dir*.035*exhale
			shape=Vector2(.028*exhale,-.04*exhale+.039*prep)
		"wonder":
			var lift:=pulse(u,.17,.35,.62,1)
			r.look=Vector2(dir*.18,-.94);r.focus=.95*lift;r.eyes=.31*settle
			r.oral=.88*env;r.open=.50*phrase;r.quiet=.40*settle
			bob=-3.8*lift;tilt=dir*.045*lift;shape=Vector2(-.033*lift,.063*lift)
		"wake_up":
			var stretch:=pulse(u,.16,.46,.60,.95)
			r.look=Vector2(dir*.36,-.57);r.eyes=.93*prep+.32*stretch;r.focus=.62*settle
			r.oral=.88*env;r.open=.55*pulse(u,.30,.47,.59,.74);r.quiet=.45*settle
			bob=-3.0*stretch;tilt=dir*.04*stretch;shape=Vector2(-.05*stretch,.105*stretch)
		"ball_pass":
			# A compact follow-through after the actual impulse; keep the
			# gaze on the moving toy, not a fixed celebratory direction.
			var push:=pulse(u,0,.14,.32,.73)
			var grin:=pulse(u,.07,.28,.56,.92)
			r.look=Vector2(.55,.21);r.look_mix=.18*env
			r.eyes=.32*grin;r.oral=env*.8;r.open=.48*grin
			bob=-3.1*push;tilt=.065*push;shape=Vector2(-.033*push,.065*push)
		"ball_invite":
			# Glance up from the ball toward the player, pause, then relax.
			var nod:=pulse(u,.14,.32,.49,.75)
			r.look=Vector2(dir*.15,-.67);r.focus=.62*phrase;r.eyes=.38*settle
			r.oral=.80*env;r.open=.42*phrase;r.quiet=.48*settle
			bob=-2.2*nod;tilt=dir*.055*nod;shape=Vector2(-.026*nod,.035*nod)
		"cheer":
			var chuckle:=pow(absf(sin(u*TAU*2.2)),1.7)*phrase
			r.look=Vector2(dir*.25,-.53);r.eyes=.72*phrase;r.oral=env;r.open=.75*chuckle;r.quiet=.28*settle
			bob=-4.4*chuckle;tilt=.05*dir*sin(u*TAU*1.4)*env
			shape=Vector2(.025*chuckle,-.036*chuckle)
	# Intensity changes smoothly; social trust adds expressiveness only to
	# social reactions. Need severity and age never force a physical action.
	if kind in ["request_company","cheer"]: s*=lerpf(.74,1.0,trust)
	for key in ["oral","open","eyes","look_mix","quiet","focus"]:
		r[key]=clampf(float(r[key])*s,0,1)
	r.body={"bob":bob*age*s,"tilt":tilt*age*s,"scale":Vector2.ONE+shape*age*s}
	return r
