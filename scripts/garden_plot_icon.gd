extends Control
const Symbol=preload("res://scripts/element_symbol.gd")
var progress:=0.0
var ripe:=false
var thirsty:=false
var color:=Color("#9dd29e")
var species:=2
var t:=0.0
func _ready()->void: mouse_filter=Control.MOUSE_FILTER_IGNORE
func _process(delta:float)->void:
	t+=delta
	queue_redraw()
func _draw()->void:
	draw_set_transform(Vector2.ZERO,0,size/Vector2(96,98))
	draw_circle(Vector2(48,47),43,Color("#29484c"))
	draw_arc(Vector2(48,47),42,0,TAU,48,Color("#52766d"),1.5,true)
	draw_set_transform(Vector2(48,78),0,size/Vector2(96,98))
	draw_colored_polygon(PackedVector2Array([Vector2(-31,-3),Vector2(31,-3),Vector2(24,17),Vector2(-24,17)]),Color("#9e684f"))
	draw_set_transform(Vector2.ZERO,0,size/Vector2(96,98))
	var soil:=PackedVector2Array()
	for i in range(32):
		var a:=TAU*i/32
		soil.append(Vector2(48,75)+Vector2(cos(a)*31,sin(a)*8))
	draw_colored_polygon(soil,Color("#76513e"))
	if progress<=0: return
	var h:=16+progress*37
	var top:=Vector2(48+sin(t*2)*1.4,74-h)
	draw_line(Vector2(48,75),top,Color("#8bbf72"),3.5,true)
	for i in range(2 if progress<.4 else 4):
		var y:=74-h*(.22+.19*i)
		var side:float=1 if i%2==0 else -1
		var root:=Vector2(48,y)
		var end:=root+Vector2(side*(12+i*1.5),-10-i)
		draw_colored_polygon(PackedVector2Array([root,end+Vector2(-side*4,-8),end,end+Vector2(-side*12,5)]),Color("#85bc76").lightened(i*.06))
		draw_line(root,end,Color("#cee7a2"),1,true)
	if progress>.33:
		draw_circle(top,11 if ripe else 6,color.darkened(.2))
		Symbol.paint(self,top,8 if ripe else 4,species,color.lightened(.4))
	if ripe:
		for i in range(3):
			var p:=top+Vector2.from_angle(t+i*TAU/3)*18
			draw_circle(p,2.1,Color("#ffe8a7"))
	if thirsty:
		Symbol.paint(self,Vector2(75,27),8,1,Color("#9cdef5"))
