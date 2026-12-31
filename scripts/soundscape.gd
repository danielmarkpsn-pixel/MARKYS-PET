extends Node
## Persistent, two-deck soundtrack. UI rebuilds never own these players.
const TRACKS := {
	"home": preload("res://assets/music/home.ogg"),
	"arcade": preload("res://assets/music/arcade.ogg"),
	"night": preload("res://assets/music/night.ogg")
}
const MUSIC_DB := {"home": -12.0, "arcade": -11.0, "night": -18.0}
const ARCADE_SCREENS := ["arcade_menu","arcade_detail","arcade_tutorial","competition_cup","game","result","trials_menu","trials_detail","trials_room","trials_game","trials_result"]
var decks: Array[AudioStreamPlayer] = []
var deck_keys: Array[String] = ["",""]
var gains := [0.0,0.0]
var desired := ""
var active_deck := -1
var duck_gain := 1.0
var ducking := false
var changes := 0

static func track_for(screen:String, sleeping:bool)->String:
	if screen in ["echo","parent_gate"]: return ""
	if screen in ARCADE_SCREENS: return "arcade"
	if screen in ["house","routine","settings"] and sleeping: return "night"
	return "home"

static func ensure_buses()->void:
	for bus_name in ["Music","Effects","Creature"]:
		if AudioServer.get_bus_index(bus_name)>=0: continue
		AudioServer.add_bus()
		var index:=AudioServer.bus_count-1
		AudioServer.set_bus_name(index,bus_name)
		AudioServer.set_bus_send(index,"Master")

func _ready()->void:
	ensure_buses()
	for i in range(2):
		var deck:=AudioStreamPlayer.new()
		deck.bus="Music"
		deck.volume_db=-80.0
		add_child(deck)
		decks.append(deck)
	for track in TRACKS.values():
		track.loop=true

func set_scene(screen:String,sleeping:bool,enabled:bool,focused:bool)->void:
	var next:=track_for(screen,sleeping) if enabled and focused else ""
	if next==desired: return
	desired=next
	changes+=1
	if desired.is_empty():
		# Recording, mute and application suspension must be silent immediately.
		active_deck=-1
		for i in range(decks.size()):
			decks[i].stop()
			decks[i].stream=null
			deck_keys[i]=""
			gains[i]=0.0
		return
	if DisplayServer.get_name()=="headless": return
	var existing:=deck_keys.find(desired)
	if existing>=0 and decks[existing].playing:
		active_deck=existing
		return
	active_deck=0 if active_deck!=0 else 1
	var deck:=decks[active_deck]
	deck.stop()
	deck.stream=TRACKS[desired]
	deck_keys[active_deck]=desired
	gains[active_deck]=0.0
	deck.volume_db=-80.0
	deck.play()

func _process(delta:float)->void:
	duck_gain=move_toward(duck_gain,0.36 if ducking else 1.0,delta*(5.0 if ducking else 1.7))
	for i in range(decks.size()):
		var deck:=decks[i]
		if deck_keys[i].is_empty(): continue
		var goal:=1.0 if i==active_deck else 0.0
		gains[i]=move_toward(float(gains[i]),goal,delta/1.15)
		var gain:=float(gains[i])
		deck.volume_db=float(MUSIC_DB[deck_keys[i]])+linear_to_db(maxf(0.0001,gain*duck_gain))
		if goal==0.0 and gain<=0.0:
			deck.stop()
			deck.stream=null
			deck_keys[i]=""
