extends RefCounted
class_name PetState

const SAVE_PATH := "user://encantics_prototype_05.json"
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
const RATES := [2.5, 1.5, 2.0, 2.0, 0.0, 1.0]
var species := 0
var pet_name := ""
var coins := 100
var xp := 0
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
var wardrobe: Array[String] = ["none"]
var worn := "none"
var daily_date := ""
var daily_progress: Dictionary = {}
var daily_claimed: Array[String] = []
var lifetime_care := 0

func level() -> int:
	return 1 + int(xp / 100.0)

func stage() -> String:
	if level() >= 8: return "Guardião"
	if level() >= 3: return "Jovem"
	return "Bebê"

func start(index: int, given_name: String, now: float) -> void:
	species = clampi(index, 0, SPECIES.size()-1)
	pet_name = given_name.strip_edges().substr(0, 18)
	if pet_name.is_empty(): pet_name = SPECIES[species].name
	coins = 100
	xp = 0
	records.clear()
	games_played=0
	collection.clear()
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
	return {"species":species,"name":pet_name,"xp":xp,"needs":needs.duplicate(),"sleeping":sleeping,"last_seen":last_seen,"worn":worn}

func sync_current() -> void:
	if born: collection[str(species)]=snapshot()

func owns(index:int) -> bool:
	return born and (index==species or collection.has(str(index)))

func owned_count() -> int:
	sync_current()
	return collection.size()

func adopt_extra(index:int,given_name:String,at:float) -> bool:
	if not born or index<0 or index>=SPECIES.size() or owns(index) or coins<EGG_PRICE: return false
	advance(at)
	sync_current()
	coins-=EGG_PRICE
	species=index
	pet_name=given_name.strip_edges().substr(0,18)
	if pet_name.is_empty(): pet_name=SPECIES[index].name
	xp=0
	needs=[80.0,85.0,85.0,75.0,100.0,40.0]
	sleeping=false
	worn="none"
	last_seen=at
	sync_current()
	return true

func switch_to(index:int,at:float) -> bool:
	if not owns(index): return false
	if index==species: return true
	advance(at)
	sync_current()
	var d:Dictionary=collection[str(index)]
	species=index
	pet_name=str(d.name)
	xp=int(d.xp)
	needs=d.needs.duplicate()
	sleeping=bool(d.sleeping)
	last_seen=float(d.last_seen)
	worn=str(d.get("worn","none"))
	if not worn in wardrobe: worn="none"
	advance(at)
	sync_current()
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

func advance(now: float) -> void:
	if not born: return
	if last_seen <= 0.0:
		last_seen = now
		return
	if now <= last_seen: return
	# Real-time needs, with a humane 48-hour cap. The pet cannot die.
	var hours := minf((now - last_seen) / 3600.0, 48.0)
	for i in range(needs.size()):
		if i == 2 and sleeping:
			needs[i] = minf(100.0, needs[i] + hours * 25.0)
		else:
			needs[i] = clampf(float(needs[i]) - hours * float(RATES[i]), 0.0, 100.0)
	if needs[0] < 20.0 or needs[1] < 20.0 or needs[2] < 20.0:
		needs[4] = maxf(15.0, needs[4] - hours * 2.0)
	else:
		needs[4] = minf(100.0, needs[4] + hours * 0.4)
	last_seen = now

func care(stat: int, amount: float, cost: int, reward_xp: int = 12) -> bool:
	if not born or stat < 0 or stat >= needs.size() or coins < cost or needs[stat] >= 99.5 or amount <= 0.0 or cost < 0:
		return false
	coins -= cost
	needs[stat] = minf(100.0, needs[stat] + amount)
	xp += reward_xp
	lifetime_care+=1
	if stat==0: note_daily("food")
	if stat==3: note_daily("joy")
	return true

func current_mood(ignored: float=0.0) -> String:
	if sleeping: return "sleep"
	if needs[0]<18 or needs[4]<30 or needs[3]<15: return "cry"
	if needs[2]<30: return "tired"
	if needs[1]<27 or needs[0]<36: return "angry"
	if ignored>45 and needs[3]<70: return "attention"
	if needs[3]<40: return "cry"
	return "happy"

func reward_game(hits: int, game: String="stars") -> void:
	var points := clampi(hits, 0, 20)
	records[game]=maxi(int(records.get(game,0)),points)
	games_played+=1
	if points>0: note_daily("joy")
	if points>=10 and game==daily_game(): note_daily("challenge")
	coins += points * 2
	xp += points * 3
	needs[3] = minf(100.0, needs[3] + points * 1.8)
	needs[2] = maxf(0.0, needs[2] - points * 0.7)
	needs[0] = maxf(0.0, needs[0] - points * .36)
	needs[1] = maxf(0.0, needs[1] - points * .16)

func save() -> bool:
	if not born: return true
	sync_current()
	var file := FileAccess.open(save_path + ".tmp", FileAccess.WRITE)
	if file == null:
		save_error = true
		return false
	file.store_string(JSON.stringify({"version":5,"species":species,"name":pet_name,"coins":coins,"xp":xp,"needs":needs,"sleeping":sleeping,"last_seen":last_seen,"sound":sound,"records":records,"games_played":games_played,"collection":collection,"wardrobe":wardrobe,"worn":worn,"daily_date":daily_date,"daily_progress":daily_progress,"daily_claimed":daily_claimed,"lifetime_care":lifetime_care}))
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
	if not data is Dictionary or data.get("version",0) != 5: return false
	var raw = data.get("needs",[])
	if not raw is Array or raw.size() != 6: return false
	for item in raw:
		if not item is float and not item is int: return false
	species = clampi(int(data.get("species",0)),0,SPECIES.size()-1)
	pet_name = str(data.get("name","")).strip_edges().substr(0,18)
	if pet_name.is_empty(): pet_name = SPECIES[species].name
	coins = maxi(0, int(data.get("coins",100)))
	xp = maxi(0, int(data.get("xp",0)))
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
			collection[str(key)]={"species":int(key),"name":str(d.get("name",SPECIES[int(key)].name)).substr(0,18),"xp":maxi(0,int(d.get("xp",0))),"needs":n,"sleeping":bool(d.get("sleeping",false)),"last_seen":minf(now,maxf(0,float(d.get("last_seen",now)))),"worn":str(d.get("worn","none"))}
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
	born = true
	advance(now)
	sync_current()
	return true
