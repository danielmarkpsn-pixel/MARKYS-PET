extends Control
# Generated enamel-and-gold emblems for the ten arcade stations.
const MagicArt=preload("res://scripts/arcade_art.gd")
const ATLAS := preload("res://assets/game_icons.webp")
const ORDER := ["stars","catch","runner","memory","rhythm","runes","alchemy","mosaic","fusion","portals"]
var station := "stars"
var species := 0
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
func _draw() -> void:
	if station=="match":
		var c:=size/2
		var r:=minf(size.x,size.y)*.30
		draw_circle(c,r*1.55,Color("#253653"))
		draw_arc(c,r*1.55,0,TAU,48,Color("#d6ba77"),2,true)
		MagicArt.gem(self,c+Vector2(-r*.55,r*.23),r*.62,species)
		MagicArt.gem(self,c+Vector2(r*.55,r*.23),r*.62,(species+2)%6)
		MagicArt.gem(self,c+Vector2(0,-r*.62),r*.75,(species+4)%6,3)
		return
	if station=="dash":
		var c:=size/2
		var r:=minf(size.x,size.y)*.35
		draw_circle(c,r*1.24,Color("#27494a"))
		draw_arc(c,r*1.24,0,TAU,40,Color("#efcf8b"),2,true)
		for j in range(3):
			var y:float=(j-1)*r*.49
			draw_line(c+Vector2(-r,y),c+Vector2(-r*.28,y),Color("#ffe3a9"),2.4,true)
		var p:=c+Vector2(r*.25,0)
		draw_colored_polygon(PackedVector2Array([p+Vector2(0,-r*.85),p+Vector2(r*.65,-r*.24),p+Vector2(r*.43,r*.54),p+Vector2(0,r*.88),p+Vector2(-r*.48,r*.54),p+Vector2(-r*.65,-r*.24)]),Color("#8fe3c0"))
		draw_line(p+Vector2(0,-r*.85),p+Vector2(0,r*.88),Color("#e7ffed"),1.9,true)
		return
	var i := ORDER.find(station)
	if i < 0: i = 0
	var region := Rect2(Vector2(i % 5, i / 5) * 256.0, Vector2(256, 256))
	var side := minf(size.x, size.y)
	var rect := Rect2((size - Vector2(side, side)) / 2.0, Vector2(side, side))
	draw_texture_rect_region(ATLAS, rect, region)
