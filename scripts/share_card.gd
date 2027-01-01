extends Control
# Cartao ilustrado de conquista/resultado, desenhado pelo proprio jogo
# (arte do Felidraco + medalha ilustrada do lote 2 + marca Encantics) e
# renderizado num SubViewport em 1080x1350 para compartilhar/salvar.
# Privacidade por construcao: este cartao nao recebe nome do Felidraco nem
# nenhum dado da crianca — so especie/elemento, conquista ou jogo,
# medalha e placar. Quem monta o payload e o main.gd.
const Art = preload("res://scripts/art.gd")
const MenuIcon = preload("res://scripts/menu_icon.gd")
const Pet = preload("res://scripts/pet_state.gd")
const DISPLAY_FONT = preload("res://fonts/Fraunces_700Bold.ttf")
const BOLD = preload("res://fonts/Nunito_700Bold.ttf")
const BG := Color("#17102b")
const PANEL := Color("#2e2350")
const CREAM := Color("#fff3d6")
const MUTED := Color("#d3c6ec")
const GOLD := Color("#f6cf7d")
const CARD_SIZE := Vector2(1080, 1350)

var species := 2
var stage := 2
var title := "Conquista"
var subtitle := ""
var detail := ""
var medal_tier := 0 # 0 = sem medalha (usa icon_kind), 1..3 bronze/prata/ouro
var icon_kind := "achievements"
var accent := Color("#83bd65")

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s := size.x / 540.0
	var draco = Art.new()
	draco.position = Vector2(110, 152) * s
	draco.size = Vector2(320, 288) * s
	draco.species = species
	draco.mode = "pet_icon"
	draco.stage = stage
	draco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(draco)
	var emblem = MenuIcon.new()
	emblem.position = Vector2(228, 450) * s
	emblem.size = Vector2(84, 84) * s
	emblem.kind = ["medal_bronze", "medal_silver", "medal_gold"][clampi(medal_tier, 1, 3) - 1] if medal_tier > 0 else icon_kind
	emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(emblem)
	var logo = MenuIcon.new()
	logo.position = Vector2(40, 30) * s
	logo.size = Vector2(56, 56) * s
	logo.kind = "logo"
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(logo)

func _centered(text: String, y: float, font: Font, font_size: int, color: Color, s: float) -> void:
	if text.is_empty():
		return
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	while width > size.x - 72.0 * s and font_size > int(16 * s):
		font_size -= int(2 * s)
		width = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(font, Vector2((size.x - width) / 2.0, y * s), text,
		HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)

func _draw() -> void:
	var s := size.x / 540.0
	# Fundo do reino: roxo profundo com brilho do elemento e estrelas fixas.
	draw_rect(Rect2(Vector2.ZERO, size), BG)
	for i in range(9):
		var t := float(i) / 8.0
		var band := BG.lerp(accent.darkened(0.55), 0.35 * (1.0 - t))
		draw_rect(Rect2(0, size.y * t, size.x, size.y / 8.0 + 2), band)
	var rng := RandomNumberGenerator.new()
	rng.seed = 20270101
	for i in range(90):
		var p := Vector2(rng.randf() * size.x, rng.randf() * size.y)
		var r := rng.randf_range(1.2, 3.4) * s
		draw_circle(p, r, Color(1, 0.95, 0.8, rng.randf_range(0.25, 0.8)))
	# Moldura dourada e painel central.
	var frame := StyleBoxFlat.new()
	frame.bg_color = Color.TRANSPARENT
	frame.border_color = GOLD.darkened(0.15)
	frame.set_border_width_all(int(5 * s))
	frame.set_corner_radius_all(int(36 * s))
	draw_style_box(frame, Rect2(Vector2(18, 18) * s, size - Vector2(36, 36) * s))
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(PANEL, 0.88)
	panel.border_color = accent.darkened(0.2)
	panel.set_border_width_all(int(3 * s))
	panel.set_corner_radius_all(int(30 * s))
	draw_style_box(panel, Rect2(Vector2(48, 142) * s, Vector2(444, 304) * s))
	# Marca e textos (sem nome pessoal: so o tipo de Felidraco).
	draw_string(DISPLAY_FONT, Vector2(110, 72) * s, "ENCANTICS",
		HORIZONTAL_ALIGNMENT_LEFT, -1, int(40 * s), GOLD)
	_centered("Meu " + str(Pet.SPECIES[clampi(species, 0, 5)].kind), 128, BOLD, int(27 * s), accent.lightened(0.25), s)
	_centered(title, 570, DISPLAY_FONT, int(40 * s), CREAM, s)
	_centered(subtitle, 600, BOLD, int(27 * s), GOLD, s)
	_centered(detail, 626, BOLD, int(22 * s), MUTED, s)
	_centered("Um mundo de Felidracos encantados", 650, BOLD, int(19 * s), MUTED, s)
