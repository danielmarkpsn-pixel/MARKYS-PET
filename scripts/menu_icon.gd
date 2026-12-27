extends Control

# Enamel-and-gold menu emblems generated for the dragon kingdom template.
# One atlas, 4x4 cells of 256px; names keep call sites readable.
const ATLAS := preload("res://assets/menu_icons.webp")
const INDEX := {
	"bed": 0, "food": 1, "bath": 2, "garden": 3,
	"game": 4, "heart": 5, "egg": 6, "book": 7,
	"brush": 8, "camera": 9, "gear": 10, "trophy": 11,
	"coin": 12, "clinic": 13, "market": 14, "echo": 15,
}
var kind := "egg"

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var i: int = int(INDEX.get(kind, 6))
	var region := Rect2(Vector2(i % 4, i / 4) * 256.0, Vector2(256, 256))
	var side := minf(size.x, size.y)
	var rect := Rect2((size - Vector2(side, side)) / 2.0, Vector2(side, side))
	draw_texture_rect_region(ATLAS, rect, region)
