extends RefCounted
# Botões de jogo com a identidade do reino: medalhão, cristal do Felidraco e setas douradas.
const Props=preload("res://scripts/arcade_prop_art.gd")
const GOLD:=Color("#ffdb82")

static func medallion(canvas:CanvasItem,c:Vector2,r:float,species:int,pressed:=false,gem:=true)->void:
	var k:=.9 if pressed else 1.0
	if pressed: canvas.draw_circle(c,r*1.18,Color(1,.86,.46,.35))
	Props.prop(canvas,Rect2(c-Vector2.ONE*r*k,Vector2.ONE*r*2*k),Props.MEDALLION)
	if gem: Props.crystal(canvas,c,r*.46*k,species)

static func chevron(canvas:CanvasItem,tip:Vector2,dir:Vector2,s:float,color:=GOLD)->void:
	var back:=tip-dir*s
	var side:=dir.orthogonal()*s
	var pts:=PackedVector2Array([back+side,tip,back-side])
	canvas.draw_polyline(pts,Color("#3a1f0e"),s*.72,true)
	canvas.draw_polyline(pts,color,s*.42,true)

static func arrows(canvas:CanvasItem,c:Vector2,r:float,dirs:Array,active:=Vector2.ZERO)->void:
	for d:Vector2 in dirs:
		chevron(canvas,c+d*(r+r*.34),d,r*.3,Color.WHITE if active.dot(d)>.4 else GOLD)
