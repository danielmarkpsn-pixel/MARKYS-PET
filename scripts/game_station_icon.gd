extends Control
# Tiny original game illustrations, drawn as native UI rather than emoji fonts.
const Symbol=preload("res://scripts/element_symbol.gd")
const Pet=preload("res://scripts/pet_state.gd")
const Games=preload("res://scripts/game_catalog.gd")
var station:="stars"
var species:=0
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
func tile(r:Rect2,c:Color)->void:
	var s:=StyleBoxFlat.new()
	s.bg_color=c
	s.set_corner_radius_all(4)
	draw_style_box(s,r)
func _draw()->void:
	draw_set_transform(Vector2.ZERO,0,size/Vector2(64,64))
	var c:=Color(Games.INFO[station][5])
	var personal:=Color(Pet.SPECIES[species].color)
	draw_circle(Vector2(32,32),29,c.darkened(.74))
	draw_arc(Vector2(32,32),28.5,0,TAU,40,c.darkened(.2),1.5,true)
	match station:
		"stars":
			for i in range(3):
				Symbol.paint(self,[Vector2(21,22),Vector2(41,18),Vector2(37,42)][i],7+i*1.2,species,personal.lightened(.45))
		"catch":
			for i in range(3): Symbol.paint(self,Vector2(18+i*13,15+i*5),6,species,personal.lightened(.5))
			draw_arc(Vector2(32,30),22,0,PI,28,c,5,true)
		"runner":
			draw_line(Vector2(10,48),Vector2(55,48),c,2,true)
			Symbol.paint(self,Vector2(21,26),11,species,personal)
			draw_colored_polygon(PackedVector2Array([Vector2(36,48),Vector2(44,29),Vector2(53,48)]),c)
		"memory":
			tile(Rect2(13,16,19,33),c.darkened(.35)); tile(Rect2(33,10,19,33),c.darkened(.05))
			Symbol.paint(self,Vector2(22.5,33),6,species,Color.WHITE); Symbol.paint(self,Vector2(42.5,26),6,species,Color.WHITE)
		"rhythm":
			for i in range(4):
				var h:=17+i*7
				tile(Rect2(12+i*11,48-h,8,h),c.lightened(.1+i*.08))
		"runes":
			for i in range(9):
				var p:=Vector2(17+i%3*15,17+floori(float(i)/3)*15)
				var idx:=(species+(0 if i in [0,1,4] else i))%6
				tile(Rect2(p-Vector2(7,7),Vector2(14,14)),Color(Pet.SPECIES[idx].color).darkened(.5))
				Symbol.paint(self,p,5,idx,Color(Pet.SPECIES[idx].color))
		"alchemy":
			for i in range(3):
				var p:=Vector2(14+i*18,15)
				tile(Rect2(p-Vector2(5,0),Vector2(12,34)),c.darkened(.45))
				for j in range(3): tile(Rect2(p+Vector2(-3,30-j*8),Vector2(8,7)),Color(Pet.SPECIES[(species+i+j)%6].color))
				draw_line(p-Vector2(5,1),p+Vector2(7,-1),Color.WHITE,2,true)
		"mosaic":
			for point in [Vector2(0,0),Vector2(1,0),Vector2(0,1),Vector2(2,1),Vector2(2,2),Vector2(1,2)]:
				tile(Rect2(Vector2(12,12)+point*14,Vector2(12,12)),c.lightened(point.x*.1))
		"fusion":
			for i in range(2):
				var p:=Vector2(21+i*22,30)
				draw_colored_polygon(PackedVector2Array([p-Vector2(0,15),p+Vector2(10,0),p+Vector2(0,15),p-Vector2(10,0)]),personal.lightened(i*.25))
				draw_line(p-Vector2(0,15),p+Vector2(0,15),Color.WHITE,1,true)
		"portals":
			for i in range(3):
				draw_arc(Vector2(32,32),10+i*7,0,TAU,45,c.lightened(i*.17),2,true)
			Symbol.paint(self,Vector2(32,32),6,species,personal.lightened(.35))
