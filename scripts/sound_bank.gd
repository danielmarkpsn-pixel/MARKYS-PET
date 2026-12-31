extends RefCounted
## Licensed interface sounds complement the original creature/room Foley.
## Every variant is a different recording, not merely another pitch.
const VARIANTS := {
	"ui": [preload("res://assets/foley/kenney/click_001.wav"),preload("res://assets/foley/kenney/click_002.wav"),preload("res://assets/foley/kenney/click_003.wav"),preload("res://assets/foley/kenney/click_004.wav"),preload("res://assets/foley/kenney/click_005.wav")],
	"select": [preload("res://assets/foley/kenney/select_001.wav"),preload("res://assets/foley/kenney/pluck_001.wav")],
	"door": [preload("res://assets/foley/kenney/switch_001.wav"),preload("res://assets/foley/kenney/switch_002.wav")],
	"toggle": [preload("res://assets/foley/kenney/toggle_001.wav")],
	"tile": [preload("res://assets/foley/tile.wav"),preload("res://assets/foley/kenney/pluck_001.wav")],
	"confirm": [preload("res://assets/foley/kenney/confirmation_001.wav"),preload("res://assets/foley/kenney/confirmation_002.wav"),preload("res://assets/foley/kenney/confirmation_003.wav")],
	"drop": [preload("res://assets/foley/kenney/drop_001.wav"),preload("res://assets/foley/kenney/drop_002.wav")],
	"open": [preload("res://assets/foley/kenney/maximize_001.wav")],
	"close": [preload("res://assets/foley/kenney/minimize_001.wav")],
	"error": [preload("res://assets/foley/kenney/error_001.wav")],
	"bite": [preload("res://assets/foley/bite_01.wav"),preload("res://assets/foley/bite_02.wav")]
}
var previous:Dictionary={}

func choose(kind:String,fallback:AudioStream,rng:RandomNumberGenerator)->AudioStream:
	var pool:Array=VARIANTS.get(kind,[])
	if pool.is_empty(): return fallback
	var index:=rng.randi_range(0,pool.size()-1)
	if pool.size()>1 and index==int(previous.get(kind,-1)):
		index=(index+rng.randi_range(1,pool.size()-1))%pool.size()
	previous[kind]=index
	return pool[index]
