extends Control

# Enamel-and-gold menu emblems generated for the dragon kingdom template.
# Two atlases, 4x4 cells of 256px; names keep call sites readable.
# menu_icons.webp: care/room emblems. kingdom_icons.webp (lote 2 da
# varredura de genéricos): logo, rede/mural/conta/cofre, desafio, jornada,
# decoração, conquistas, duelo, centelha, saudação, medalhas e troféu —
# substituem o glifo losango desenhado em código.
const ATLAS := preload("res://assets/menu_icons.webp")
const KINGDOM_ATLAS := preload("res://assets/kingdom_icons.webp")
const INDEX := {
	"bed": 0, "food": 1, "bath": 2, "garden": 3,
	"game": 4, "heart": 5, "egg": 6, "book": 7,
	"brush": 8, "camera": 9, "gear": 10, "trophy": 11,
	"coin": 12, "clinic": 13, "market": 14, "echo": 15,
}
const KINGDOM_INDEX := {
	"logo": 0, "network": 1, "mural": 2, "account": 3,
	"vault": 4, "daily": 5, "journey": 6, "decor": 7,
	"achievements": 8, "duel": 9, "sparkle": 10, "wave": 11,
	"medal_bronze": 12, "medal_silver": 13, "medal_gold": 14, "cup_trophy": 15,
}
var kind := "egg"

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var atlas: Texture2D = ATLAS
	var i: int = int(INDEX.get(kind, -1))
	if i < 0:
		atlas = KINGDOM_ATLAS
		i = int(KINGDOM_INDEX.get(kind, 0))
	var region := Rect2(Vector2(i % 4, i / 4) * 256.0, Vector2(256, 256))
	var side := minf(size.x, size.y)
	var rect := Rect2((size - Vector2(side, side)) / 2.0, Vector2(side, side))
	draw_texture_rect_region(atlas, rect, region)
