extends RefCounted
signal changed(state:String)
const DURATIONS:={"fall":.48,"dizzy":1.35,"rise":.72,"angry":1.75}
var state:="idle"
var elapsed:=0.0
var cooldown:=0.0
var lean:=0.0
var pitch:=0.0
var wobble:=0.0
var direction:=1.0
var demo:=false
var quiet:=0.0

func transition(next:String)->void:
	if next==state: return
	state=next; elapsed=0; quiet=0
	changed.emit(state)

func cancel()->void:
	demo=false; lean=0; pitch=0; wobble=0
	transition("idle")

func blocked()->bool:
	return state in ["fall","dizzy","rise"]

func holds_body()->bool:
	return state!="idle"

func feed(sample:Dictionary)->void:
	if blocked() or state=="angry" or demo or cooldown>0: return
	lean=clampf(float(sample.get("lean",0)),-1,1)
	pitch=clampf(float(sample.get("pitch",0)),-1,1)
	wobble=clampf(float(sample.get("wobble",0)),0,1)
	if bool(sample.get("fall",false)):
		direction=signf(lean) if absf(lean)>.15 else direction
		transition("fall"); return
	if state=="idle" and (absf(lean)>.14 or absf(pitch)>.17 or wobble>.18):
		direction=signf(lean) if absf(lean)>.15 else 1.0
		transition("sway")

func request_touch(side:float)->bool:
	if state!="idle" or cooldown>0: return false
	demo=true;direction=1.0 if side>=0.0 else -1.0
	lean=direction*.66;wobble=.88
	transition("sway")
	return true

func request_demo()->bool:
	if state!="idle" or cooldown>0: return false
	demo=true; direction=1; lean=.65; wobble=.85
	transition("sway")
	return true

func step(delta:float)->void:
	if not is_finite(delta) or delta<=0: return
	cooldown=maxf(0,cooldown-delta)
	elapsed+=delta
	if state=="sway":
		if demo and elapsed>=.65:
			demo=false
			transition("fall")
		elif not demo:
			if absf(lean)<.10 and absf(pitch)<.12 and wobble<.12: quiet+=delta
			else: quiet=0
			if quiet>.28: transition("idle")
	elif state in DURATIONS and elapsed>=float(DURATIONS[state]):
		match state:
			"fall": transition("dizzy")
			"dizzy": transition("rise")
			"rise": transition("angry")
			"angry":
				cooldown=2.5
				cancel()

func ground_frame()->bool:
	return state=="dizzy" or (state=="fall" and elapsed>.30) or (state=="rise" and elapsed<.32)

func angry_frame()->bool:
	return state=="angry" or (state=="rise" and elapsed>=.32)

func pose(species:int=0,stage:int=1)->Dictionary:
	# Wind flutters and fire jolts; earth and shadow brace more heavily.
	var sway_scale:float=[1.0,.83,.74,1.14,.95,.70][clampi(species,0,5)]
	var tempo:float=[1.13,.82,.77,1.28,1.02,.69][clampi(species,0,5)]
	var age:float=[.90,1.0,.96,.91,.76][clampi(stage,0,4)]
	var tilt:=0.0
	var scale:=Vector2.ONE
	var bob:=0.0
	match state:
		"sway":
			tilt=clampf((lean*.36+sin(elapsed*15*tempo)*wobble*.12)*sway_scale*age,-.42,.42)
			bob=-absf(sin(elapsed*15*tempo))*wobble*3*sway_scale*age-absf(pitch)*6.0
		"fall":
			var p:=clampf(elapsed/.48,0,1)
			tilt=direction*.65*sin(p*PI) if not ground_frame() else 0
			scale=Vector2(1+.12*p,1-.12*p)
		"dizzy": scale=Vector2(1.0+.016*sin(elapsed*9),1.0+.018*sin(elapsed*8))
		"rise":
			var p:=clampf(elapsed/.72,0,1)
			scale=Vector2(1.07-.07*p,.74+.26*p) if not ground_frame() else Vector2.ONE
			tilt=direction*.12*sin(p*PI) if not ground_frame() else 0
			bob=-3*sin(p*PI)
		"angry": tilt=.027*sin(elapsed*16*tempo)*exp(-elapsed)*sway_scale*age
	return {"bob":bob,"scale":scale,"tilt":tilt}
