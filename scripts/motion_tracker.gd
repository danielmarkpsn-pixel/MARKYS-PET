extends RefCounted
# Device-local motion filtering. No calibration or samples are persisted.
const WARMUP:=.55
var warmed:=0.0
var baseline:=Vector3.ZERO
var neutral_x:=0.0
var neutral_z:=0.0
var pitch:=0.0
var gyro_lean:=0.0
var lean:=0.0
var wobble:=0.0
var clock:=0.0
var last_impulse:=-10.0
var first_impulse:=0.0
var polarity:=0
var axis:=-1
var alternations:=0
var cooldown:=0.0
var previous_accel:=Vector3.ZERO
var last_axis_sign:=[0,0,0,0,0,0]
var axis_pulses:=[0,0,0,0,0,0]
var axis_last:=[-10.,-10.,-10.,-10.,-10.,-10.]
var axis_first:=[0.,0.,0.,0.,0.,0.]

func reset()->void:
	warmed=0; baseline=Vector3.ZERO; neutral_x=0;neutral_z=0;pitch=0;gyro_lean=0
	lean=0; wobble=0; clock=0; last_impulse=-10
	first_impulse=0; polarity=0; axis=-1; alternations=0; cooldown=0
	previous_accel=Vector3.ZERO;last_axis_sign=[0,0,0,0,0,0];axis_pulses=[0,0,0,0,0,0];axis_last=[-10.,-10.,-10.,-10.,-10.,-10.];axis_first=[0.,0.,0.,0.,0.,0.]

func sample(accel:Vector3, gyro:Vector3, gravity:Vector3, delta:float)->Dictionary:
	var available:=accel.is_finite() and gyro.is_finite() and gravity.is_finite() and (accel.length_squared()+gyro.length_squared()+gravity.length_squared()>.001)
	if not available or not is_finite(delta) or delta<=0 or delta>.2:
		reset()
		return {"lean":0.0,"wobble":0.0,"fall":false,"available":false}
	clock+=delta
	cooldown=maxf(0,cooldown-delta)
	var g:=gravity if gravity.length()>3 else accel
	if warmed<WARMUP:
		if warmed==0: baseline=accel; neutral_x=g.x;neutral_z=g.z
		else:
			baseline=baseline.lerp(accel,.12)
			neutral_x=lerpf(neutral_x,g.x,.12)
			neutral_z=lerpf(neutral_z,g.z,.12)
		warmed+=delta
		return {"lean":0.0,"wobble":0.0,"fall":false,"available":true}
	var linear:=accel-gravity if gravity.length()>3.0 and accel.length()>1.0 and baseline.dot(gravity)>0.0 else accel-baseline
	baseline=baseline.lerp(accel,1-exp(-delta*3.0))
	# Low-angle motion must be visible without vigorous shaking. Gravity
	# tracks sustained roll and pitch; angular velocity supplements it if
	# the gravity channel is missing or temporarily stale.
	var gravity_ok:=g.length()>3.0
	var tilt:=clampf((g.x-neutral_x)/3.4,-1,1) if gravity_ok else 0.0
	var pitch_target:=clampf((g.z-neutral_z)/3.8,-1,1) if gravity_ok else 0.0
	gyro_lean=clampf((gyro_lean+gyro.z*delta*.85)*exp(-delta*1.6),-1,1)
	if absf(tilt)<.12: tilt=clampf(tilt+gyro_lean*.8,-1,1)
	lean=lerpf(lean,tilt,1-exp(-delta*9.0))
	pitch=lerpf(pitch,pitch_target,1-exp(-delta*8.0))
	var values:=[linear.x/2.2,linear.y/2.6,linear.z/2.8,gyro.x/1.1,gyro.y/1.1,gyro.z/1.0]
	var dominant:=0
	for i in range(1,values.size()):
		if absf(values[i])>absf(values[dominant]): dominant=i
	var strength:=absf(values[dominant])
	wobble=move_toward(wobble,clampf((strength-.30)*.58,0,1),delta*(5.0 if strength>.6 else 3.2))
	var fall:=false
	# Independent channels tolerate the changing dominant axis of a real
	# phone. Four alternating impulses within a short window are deliberate.
	for i in range(values.size()):
		if clock-float(axis_last[i])>.68 or clock-float(axis_first[i])>1.65:
			axis_pulses[i]=0;last_axis_sign[i]=0
		if absf(values[i])<1.0 or cooldown>0: continue
		var sign_now:=1 if values[i]>0 else -1
		if last_axis_sign[i]==0:
			last_axis_sign[i]=sign_now;axis_pulses[i]=1;axis_first[i]=clock;axis_last[i]=clock
		elif sign_now!=last_axis_sign[i] and clock-float(axis_last[i])>=.075:
			last_axis_sign[i]=sign_now;axis_pulses[i]+=1;axis_last[i]=clock
			if axis_pulses[i]>=4:
				fall=true;cooldown=5.0
				axis_pulses=[0,0,0,0,0,0];last_axis_sign=[0,0,0,0,0,0]
				break
	# Rotational sensor input can lean the creature even if gravity is absent.
	if absf(tilt)<.1 and strength>.5:
		lean=lerpf(lean,clampf(float(values[dominant])*.55,-1,1),delta*6)
	return {"lean":lean,"pitch":pitch,"wobble":wobble,"fall":fall,"available":true}
