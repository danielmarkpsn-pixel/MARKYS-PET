extends RefCounted
class_name PetState

const Trails=preload("res://scripts/trail_catalog.gd")
const Garden=preload("res://scripts/garden_catalog.gd")
const Games=preload("res://scripts/game_catalog.gd")
const CupJournal=preload("res://scripts/cup_journal.gd")
const Catalog=preload("res://scripts/care_catalog.gd")
const Guide=preload("res://scripts/care_guide.gd")
const Personality=preload("res://scripts/draco_personality.gd")
const Habits=preload("res://scripts/draco_habits.gd")
const WorldFeed=preload("res://scripts/world_feed.gd")
const SAVE_PATH := "user://encantics_prototype_09.json"
# Elapsed foreground play/care time per creature, never XP or calendar time.
const GROWTH_STAGES := ["Recém-nascido","Filhote","Jovem","Adolescente","Adulto"]
const GROWTH_THRESHOLDS := [0.0,5400.0,36000.0,99000.0,216000.0]
const DEPARTURE_SECONDS := 360000.0
# Preserve actual elapsed ages from v0.34, including adults above 100h.
const MAX_RECORDED_AGE := 720000.0
const GROWTH_MILESTONES := ["Nascimento","1h 30min","10 horas","27h 30min","60 horas"]
# One care rhythm: needs can fall and mild illness is reversible; no
# neglect ever removes a companion. The old fast timeline is migration only.
const SAVE_VERSION:=10
const LEGACY_FAST_THRESHOLDS := [0.0,900.0,14400.0,43200.0,108000.0]
const HEALTH_FLOOR:=45.0
const GUARDIAN_FLOORS:=[45.0,45.0,45.0,45.0,80.0,25.0]
const GUARDIAN_MIN_ABSENCE:=300.0
const EGG_PRICE := 60
const COLLECTION_LIMIT := 6
const DAILY_TASKS := [
	{"key":"food","title":"Barriguinha feliz","desc":"Alimente seus Felidracos 2 vezes","goal":2,"coins":20},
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
	{"name":"Flamy","element":"Fogo","kind":"Felidraco de Fogo","color":"#f2964e","light":"#ffd28a","dark":"#9f4944"},
	{"name":"Aqualy","element":"Água","kind":"Felidraco de Água","color":"#5bbdcb","light":"#abeae4","dark":"#286580"},
	{"name":"Leafy","element":"Natureza","kind":"Felidraco da Natureza","color":"#83bd65","light":"#d5eaa2","dark":"#426c4d"},
	{"name":"Sky","element":"Ar","kind":"Felidraco do Ar","color":"#b3cbe2","light":"#e8f5fa","dark":"#6476ac"},
	{"name":"Lumy","element":"Luz","kind":"Felidraco da Luz","color":"#efbd65","light":"#fff0ac","dark":"#ae7154"},
	{"name":"Shadow","element":"Sombra","kind":"Felidraco da Sombra","color":"#ab91ca","light":"#e2c8f4","dark":"#66518e"},
]
const STAT_NAMES := ["Comida","Higiene","Energia","Alegria","Saúde","Magia"]
# Hourly base needs decay even while the application is closed.
const RATES := [4.0, 2.8, 3.0, 3.0, 0.0, 1.5]
const CRITICAL_GRACE_HOURS := 2.0
const PROFILES := [
	{"trait":"Faísca inquieta","food":"Pimenta solar","food_color":"#f28c49","relic":"Chama","glyph":"fire","food_rate":1.17,"dirt_rate":1.05,"play":1.08,"favorite":"dash"},
	{"trait":"Maré carinhosa","food":"Baga das fontes","food_color":"#51cde5","relic":"Gota","glyph":"water","food_rate":.93,"dirt_rate":.78,"play":1.03,"favorite":"catch"},
	{"trait":"Raiz curiosa","food":"Fruta da floresta","food_color":"#8fc766","relic":"Folha","glyph":"leaf","food_rate":.88,"dirt_rate":1.08,"play":.96,"favorite":"memory"},
	{"trait":"Asa livre","food":"Pêssego das nuvens","food_color":"#9ac9ee","relic":"Pluma","glyph":"wind","food_rate":1.07,"dirt_rate":.86,"play":1.12,"favorite":"dash"},
	{"trait":"Luz brincalhona","food":"Mel dourado","food_color":"#f4d36b","relic":"Estrela","glyph":"sun","food_rate":1.02,"dirt_rate":.95,"play":1.05,"favorite":"rhythm"},
	{"trait":"Luar reservado","food":"Amora lunar","food_color":"#ac89d7","relic":"Lua","glyph":"shadow","food_rate":.94,"dirt_rate":.93,"play":.90,"favorite":"stars"}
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
var legacy_fast_growth:=false # read only to interpret pre-v10 saves
var save_path := SAVE_PATH
var save_error := false
var records: Dictionary = {}
var dash_records:Dictionary={}
var games_played := 0
var element_records:Dictionary={}
var medal_claimed:Array[String]=[]
var garden_plots:Array=[{},{},{}]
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
var lifetime_meals := 0
var inventory:Dictionary={}
var habits:Dictionary={} # positive experiences belonging to this individual only
var bond:=0.0
var best_bond:=0.0
var condition:="healthy"
var decor_owned:Array[String]=["classic"]
var room_decor:="classic"
var achievement_claimed:Array[String]=[]
# Prototype-only, per save (not a server-authoritative wallet).
var world_claimed:Array[String]=[]
var trails:Dictionary=Trails.empty_progress()
var cup_book:Dictionary={}
const WORLD_CLAIM_LIMIT:=128

func level() -> int:
	return 1 + int(xp / 100.0)

func thresholds() -> Array:
	return GROWTH_THRESHOLDS

func milestones() -> Array:
	return GROWTH_MILESTONES

static func migrated_age(age:float,fast:bool)->float:
	age=clampf(age,0,MAX_RECORDED_AGE)
	if not fast: return age
	for i in range(LEGACY_FAST_THRESHOLDS.size()-1):
		if age<float(LEGACY_FAST_THRESHOLDS[i+1]):
			var fraction:=inverse_lerp(LEGACY_FAST_THRESHOLDS[i],LEGACY_FAST_THRESHOLDS[i+1],age)
			return lerpf(GROWTH_THRESHOLDS[i],GROWTH_THRESHOLDS[i+1],fraction)
	# An already-adult friend remains adult. The optional journey still
	# needs its own 100h equivalent milestone.
	return maxf(age,float(GROWTH_THRESHOLDS[-1]))

func growth_stage_for(age:float) -> int:
	var index:=0
	var limits:=thresholds()
	for i in range(limits.size()):
		if age>=float(limits[i]): index=i
	return index

func growth_stage() -> int:
	return growth_stage_for(growth_seconds)

func stage() -> String:
	return GROWTH_STAGES[growth_stage()]

func growth_remaining() -> float:
	var index:=growth_stage()
	var limits:=thresholds()
	if index>=limits.size()-1:
		return maxf(0,DEPARTURE_SECONDS-growth_seconds)
	return maxf(0.0,float(limits[index+1])-growth_seconds)

func growth_progress() -> float:
	var i:=growth_stage()
	var limits:=thresholds()
	if i>=limits.size()-1:
		return clampf((growth_seconds-float(limits[i]))/(DEPARTURE_SECONDS-float(limits[i])),0,1)
	return clampf((growth_seconds-float(limits[i]))/(float(limits[i+1])-float(limits[i])),0,1)

func grow_active(seconds:float) -> bool:
	if not born or not is_finite(seconds) or seconds<=0.0: return false
	var previous:=growth_stage()
	growth_seconds=minf(MAX_RECORDED_AGE,growth_seconds+seconds)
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
	return play_refusal().is_empty()

func food_refusal()->String:
	if not born or needs[4]<=0: return "unavailable"
	if sleeping: return "sleep"
	if needs[0]>=95: return "full"
	return ""

func play_refusal()->String:
	if not born or needs[4]<=0: return "unavailable"
	if sleeping: return "sleep"
	if needs[4]<60 or diagnosis()!="healthy": return "sick"
	if needs[2]<30: return "tired"
	if needs[0]<18: return "hungry"
	return ""

func movement_factor()->float:
	var e:=float(needs[2])
	var pace:=lerpf(.19,.46,e/30.0) if e<30 else lerpf(.46,1.0,clampf((e-30.0)/45.0,0,1))
	if needs[4]<60 or diagnosis()!="healthy": pace*=.58
	if needs[0]<18: pace*=.8
	return pace*(.73 if growth_stage()==4 else 1.0)

func diagnosis() -> String:
	return Catalog.diagnosis(needs,condition)

func bond_name() -> String:
	if bond>=80: return "Inseparáveis"
	if bond>=50: return "Amizade verdadeira"
	if bond>=20: return "Confiante"
	return "Conhecendo você"

func add_bond(amount:float) -> void:
	bond=clampf(bond+amount,0,100)
	best_bond=maxf(best_bond,bond)

func learned_preference(group:String)->String:
	return Habits.preference(habits,group)

func learn_experience(group:String,key:String)->bool:
	if not born or sleeping or needs[4]<=0: return false
	if group in ["contact","room"] and not Personality.can_idle(needs,sleeping,diagnosis()): return false
	return Habits.observe(habits,group,key)

func quantity(key:String) -> int:
	return maxi(0,int(inventory.get(key,0)))

func buy_item(key:String,count:int=1) -> bool:
	var d:=Catalog.item(key)
	if not born or d.is_empty() or count<1 or count>99 or quantity(key)+count>99 or coins<int(d.price)*count: return false
	coins-=int(d.price)*count
	inventory[key]=quantity(key)+count
	return true

func use_item(key:String) -> Dictionary:
	var d:=Catalog.item(key)
	if not born or sleeping or needs[4]<=0 or d.is_empty() or quantity(key)<=0: return {}
	if d.group=="food" and not food_refusal().is_empty(): return {}
	var changes:Dictionary=d.effects.duplicate()
	var taste:=Catalog.taste(d,species)
	if taste==1:
		changes[0]=float(changes.get(0,0))+10
		changes[3]=float(changes.get(3,0))+7
	elif taste==-1:
		changes[0]=maxf(1,float(changes.get(0,0))-8)
		changes[3]=-3.0
	var before:=diagnosis()
	var benefit:=false
	var gains:=0.0
	for stat in changes:
		if stat>=0 and stat<needs.size() and changes[stat]>0 and needs[stat]<99.5: benefit=true
	if not benefit: return {}
	for stat in changes:
		var old:float=needs[stat]
		needs[stat]=clampf(old+float(changes[stat]),0,100)
		gains+=maxf(0,needs[stat]-old)
	var targeted:bool=d.get("treats","")!="" and d.get("treats","")==before
	if targeted:
		var old:float=needs[4]
		needs[4]=minf(100,old+8)
		gains+=needs[4]-old
	inventory[key]=quantity(key)-1
	xp+=12
	lifetime_care+=1
	if changes.has(0) and changes[0]>0:
		lifetime_meals+=1
		note_daily("food")
	if changes.get(3,0)>0: note_daily("joy")
	add_bond(minf(1,gains/45)*.45+(.15 if taste==1 else 0))
	condition=diagnosis()
	if d.group=="food" and taste>=0: learn_experience("food",key)
	return {"taste":taste,"targeted":targeted,"name":d.name,"group":d.group,"remaining":quantity(key)}

func equip_decor(key:String) -> bool:
	var d:=Catalog.decor(key)
	if not born or d.is_empty(): return false
	if not key in decor_owned:
		if coins<int(d.price): return false
		coins-=int(d.price)
		decor_owned.append(key)
	room_decor=key
	sync_current()
	return true

func achievement_progress(key:String) -> int:
	match key:
		"care": return lifetime_care
		"food": return lifetime_meals
		"games": return games_played
		"elements": return discovered_count()
		"bond":
			var high:=maxf(bond,best_bond)
			for d in collection.values(): high=maxf(high,float(d.get("bond",0)))
			for d in legacy: high=maxf(high,float(d.get("bond",0)))
			return floori(high)
		"journey":
			var n:=0
			for d in legacy:
				if d.get("outcome")=="journey": n+=1
			return n
	return 0

func claim_achievement(key:String) -> bool:
	if key in achievement_claimed: return false
	for a in Catalog.ACHIEVEMENTS:
		if a.key==key and achievement_progress(key)>=int(a.goal):
			achievement_claimed.append(key)
			coins+=int(a.reward)
			return true
	return false

func care_priority() -> int:
	return Guide.priority(needs,diagnosis(),sleeping)

func care_warning() -> String:
	return Guide.warning(needs,diagnosis(),sleeping)

func care_room() -> int:
	return Guide.room_for(care_priority())

func food_cost() -> int:
	return 5 if coins>=5 else 0

func potion_cost() -> int:
	return 8 if coins>=8 else 0

func export_backup(path:String) -> bool:
	var file:=FileAccess.open(path,FileAccess.WRITE)
	if file==null: return false
	file.store_string(JSON.stringify(export_snapshot()))
	file.flush()
	file.close()
	return true

func import_backup(path:String, now:float) -> bool:
	if not FileAccess.file_exists(path): return false
	var file:=FileAccess.open(path,FileAccess.READ)
	if file==null: return false
	var text:=file.get_as_text()
	file.close()
	if not save_payload_valid(text): return false
	# Preserve the current save as .bak before replacing it.
	if FileAccess.file_exists(save_path) and save_payload_valid(FileAccess.get_file_as_string(save_path)):
		DirAccess.copy_absolute(ProjectSettings.globalize_path(save_path),ProjectSettings.globalize_path(save_path+".bak"))
	var out:=FileAccess.open(save_path+".import.tmp",FileAccess.WRITE)
	if out==null: return false
	out.store_string(text)
	out.flush()
	out.close()
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(save_path+".import.tmp"),ProjectSettings.globalize_path(save_path))!=OK: return false
	return load_save(now)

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
	dash_records.clear()
	element_records.clear()
	medal_claimed.clear()
	garden_plots=[{},{},{}]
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
	lifetime_meals=0
	inventory=Catalog.STARTER.duplicate()
	bond=0.0
	habits={}
	best_bond=0.0
	condition="healthy"
	decor_owned=["classic"]
	room_decor="classic"
	achievement_claimed.clear()
	world_claimed.clear()
	trails=Trails.empty_progress()
	cup_book={}
	needs = [80.0, 85.0, 85.0, 75.0, 100.0, 40.0]
	sleeping = false
	born = true
	last_seen = now
	sync_current()

func snapshot() -> Dictionary:
	return {"species":species,"name":pet_name,"xp":xp,"growth_seconds":growth_seconds,"critical_hours":critical_hours,"needs":needs.duplicate(),"sleeping":sleeping,"last_seen":last_seen,"worn":worn,"generation":generation,"bond":bond,"condition":condition,"room_decor":room_decor,"habits":habits.duplicate(true)}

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
	bond=0.0
	habits={}
	condition="healthy"
	room_decor="classic"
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
	bond=clampf(float(d.get("bond",0)),0,100)
	habits=Habits.sanitize(d.get("habits",{}))
	condition=str(d.get("condition","healthy"))
	room_decor=str(d.get("room_decor","classic"))
	if not room_decor in decor_owned: room_decor="classic"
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
	if trail_ours(): trails.active={}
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
	return daily_game_for(daily_date)

static func daily_game_for(date:String)->String:
	var order:=Games.FEATURED
	var d:=date.split("-")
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

func age_snapshot(d:Dictionary, at:float, guarded:bool=false) -> Dictionary:
	var seen:float=float(d.get("last_seen",at))
	var n:Array=d.needs
	n[4]=clampf(float(n[4]),HEALTH_FLOOR,100.0)
	var passed:=maxf(0.0,at-seen) if at>seen and seen>0 else 0.0
	var hours:=minf(passed/3600.0,168.0)
	var profile_data:Dictionary=PROFILES[int(d.species)]
	var critical:float=float(d.get("critical_hours",0))
	var age:=growth_stage_for(float(d.get("growth_seconds",0)))
	# Guardian care protects absent residents without granting age, XP,
	# rewards or taking away bond. Active care can still lead to fatigue.
	while hours>0.0000001:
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
			critical=minf(168.0,critical+dt)
			var exposed:=maxf(0,critical-CRITICAL_GRACE_HOURS)-maxf(0,before-CRITICAL_GRACE_HOURS)
			n[4]=maxf(HEALTH_FLOOR,float(n[4])-severity*exposed)
		else:
			critical=0
			if n[0]>=35 and n[1]>=35 and n[2]>=30: n[4]=minf(100,float(n[4])+dt*1.8)
	if guarded:
		for i in range(n.size()): n[i]=maxf(float(n[i]),float(GUARDIAN_FLOORS[i]))
		critical=0.0
		d["condition"]="healthy"
	else:
		d["condition"]=Catalog.diagnosis(n,str(d.get("condition","healthy")))
	d["critical_hours"]=critical
	d["needs"]=n
	d["last_seen"]=maxf(at,seen) if seen>0 else at
	return d

func advance(at: float, returning:bool=false) -> void:
	# All residents survive. An inactive resident is always cared for by
	# the guardian; a selected one gets care after a genuine break.
	if not is_finite(at): return
	if born: sync_current()
	for key in collection.keys():
		var is_current:bool=born and int(key)==slot_id
		var row:Dictionary=collection[key]
		var guarded:bool=not is_current or (returning and at-float(row.get("last_seen",at))>=GUARDIAN_MIN_ABSENCE)
		var d:=age_snapshot(row,at,guarded)
		collection[key]=d
		if is_current: activate_slot(int(key))

# Only reached when upgrading a legacy save that already recorded a loss.
# Restore the actual companion, including its memory's bond/XP if available.
func recover_legacy_loss(at:float)->bool:
	if pending_loss.is_empty(): return false
	var rescued:=pending_loss.duplicate(true)
	var slot:=-1
	for i in range(COLLECTION_LIMIT):
		if not collection.has(str(i)): slot=i; break
	if slot<0:
		pending_loss.clear()
		for key in collection.keys():
			if activate_slot(int(key)): return true
		return false
	for i in range(legacy.size()-1,-1,-1):
		var memory:Dictionary=legacy[i]
		if memory.get("outcome")=="neglect" and memory.get("name")==rescued.get("name") and int(memory.get("species",-1))==int(rescued.get("species",-2)) and int(memory.get("generation",0))==int(rescued.get("generation",1)):
			rescued.merge(memory,true)
			legacy.remove_at(i)
			break
	pending_loss.clear()
	initialize_individual(int(rescued.get("species",0)),str(rescued.get("name","Felidraco")),at,slot,int(rescued.get("generation",1)))
	growth_seconds=clampf(float(rescued.get("growth_seconds",0)),0,MAX_RECORDED_AGE)
	xp=maxi(0,int(rescued.get("xp",0)))
	bond=clampf(float(rescued.get("bond",0)),0,100)
	habits=Habits.sanitize(rescued.get("habits",{}))
	worn=str(rescued.get("worn","none"))
	if not worn in wardrobe: worn="none"
	needs=[60.0,60.0,60.0,60.0,80.0,40.0]
	sync_current()
	return true

func care(stat: int, amount: float, cost: int, reward_xp: int = 12, food_key:String="valley_fruit") -> bool:
	if not born or needs[4]<=0 or stat < 0 or stat >= needs.size() or coins < cost or needs[stat] >= 99.5 or amount <= 0.0 or cost < 0:
		return false
	if stat==0 and not food_refusal().is_empty(): return false
	if stat==5 and not can_play(): return false
	coins -= cost
	var actual:=minf(amount,100.0-float(needs[stat]))
	needs[stat] = minf(100.0, needs[stat] + amount)
	xp += reward_xp
	lifetime_care+=1
	add_bond(minf(.45,actual*.012))
	condition=diagnosis()
	if stat==0:
		lifetime_meals+=1
		note_daily("food")
		var food:=Catalog.item(food_key)
		if not food.is_empty() and Catalog.taste(food,species)>=0: learn_experience("food",food_key)
	if stat==3: note_daily("joy")
	return true

func current_mood(ignored: float=0.0) -> String:
	if needs[4]<25: return "sick"
	if sleeping: return "sleep"
	if needs[4]<60 or diagnosis()!="healthy": return "sick"
	if needs[0]<18 or needs[4]<30 or needs[3]<15: return "cry"
	if needs[2]<30: return "tired"
	if needs[1]<27 or needs[0]<36: return "angry"
	if ignored>Personality.attention_seconds(species,growth_stage(),bond) and needs[3]<78: return "attention"
	if needs[3]<40: return "cry"
	return "happy"

func plant_crop(slot:int,key:String,now:float)->bool:
	if not born or slot<0 or slot>=Garden.PLOTS or not garden_plots[slot].is_empty() or not Garden.CROPS.has(key): return false
	var d:Dictionary=Garden.CROPS[key]
	var plot:=Garden.new_plot(key,species,now)
	if coins<int(d.price) or plot.is_empty(): return false
	coins-=int(d.price)
	garden_plots[slot]=plot
	return true

func water_crop(slot:int,now:float)->bool:
	if not born or slot<0 or slot>=Garden.PLOTS or not is_finite(now): return false
	var plot:Dictionary=garden_plots[slot]
	if Garden.phase(plot,now)!="thirsty": return false
	plot.watered=now
	return true

func harvest_crop(slot:int,now:float)->String:
	if not born or slot<0 or slot>=Garden.PLOTS or not is_finite(now): return ""
	var plot:Dictionary=garden_plots[slot]
	if Garden.phase(plot,now)!="ripe": return ""
	var item:String=plot.item
	var amount:int=Garden.CROPS[plot.crop]["yield"]
	if quantity(item)+amount>99: return ""
	inventory[item]=quantity(item)+amount
	garden_plots[slot]={}
	trails.harvests=mini(1000000,int(trails.harvests)+1)
	return item

func favorite_game(game:String)->bool:
	return game==str(profile().favorite) or game==["portals","alchemy","match","mosaic","match","alchemy"][species]

func element_record(which:int,game:String)->int:
	var sheet:Dictionary=element_records.get(str(which),{})
	return int(sheet.get(game,0))

func medal_count(which:int,tier:int)->int:
	var count:=0
	for key in Games.ORDER:
		if Games.medal(element_record(which,key))>=tier: count+=1
	return count

func claim_mastery(which:int,tier:int)->bool:
	if which<0 or which>=SPECIES.size() or tier<1 or tier>3: return false
	var key:="%d:%d" % [which,tier]
	var goal:int=Games.mastery_goal(tier)
	if key in medal_claimed or medal_count(which,tier)<goal: return false
	medal_claimed.append(key)
	coins+=int([0,30,60,120][tier])
	return true

func reward_game(hits: int, game: String="stars",active_seconds:float=0.0,companion_played:=true) -> void:
	if not born or not Games.INFO.has(game): return
	var points := clampi(hits, 0, 20)
	records[game]=maxi(int(records.get(game,0)),points)
	var sheet:Dictionary=element_records.get(str(species),{})
	sheet[game]=maxi(int(sheet.get(game,0)),points)
	element_records[str(species)]=sheet
	games_played+=1
	coins += points * 2
	xp += points * 3
	if points>=10 and game==daily_game(): note_daily("challenge")
	if not companion_played: return
	add_bond(float(points)*.025)
	if points>0:
		note_daily("joy")
		if active_seconds>=8.0 and is_finite(active_seconds): learn_experience("game",game)
	needs[3] = minf(100.0, needs[3] + points * 1.8 * play_drive() * (1.25 if favorite_game(game) else 1.0))
	# Even unsuccessful long sessions consume a little energy; bounded for relaxed puzzles.
	var duration:=clampf(active_seconds,0,75.0) if is_finite(active_seconds) else 0.0
	needs[2] = maxf(0.0, needs[2] - points * 0.7-duration*.08)
	needs[0] = maxf(0.0, needs[0] - points * .36-duration*.025)
	needs[1] = maxf(0.0, needs[1] - points * .16-duration*.009)

func world_reward_eligible(reward:String) -> bool:
	if not born or needs[4]<=0 or not pending_loss.is_empty() or not pending_legacy.is_empty(): return false
	match reward:
		"welcome": return true
		"arcade10":
			for key in Games.ORDER:
				if int(records.get(key,0))>=10: return true
	return false

func claim_world_reward(event:Dictionary) -> bool:
	# Caller must obtain this event from WorldFeed.reward_event (fresh online snapshot).
	var id:Variant=event.get("id")
	var template:Variant=event.get("reward")
	if not WorldFeed.valid_id(id) or not template is String or not WorldFeed.REWARDS.has(template): return false
	if id in world_claimed or world_claimed.size()>=WORLD_CLAIM_LIMIT or not world_reward_eligible(template): return false
	var amount:int=WorldFeed.REWARDS[template]
	coins+=amount
	world_claimed.append(id)
	# Claim marker and reward are written together. Failure rolls both back in memory.
	if not save():
		coins-=amount
		world_claimed.erase(id)
		return false
	return true

func export_snapshot() -> Dictionary:
	# A standalone copy; no account token, audio, or path is part of this format.
	sync_current()
	return {"version":SAVE_VERSION,"born":born,"slot_id":slot_id,"generation":generation,"discovered":discovered,"legacy":legacy,"pending_legacy":pending_legacy,"pending_loss":pending_loss,"critical_hours":critical_hours,"species":species,"name":pet_name,"coins":coins,"xp":xp,"growth_seconds":growth_seconds,"needs":needs,"sleeping":sleeping,"last_seen":last_seen,"sound":sound,"records":records,"dash_records":dash_records,"element_records":element_records,"medal_claimed":medal_claimed,"garden_plots":garden_plots,"games_played":games_played,"collection":collection,"wardrobe":wardrobe,"worn":worn,"daily_date":daily_date,"daily_progress":daily_progress,"daily_claimed":daily_claimed,"lifetime_care":lifetime_care,"lifetime_meals":lifetime_meals,"best_bond":best_bond,"inventory":inventory,"bond":bond,"condition":condition,"room_decor":room_decor,"habits":habits,"decor_owned":decor_owned,"achievement_claimed":achievement_claimed,"world_claimed":world_claimed,"trails":trails,"cup_book":cup_book}.duplicate(true)

static func save_payload_valid(raw:String)->bool:
	var parser:=JSON.new()
	if parser.parse(raw)!=OK or not parser.data is Dictionary: return false
	var d:Dictionary=parser.data
	var version:Variant=d.get("version",0)
	if not (version is int or version is float) or int(version)<7 or int(version)>SAVE_VERSION: return false
	var n:Variant=d.get("needs",[])
	if not n is Array or n.size()!=6: return false
	for item in n:
		if not (item is float or item is int) or not is_finite(float(item)): return false
	return true

func save() -> bool:
	if not born and pending_legacy.is_empty() and collection.is_empty() and legacy.is_empty() and pending_loss.is_empty(): return true
	var file := FileAccess.open(save_path + ".tmp", FileAccess.WRITE)
	if file == null:
		save_error = true
		return false
	file.store_string(JSON.stringify(export_snapshot()))
	file.flush()
	file.close()
	# Never overwrite a known-good backup with the corrupt primary that
	# triggered recovery. Copy/rename atomically; keep the old backup on error.
	if FileAccess.file_exists(save_path) and save_payload_valid(FileAccess.get_file_as_string(save_path)):
		var primary:=ProjectSettings.globalize_path(save_path)
		var backup_tmp:=primary+".bak.tmp"
		if DirAccess.copy_absolute(primary,backup_tmp)==OK:
			DirAccess.rename_absolute(backup_tmp,primary+".bak")
	var err := DirAccess.rename_absolute(ProjectSettings.globalize_path(save_path + ".tmp"), ProjectSettings.globalize_path(save_path))
	save_error = err != OK
	return not save_error

func load_save(now: float) -> bool:
	# Main save first, then the rotating backup. Older save versions are
	# migrated in place: every field below already falls back to a safe
	# default when it did not exist yet.
	for path in [save_path,save_path+".bak"]:
		if _load_from(path,now): return true
	return false

func _load_from(path:String, now: float) -> bool:
	if not FileAccess.file_exists(path): return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null: return false
	var data = JSON.parse_string(file.get_as_text())
	if not data is Dictionary: return false
	var version:int=int(data.get("version",0))
	if version<7 or version>SAVE_VERSION: return false
	var fast:bool=version<SAVE_VERSION and legacy_fast_growth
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
	growth_seconds=migrated_age(float(data.get("growth_seconds",0.0)),fast)
	critical_hours=maxf(0,float(data.get("critical_hours",0)))
	bond=clampf(float(data.get("bond",0)),0,100)
	habits=Habits.sanitize(data.get("habits",{}))
	condition=str(data.get("condition","healthy"))
	room_decor=str(data.get("room_decor","classic"))
	needs = []
	for item in raw: needs.append(clampf(float(item), 0.0, 100.0))
	sleeping = bool(data.get("sleeping",false))
	last_seen = minf(now,maxf(0.0,float(data.get("last_seen",now))))
	sound = bool(data.get("sound",true))
	records={}
	var stored_records=data.get("records",{})
	if stored_records is Dictionary:
		for key in Games.HISTORICAL:
			if stored_records.has(key): records[key]=clampi(int(stored_records.get(key,0)),0,20)
	dash_records={}
	var stored_dash:Variant=data.get("dash_records",{})
	if stored_dash is Dictionary:
		for i in range(SPECIES.size()):
			var row:Variant=stored_dash.get(str(i),{})
			if row is Dictionary and not row.is_empty():
				var crystals:Variant=row.get("crystals",0)
				var meters:Variant=row.get("meters",0)
				if (crystals is int or crystals is float) and (meters is int or meters is float) and is_finite(float(crystals)) and is_finite(float(meters)):
					dash_records[str(i)]={"crystals":clampi(int(crystals),0,1000000),"meters":clampi(int(meters),0,1000000)}
	element_records={}
	var er=data.get("element_records",{})
	if er is Dictionary:
		for i in range(SPECIES.size()):
			var sheet=er.get(str(i),{})
			if not sheet is Dictionary: continue
			var clean:Dictionary={}
			for key in Games.HISTORICAL:
				if sheet.has(key): clean[key]=clampi(int(sheet[key]),0,20)
			if not clean.is_empty(): element_records[str(i)]=clean
	medal_claimed=[]
	var mc=data.get("medal_claimed",[])
	if mc is Array:
		for i in range(SPECIES.size()):
			for tier in range(1,4):
				var key:="%d:%d" % [i,tier]
				if key in mc: medal_claimed.append(key)
	garden_plots=[{},{},{}]
	var gp=data.get("garden_plots",[])
	if gp is Array:
		for i in range(mini(Garden.PLOTS,gp.size())):
			garden_plots[i]=Garden.sanitize(gp[i],now)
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
			collection[str(key)]={"species":clampi(int(d.get("species",0)),0,SPECIES.size()-1),"name":str(d.get("name",SPECIES[clampi(int(d.get("species",0)),0,SPECIES.size()-1)].name)).substr(0,18),"generation":maxi(1,int(d.get("generation",1))),"xp":maxi(0,int(d.get("xp",0))),"growth_seconds":migrated_age(float(d.get("growth_seconds",0.0)),fast),"critical_hours":maxf(0,float(d.get("critical_hours",0.0))),"needs":n,"sleeping":bool(d.get("sleeping",false)),"last_seen":minf(now,maxf(0,float(d.get("last_seen",now)))),"worn":str(d.get("worn","none")),"bond":clampf(float(d.get("bond",0)),0,100),"condition":str(d.get("condition","healthy")),"room_decor":str(d.get("room_decor","classic")),"habits":Habits.sanitize(d.get("habits",{}))}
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
			legacy.append({"outcome":str(m.get("outcome","journey")),"species":clampi(int(m.get("species",0)),0,SPECIES.size()-1),"name":str(m.get("name","Felidraco")).substr(0,18),"growth_seconds":migrated_age(float(m.get("growth_seconds",0)),fast),"xp":maxi(0,int(m.get("xp",0))),"generation":maxi(1,int(m.get("generation",1))),"worn":str(m.get("worn","none")),"bond":clampf(float(m.get("bond",0)),0,100),"habits":Habits.sanitize(m.get("habits",{}))})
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
		pending_loss={"name":str(loss.get("name",pet_name)).substr(0,18),"species":clampi(int(loss.get("species",species)),0,5),"growth_seconds":migrated_age(float(loss.get("growth_seconds",0)),fast),"generation":maxi(1,int(loss.get("generation",1))),"outcome":"neglect","habits":Habits.sanitize(loss.get("habits",{}))}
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
	lifetime_meals=maxi(0,int(data.get("lifetime_meals",0)))
	best_bond=clampf(float(data.get("best_bond",0)),0,100)
	inventory={}
	var inv=data.get("inventory",{})
	if inv is Dictionary:
		for item in Catalog.ITEMS:
			inventory[item.key]=clampi(int(inv.get(item.key,0)),0,99)
	decor_owned=["classic"]
	var stored_decor=data.get("decor_owned",[])
	if stored_decor is Array:
		for d in Catalog.DECOR:
			if d.key!="classic" and d.key in stored_decor: decor_owned.append(d.key)
	if not room_decor in decor_owned: room_decor="classic"
	achievement_claimed=[]
	var ac=data.get("achievement_claimed",[])
	if ac is Array:
		for a in Catalog.ACHIEVEMENTS:
			if a.key in ac: achievement_claimed.append(a.key)
	world_claimed=[]
	var wc:Variant=data.get("world_claimed",[])
	if wc is Array:
		for id in wc:
			if WorldFeed.valid_id(id) and not id in world_claimed: world_claimed.append(id)
			if world_claimed.size()>=WORLD_CLAIM_LIMIT: break
	trails=Trails.sanitize(data.get("trails",{}))
	cup_book=CupJournal.sanitize(data.get("cup_book",{}))
	ensure_daily()
	born = bool(data.get("born",true)) and pending_legacy.is_empty() and pending_loss.is_empty()
	if not pending_loss.is_empty(): recover_legacy_loss(now)
	advance(now,true)
	if born: sync_current()
	if not trails.active.is_empty():
		var owner:Dictionary=collection.get(str(trails.active.slot),{})
		if owner.is_empty() or int(owner.species)!=int(trails.active.species) or int(owner.generation)!=int(trails.active.generation): trails.active={}
	return true

# Expedition state lives in the same atomic snapshot as its rewards and needs.
# Nothing is charged by merely opening or leaving the view.
func trail_unlocked(region:int)->bool:
	return region>=0 and region<Trails.REGION_COUNT and (region==0 or int(trails.medals[region-1])>0)

func trail_ours()->bool:
	var r:Dictionary=trails.active
	return born and not r.is_empty() and int(r.slot)==slot_id and int(r.species)==species and int(r.generation)==generation

func trail_refusal(starting:bool=false)->String:
	var reason:=play_refusal()
	if not reason.is_empty(): return reason
	if starting and needs[2]<45: return "tired"
	if starting and needs[0]<30: return "hungry"
	return ""

func start_trail(region:int,variant:int=-1)->bool:
	if not born or not trails.active.is_empty() or not trail_unlocked(region) or not trail_refusal(true).is_empty(): return false
	var mode:=posmod(int(trails.clears[region]),Trails.VARIANTS) if variant<0 else variant
	var route:=Trails.fresh_run(region,mode,slot_id,generation,species)
	if route.is_empty(): return false
	trails.active=route
	return true

func abandon_trail()->bool:
	if trails.active.is_empty(): return false
	trails.active={}
	return true

func trail_boost()->bool:
	if not trail_ours() or not trail_refusal().is_empty() or trails.active.boost or needs[5]<10: return false
	trails.active.boost=true
	trails.active.steps=int(trails.active.steps)+4
	needs[5]=maxf(0,float(needs[5])-10)
	return true

func trail_move(target:int)->Dictionary:
	if not trail_ours(): return {"status":"owner"}
	var reason:=trail_refusal()
	if not reason.is_empty(): return {"status":"care","reason":reason}
	var r:Dictionary=trails.active
	var layout:=Trails.board(r.region,r.variant)
	if not Trails.adjacent(int(r.pos),target): return {"status":"adjacent"}
	var tile:String=layout[target]
	var cost:=Trails.tile_cost(tile,species)
	if cost<=0: return {"status":"wall"}
	if tile=="O" and int(r.runes)!=7: return {"status":"closed"}
	if cost>int(r.steps): return {"status":"budget"}
	r.steps=int(r.steps)-cost
	r.pos=target
	r.moves=int(r.moves)+1
	var bit:=Trails.rune_bit(layout,target)
	var found:=bit!=0 and (int(r.runes)&bit)==0
	r.runes=int(r.runes)|bit
	var chest:bool=tile=="+" and not r.chest
	if chest: r.chest=true
	# Every traversed movement costs energy; elemental affinity rewards care
	# and planning. A pause/back never rerolls or gives resources.
	needs[2]=maxf(0,float(needs[2])-.44*cost)
	needs[0]=maxf(0,float(needs[0])-.17*cost)
	needs[1]=maxf(0,float(needs[1])-.10*cost)
	if tile=="O" and int(r.runes)==7: return finish_trail()
	if int(r.steps)==0 and (r.boost or needs[5]<10):
		trails.active={}
		return {"status":"exhausted","runes":Trails.rune_count(r.runes),"region":r.region}
	return {"status":"move","rune":found,"chest":chest,"cost":cost,"affinity":Trails.ELEMENTS.find(tile)==species}

func finish_trail()->Dictionary:
	if not trail_ours(): return {}
	var r:Dictionary=trails.active
	var layout:=Trails.board(r.region,r.variant)
	if layout[int(r.pos)]!="O" or int(r.runes)!=7: return {}
	var region:int=r.region
	var medal:=Trails.medal(r)
	var first:=int(trails.medals[region])==0
	var improved:=medal>int(trails.medals[region])
	var info:Dictionary=Trails.REGION_DATA[region]
	var prize:int=(int(info.prize) if first else 8+region*2)+(6 if r.chest else 0)
	var item:String=info.item if r.chest else ""
	if not item.is_empty() and quantity(item)<99: inventory[item]=quantity(item)+1
	elif not item.is_empty(): item=""
	trails.medals[region]=maxi(medal,int(trails.medals[region]))
	trails.clears[region]=mini(1000000,int(trails.clears[region])+1)
	trails.active={} # consume before reporting; a second finish cannot pay
	coins+=prize
	xp+=12+medal*5
	needs[3]=minf(100,float(needs[3])+8+medal*3)
	add_bond(.7+medal*.25)
	note_daily("joy")
	sync_current()
	return {"status":"won","region":region,"medal":medal,"first":first,"improved":improved,
		"coins":prize,"item":item,"remaining":int(r.steps),"chest":r.chest}

func trail_progress(key:String)->int:
	match key:
		"meal": return lifetime_meals
		"care": return lifetime_care
		"bond": return achievement_progress("bond")
		"harvest": return int(trails.harvests)
		"discovery": return discovered_count()
		"regions","gold":
			var count:=0
			for medal in trails.medals:
				if int(medal)>=(3 if key=="gold" else 1): count+=1
			return count
		"bronze","silver":
			var count:=0
			for game in Games.ORDER:
				if Games.medal(int(records.get(game,0)))>=(2 if key=="silver" else 1): count+=1
			return count
	return 0

func chapter_ready()->bool:
	var chapter:int=trails.chapter
	if not born or chapter>=Trails.CHAPTERS.size(): return false
	for goal in Trails.CHAPTERS[chapter].goals:
		if trail_progress(goal[0])<int(goal[1]): return false
	return true

func claim_chapter()->bool:
	if not chapter_ready(): return false
	var chapter:int=trails.chapter
	trails.chapter=chapter+1
	coins+=int(Trails.CHAPTERS[chapter].coins)
	inventory["valley_fruit"]=mini(99,quantity("valley_fruit")+2)
	return true


func dash_best(which:int)->Dictionary:
	return dash_records.get(str(which),{"crystals":0,"meters":0}).duplicate()

func reward_dash(crystal_count:int,distance_m:int,companion_played:=true)->Dictionary:
	if not born or needs[4]<=0: return {}
	var crystals:=clampi(crystal_count,0,1000000)
	var meters:=clampi(distance_m,0,1000000)
	var best:=dash_best(species)
	var improved:bool=crystals>int(best.crystals) or meters>int(best.meters)
	dash_records[str(species)]={"crystals":maxi(crystals,int(best.crystals)),"meters":maxi(meters,int(best.meters))}
	var points:=Games.dash_points(crystals)
	records["dash"]=maxi(points,int(records.get("dash",0)))
	var sheet:Dictionary=element_records.get(str(species),{})
	sheet["dash"]=maxi(points,int(sheet.get("dash",0)))
	element_records[str(species)]=sheet
	# One crystal is one coin, bounded per run; records never stop at 20.
	# Exertion is already charged during the run; do not charge a second time.
	var prize:=mini(100,crystals)
	var earned_xp:=mini(150,crystals*2)
	coins+=prize
	xp+=earned_xp
	games_played+=1
	if crystals>0 and companion_played:
		note_daily("joy")
		if meters>=30: learn_experience("game","dash")
		add_bond(minf(1.4,float(crystals)*.025))
		needs[3]=minf(100,float(needs[3])+minf(38,float(crystals)*.65)*play_drive())
	if points>=10 and daily_game()=="dash": note_daily("challenge")
	sync_current()
	return {"coins":prize,"xp":earned_xp,"points":points,"record":improved,"best":dash_best(species)}

# New trials have their own placement rewards; do not inject incompatible
# keys into old competition/ranking/cloud record schemas.
func reward_trial(rank:int,seconds:float,companion_played:bool)->int:
	if not born:return 0
	var points:int=[20,12,7,3][clampi(rank,1,4)-1]
	var duration:=clampf(seconds,0,100) if is_finite(seconds) else 0.0
	var award:=points*2
	coins+=award;xp+=points*3;games_played+=1
	if companion_played:
		add_bond(float(points)*.025)
		note_daily("joy")
		needs[3]=minf(100.0,float(needs[3])+points*1.8*play_drive())
		needs[2]=maxf(0,float(needs[2])-points*.7-duration*.08)
		needs[0]=maxf(0,float(needs[0])-points*.36-duration*.025)
		needs[1]=maxf(0,float(needs[1])-points*.16-duration*.009)
	return award
