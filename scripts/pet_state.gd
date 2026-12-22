extends RefCounted
class_name PetState

const SAVE_PATH := "user://markys_pet.json"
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

func level() -> int:
	return 1 + int(xp / 100.0)

func stage() -> String:
	if level() >= 8: return "Adulto"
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
	needs = [80.0, 85.0, 85.0, 75.0, 100.0, 40.0]
	sleeping = false
	born = true
	last_seen = now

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
	coins += points * 2
	xp += points * 3
	needs[3] = minf(100.0, needs[3] + points * 1.8)
	needs[2] = maxf(0.0, needs[2] - points * 0.7)
	needs[0] = maxf(0.0, needs[0] - points * .36)
	needs[1] = maxf(0.0, needs[1] - points * .16)

func save() -> bool:
	if not born: return true
	var file := FileAccess.open(save_path + ".tmp", FileAccess.WRITE)
	if file == null:
		save_error = true
		return false
	file.store_string(JSON.stringify({"version":1,"species":species,"name":pet_name,"coins":coins,"xp":xp,"needs":needs,"sleeping":sleeping,"last_seen":last_seen,"sound":sound,"records":records,"games_played":games_played}))
	file.flush()
	file.close()
	var err := DirAccess.rename_absolute(ProjectSettings.globalize_path(save_path + ".tmp"), ProjectSettings.globalize_path(save_path))
	save_error = err != OK
	return not save_error

func load_save(now: float) -> bool:
	if not FileAccess.file_exists(save_path):
		# Desktop Godot derives user:// from the display name; migrate the old save
		# only when no new save exists. Android retains the package identifier.
		if save_path==SAVE_PATH and OS.get_name() in ["Windows","macOS","Linux"]:
			var destination:=ProjectSettings.globalize_path(save_path)
			var old:=destination.get_base_dir().get_base_dir().path_join("MARKYS PET").path_join("markys_pet.json")
			if FileAccess.file_exists(old):
				DirAccess.copy_absolute(old,destination)
	if not FileAccess.file_exists(save_path): return false
	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null: return false
	var data = JSON.parse_string(file.get_as_text())
	if not data is Dictionary or data.get("version",0) != 1: return false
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
	born = true
	advance(now)
	return true
