extends RefCounted
const FOLLOW_SECONDS:=.43
const Personality=preload("res://scripts/draco_personality.gd")
# Physical, reciprocal ball play. All times are elapsed foreground seconds;
# the toy uses the existing rigid body rather than following a canned path.
static func observe_seconds(species:int,stage:int)->float:
	return [.22,.35,.46,.18,.24,.52][clampi(species,0,5)]*[1.0,.83,1.0,1.15,1.35][clampi(stage,0,4)]

static func prepare_seconds(species:int,stage:int)->float:
	return [.34,.40,.43,.32,.36,.47][clampi(species,0,5)]*[1.0,.9,1.0,1.12,1.28][clampi(stage,0,4)]

static func run_scale(stage:int)->float:
	return [1.20,1.52,1.39,1.22,1.04][clampi(stage,0,4)]

static func round_seconds(species:int,stage:int)->float:
	# Includes looking and preparation; adults get less active pursuit
	# than younger Felidracos but enough time to cross the room once.
	return maxf(3.6,Personality.chase_seconds(species,stage)+1.4)

static func reach(width:float)->float:
	return clampf(width*.34,37,58)

static func return_seconds(stage:int)->float:
	return [1.3,1.1,1.25,1.45,1.65][clampi(stage,0,4)]

static func invite_seconds(stage:int)->float:
	return [2.2,2.6,2.5,2.1,1.8][clampi(stage,0,4)]

static func return_velocity(ball_x:float,launch_x:float,actor_x:float,species:int,stage:int)->Vector2:
	var difference:=launch_x-ball_x
	# A short toss gets a gentle return into clear space, not into a wall.
	if absf(difference)<55:
		var side:=signf(ball_x-actor_x)
		if side==0: side=1 if ball_x<220 else -1
		if ball_x<74: side=1
		elif ball_x>366: side=-1
		difference=side*minf(116,absf((416.0 if side>0 else 24.0)-ball_x))
	var energy:float=[.92,1.0,1.08,.86,.66][clampi(stage,0,4)]*[1.13,.87,.80,1.17,1.05,.74][clampi(species,0,5)]
	return Vector2(signf(difference)*clampf(absf(difference)*1.35,92,235)*energy,-lerpf(45,90,clampf(energy,0,1)))

static func preparation(u:float,species:int,stage:int,side:float)->Dictionary:
	# Shift the weight and focus the eyes on the toy before contact. This
	# feeds the same original facial rig (not a generic animated overlay).
	u=clampf(u,0,1)
	var load:=smoothstep(0,.82,u)
	var age:float=[.85,1.0,.9,.78,.61][clampi(stage,0,4)]
	var strength:float=age*[1.0,.86,.79,1.09,.95,.66][clampi(species,0,5)]
	return {"oral":.40*load,"open":0.0,"eyes":.22*load,"look":Vector2(clampf(side,-1,1)*.78,.72),"look_mix":load*.87,"quiet":.35*load,"focus":load*.70,
		"body":{"bob":2.7*load*strength,"tilt":-side*.065*load*strength,"scale":Vector2(1.0+.035*load*strength,1.0-.075*load*strength)}}

static func pose_frame(prepare:float,strike:float)->int:
	if strike>=0.0:
		return 2 if strike<.14 else 3
	if prepare<0.0:return -1
	return 0 if prepare<.38 else 1

# Ball contact from a real CC0 recorded thud (see
# docs/SONS-FONTES-E-LICENCAS.md), pitched/gained by impact power.
const THUD=preload("res://assets/meal/ball_thud.wav")
static var impact_cache:Dictionary={}
static var thud_pcm:PackedFloat32Array
static func impact_sound(power:float,variant:int)->AudioStreamWAV:
	var tier:=clampi(roundi(power*2),0,2)
	var key:=tier*4+posmod(variant,4)
	if impact_cache.has(key): return impact_cache[key]
	if thud_pcm.is_empty():
		thud_pcm.resize(THUD.data.size()/2)
		for i in range(thud_pcm.size()):
			thud_pcm[i]=float(THUD.data.decode_s16(i*2))/32768.0
	var rate:=22050
	var ratio:float=[1.14,1.0,.88][tier]*[1.0,1.05,.96,1.09][posmod(variant,4)]
	var count:=mini(maxi(16,int(float(thud_pcm.size())/ratio)),int(.135*rate))
	var gain:float=[.55,.78,1.0][tier]
	var bytes:=PackedByteArray()
	bytes.resize(count*2)
	for i in range(count):
		var pos:=float(i)*ratio
		var i0:=mini(int(pos),thud_pcm.size()-1)
		var i1:=mini(i0+1,thud_pcm.size()-1)
		var frac:=pos-float(i0)
		var env:=minf(1.0,float(i)/60.0)*minf(1.0,float(count-1-i)/500.0)
		bytes.encode_s16(i*2,int(clampf((thud_pcm[i0]*(1.0-frac)+thud_pcm[i1]*frac)*gain*env,-1,1)*30000))
	var wav:=AudioStreamWAV.new()
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate=rate
	wav.data=bytes
	impact_cache[key]=wav
	return wav
