extends RefCounted
# Original endless crystal trail. Distances are world units; the renderer
# projects only visible objects. Fixed small simulation steps sweep crossings.
const LOOK:=152.0
const START_SPEED:=18.0
const MAX_SPEED:=38.0
const JUMP_DURATION:=.91
const SLIDE_DURATION:=.86
const DIVE_DURATION:=.19
const LANE_SPEED:=8.5
const MIN_ENERGY:=30.0
const MIN_FOOD:=18.0
const HAZARDS:=["rock","fire","arch","thorns"]
const BIOMES:=["Margens das cascatas","Bosque âmbar","Cavernas de cristal"]
const BIOME_LENGTH:=320.0
var rng:=RandomNumberGenerator.new()
var active:=true
var countdown:=2.65
var elapsed:=0.0
var distance:=0.0
var speed:=START_SPEED
var difficulty:=1
var origin_biome:=0
var lane:=1
var lane_pos:=1.0
var lane_before:=1.0
var lane_from:=1.0
var lane_age:=1.0
var lane_duration:=.16
var recovery:=0.0
var jump_age:=-1.0
var slide_left:=0.0
var dive_age:=-1.0
var dive_lift:=0.0
var invul:=0.0
var shield_left:=0.0
var magnet_left:=0.0
var lives:=3
var crystals:=0
var dodged:=0
var combo:=0
var best_combo:=0
var independent_stamina:=false
var jump_buffer:=0.0
var energy_start:=100.0
var food_start:=100.0
var energy_used:=0.0
var food_used:=0.0
var dirt_used:=0.0
var next_wave:=39.0
var wave_index:=0
var safe_lane:=1
var objects:Array[Dictionary]=[]
var passed:Array[Dictionary]=[]
var waves:Array[Dictionary]=[]
var events:Array[Dictionary]=[]
var reason:=""

func start(seed_value:int,energy:float=100.0,food:float=100.0)->void:
	rng.seed=seed_value
	origin_biome=difficulty-1
	energy_start=clampf(energy,0,100)
	food_start=clampf(food,0,100)
	for at in [10.0,16.0,22.0,28.0]: add_object("crystal",1,at)
	fill_ahead()

func biome()->int:
	return posmod(floori(distance/BIOME_LENGTH)+origin_biome,BIOMES.size())

func lift()->float:
	if dive_age>=0: return dive_lift*(1.0-smoothstep(0.0,DIVE_DURATION,dive_age))
	return sin(PI*clampf(jump_age/JUMP_DURATION,0,1)) if jump_age>=0 else 0.0

func airborne()->bool:
	return jump_age>=0 or dive_age>=0

func sliding()->bool:
	return slide_left>0.0

func command(action:String)->bool:
	if not active or countdown>0: return false
	match action:
		"left","right":
			var old:=lane
			lane=clampi(lane+(-1 if action=="left" else 1),0,2)
			if old!=lane:
				lane_from=lane_pos
				lane_age=0.0
				lane_duration=clampf(absf(float(lane)-lane_from)/LANE_SPEED+.04,.16,.29)
				events.append({"kind":"lane"})
			return old!=lane
		"jump":
			if airborne() or sliding():
				jump_buffer=.18
				return false
			jump_age=0.0
			energy_used+=.12
			events.append({"kind":"jump"})
			return true
		"slide":
			if sliding() or dive_age>=0: return false
			# A downward swipe tucks wings and dives into the slide rather
			# than teleporting from the top of the jump to the ground.
			if jump_age>=0:
				dive_lift=lift()
				jump_age=-1
				dive_age=0.0
			else: slide_left=SLIDE_DURATION
			energy_used+=.08
			events.append({"kind":"slide"})
			return true
	return false

func add_object(kind:String,which:int,at:float,high:bool=false)->void:
	if which<0 or which>2: return
	objects.append({"kind":kind,"lane":which,"at":at,"high":high})

func fill_ahead()->void:
	while next_wave<distance+LOOK+12.0:
		generate_wave(next_wave)
		# Breathing space between decisions; the interval grows with the
		# estimated arrival speed rather than shrinking into instant rows.
		var approach:=minf(MAX_SPEED,speed+maxf(0,next_wave-distance)/maxf(START_SPEED,speed)*.27)
		next_wave+=maxf(22.0,approach*1.12)+float(wave_index%3)*1.4

func generate_wave(at:float)->void:
	var prior:=safe_lane
	# At least one free lane each wave, and it is at most one lane from
	# the previous guaranteed route. Do not block all three lanes.
	if wave_index>0 and rng.randf()<.73:
		safe_lane=clampi(safe_lane+([-1,1][rng.randi_range(0,1)] as int),0,2)
		if safe_lane==prior and prior!=1: safe_lane=1
	var available:Array[int]=[]
	for i in range(3):
		if i!=safe_lane: available.append(i)
	if rng.randf()<.5: available.reverse()
	var double:bool=wave_index>=4 and rng.randf()<minf(.79,.30+wave_index*.012)
	var count:=2 if double else 1
	var zone:=posmod(floori(at/BIOME_LENGTH)+origin_biome,3)
	var blocked:Array[int]=[]
	for i in range(count):
		var choices:Array=["rock","fire","thorns"] if wave_index<2 else ["rock","fire","arch","thorns"]
		if zone==1: choices=["fire","fire","rock","arch"]
		elif zone==2: choices=["rock","arch","arch","thorns"]
		var kind:String=choices[rng.randi_range(0,choices.size()-1)]
		if wave_index==0: kind="rock"
		elif wave_index==1: kind="fire"
		elif wave_index==2: kind="arch"
		var which:int=available[i]
		blocked.append(which)
		add_object(kind,which,at)
		# A high crystal over a jumpable hazard gives a reason to jump,
		# but the clear lane always remains a viable route.
		if kind in ["fire","thorns"] and wave_index>=2 and rng.randf()<.68:
			for offset in [-3.8,0.0,3.8]: add_object("crystal",which,at+offset,true)
			add_object("crystal",which,at+7.2)
	for offset in [-5.5,0.0,5.5]:
		add_object("crystal",safe_lane,at+offset)
	if wave_index%9==5:
		add_object("shield" if wave_index%18==5 else "magnet",safe_lane,at+9.0)
	waves.append({"at":at,"safe":safe_lane,"blocked":blocked})
	wave_index+=1
	while waves.size()>20: waves.pop_front()

func advance(delta:float)->void:
	if not active or not is_finite(delta) or delta<=0: return
	var remaining:=minf(delta,.25)
	while remaining>.000001 and active:
		var dt:=minf(1.0/60.0,remaining)
		remaining-=dt
		step(dt)

func step(dt:float)->void:
	if countdown>0:
		countdown=maxf(0,countdown-dt)
		return
	elapsed+=dt
	var old_distance:=distance
	recovery=maxf(0.0,recovery-dt)
	var target_speed:=minf(MAX_SPEED,START_SPEED+elapsed*.27+(difficulty-1)*2.2)
	if recovery>0: target_speed*=lerpf(1.0,.70,smoothstep(0.0,.65,recovery))
	speed=lerpf(speed,target_speed,1.0-exp(-dt*4.5))
	distance+=speed*dt
	lane_before=lane_pos
	lane_age=minf(lane_duration,lane_age+dt)
	lane_pos=lerpf(lane_from,float(lane),smoothstep(0.0,lane_duration,lane_age))
	if jump_age>=0:
		jump_age+=dt
		if jump_age>=JUMP_DURATION: jump_age=-1
	if dive_age>=0:
		dive_age+=dt
		if dive_age>=DIVE_DURATION:
			dive_age=-1.0
			slide_left=SLIDE_DURATION
	slide_left=maxf(0,slide_left-dt)
	if jump_buffer>0:
		if not airborne() and not sliding(): jump_buffer=0;command("jump")
		else: jump_buffer=maxf(0,jump_buffer-dt)
	invul=maxf(0,invul-dt)
	shield_left=maxf(0,shield_left-dt)
	magnet_left=maxf(0,magnet_left-dt)
	energy_used+=dt*(.15+.045*(speed-START_SPEED)/float(MAX_SPEED-START_SPEED))
	food_used+=dt*.043
	dirt_used+=dt*.029
	# Resolve all crossed objects in chronological order, hazards first on
	# the same row. A collectible can never be awarded twice.
	var crossed:Array[Dictionary]=[]
	for i in range(objects.size()-1,-1,-1):
		var ob:=objects[i]
		if float(ob.at)<=distance:
			crossed.append(ob)
			objects.remove_at(i)
	for i in range(passed.size()-1,-1,-1):
		if float(passed[i].at)<distance-11.0: passed.remove_at(i)
	crossed.sort_custom(func(a:Dictionary,b:Dictionary): return float(a.at)<float(b.at) if not is_equal_approx(float(a.at),float(b.at)) else int(a.kind in HAZARDS)>int(b.kind in HAZARDS))
	for ob in crossed:
		if not active: break
		var fraction:=clampf((float(ob.at)-old_distance)/maxf(.001,distance-old_distance),0,1)
		var x:=lerpf(lane_before,lane_pos,fraction)
		var kind:String=ob.kind
		var count_before:=crystals
		resolve(ob,x)
		# Passed geometry continues under the camera instead of evaporating
		# at the player's feet. Only collected crystals/powers disappear.
		if kind in HAZARDS or (kind=="crystal" and crystals==count_before):
			passed.append(ob)
	fill_ahead()
	if not independent_stamina and active and energy_start-energy_used<=MIN_ENERGY: end("tired")
	elif not independent_stamina and active and food_start-food_used<=MIN_FOOD: end("hungry")

func resolve(ob:Dictionary,x:float)->void:
	var kind:String=ob.kind
	var near:=absf(float(ob.lane)-x)<.43
	if kind in HAZARDS:
		if not near:
			dodged+=1
			return
		var cleared:=((kind in ["fire","thorns"]) and lift()>=.36) or (kind=="arch" and sliding())
		if cleared:
			dodged+=1
			events.append({"kind":"dodge","hazard":kind})
			return
		if invul>0: return
		combo=0
		invul=1.05
		if shield_left>0:
			shield_left=0
			events.append({"kind":"shield_break","hazard":kind})
		else:
			lives-=1
			recovery=.78
			events.append({"kind":"hit","hazard":kind})
			if lives<=0: end("collision")
		return
	if kind=="crystal":
		if (near and (not ob.high or lift()>=.31)) or magnet_left>0:
			crystals+=1
			combo+=1
			best_combo=maxi(combo,best_combo)
			energy_used+=.017
			food_used+=.012
			events.append({"kind":"crystal","lane":ob.lane,"total":crystals})
		elif near or ob.lane==lane: combo=0
	elif near:
		if kind=="shield":
			shield_left=12.0
			events.append({"kind":"shield"})
		elif kind=="magnet":
			magnet_left=8.0
			events.append({"kind":"magnet"})

func end(why:String)->void:
	if not active: return
	active=false
	reason=why
	events.append({"kind":"finish"})

func snapshot()->Dictionary:
	return {"crystals":crystals,"meters":floori(distance),"dodged":dodged,"combo":best_combo,"seconds":elapsed,"reason":reason,"energy":energy_used,"food":food_used,"dirt":dirt_used}
