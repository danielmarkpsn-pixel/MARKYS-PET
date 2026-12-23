extends RefCounted
class_name PetState

const SAVE_PATH := "user://encantics_prototype_07.json"
# Elapsed foreground play/care time per creature, never XP or calendar time.
const GROWTH_STAGES := ["Recém-nascido","Filhote","Jovem","Adolescente","Adulto"]
const GROWTH_THRESHOLDS := [0.0,10800.0,72000.0,198000.0,432000.0]
const DEPARTURE_SECONDS := 720000.0
const GROWTH_MILESTONES := ["Nascimento","3 horas","20 horas","55 horas","120 horas"]
const EGG_PRICE := 60
const COLLECTION_LIMIT := 6
const DAILY_TASKS := [
	{"key":"food","title":"Barriguinha feliz","desc":"Alimente seus Dracos 2 vezes","goal":2,"coins":20},
	{"key":"joy","title":"Carinho mágico","desc":"Brinque ou faça carinho 3 vezes","goal":3,"coins":20},
	{"key":"challenge","title":"Desafio do dia","desc":"Faça 10 pontos no jogo do dia","goal":1,"coins":35}
]
const COSMETICS := [
	{"key":"none","name":"Natural","price":0,"color":"#e4bb7a"},
	{"key":"halo","name":"Halo celestial","price":35,"color":"#f2d19b"},
	{"key":"crystal","name":"Cristais orbitais","price":45,"color":"#8fdde8"},
	{"key":"petals","name":"Pétalas de fada","price":50,"color":"#e6a1cb"},
	{"key":"stars","name":"Órbita estelar","price":60,"color":"#b3a0f1"},
	{"key":"flames","name":"Chama encantada","price":75,"color":"#f3a066"}
]
const SPECIES := [
	{"name":"Flamy","element":"Fogo","kind":"Draco de Fogo","color":"#f2964e","light":"#ffd28a","dark":"#9f4944"},
	{"name":"Aqualy","element":"Água","kind":"Draco de Água","color":"#5bbdcb","light":"#abeae4","dark":"#286580"},
	{"name":"Leafy","element":"Natureza","kind":"Draco da Natureza","color":"#83bd65","light":"#d5eaa2","dark":"#426c4d"},
	{"name":"Sky","element":"Ar","kind":"Draco do Ar","color":"#b3cbe2","light":"#e8f5fa","dark":"#6476ac"},
	{"name":"Lumy","element":"Luz","kind":"Draco da Luz","color":"#efbd65","light":"#fff0ac","dark":"#ae7154"},
	{"name":"Shadow","element":"Sombra","kind":"Draco da Sombra","color":"#ab91ca","light":"#e2c8f4","dark":"#66518e"},
]
const STAT_NAMES := ["Comida","Higiene","Energia","Alegria","Saúde","Magia"]
# Hourly base needs decay even while the application is closed.
const RATES := [4.0, 2.8, 3.0, 3.0, 0.0, 1.5]
const CRITICAL_GRACE_HOURS := 2.0
const PROFILES := [
	{"trait":"Energético","food":"Pimenta solar","food_color":"#f28c49","relic":"Chama","glyph":"fire","food_rate":1.17,"dirt_rate":1.05,"play":1.08,"favorite":"runner"},
	{"trait":"Afetuoso","food":"Baga das fontes","food_color":"#51cde5","relic":"Gota","glyph":"water","food_rate":.93,"dirt_rate":.78,"play":1.03,"favorite":"catch"},
	{"trait":"Dócil","food":"Fruta da floresta","food_color":"#8fc766","relic":"Folha","glyph":"leaf","food_rate":.88,"dirt_rate":1.08,"play":.96,"favorite":"memory"},
	{"trait":"Agitado","food":"Pêssego das nuvens","food_color":"#9ac9ee","relic":"Pluma","glyph":"wind","food_rate":1.07,"dirt_rate":.86,"play":1.12,"favorite":"runner"},
	{"trait":"Alegre","food":"Mel dourado","food_color":"#f4d36b","relic":"Estrela","glyph":"sun","food_rate":1.02,"dirt_rate":.95,"play":1.05,"favorite":"rhythm"},
	{"trait":"Reservado","food":"Amora lunar","food_color":"#ac89d7","relic":"Lua","glyph":"shadow","food_rate":.94,"dirt_rate":.93,"play":.90,"favorite":"stars"}
]
var species := 0
var pet_name := ""
var coins := 100
var xp := 0
var growth_seconds := 0.0
var needs := [80.0, 85.0, 85.0, 75.0, 100.0, 40.0]
var sleeping := false
var last_seen := 0.0
var born := false
var sound := true
var save_path := SAVE_PATH
var save_error := false
var records: Dictionary = {}
var games_played := 0
var collection: Dictionary = {}
var slot_id := 0
var generation := 1
var discovered: Array[int] = []
var legacy: Array[Dictionary] = []
var pending_legacy: Dictionary = {}
var pending_loss: Dictionary = {}
var critical_hours := 0.0
var wardrobe: Array[String] = ["none"]
var worn := "none"
var daily_date := ""
var daily_progress: Dictionary = {}
var daily_claimed: Array[String] = []
var lifetime_care := 0

func level() -> int:
	return 1 + int(xp / 100.0)

func growth_stage_for(age:float) -> int:
	var index:=0
	for i in range(GROWTH_THRESHOLDS.size()):
		if age>=float(GROWTH_THRESHOLDS[i]): index=i
	return index

func growth_stage() -> int:
	return growth_stage_for(growth_seconds)

func stage() -> String:
	return GROWTH_STAGES[growth_stage()]

func growth_remaining() -> float:
	var index:=growth_stage()
	if index>=GROWTH_THRESHOLDS.size()-1: return maxf(0,DEPARTURE_SECONDS-growth_seconds)
	return maxf(0.0,float(GROWTH_THRESHOLDS[index+1])-growth_seconds)

func growth_progress() -> float:
	var i:=growth_stage()
	if i>=GROWTH_THRESHOLDS.size()-1: return clampf((growth_seconds-float(GROWTH_THRESHOLDS[i]))/(DEPARTURE_SECONDS-float(GROWTH_THRESHOLDS[i])),0,1)
	return clampf((growth_seconds-float(GROWTH_THRESHOLDS[i]))/(float(GROWTH_THRESHOLDS[i+1])-float(GROWTH_THRESHOLDS[i])),0,1)

func grow_active(seconds:float) -> bool:
	if not born or not is_finite(seconds) or seconds<=0.0: return false
	var previous:=growth_stage()
	growth_seconds=minf(DEPARTURE_SECONDS,growth_seconds+seconds)
	return growth_stage()!=previous

func ready_to_depart() -> bool:
	return born and needs[4]>0 and growth_seconds>=DEPARTURE_SECONDS and pending_legacy.is_empty()

func temperament() -> String:
	match growth_stage():
		0: return "Curioso e dependente"
		1: return "Brincalhão"
		2: return "Explorador"
		3: return "Teimoso e independente"
		_: return "Calmo e sábio"

func play_drive() -> float:
	return [1.05,1.2,1.0,.82,.43][growth_stage()] * float(profile().play)

func profile() -> Dictionary:
	return PROFILES[species]

func can_play() -> bool:
	return born and not sleeping and needs[2]>=10 and needs[0]>=10 and needs[4]>=25

func care_warning() -> String:
	if needs[4]<=25:
		if needs[0]<15: return "URGENTE: saúde crítica! Alimente primeiro."
		if needs[1]<15: return "URGENTE: saúde crítica! Dê um banho."
		if needs[2]<15: return "URGENTE: saúde crítica! Hora de dormir."
		return "URGENTE: saúde crítica! Procure a poção."
	if needs[4]<60: return "Seu Draco está doente. Precisa de cuidados."
	if needs[0]<15: return "Muita fome! Alimente seu Draco."
	if needs[1]<15: return "Muito sujo! Leve seu Draco ao banho."
	if needs[2]<15: return "Exausto! Seu Draco precisa dormir."
	if needs[0]<35: return "Está com fome. Hora de comer!"
	if needs[1]<35: return "Está sujo. Hora do banho!"
	return ""

func care_room() -> int:
	if needs[0]<15: return 1
	if needs[1]<15: return 2
	if needs[2]<15: return 0
	if needs[4]<60: return 2
	return 1 if needs[0]<35 else 2

func food_cost() -> int:
	return 5 if coins>=5 else 0

func potion_cost() -> int:
	return 8 if coins>=8 else 0

func format_age(seconds:float, round_up:bool=false) -> String:
	var minutes:=ceili(seconds/60.0) if round_up else floori(seconds/60.0)
	var hours:=floori(float(minutes)/60.0)
	if hours>0: return "%dh %02dmin" % [hours,minutes%60]
	if minutes<1: return "%ds" % maxi(0,ceili(seconds) if round_up else floori(seconds))
	return "%dmin" % minutes

func start(index: int, given_name: String, now: float) -> void:
	species = clampi(index, 0, SPECIES.size()-1)
	pet_name = given_name.strip_edges().substr(0, 18)
	if pet_name.is_empty(): pet_name = SPECIES[species].name
	coins = 100
	xp = 0
	growth_seconds=0.0
	records.clear()
	games_played=0
	collection.clear()
	slot_id=0
	generation=1
	discovered=[species]
	legacy.clear()
	pending_legacy.clear()
	pending_loss.clear()
	critical_hours=0.0
	wardrobe=["none"]
	worn="none"
	daily_date=""
	daily_progress.clear()
	daily_claimed.clear()
	lifetime_care=0
	needs = [80.0, 85.0, 85.0, 75.0, 100.0, 40.0]
	sleeping = false
	born = true
	last_seen = now
	sync_current()

func snapshot() -> Dictionary:
	return {"species":species,"name":pet_name,"xp":xp,"growth_seconds":growth_seconds,"critical_hours":critical_hours,"needs":needs.duplicate(),"sleeping":sleeping,"last_seen":last_seen,"worn":worn,"generation":generation}

func sync_current() -> void:
	if born:
		collection[str(slot_id)]=snapshot()
		if not species in discovered: discovered.append(species)

func owns(index:int) -> bool:
	sync_current()
	for d in collection.values():
		if int(d.species)==index: return true
	return false

func owned_count() -> int:
	sync_current()
	return collection.size()

func discovered_count() -> int:
	sync_current()
	return discovered.size()

func free_slot() -> int:
	sync_current()
	for i in range(COLLECTION_LIMIT):
		if not collection.has(str(i)): return i
	return -1

func initialize_individual(index:int,given_name:String,at:float,slot:int,gen:int) -> void:
	species=index
	slot_id=slot
	generation=gen
	pet_name=given_name.strip_edges().substr(0,18)
	if pet_name.is_empty(): pet_name=SPECIES[index].name
	xp=0
	growth_seconds=0.0
	critical_hours=0.0
	needs=[80.0,85.0,85.0,75.0,100.0,40.0]
	sleeping=false
	worn="none"
	last_seen=at
	born=true
	sync_current()

func adopt_extra(index:int,given_name:String,at:float) -> bool:
	if not born or index<0 or index>=SPECIES.size() or owns(index) or coins<EGG_PRICE or not pending_legacy.is_empty(): return false
	var slot:=free_slot()
	if slot<0: return false
	advance(at)
	if not born: return false
	sync_current()
	coins-=EGG_PRICE
	initialize_individual(index,given_name,at,slot,1)
	return true

func activate_slot(slot:int) -> bool:
	if not collection.has(str(slot)): return false
	var d:Dictionary=collection[str(slot)]
	slot_id=slot
	species=int(d.species)
	generation=maxi(1,int(d.get("generation",1)))
	pet_name=str(d.name)
	xp=int(d.xp)
	growth_seconds=maxf(0,float(d.get("growth_seconds",0.0)))
	critical_hours=maxf(0,float(d.get("critical_hours",0.0)))
	needs=d.needs.duplicate()
	sleeping=bool(d.sleeping)
	last_seen=float(d.last_seen)
	worn=str(d.get("worn","none"))
	if not worn in wardrobe: worn="none"
	born=true
	return true

func switch_slot(slot:int,at:float) -> bool:
	if not born or not pending_legacy.is_empty() or not pending_loss.is_empty(): return false
	advance(at)
	if not born or not collection.has(str(slot)): return false
	return activate_slot(slot)

func acknowledge_loss(at:float) -> bool:
	if pending_loss.is_empty(): return false
	pending_loss.clear()
	advance(at)
	for key in collection.keys():
		if activate_slot(int(key)): return true
	return false

func restart_after_loss(index:int,given_name:String,at:float) -> bool:
	if born or not pending_loss.is_empty() or not pending_legacy.is_empty() or legacy.is_empty() or not collection.is_empty(): return false
	# A fresh friend, not the heir of a completed journey. Preserve memories.
	initialize_individual(clampi(index,0,SPECIES.size()-1),given_name,at,0,1)
	return true

func switch_to(index:int,at:float) -> bool:
	if not owns(index): return false
	if species==index and born: return true
	for key in collection:
		if int(collection[key].species)==index: return switch_slot(int(key),at)
	return false

func depart_active(paused_egg:Dictionary={}) -> bool:
	if not ready_to_depart(): return false
	sync_current()
	var options:Array[int]=[]
	var undiscovered:Array[int]=[]
	for i in range(SPECIES.size()):
		if i==species: continue
		options.append(i)
		if not i in discovered: undiscovered.append(i)
	var next_species:int=undiscovered.pick_random() if not undiscovered.is_empty() else options.pick_random()
	var memory:=snapshot()
	memory["journey_finished"]=true
	memory["outcome"]="journey"
	legacy.append(memory)
	pending_legacy={"slot":slot_id,"species":next_species,"generation":generation+1,"parent_species":species,"parent_name":pet_name,"paused_egg":paused_egg.duplicate(true)}
	collection.erase(str(slot_id))
	born=false
	sleeping=false
	return true

func adopt_legacy(given_name:String,at:float) -> bool:
	if pending_legacy.is_empty() or born: return false
	var d:=pending_legacy.duplicate(true)
	pending_legacy.clear()
	initialize_individual(int(d.species),given_name,at,int(d.slot),int(d.generation))
	return true

func cosmetic(key:String) -> Dictionary:
	for item in COSMETICS:
		if item.key==key: return item
	return COSMETICS[0]

func wear(key:String) -> bool:
	if not born: return false
	var item:=cosmetic(key)
	if item.key!=key: return false
	if not key in wardrobe:
		if coins<int(item.price): return false
		coins-=int(item.price)
		wardrobe.append(key)
	worn=key
	sync_current()
	return true

func ensure_daily(date:String="") -> void:
	var today:=Time.get_date_string_from_system() if date.is_empty() else date
	if daily_date==today: return
	daily_date=today
	daily_progress={}
	daily_claimed.clear()

func daily_game() -> String:
	ensure_daily()
	var order:=["stars","catch","runner","memory","rhythm"]
	var d:=daily_date.split("-")
	var n:=int(d[0])*372+int(d[1])*31+int(d[2]) if d.size()==3 else 0
	return order[posmod(n,order.size())]

func note_daily(key:String,amount:int=1) -> void:
	ensure_daily()
	for task in DAILY_TASKS:
		if task.key==key:
			daily_progress[key]=mini(int(task.goal),int(daily_progress.get(key,0))+maxi(amount,0))
			return

func claim_daily(key:String) -> bool:
	ensure_daily()
	for task in DAILY_TASKS:
		if task.key==key and not key in daily_claimed and int(daily_progress.get(key,0))>=int(task.goal):
			daily_claimed.append(key)
			coins+=int(task.coins)
			return true
	return false

func age_snapshot(d:Dictionary, at:float) -> Dictionary:
	var seen:float=float(d.get("last_seen",at))
	if seen<=0 or at<=seen:
		if seen<=0: d["last_seen"]=at
		return d
	var hours:=minf((at-seen)/3600.0,168.0)
	var n:Array=d.needs
	var profile_data:Dictionary=PROFILES[int(d.species)]
	var critical:float=float(d.get("critical_hours",0))
	var age:=growth_stage_for(float(d.get("growth_seconds",0)))
	# Integrate small steps so a long absence does not retroactively apply
	# starvation damage before the animal actually becomes critical.
	while hours>0.0000001 and float(n[4])>0:
		var dt:=minf(hours,1.0/60.0)
		hours-=dt
		n[0]=maxf(0,float(n[0])-dt*float(RATES[0])*float(profile_data.food_rate))
		n[1]=maxf(0,float(n[1])-dt*float(RATES[1])*float(profile_data.dirt_rate))
		n[2]=minf(100,float(n[2])+dt*25.0) if bool(d.sleeping) else maxf(0,float(n[2])-dt*float(RATES[2]))
		n[3]=maxf(0,float(n[3])-dt*float(RATES[3])*(.50 if age==4 else 1.0))
		n[5]=maxf(0,float(n[5])-dt*float(RATES[5]))
		var severity:=0.0
		if n[0]<15: severity+=4.0
		if n[1]<15: severity+=2.5
		if n[2]<10: severity+=1.5
		if severity>0:
			var before:=critical
			critical+=dt
			var exposed:=maxf(0,critical-CRITICAL_GRACE_HOURS)-maxf(0,before-CRITICAL_GRACE_HOURS)
			n[4]=maxf(0,float(n[4])-severity*exposed)
		else:
			critical=0
			if n[0]>=35 and n[1]>=35 and n[2]>=30: n[4]=minf(100,float(n[4])+dt*1.8)
	d["critical_hours"]=critical
	d["needs"]=n
	d["last_seen"]=at
	return d

func archive_loss(d:Dictionary, is_current:bool) -> void:
	var memory:=d.duplicate(true)
	memory["outcome"]="neglect"
	memory["journey_finished"]=false
	legacy.append(memory)
	if is_current:
		pending_loss=memory.duplicate(true)
		born=false
		sleeping=false

func advance(at: float) -> void:
	# Update every living Draco, including those not currently selected.
	if born: sync_current()
	for key in collection.keys():
		var is_current:bool=born and int(key)==slot_id
		var d:=age_snapshot(collection[key],at)
		if float(d.needs[4])<=0.000001:
			d.needs[4]=0.0
			if is_current:
				needs=d.needs.duplicate()
				critical_hours=float(d.critical_hours)
				last_seen=float(d.last_seen)
			archive_loss(d,is_current)
			collection.erase(key)
		else:
			collection[key]=d
			if is_current: activate_slot(int(key))

func care(stat: int, amount: float, cost: int, reward_xp: int = 12) -> bool:
	if not born or needs[4]<=0 or stat < 0 or stat >= needs.size() or coins < cost or needs[stat] >= 99.5 or amount <= 0.0 or cost < 0:
		return false
	coins -= cost
	needs[stat] = minf(100.0, needs[stat] + amount)
	xp += reward_xp
	lifetime_care+=1
	if stat==0: note_daily("food")
	if stat==3: note_daily("joy")
	return true

func current_mood(ignored: float=0.0) -> String:
	if needs[4]<25: return "sick"
	if sleeping: return "sleep"
	if needs[4]<60: return "sick"
	if needs[0]<18 or needs[4]<30 or needs[3]<15: return "cry"
	if needs[2]<30: return "tired"
	if needs[1]<27 or needs[0]<36: return "angry"
	if ignored>(100 if growth_stage()==4 else 45) and needs[3]<70: return "attention"
	if needs[3]<40: return "cry"
	return "happy"

func reward_game(hits: int, game: String="stars") -> void:
	if not born: return
	var points := clampi(hits, 0, 20)
	records[game]=maxi(int(records.get(game,0)),points)
	games_played+=1
	if points>0: note_daily("joy")
	if points>=10 and game==daily_game(): note_daily("challenge")
	coins += points * 2
	xp += points * 3
	needs[3] = minf(100.0, needs[3] + points * 1.8 * play_drive() * (1.25 if game==str(profile().favorite) else 1.0))
	needs[2] = maxf(0.0, needs[2] - points * 0.7)
	needs[0] = maxf(0.0, needs[0] - points * .36)
	needs[1] = maxf(0.0, needs[1] - points * .16)

func save() -> bool:
	if not born and pending_legacy.is_empty() and collection.is_empty() and legacy.is_empty() and pending_loss.is_empty(): return true
	sync_current()
	var file := FileAccess.open(save_path + ".tmp", FileAccess.WRITE)
	if file == null:
		save_error = true
		return false
	file.store_string(JSON.stringify({"version":7,"born":born,"slot_id":slot_id,"generation":generation,"discovered":discovered,"legacy":legacy,"pending_legacy":pending_legacy,"pending_loss":pending_loss,"critical_hours":critical_hours,"species":species,"name":pet_name,"coins":coins,"xp":xp,"growth_seconds":growth_seconds,"needs":needs,"sleeping":sleeping,"last_seen":last_seen,"sound":sound,"records":records,"games_played":games_played,"collection":collection,"wardrobe":wardrobe,"worn":worn,"daily_date":daily_date,"daily_progress":daily_progress,"daily_claimed":daily_claimed,"lifetime_care":lifetime_care}))
	file.flush()
	file.close()
	var err := DirAccess.rename_absolute(ProjectSettings.globalize_path(save_path + ".tmp"), ProjectSettings.globalize_path(save_path))
	save_error = err != OK
	return not save_error

func load_save(now: float) -> bool:
	if not FileAccess.file_exists(save_path): return false
	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null: return false
	var data = JSON.parse_string(file.get_as_text())
	if not data is Dictionary or data.get("version",0) != 7: return false
	var raw = data.get("needs",[])
	if not raw is Array or raw.size() != 6: return false
	for item in raw:
		if not item is float and not item is int: return false
	species = clampi(int(data.get("species",0)),0,SPECIES.size()-1)
	slot_id=clampi(int(data.get("slot_id",0)),0,COLLECTION_LIMIT-1)
	generation=maxi(1,int(data.get("generation",1)))
	pet_name = str(data.get("name","")).strip_edges().substr(0,18)
	if pet_name.is_empty(): pet_name = SPECIES[species].name
	coins = maxi(0, int(data.get("coins",100)))
	xp = maxi(0, int(data.get("xp",0)))
	growth_seconds=maxf(0.0,float(data.get("growth_seconds",0.0)))
	critical_hours=maxf(0,float(data.get("critical_hours",0)))
	needs = []
	for item in raw: needs.append(clampf(float(item), 0.0, 100.0))
	sleeping = bool(data.get("sleeping",false))
	last_seen = minf(now,maxf(0.0,float(data.get("last_seen",now))))
	sound = bool(data.get("sound",true))
	records={}
	var stored_records=data.get("records",{})
	if stored_records is Dictionary:
		for key in ["stars","catch","runner","memory","rhythm"]:
			records[key]=clampi(int(stored_records.get(key,0)),0,20)
	games_played=maxi(0,int(data.get("games_played",0)))
	collection={}
	var stored=data.get("collection",{})
	if stored is Dictionary:
		for key in stored:
			if not str(key).is_valid_int() or int(key)<0 or int(key)>=SPECIES.size(): continue
			var d=stored[key]
			if not d is Dictionary or not d.get("needs") is Array or d.needs.size()!=6: continue
			var n:Array=[]
			for v in d.needs:
				n.append(clampf(float(v),0,100) if v is float or v is int else 80.0)
			collection[str(key)]={"species":clampi(int(d.get("species",0)),0,SPECIES.size()-1),"name":str(d.get("name",SPECIES[clampi(int(d.get("species",0)),0,SPECIES.size()-1)].name)).substr(0,18),"generation":maxi(1,int(d.get("generation",1))),"xp":maxi(0,int(d.get("xp",0))),"growth_seconds":maxf(0,float(d.get("growth_seconds",0.0))),"critical_hours":maxf(0,float(d.get("critical_hours",0.0))),"needs":n,"sleeping":bool(d.get("sleeping",false)),"last_seen":minf(now,maxf(0,float(d.get("last_seen",now)))),"worn":str(d.get("worn","none"))}
	discovered=[]
	var discovery=data.get("discovered",[])
	if discovery is Array:
		for v in discovery:
			var i:=int(v)
			if i>=0 and i<SPECIES.size() and not i in discovered: discovered.append(i)
	legacy=[]
	var memories=data.get("legacy",[])
	if memories is Array:
		for m in memories:
			if not m is Dictionary: continue
			legacy.append({"outcome":str(m.get("outcome","journey")),"species":clampi(int(m.get("species",0)),0,SPECIES.size()-1),"name":str(m.get("name","Draco")).substr(0,18),"growth_seconds":maxf(0,float(m.get("growth_seconds",0))),"xp":maxi(0,int(m.get("xp",0))),"generation":maxi(1,int(m.get("generation",1))),"worn":str(m.get("worn","none"))})
	pending_legacy={}
	var pending=data.get("pending_legacy",{})
	if pending is Dictionary and not pending.is_empty():
		var slot:=clampi(int(pending.get("slot",slot_id)),0,COLLECTION_LIMIT-1)
		var next:=clampi(int(pending.get("species",0)),0,SPECIES.size()-1)
		var parent:=clampi(int(pending.get("parent_species",species)),0,SPECIES.size()-1)
		if next==parent: next=(parent+1)%SPECIES.size()
		var paused=pending.get("paused_egg",{})
		pending_legacy={"slot":slot,"species":next,"generation":maxi(2,int(pending.get("generation",generation+1))),"parent_species":parent,"parent_name":str(pending.get("parent_name",pet_name)).substr(0,18),"paused_egg":paused if paused is Dictionary else {}}
	pending_loss={}
	var loss=data.get("pending_loss",{})
	if loss is Dictionary and not loss.is_empty():
		pending_loss={"name":str(loss.get("name",pet_name)).substr(0,18),"species":clampi(int(loss.get("species",species)),0,5),"growth_seconds":maxf(0,float(loss.get("growth_seconds",0))),"generation":maxi(1,int(loss.get("generation",1))),"outcome":"neglect"}
	wardrobe=["none"]
	var w=data.get("wardrobe",[])
	if w is Array:
		for item in COSMETICS:
			if item.key!="none" and item.key in w: wardrobe.append(item.key)
	worn=str(data.get("worn","none"))
	if not worn in wardrobe: worn="none"
	daily_date=str(data.get("daily_date",""))
	daily_progress={}
	var dp=data.get("daily_progress",{})
	if dp is Dictionary:
		for task in DAILY_TASKS: daily_progress[task.key]=clampi(int(dp.get(task.key,0)),0,int(task.goal))
	daily_claimed=[]
	var dc=data.get("daily_claimed",[])
	if dc is Array:
		for task in DAILY_TASKS:
			if task.key in dc: daily_claimed.append(task.key)
	lifetime_care=maxi(0,int(data.get("lifetime_care",0)))
	ensure_daily()
	born = bool(data.get("born",true)) and pending_legacy.is_empty() and pending_loss.is_empty()
	advance(now)
	if born: sync_current()
	return true
