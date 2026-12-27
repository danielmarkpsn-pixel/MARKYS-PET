extends Control
# Generated enamel-and-gold emblems for the ten arcade stations.
const ATLAS := preload("res://assets/game_icons.webp")
const ORDER := ["stars","catch","runner","memory","rhythm","runes","alchemy","mosaic","fusion","portals"]
var station := "stars"
var species := 0
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
func _draw() -> void:
	var i := ORDER.find(station)
	if i < 0: i = 0
	var region := Rect2(Vector2(i % 5, i / 5) * 256.0, Vector2(256, 256))
	var side := minf(size.x, size.y)
	var rect := Rect2((size - Vector2(side, side)) / 2.0, Vector2(side, side))
	draw_texture_rect_region(ATLAS, rect, region)
