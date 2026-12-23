extends Control
const Symbol=preload("res://scripts/element_symbol.gd")
var item:Dictionary={}
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
func _draw()->void:
	paint(self,size/2,minf(size.x,size.y)*.39,item)
static func paint(node:CanvasItem,p:Vector2,r:float,d:Dictionary)->void:
	if d.is_empty(): return
	var c:=Color(d.color)
	var edge:=c.darkened(.45)
	var pale:=c.lightened(.55)
	match d.form:
		"fruit":
			node.draw_circle(p+Vector2(-.27,.10)*r,.64*r,edge)
			node.draw_circle(p+Vector2(.27,.10)*r,.64*r,c)
			node.draw_circle(p+Vector2(-.32,-.11)*r,.25*r,pale)
			node.draw_line(p+Vector2(0,-.43)*r,p+Vector2(.07,-.94)*r,Color("#806749"),maxf(1,r*.14),true)
			Symbol.shape(node,p+Vector2(.32,-.73)*r,r*.40,[Vector2(-.65,.55),Vector2(-.4,-.25),Vector2(.94,-.72),Vector2(.68,.28)],Color("#8ec681"))
			if int(d.element)>=0: Symbol.paint(node,p+Vector2(.26,.1)*r,r*.36,int(d.element),pale)
		"bowl":
			node.draw_circle(p+Vector2(0,.14)*r,.77*r,edge)
			node.draw_colored_polygon(PackedVector2Array([p+Vector2(-.9,-.22)*r,p+Vector2(.9,-.22)*r,p+Vector2(.54,.67)*r,p+Vector2(-.54,.67)*r]),c)
			node.draw_line(p+Vector2(-.92,-.22)*r,p+Vector2(.92,-.22)*r,pale,maxf(3,r*.23),true)
			for i in range(3):
				var base:=p+Vector2(-.53+i*.53,-.43)*r
				node.draw_arc(base,r*.18,PI,PI*1.75,10,Color("#fff1c7"),maxf(1,r*.07),true)
		"cookie":
			node.draw_circle(p,r*.89,edge)
			node.draw_circle(p,r*.79,c)
			for i in range(6): node.draw_circle(p+Vector2.from_angle(i*TAU/6)*r*.48,r*.11,edge)
			Symbol.paint(node,p,r*.33,4,pale)
		"soap":
			node.draw_rect(Rect2(p-Vector2(.85,.48)*r,Vector2(1.7,.96)*r),edge)
			node.draw_rect(Rect2(p-Vector2(.78,.42)*r,Vector2(1.56,.70)*r),c)
			Symbol.paint(node,p,r*.31,4,pale)
			for i in range(3): node.draw_arc(p+Vector2(.42+i*.27,-.62-i*.19)*r,r*(.18+i*.045),0,TAU,20,pale,maxf(1,r*.06),true)
		_:
			node.draw_circle(p+Vector2(0,.23)*r,r*.72,edge)
			node.draw_circle(p+Vector2(0,.20)*r,r*.59,c)
			node.draw_rect(Rect2(p+Vector2(-.25,-.90)*r,Vector2(.5,.60)*r),edge)
			node.draw_rect(Rect2(p+Vector2(-.32,-.98)*r,Vector2(.64,.27)*r),Color("#bea17c"))
			node.draw_circle(p+Vector2(-.27,-.02)*r,.16*r,pale)
			if int(d.element)>=0: Symbol.paint(node,p+Vector2(0,.28)*r,r*.34,int(d.element),pale)
			else:
				node.draw_line(p+Vector2(-.22,.26)*r,p+Vector2(.22,.26)*r,pale,maxf(1,r*.13),true)
				node.draw_line(p+Vector2(0,.04)*r,p+Vector2(0,.48)*r,pale,maxf(1,r*.13),true)
