extends Control
# Enchanted dragon-realm theme art: gradient panels with gold filigree,
# corner gems and dragon-scale pattern, plus the realm backdrop.
# Drawn in code so every screen shares one defined visual template.
var mode := "panel" # panel | frame | backdrop
var fill := Color("#2b2145")
var border := Color("#c9a45c")
var radius := 18.0
var accent := Color("#7fe7d2")
const REALM := preload("res://assets/realm.webp")
const GOLD := Color("#e8c476")
const GOLD_DARK := Color("#9a7434")
const GOLD_LIGHT := Color("#ffe9b0")

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()

func rounded_inset(y: float, h: float, r: float) -> float:
	# Horizontal inset of a rounded rect at height y.
	if y < r:
		var dy := r - y
		return r - sqrt(maxf(0.0, r * r - dy * dy))
	if y > h - r:
		var dy := y - (h - r)
		return r - sqrt(maxf(0.0, r * r - dy * dy))
	return 0.0

func gradient_rounded(rect: Rect2, top: Color, bottom: Color, r: float) -> void:
	var steps := clampi(int(rect.size.y / 1.5), 4, 96)
	for i in range(steps):
		var y0 := rect.size.y * float(i) / steps
		var y1 := rect.size.y * float(i + 1) / steps
		var inset := maxf(rounded_inset(y0, rect.size.y, r), rounded_inset(y1, rect.size.y, r))
		var col := top.lerp(bottom, float(i) / maxf(1.0, steps - 1))
		draw_rect(Rect2(rect.position + Vector2(inset, y0), Vector2(rect.size.x - inset * 2.0, y1 - y0 + 1.0)), col)

func rounded_outline(rect: Rect2, r: float, col: Color, width: float) -> void:
	var corners := [
		[rect.position + Vector2(r, r), PI, PI * 1.5],
		[rect.position + Vector2(rect.size.x - r, r), PI * 1.5, TAU],
		[rect.position + Vector2(rect.size.x - r, rect.size.y - r), 0.0, PI * 0.5],
		[rect.position + Vector2(r, rect.size.y - r), PI * 0.5, PI],
	]
	for c in corners:
		draw_arc(c[0], r, c[1], c[2], 16, col, width, true)
	draw_line(rect.position + Vector2(r, 0), rect.position + Vector2(rect.size.x - r, 0), col, width, true)
	draw_line(rect.position + Vector2(r, rect.size.y), rect.position + Vector2(rect.size.x - r, rect.size.y), col, width, true)
	draw_line(rect.position + Vector2(0, r), rect.position + Vector2(0, rect.size.y - r), col, width, true)
	draw_line(rect.position + Vector2(rect.size.x, r), rect.position + Vector2(rect.size.x, rect.size.y - r), col, width, true)

func gem(center: Vector2, size: float, col: Color) -> void:
	var pts := PackedVector2Array([
		center + Vector2(0, -size), center + Vector2(size * 0.62, 0),
		center + Vector2(0, size), center + Vector2(-size * 0.62, 0)])
	draw_colored_polygon(pts, col)
	var inner := PackedVector2Array([
		center + Vector2(0, -size * 0.55), center + Vector2(size * 0.34, 0),
		center + Vector2(0, size * 0.55), center + Vector2(-size * 0.34, 0)])
	draw_colored_polygon(inner, col.lightened(0.45))
	var frame := PackedVector2Array(pts)
	frame.append(pts[0])
	draw_polyline(frame, GOLD_DARK, 1.6, true)

func corner_curl(center: Vector2, flip: Vector2) -> void:
	# Small filigree spiral in each corner of larger panels.
	var pts := PackedVector2Array()
	for i in range(25):
		var u := float(i) / 24.0
		var angle := u * PI * 1.7
		var rad := lerpf(6.0, 1.6, u)
		pts.append(center + Vector2(cos(angle) * rad * flip.x, sin(angle) * rad * flip.y))
	draw_polyline(pts, Color(GOLD.r, GOLD.g, GOLD.b, 0.75), 1.8, true)
	draw_circle(center + Vector2(10.0 * flip.x, 0), 1.8, GOLD)
	draw_circle(center + Vector2(0, 10.0 * flip.y), 1.8, GOLD)

func scale_pattern(rect: Rect2) -> void:
	# Subtle overlapping dragon scales inside the panel.
	var col := Color(1, 1, 1, 0.045)
	var step := 26.0
	var row := 0
	var y := rect.position.y + 14.0
	while y < rect.position.y + rect.size.y - 6.0:
		var x := rect.position.x + 14.0 + (step * 0.5 if row % 2 else 0.0)
		while x < rect.position.x + rect.size.x - 8.0:
			draw_arc(Vector2(x, y), 13.0, 0.15 * PI, 0.85 * PI, 12, col, 1.4, true)
			x += step
		y += 15.0
		row += 1

func draw_panel_art() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	var r := minf(radius, minf(size.x, size.y) * 0.5)
	# Soft shadow, then gradient body.
	gradient_rounded(Rect2(Vector2(0, 3), size), Color(0.03, 0.01, 0.08, 0.45), Color(0.03, 0.01, 0.08, 0.45), r)
	gradient_rounded(rect, fill.lightened(0.16), fill.darkened(0.22), r)
	if size.y >= 44.0 and size.x >= 90.0:
		scale_pattern(rect.grow(-6.0))
	# Double gold frame.
	rounded_outline(rect.grow(-1.0), maxf(2.0, r - 1.0), GOLD_DARK, 2.6)
	rounded_outline(rect.grow(-4.5), maxf(2.0, r - 4.0), Color(GOLD_LIGHT.r, GOLD_LIGHT.g, GOLD_LIGHT.b, 0.55), 1.2)
	# Top sheen.
	draw_line(Vector2(r + 4.0, 3.0), Vector2(size.x - r - 4.0, 3.0), Color(1, 1, 1, 0.20), 2.0, true)
	if size.y >= 64.0 and size.x >= 150.0:
		corner_curl(Vector2(12, 12), Vector2(1, 1))
		corner_curl(Vector2(size.x - 12, 12), Vector2(-1, 1))
		corner_curl(Vector2(size.x - 12, size.y - 12), Vector2(-1, -1))
		corner_curl(Vector2(12, size.y - 12), Vector2(1, -1))
	if size.y >= 90.0 and size.x >= 220.0:
		gem(Vector2(size.x * 0.5, 1.0), 10.0, accent)

func draw_frame_art() -> void:
	# Frame-only overlay for buttons: center stays transparent for the label.
	var rect := Rect2(Vector2.ZERO, size)
	var r := minf(radius, minf(size.x, size.y) * 0.5)
	rounded_outline(rect.grow(-1.0), maxf(2.0, r - 1.0), GOLD_DARK, 2.4)
	rounded_outline(rect.grow(-4.0), maxf(2.0, r - 3.5), Color(GOLD_LIGHT.r, GOLD_LIGHT.g, GOLD_LIGHT.b, 0.5), 1.1)
	draw_line(Vector2(r + 4.0, 3.0), Vector2(size.x - r - 4.0, 3.0), Color(1, 1, 1, 0.28), 2.0, true)
	draw_line(Vector2(r + 4.0, size.y - 3.0), Vector2(size.x - r - 4.0, size.y - 3.0), Color(0, 0, 0, 0.22), 2.0, true)
	if size.x >= 120.0 and size.y >= 44.0:
		gem(Vector2(13, size.y * 0.5), 6.5, accent)
		gem(Vector2(size.x - 13, size.y * 0.5), 6.5, accent)

func draw_backdrop() -> void:
	# Realm illustration cropped to portrait, deepened for readable menus.
	var tex_size := REALM.get_size()
	var crop_w := tex_size.y * size.x / maxf(1.0, size.y)
	var src := Rect2(Vector2((tex_size.x - crop_w) * 0.5, 0), Vector2(crop_w, tex_size.y))
	draw_texture_rect_region(REALM, Rect2(Vector2.ZERO, size), src)
	# Twilight veil: darker at top and bottom, clearer in the middle.
	var steps := 120
	for i in range(steps):
		var u := float(i) / steps
		var alpha := lerpf(0.62, 0.30, sin(u * PI))
		draw_rect(Rect2(0, size.y * u, size.x, size.y / steps + 1.0), Color(0.07, 0.04, 0.16, alpha))
	# Fireflies / magic dust, deterministic.
	for i in range(42):
		var x := fposmod(float(i * 173 + 41), maxf(1.0, size.x))
		var y := fposmod(float(i * 271 + 97), maxf(1.0, size.y))
		var tw := 0.35 + 0.65 * pow(0.5 + 0.5 * sin(float(i) * 2.39), 2.0)
		draw_circle(Vector2(x, y), 1.6 + float(i % 3) * 0.7, Color(1.0, 0.9, 0.6, 0.35 * tw))
	# Gilded screen frame.
	rounded_outline(Rect2(Vector2(7, 7), size - Vector2(14, 14)), 24.0, Color(GOLD.r, GOLD.g, GOLD.b, 0.65), 2.0)
	rounded_outline(Rect2(Vector2(13, 13), size - Vector2(26, 26)), 20.0, Color(GOLD_LIGHT.r, GOLD_LIGHT.g, GOLD_LIGHT.b, 0.30), 1.0)
	gem(Vector2(size.x * 0.5, 8), 11.0, accent)
	gem(Vector2(8, size.y * 0.5), 8.0, accent)
	gem(Vector2(size.x - 8, size.y * 0.5), 8.0, accent)

func _draw() -> void:
	if size.x < 2.0 or size.y < 2.0:
		return
	match mode:
		"portal":
			draw_portal()
		"backdrop":
			draw_backdrop()
		"frame":
			draw_frame_art()
		_:
			draw_panel_art()

# --- Room portal transition -------------------------------------------------
# Two realm doors with a gold arch close over the scene, the room emblem
# shines in the middle, then the doors part onto the new room.
var portal_progress := 0.0 # 0 open, 1 closed
var portal_icon := "bed"
var portal_name := ""
const MENU_ICONS := preload("res://assets/menu_icons.webp")
const PORTAL_INDEX := {"bed":0,"food":1,"bath":2,"garden":3,"game":4}
const PORTAL_FONT := preload("res://fonts/Fraunces_700Bold.ttf")

func draw_portal() -> void:
	var u := clampf(portal_progress, 0.0, 1.0)
	if u <= 0.001:
		return
	var w := size.x
	var h := size.y
	var door_w := (w / 2.0 + 30.0) * u
	for side in [-1.0, 1.0]:
		var x0 := 0.0 if side < 0.0 else w - door_w
		# Deep twilight door with vertical gradient bands.
		var steps := 28
		for i in range(steps):
			var y0 := h * float(i) / steps
			var col := Color("#2e2350").lerp(Color("#17102b"), float(i) / steps)
			draw_rect(Rect2(x0, y0, door_w, h / steps + 1.0), col)
		# Dragon scales on the door.
		var rows := int(h / 46.0)
		var cols := int(door_w / 40.0) + 1
		for r in range(rows):
			for c in range(cols):
				var cx := x0 + 20.0 + c * 40.0 + (20.0 if r % 2 else 0.0)
				if cx > x0 + door_w - 6.0:
					continue
				draw_arc(Vector2(cx, 30.0 + r * 46.0), 19.0, 0.15 * PI, 0.85 * PI, 14, Color(1, 1, 1, 0.07), 2.0, true)
		# Gold arch edge where the doors meet.
		var edge_x := door_w if side < 0.0 else w - door_w
		draw_line(Vector2(edge_x, 0), Vector2(edge_x, h), GOLD_DARK, 7.0, true)
		draw_line(Vector2(edge_x, 0), Vector2(edge_x, h), GOLD, 3.0, true)
		for i in range(9):
			var gy := h * (float(i) + 0.5) / 9.0
			gem(Vector2(edge_x, gy), 7.0, Color("#8fe3c0") if i % 2 else Color("#c9a8ff"))
	if u > 0.55:
		var a := clampf((u - 0.55) / 0.35, 0.0, 1.0)
		var center := Vector2(w / 2.0, h * 0.44)
		draw_circle(center, 86.0, Color(0.09, 0.06, 0.20, 0.72 * a))
		draw_arc(center, 86.0, 0, TAU, 48, Color(GOLD, a), 3.0, true)
		draw_arc(center, 76.0, 0, TAU, 48, Color(GOLD_DARK, a), 2.0, true)
		var idx: int = int(PORTAL_INDEX.get(portal_icon, 0))
		var region := Rect2(Vector2(idx % 4, idx / 4) * 256.0, Vector2(256, 256))
		draw_texture_rect_region(MENU_ICONS, Rect2(center - Vector2(58, 58), Vector2(116, 116)), region, Color(1, 1, 1, a))
		if portal_name != "":
			draw_string(PORTAL_FONT, Vector2(0, h * 0.44 + 138.0), portal_name, HORIZONTAL_ALIGNMENT_CENTER, w, 34, Color("#fff3d6", a))
