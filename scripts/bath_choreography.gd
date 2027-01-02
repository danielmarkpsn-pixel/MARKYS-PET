extends RefCounted
# Stable spatial choreography, independent from FPS and rendering.
# Pose/occlusion are driven by the same normalized contact timeline.
const TAKEOFF:=.20
const LAND:=.91
const ENTRY_DURATION:=1.12
const EXIT_DURATION:=1.02
const DRY_DURATION:=1.35

static func sample(entering:bool,progress:float,from:Vector2,to:Vector2)->Dictionary:
	var u:=clampf(progress,0,1)
	var air:=clampf((u-TAKEOFF)/(LAND-TAKEOFF),0,1)
	var travel:=smoothstep(0,1,air)
	var height:=64.0 if entering else 65.0
	# An eased horizontal path clears the rim, with positive lift only
	# during airborne travel. Stay at the contact anchor during landing.
	var lift:=sin(PI*air)*height
	var feet:=from.lerp(to,travel)-Vector2(0,lift)
	var prep:=smoothstep(0,TAKEOFF,u)
	var landing:=smoothstep(LAND,1,u)
	var compression:=prep if u<TAKEOFF else 0.0
	if u>=LAND:compression=sin(PI*landing)
	# Remain in front of the rim until crossing into the water. On exit,
	# stop compositing the rim once airborne over its edge.
	var overlap:=feet.x<204.0 and feet.y>168.0
	var phase:="prepare" if u<TAKEOFF else "airborne" if u<LAND else "land"
	return {"feet":feet,"air":air,"travel":travel,"lift":lift,"compression":compression,"phase":phase,"overlap":overlap}
