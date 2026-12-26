extends RefCounted
# Device-local motion filtering. No calibration or samples are persisted.
const WARMUP:=.55
var warmed:=0.0
var baseline:=Vector3.ZERO
var neutral_x:=0.0
var lean:=0.0
var wobble:=0.0
var clock:=0.0
var last_impulse:=-10.0
var first_impulse:=0.0
var polarity:=0
var axis:=-1
var alternations:=0
var cooldown:=0.0

func reset()->void:
	warmed=0; baseline=Vector3.ZERO; neutral_x=0
	lean=0; wobble=0; clock=0; last_impulse=-10
	first_impulse=0; polarity=0; axis=-1; alternations=0; cooldown=0

func sample(accel:Vector3, gyro:Vector3, gravity:Vector3, delta:float)->Dictionary:
	var available:=accel.is_finite() and gyro.is_finite() and gravity.is_finite() and (accel.length_squared()+gyro.length_squared()+gravity.length_squared()>.001)
	if not available or not is_finite(delta) or delta<=0 or delta>.2:
		reset()
		return {"lean":0.0,"wobble":0.0,"fall":false,"available":false}
	clock+=delta
	cooldown=maxf(0,cooldown-delta)
	var g:=gravity if gravity.length()>3 else accel
	if warmed<WARMUP:
		if warmed==0: baseline=accel; neutral_x=g.x
		else:
			baseline=baseline.lerp(accel,.12)
			neutral_x=lerpf(neutral_x,g.x,.12)
		warmed+=delta
		return {"lean":0.0,"wobble":0.0,"fall":false,"available":true}
	var linear:=accel-baseline
	baseline=baseline.lerp(accel,1-exp(-delta*3.0))
	var tilt:=clampf((g.x-neutral_x)/6.0,-1,1) if g.length()>3 else 0.0
	lean=lerpf(lean,tilt,1-exp(-delta*7.0))
	var values:=[linear.x/2.8,linear.y/3.2,linear.z/3.5,gyro.x/1.6,gyro.y/1.6,gyro.z/1.4]
	var dominant:=0
	for i in range(1,values.size()):
		if absf(values[i])>absf(values[dominant]): dominant=i
	var strength:=absf(values[dominant])
	wobble=move_toward(wobble,clampf((strength-.30)*.58,0,1),delta*(5.0 if strength>.6 else 3.2))
	var fall:=false
	if clock-last_impulse>.60:
		alternations=0; polarity=0; axis=-1
	if strength>=1.0 and cooldown<=0:
		var sign_now:=1 if values[dominant]>0 else -1
		if axis!=dominant or polarity==0 or clock-first_impulse>1.4:
			axis=dominant; polarity=sign_now; alternations=1; first_impulse=clock; last_impulse=clock
		elif sign_now!=polarity and clock-last_impulse>=.085:
			polarity=sign_now; alternations+=1; last_impulse=clock
			if alternations>=4:
				fall=true; cooldown=5; alternations=0; polarity=0; axis=-1
	# Rotational sensor input can lean the creature even if gravity is absent.
	if absf(tilt)<.1 and strength>.5:
		lean=lerpf(lean,clampf(float(values[dominant])*.55,-1,1),delta*6)
	return {"lean":lean,"wobble":wobble,"fall":fall,"available":true}
