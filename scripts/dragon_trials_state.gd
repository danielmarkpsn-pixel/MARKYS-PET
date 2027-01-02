extends RefCounted
# Pure authoritative simulation: same code for solo play and dedicated
# multiplayer. No rendering, device input, rewards, network or wall clock.
const Campaign=preload("res://scripts/trial_campaign.gd")
const MODES:=["mountain","vault","sky"]
const TITLES:=["Pico das Escamas","O Guardião Acorrentado","Voo da Mamãe Felidraco"]
const DURATIONS:=[65.0,60.0,0.0]
const SUMMIT:=2000.0
const CENTER:=Vector2(214,309)
const RADIUS:=178.0
const SPEED:=155.0
const ACCEL:=950.0
const BRAKE:=1100.0
const ACTION_BUFFER:=.22
const STEP:=1.0/60
const JUMP_TIME:=.86
const DUCK_TIME:=.78
const NAMES:=["Flamy","Aqualy","Leafy","Sky","Lumy","Shadow"]
const DOUBLE_TIME:=8.0
const ARMOR_TIME:=7.0
const LOW_HEIGHT:=8.0
const HIGH_HEIGHT:=36.0
const SKY_JUMP_HEIGHT:=33.0 # clearance above red, never above the yellow bar
const CHAIN_THICKNESS:=4.0
const PHASE_TITLES:={"mountain":["Encosta","Passagem das pedras","Cume tempestuoso"],"vault":["Câmara adormecida","Guardião desperto","Vórtice de cristais"],"sky":["Vale das nuvens","Correntes de vento","Oceano celeste"]}
const RIDER_HEIGHT:=43.0
const DUCK_HEIGHT:=19.0
static func rival_name(a:Dictionary,local:int)->String:
	if a.id==local:return "Você"
	return NAMES[clampi(int(a.species),0,5)] if a.bot else "P%d"%(int(a.id)+1)
static func chain_height(kind:String)->float:return HIGH_HEIGHT if kind=="high" else LOW_HEIGHT
static func sky_collision(a:Dictionary,kind:String)->bool:
	var bottom:=float(a.z)
	var top:=bottom+(DUCK_HEIGHT if a.duck>0 else RIDER_HEIGHT)
	var h:=chain_height(kind)
	return bottom<h+CHAIN_THICKNESS and top>h-CHAIN_THICKNESS
const SLOT_COLORS:=["#84f9d5","#ffbc75","#c5aaff","#85caff"]
var rng:=RandomNumberGenerator.new()
var ai_rng:=RandomNumberGenerator.new()
var mode:="mountain"
var difficulty:=1
var phase:=1
var sweep_duration:=3.6
var players:Array[Dictionary]=[]
var rocks:Array[Dictionary]=[]
var items:Array[Dictionary]=[]
var chains:Array[Dictionary]=[]
var events:Array[Dictionary]=[]
var elapsed:=0.0
var duration:=65.0
var complete:=false
var started:=false
var event_id:=0
var spawn_due:=0.0
var item_due:=0.0
var power_due:=0.0
var wake_phase:="sleep"
var wake_timer:=0.0
var angle:=-PI*.5
var sweep_id:=0
var serial:=0
var power_kind_index:=0
var mission:Dictionary={}
var mission_level:=0
var summit:=SUMMIT
var wave_index:=0

func setup(which:String,specs:Array,bots:Array,level:int,seed_value:int,stages:Array=[],expedition:int=0)->void:
	mode=which if which in MODES else "mountain"
	difficulty=clampi(level,1,3);rng.seed=seed_value;ai_rng.seed=seed_value^0x7703
	mission=Campaign.stage(mode,expedition)
	mission_level=expedition if not mission.is_empty() else 0
	summit=float(mission.goal) if mission_level>0 and mode=="mountain" else SUMMIT
	wave_index=0
	duration=float(mission.seconds) if mission_level>0 else DURATIONS[MODES.find(mode)]
	players.clear();rocks.clear();items.clear();chains.clear();events.clear()
	elapsed=0;complete=false;started=false;event_id=0;serial=0;power_kind_index=0;phase=1;sweep_duration=3.6
	spawn_due=1.05;item_due=0;power_due=5.5;wake_phase="sleep";wake_timer=clampf(5.2-mission_level*.52,2.5,4.5) if mission_level>0 else 4.5;angle=-PI*.5;sweep_id=0
	for i in range(clampi(specs.size(),1 if mission_level>0 else 2,4)):
		var p:=Vector2(77+i*91,0)
		if mission_level>0 and mode=="mountain":p=Vector2(214,0)
		if mode=="vault":p=CENTER+Vector2.from_angle(PI*.25+i*TAU/float(specs.size()))*125
		if mode=="sky":p=Vector2(214,350) if mission_level>0 else Vector2(187+(i%2)*54,350+floori(i/2.0)*36)
		players.append({"id":i,"species":clampi(int(specs[i]),0,5),"stage":clampi(int(stages[i]),0,4) if i<stages.size() else 1,"bot":i in bots,"p":p,"v":Vector2.ZERO,"move":Vector2.ZERO,"z":0.0,"jump":0.0,"duck":0.0,"buffer":0.0,"buffer_action":"","stun":0.0,"safe":0.0,"armor":0.0,"double":0.0,"crystals":0,"lives":3,"survival":0.0,"alive":true,"gait":0.0,"face":1.0,"ai":.20+i*.09,"sweep_hit":-1,"chain_contact":false,"ai_chain":-1,"last_hit":-100.0,"hits":0,"evaded":0})
	if mode=="vault":
		for i in range(16 if mission_level>0 else 28): spawn_item("gem")
func begin()->void:
	if not complete:started=true
func event(kind:String,who:int,p:Vector2,value:=0)->void:
	event_id+=1
	events.append({"id":event_id,"kind":kind,"who":who,"p":p,"value":value,"time":elapsed})
	while events.size()>36:events.pop_front()
func command(id:int,move:Vector2,action:="")->bool:
	if not started or complete or id<0 or id>=players.size() or not move.is_finite():return false
	var a:=players[id]
	if not a.alive:return false
	a.move=move.limit_length(1.0) if mode!="sky" else Vector2.ZERO
	if a.stun>0:return true
	if action in ["jump","duck"] and (mode=="sky" or mode=="vault" and action=="jump"):
		if a.jump<=0 and a.duck<=0:
			apply_action(a,action)
		else:
			# Queue during the whole action; the buffer only starts
			# counting down once the current action ends (see tick).
			a.buffer=ACTION_BUFFER;a.buffer_action=action
	return true
func apply_action(a:Dictionary,action:String)->void:
	a.buffer=0.0;a.buffer_action=""
	if action=="jump":a.jump=JUMP_TIME;event("jump",a.id,a.p)
	elif action=="duck":a.duck=DUCK_TIME;event("duck",a.id,a.p)
func drop_player(id:int)->void:
	if id<0 or id>=players.size():return
	var a:=players[id]
	if not a.alive:return
	a.alive=false;a.move=Vector2.ZERO;a.v=Vector2.ZERO;a.lives=0
	event("left",id,a.p)
func floor_position(p:Vector2)->Vector2:
	return CENTER+(p-CENTER).limit_length(RADIUS-12) if mode=="vault" else Vector2(clampf(p.x,31,397),clampf(p.y,0,summit))
func tick()->void:
	if not started or complete:return
	elapsed=elapsed+STEP if mode=="sky" and mission_level==0 else minf(duration,elapsed+STEP)
	for a in players:
		if not a.alive:continue
		for key in ["stun","safe","armor","double","duck","jump"]:a[key]=maxf(0,float(a[key])-STEP)
		if a.jump>0:
			var u:=1.0-float(a.jump)/JUMP_TIME
			a.z=(SKY_JUMP_HEIGHT if mode=="sky" else 54.0)*4.0*u*(1-u)
		elif a.z>0:
			a.z=0.0;event("land",a.id,a.p)
		if a.buffer>0 and a.jump<=0 and a.duck<=0:
			if a.stun<=0:apply_action(a,str(a.buffer_action))
			else:
				a.buffer=maxf(0,float(a.buffer)-STEP)
				if a.buffer<=0:a.buffer_action=""
		if a.bot:update_cpu(a)
		if mode!="sky":
			var wanted:=Vector2(a.move)*SPEED
			if a.stun>0:
				a.v=Vector2(a.v)*exp(-STEP*4.2)
			else:a.v=Vector2(a.v).move_toward(wanted,STEP*(BRAKE if wanted.length()<Vector2(a.v).length() else ACCEL))
			var before:Vector2=a.p
			a.p=floor_position(before+Vector2(a.v)*STEP)
			a.gait+=before.distance_to(a.p)*.045
			if absf(a.v.x)>10:a.face=signf(a.v.x)
		a.survival=elapsed
	if mode!="sky":
		for i in range(players.size()):
			for j in range(i+1,players.size()):
				var a:=players[i];var b:=players[j]
				if not a.alive or not b.alive:continue
				var diff:Vector2=b.p-a.p;var d:=diff.length()
				if d<25:
					var n:=diff/d if d>.01 else Vector2.RIGHT
					var overlap:float=(25-d)*.5
					a.p=floor_position(a.p-n*overlap);b.p=floor_position(b.p+n*overlap)
	# The same progression applies to every player, independent of CPU setting.
	var next_phase:=mini(3,1+floori(elapsed/20.0))
	if mode=="mountain":
		var leader:=0.0
		for a in players:
			if a.alive:leader=maxf(leader,float(a.p.y))
		next_phase=mini(3,1+floori(leader/(summit/3.0)))
	if next_phase>phase:
		phase=next_phase
		event("phase",-1,CENTER,phase)
	match mode:
		"mountain":step_mountain()
		"vault":step_vault()
		"sky":step_sky()
	if mission_level>0:
		var hero:=players[0]
		if (Campaign.metric(mode,hero)>=int(mission.goal) and elapsed>=float(mission.get("hold",0))) or not hero.alive or elapsed>=duration-.001:complete=true
		return
	var alive:=0
	for a in players:if a.alive:alive+=1
	if (mode!="sky" and elapsed>=duration-.001) or alive<=1:complete=true
	if mode=="mountain":
		for a in players:
			if a.alive and a.p.y>=SUMMIT-.01:complete=true
func spawn_rocks()->void:
	var leader:=0.0
	for a in players:
		if a.alive:leader=maxf(leader,a.p.y)
	# Lanes are merely spawn points; collisions/movement are continuous.
	# Never cover all lanes. An untouched passage is always left available.
	var lanes:=[63.,139.,214.,289.,365.]
	var count:=mini(4,phase+1) if mission_level==0 else int(mission.wave)
	for i in range(lanes.size()-1,0,-1):
		var k:=rng.randi_range(0,i);var tmp:float=lanes[i];lanes[i]=lanes[k];lanes[k]=tmp
	if mission_level>0:
		# Authored alternating openings; the safe lane migrates gradually.
		var opening:int=[2,3,4,3,2,1,0,1][wave_index%8]
		var safe_x:float=[63.,139.,214.,289.,365.][opening]
		lanes.erase(safe_x)
		wave_index+=1
	for i in range(count):
		var radius:=rng.randf_range(28,40)
		rocks.append({"id":serial,"p":Vector2(lanes[i]+rng.randf_range(-9,9),leader+475+i*56),"r":radius,"speed":(rng.randf_range(175,215)+float(phase-1)*29.0)*float(mission.get("speed",1.0)),"accel":18.0+phase*7.0,"roll":rng.randf_range(0,TAU),"hit":[]})
		serial+=1
	event("rock_warning",-1,Vector2(214,leader+450))
func step_mountain()->void:
	spawn_due-=STEP
	if spawn_due<=0:
		spawn_rocks();spawn_due=float(mission.get("interval",[1.90,1.68,1.46][phase-1]))
	for i in range(rocks.size()-1,-1,-1):
		var r:=rocks[i]
		r.speed=minf(330.0,float(r.speed)+float(r.get("accel",0))*STEP)
		r.p.y-=float(r.speed)*STEP;r.roll+=STEP*float(r.speed)/float(r.r)
		for a in players:
			if not a.alive or a.id in r.hit or a.safe>0:continue
			if Vector2(a.p).distance_to(r.p)<=float(r.r)+13:
				r.hit.append(a.id);a.hits+=1
				var side:=signf(a.p.x-r.p.x)
				a.v=Vector2(side*135,-365);a.stun=.55;a.safe=1.08;a.last_hit=elapsed
				a.p=floor_position(a.p+Vector2(side*4,-5))
				event("rock_hit",a.id,a.p)
		if r.p.y<-70:rocks.remove_at(i)
func spawn_item(kind:String,p:=Vector2(-100,-100))->void:
	if p.x<0:
		for attempt in range(24):
			var direction:=rng.randf_range(0,TAU)
			p=CENTER+Vector2.from_angle(direction)*rng.randf_range(43,RADIUS-25)
			if kind=="gem":
				if chain_distance(p)>20 and p.distance_to(dragon_position())>36:break
				if attempt==23:return
				continue
			if chain_distance(p)>35 and players.all(func(a):return Vector2(a.p).distance_to(p)>32) and items.all(func(item):return item.kind=="gem" or Vector2(item.p).distance_to(p)>42):break
			if attempt==23:return
	items.append({"id":serial,"p":floor_position(p),"kind":kind,"gem":rng.randi_range(0,5),"ttl":14.0 if kind!="gem" else 28.0})
	serial+=1
func dragon_position()->Vector2:
	return CENTER+Vector2.from_angle(angle)*(RADIUS-26.0)
func chain_distance(p:Vector2)->float:
	return p.distance_to(Geometry2D.get_closest_point_to_segment(p,CENTER,dragon_position()))
func step_vault()->void:
	item_due-=STEP;power_due-=STEP
	if item_due<=0:
		var count:=0
		for item in items:
			if item.kind=="gem":count+=1
		for i in range(mini(3 if mission_level>0 else 5,maxi(0,(20 if mission_level>0 else 32)-count))):spawn_item("gem")
		item_due=float(mission.get("interval",1.28))
	if power_due<=0:
		var kind:String=["double","armor"][power_kind_index%2]
		if not items.any(func(item):return item.kind==kind):spawn_item(kind)
		power_kind_index+=1
		power_due=5.0+mission_level*1.5 if mission_level>0 else 4.25
	wake_timer-=STEP
	if wake_phase=="sleep" and wake_timer<=0:
		wake_phase="warning";wake_timer=[1.55,1.40,1.25][phase-1]/float(mission.get("speed",1.0));event("wake",-1,dragon_position())
	elif wake_phase=="warning" and wake_timer<=0:
		wake_phase="sweep";sweep_duration=[3.6,3.25,2.85][phase-1]/float(mission.get("speed",1.0));wake_timer=sweep_duration;sweep_id+=1;event("sweep",-1,dragon_position())
	elif wake_phase=="sweep":
		var u:=clampf(1.0-wake_timer/sweep_duration,0,1)
		var omega:=TAU/sweep_duration*(1.0-.58*cos(TAU*u))
		angle=fposmod(angle+omega*STEP,TAU)
		if wake_timer<=0:
			wake_phase="sleep";wake_timer=[4.6,4.0,3.3][phase-1]/float(mission.get("speed",1.0))
	# The entire chain is solid during sleep, warning AND sweep.
	# A contact latch prevents repeated crystal loss while overlapping.
	for a in players:
		if not a.alive:continue
		var distance:=chain_distance(a.p)
		var body_distance:=Vector2(a.p).distance_to(dragon_position())
		if distance>24 and body_distance>42:a.chain_contact=false
		if (distance>14 and body_distance>29) or a.chain_contact or a.safe>0 or a.z>=21 or a.armor>0:continue
		a.chain_contact=true;a.sweep_hit=sweep_id;a.hits+=1
		a.safe=1.05;a.stun=.68;a.jump=0.0;a.z=0.0;a.last_hit=elapsed
		var lost:=mini(int(a.crystals),maxi(1,ceili(a.crystals*.30)))
		a.crystals-=lost
		var near:=Geometry2D.get_closest_point_to_segment(a.p,CENTER,dragon_position())
		var away:=Vector2(a.p-near).normalized()
		if away.length_squared()<.01:away=Vector2.from_angle(angle+PI*.5)
		a.v=away*260
		for j in range(mini(lost,10)):spawn_item("gem",a.p+Vector2.from_angle(rng.randf_range(0,TAU))*rng.randf_range(32,76))
		event("chain_hit",a.id,a.p,lost)
	for i in range(items.size()-1,-1,-1):
		var item:=items[i];item.ttl=float(item.ttl)-STEP
		if item.ttl<=0:items.remove_at(i);continue
		var nearest:=-1;var dist:=20.0
		for a in players:
			if not a.alive or a.stun>0 or a.z>24:continue
			var d:=Vector2(a.p).distance_to(item.p)
			if d<dist:nearest=a.id;dist=d
		if nearest<0:continue
		var a:=players[nearest]
		match str(item.kind):
			"gem":
				var count:=2 if a.double>0 else 1
				a.crystals+=count;event("collect",nearest,item.p,count)
			"armor":
				a.armor=ARMOR_TIME;event("armor",nearest,item.p)
			"double":
				a.double=DOUBLE_TIME;event("double",nearest,item.p)
		items.remove_at(i)
func chain_speed()->float:return (107.0+minf(198.0,elapsed*2.65))*float(mission.get("speed",1.0))
func spawn_chain()->void:
	var kind:="low" if rng.randi_range(0,1)==0 else "high"
	if mission_level>0:
		var patterns:=[["low","high"],["low","low","high","high"],["low","high","high","low"],["high","low","high","low","low"],["low","high","low","low","high","high"]]
		var pattern:Array=patterns[mission_level-1]
		kind=pattern[wave_index%pattern.size()];wave_index+=1
	elif chains.size()>0 and elapsed<9:kind="high" if chains.back().kind=="low" else "low"
	chains.append({"id":serial,"kind":kind,"y":99.0,"hit":[]})
	serial+=1;event("approach",-1,Vector2(214,99),1 if kind=="high" else 0)
func step_sky()->void:
	spawn_due-=STEP
	if spawn_due<=0:
		spawn_chain();spawn_due=float(mission.get("interval",maxf(1.24,2.68-elapsed*.019)))
	for i in range(chains.size()-1,-1,-1):
		var c:=chains[i];var before:float=c.y;c.y+=chain_speed()*STEP
		for a in players:
			if not a.alive or a.id in c.hit:continue
			# Segment crossing is evaluated exactly once per rider.
			if before<=a.p.y and c.y>=a.p.y:
				c.hit.append(a.id)
				var avoided:=not sky_collision(a,str(c.kind))
				if avoided:
					a.evaded+=1
					event("evade",a.id,a.p)
				else:
					a.hits+=1;a.lives-=1;a.stun=.28;a.last_hit=elapsed;a.jump=0.0;a.duck=0.0;a.z=0.0
					if a.lives<=0:a.alive=false
					event("eliminate" if not a.alive else "chain_hit",a.id,a.p,1)
		if c.y>566:chains.remove_at(i)
func update_cpu(a:Dictionary)->void:
	a.ai=float(a.ai)-STEP
	if a.ai>0:return
	a.ai=[.28,.17,.085][difficulty-1]+ai_rng.randf_range(.015,.07)
	if a.stun>0:return
	match mode:
		"mountain":
			var best:=-INF;var chosen:=Vector2.UP
			var horizon:float=[.61,.95,1.45][difficulty-1]
			for d in [Vector2(0,1),Vector2(-.65,.76),Vector2(.65,.76),Vector2(-1,0),Vector2(1,0),Vector2.ZERO]:
				var end:=floor_position(a.p+d*SPEED*horizon)
				var utility:float=(end.y-a.p.y)*.90+ai_rng.randf_range(-14,14)*float(4-difficulty)
				for r in rocks:
					var dy:float=r.p.y-a.p.y
					var t:float=dy/maxf(30,float(r.speed)+d.y*SPEED)
					if t>=0 and t<horizon:
						var px:float=clampf(a.p.x+d.x*SPEED*t,31,397)
						utility-=maxf(0,float(r.r)+22-absf(px-r.p.x))*5.8
				if utility>best:best=utility;chosen=d
			command(a.id,chosen)
		"vault":
			var best:=-INF;var dest:Vector2=a.p
			for item in items:
				var d:float=a.p.distance_to(item.p)
				var utility:=120.0-d- (65.0 if a.armor<=0 and chain_distance(item.p)<24 else 0.0)+((50.0 if difficulty>1 else 18.0) if item.kind!="gem" else 0.0)+ai_rng.randf_range(-9,9)*(4-difficulty)
				if utility>best:best=utility;dest=item.p
			var action:=""
			if a.armor<=0 and chain_distance(Vector2(a.p).move_toward(dest,32.0))<18 and chain_distance(a.p)>14 and ai_rng.randf()<[.55,.80,.96][difficulty-1]:action="jump"
			if wake_phase=="sweep" and a.armor<=0:
				var gap:=fposmod(Vector2(a.p-CENTER).angle()-angle,TAU)/(TAU/sweep_duration)
				if gap<=[.24,.32,.42][difficulty-1] and gap>.05 and ai_rng.randf()<[.56,.83,.97][difficulty-1]:action="jump"
			command(a.id,(dest-Vector2(a.p)).limit_length(18.0)/18.0,action)
		"sky":
			for c in chains:
				var t:float=(a.p.y-c.y)/chain_speed()
				if c.id==a.ai_chain or t<.07 or t>[.23,.34,.43][difficulty-1]:continue
				a.ai_chain=c.id
				if ai_rng.randf()<[.61,.81,.94][difficulty-1]:command(a.id,Vector2.ZERO,"jump" if c.kind=="low" else "duck")
				break
func scores()->Array:
	var out:=[]
	for a in players:
		var score:=0
		match mode:
			"mountain":score=roundi(a.p.y)
			"vault":score=int(a.crystals)
			"sky":score=int(a.lives)*10000+roundi(a.survival*10)
		out.append(score if a.alive or mode=="sky" else -1)
	return out
func ranks()->Array:
	var values:=scores();var out:=[]
	for v in values:
		var rank:=1
		for other in values:
			if other>v:rank+=1
		out.append(rank)
	return out
func snapshot()->Dictionary:
	return {"mode":mode,"players":players.duplicate(true),"rocks":rocks.duplicate(true),"items":items.duplicate(true),"chains":chains.duplicate(true),"events":events.duplicate(true),"elapsed":elapsed,"duration":duration,"phase":phase,"complete":complete,"started":started,"wake_phase":wake_phase,"wake_timer":wake_timer,"angle":angle,"scores":scores(),"ranks":ranks(),"summit":summit,"mission_level":mission_level,"mission_goal":int(mission.get("goal",0))}
