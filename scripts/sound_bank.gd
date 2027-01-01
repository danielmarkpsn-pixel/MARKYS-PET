extends RefCounted
## Recorded CC0 Foley pools (see docs/SONS-FONTES-E-LICENCAS.md).
## Every variant is a different recording, not merely another pitch.
const VARIANTS := {
	"ui": [preload("res://assets/foley/ui_1.ogg"),preload("res://assets/foley/ui_2.ogg"),preload("res://assets/foley/ui_3.ogg"),preload("res://assets/foley/ui_4.ogg")],
	"select": [preload("res://assets/foley/select_1.ogg"),preload("res://assets/foley/select_2.ogg")],
	"door": [preload("res://assets/foley/door_1.ogg"),preload("res://assets/foley/door_2.ogg")],
	"toggle": [preload("res://assets/foley/toggle_1.ogg")],
	"tile": [preload("res://assets/foley/tile_1.ogg"),preload("res://assets/foley/tile_2.ogg")],
	"confirm": [preload("res://assets/foley/confirm_1.ogg"),preload("res://assets/foley/confirm_2.ogg"),preload("res://assets/foley/confirm_3.ogg")],
	"coin": [preload("res://assets/foley/coin_1.ogg"),preload("res://assets/foley/coin_2.ogg"),preload("res://assets/foley/coin_3.ogg")],
	"drop": [preload("res://assets/foley/drop_1.ogg"),preload("res://assets/foley/drop_2.ogg")],
	"open": [preload("res://assets/foley/open_1.ogg"),preload("res://assets/foley/open_2.ogg")],
	"close": [preload("res://assets/foley/close_1.ogg")],
	"error": [preload("res://assets/foley/error_1.ogg")],
	"bite": [preload("res://assets/foley/bite_1.ogg"),preload("res://assets/foley/bite_2.ogg"),preload("res://assets/foley/bite_3.ogg")],
	"footstep": [preload("res://assets/foley/footstep_1.ogg"),preload("res://assets/foley/footstep_2.ogg"),preload("res://assets/foley/footstep_3.ogg")],
	"splash": [preload("res://assets/foley/splash_1.ogg"),preload("res://assets/foley/splash_2.ogg"),preload("res://assets/foley/splash_3.ogg")],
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
