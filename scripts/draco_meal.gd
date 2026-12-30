extends RefCounted
# A single clock drives the jaw, food contact, crumbs, sound and completion.
const APPROACH:=.38
const CYCLE:=.90
const SWALLOW:=.46
const BITE_AT:=.36
const FOODS:=["solar_pepper","spring_berry","forest_fruit","cloud_peach","gold_honey","moon_berry"]

static func duration(liquid:bool)->float:
	return APPROACH+(.78*2 if liquid else CYCLE*3)+SWALLOW

static func sample(time:float,liquid:bool)->Dictionary:
	var result:Dictionary={"jaw":-.55,"open":0.0,"contact":0.0,"chew":0.0,"swallow":0.0,"bites":0,"crumb":0.0,"visible":true,"retreat":0.0,"liquid_level":0,"approach":smoothstep(0.0,APPROACH,time)}
	var cycle:=.78 if liquid else CYCLE
	var count:=2 if liquid else 3
	var elapsed:=maxf(0,time-APPROACH)
	if time<APPROACH:
		result.jaw=-.55+.34*result.approach
		return result
	if elapsed>=cycle*count:
		var u:=clampf((elapsed-cycle*count)/SWALLOW,0,1)
		result.bites=count
		result.visible=liquid and u<.77
		result.retreat=smoothstep(0.0,.77,u) if liquid else 0.0
		result.liquid_level=3
		result.jaw=-.75
		result.swallow=sin(PI*u)
		return result
	var index:=mini(count-1,int(elapsed/cycle))
	var phase:=fposmod(elapsed,cycle)/cycle
	result.bites=index+(1 if phase>=BITE_AT else 0)
	if liquid:
		# Sip, hold the vessel at the lip, then lower it before the next sip.
		var lift:=smoothstep(0.0,.23,phase)*(1.0-smoothstep(.60,.94,phase))
		result.contact=lift
		result.open=.48*lift
		result.jaw=lerpf(-.72,.38,lift)
		result.swallow=.66*smoothstep(.46,.60,phase)*(1.0-smoothstep(.72,.94,phase))
		result.liquid_level=mini(3,index*2+(1 if phase>=BITE_AT else 0)+(1 if phase>=.64 else 0))
		return result
	if phase<BITE_AT:
		var opening:=smoothstep(0.0,.13,phase)*(1.0-smoothstep(.28,BITE_AT,phase))
		result.open=opening*(.56 if liquid else 1.0)
		result.jaw=lerpf(-.78,.92,opening)
		result.contact=smoothstep(.18,.34,phase)
	else:
		result.contact=1.0-smoothstep(BITE_AT,.49,phase)
		var chew_time:=clampf((phase-.45)/.50,0,1)
		var chew:=pow(maxf(0.0,sin(chew_time*TAU*2.0)),1.6)
		result.chew=chew if not liquid else 0.0
		result.open=chew*.19 if not liquid else 0.0
		result.jaw=lerpf(-.88,-.08,chew) if not liquid else -.7
		result.crumb=maxf(0.0,1.0-(phase-BITE_AT)/.30) if not liquid else 0.0
	result.visible=liquid or result.bites<count
	return result

static func events_between(previous:float,current:float,liquid:bool)->Array[String]:
	var events:Array[String]=[]
	var cycle:=.78 if liquid else CYCLE
	var count:=2 if liquid else 3
	for i in range(count):
		var t:=APPROACH+cycle*(i+BITE_AT)
		if previous<t and current>=t: events.append("sip" if liquid else "bite")
		if not liquid:
			for offset in [.59,.82]:
				t=APPROACH+cycle*(i+offset)
				if previous<t and current>=t: events.append("chew")
	var swallow:=APPROACH+cycle*count+.15
	if previous<swallow and current>=swallow: events.append("swallow")
	return events
