extends RefCounted
# Presentation rules for quadruped movement; independent of wall-clock time.
# One complete four-frame stride is two measured step lengths.
const STEPS_PER_CYCLE:=2.0
const FRAMES:=4
const WALK_HEIGHTS:=[175.0,200.0,204.0,211.0,217.0]
const STAGE_MARGIN:=[76.0,86.0,96.0,116.0,134.0]
const STRIDE_AGE:=[.80,1.0,1.12,1.25,1.34]

static func frame_index(gait:float)->int:
	return floori(fposmod(gait,STEPS_PER_CYCLE)*FRAMES/STEPS_PER_CYCLE)

static func stride(base:float,stage:int)->float:
	return maxf(1,base*STRIDE_AGE[clampi(stage,0,4)])

static func height(stage:int)->float:
	return WALK_HEIGHTS[clampi(stage,0,4)]

static func margin(stage:int,body_width:float)->float:
	return clampf(maxf(STAGE_MARGIN[clampi(stage,0,4)],body_width*.5+12),76,166)

static func turn_scale(progress:float)->float:
	return 1.0-.075*pow(sin(PI*clampf(progress,0,1)),2)

static func desired_speed(distance:float,maximum:float,brake:float)->float:
	# Stop at the destination without oscillating around it.
	var d:=absf(distance)
	if d<=1.5: return 0
	return signf(distance)*minf(maximum,minf(sqrt(2*brake*(d-1.0)),d*5.5))
