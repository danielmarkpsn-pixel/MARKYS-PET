extends Control
# Generated enamel-and-gold emblems for the ten arcade stations.
const MagicArt=preload("res://scripts/arcade_art.gd")
const ATLAS := preload("res://assets/game_icons.webp")
const KINGDOM_ATLAS := preload("res://assets/kingdom_icons.webp")
const ORDER := ["stars","catch","runner","memory","rhythm","runes","alchemy","mosaic","fusion","portals"]
var station := "stars"
var species := 0
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
func _draw() -> void:
	if station=="cup":
		# Illustrated kingdom trophy (kingdom_icons.webp), replacing the
		# code-drawn chalice polygons.
		var side:=minf(size.x,size.y)
		var rect:=Rect2((size-Vector2(side,side))/2.0,Vector2(side,side))
		draw_texture_rect_region(KINGDOM_ATLAS,rect,Rect2(Vector2(3,3)*256.0,Vector2(256,256)))
		return
	if station in ["rune_claim","orb_match","storm_circle"]:
		var c:=size/2
		var r:=minf(size.x,size.y)*.32
		draw_circle(c,r*1.46,Color("#26364c"))
		draw_arc(c,r*1.46,0,TAU,44,Color("#ebca83"),1.8,true)
		match station:
			"rune_claim":
				for i in range(3):
					var q:=c+Vector2.from_angle(i*TAU/3-PI/2)*r*.62
					draw_arc(q,r*.48,0,TAU,24,Color("#b8edb5"),2,true)
					MagicArt.gem(self,q,r*.34,species+i)
			"orb_match":
				draw_line(c+Vector2(-r,-r*.82),c+Vector2(r,-r*.82),Color("#fbdd8c"),3,true)
				draw_line(c+Vector2(-r,r*.82),c+Vector2(r,r*.82),Color("#a9edcf"),3,true)
				MagicArt.gem(self,c,r*.67,species,1)
			"storm_circle":
				for i in range(3): draw_arc(c,r*(.40+i*.32),PI*.2,TAU+PI*.2,32,Color("#d7afff"),1.4,true)
				MagicArt.gem(self,c,r*.38,species+3,3)
		return
	if station in ["islands","wings","hurdles","blasts","lanterns"]:
		var c:=size/2
		var r:=minf(size.x,size.y)*.31
		draw_circle(c,r*1.48,Color("#26364c"))
		draw_arc(c,r*1.48,0,TAU,40,Color("#ebca83"),1.7,true)
		match station:
			"islands":
				for i in range(3): draw_line(c+Vector2(-r*.9+i*r*.5,r*.7-i*r*.65),c+Vector2(-r*.15+i*r*.5,r*.7-i*r*.65),Color("#b8edb5"),3,true)
			"wings":
				draw_arc(c,r*.95,-PI*.75,PI*.75,37,Color("#d4c4ff"),2.6,true)
				draw_colored_polygon(PackedVector2Array([c+Vector2(-r,-r*.3),c+Vector2(r*.9,-r*.78),c+Vector2(r*.4,r*.26),c+Vector2(-r*.24,r*.75)]),Color("#9ad9f3"))
			"hurdles":
				for i in range(2): MagicArt.gem(self,c+Vector2((i-.5)*r,r*.35),r*.65,(species+i)%6)
			"blasts":
				draw_arc(c,r*.91,0,TAU,36,Color("#ffdc95"),2,true)
				MagicArt.gem(self,c,r*.55,species,1)
			"lanterns":
				MagicArt.gem(self,c,r*.75,(species+2)%6,1)
				draw_line(c+Vector2(0,-r*1.2),c+Vector2(0,-r*.8),Color("#f6e6b4"),1.7,true)
		return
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
