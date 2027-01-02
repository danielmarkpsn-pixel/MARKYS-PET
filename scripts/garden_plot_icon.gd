extends Control
const Visual=preload("res://scripts/garden_visual.gd")
const Supply=preload("res://scripts/supply_icon.gd")
const Catalog=preload("res://scripts/care_catalog.gd")
var plot:Dictionary={}
var stamp:=0.0
var transition:Dictionary={}
var reduced:=false
func _ready()->void: mouse_filter=Control.MOUSE_FILTER_IGNORE
func _process(_delta:float)->void:
	queue_redraw()
func _draw()->void:
	draw_set_transform(Vector2.ZERO,0,size/Vector2(110,115))
	var feet:=Vector2(55,108)
	var u:=clampf(float(Time.get_ticks_msec()-int(transition.get("start",0)))/1050.0,0,1)
	var action:=str(transition.get("kind","")) if u<1 and not reduced else ""
	if action=="harvest":
		Visual.paint(self,feet,105,transition.get("old",{}),stamp,1-smoothstep(.25,.85,u))
		Visual.paint(self,feet,105,{},stamp,smoothstep(.25,.85,u))
		Visual.prop(self,3,Rect2(65,67,44,45))
		for i in range(2):
			var q:=clampf(u*1.6-i*.22,0,1)
			if q>=1:continue
			var p:=Vector2(35+i*30,40).lerp(Vector2(89,89),q)-Vector2(0,sin(q*PI)*21)
			Supply.paint(self,p,11,Catalog.item(str(transition.old.item)))
		return
	Visual.paint(self,feet,105,{} if action=="plant" and u<.8 else plot,stamp)
	if action=="plant":
		Visual.prop(self,1,Rect2(63,13,43,43))
		var q:=smoothstep(0,.8,u)
		if q<1:
			var p:=Vector2(83,34).lerp(Vector2(55,75),q)-Vector2(0,sin(PI*q)*12)
			draw_circle(p,3.0,Color("#d8a263"))
	elif action=="water":
		var sc:=size/Vector2(110,115)
		draw_set_transform(Vector2(85,29)*sc,-.39*sin(PI*u),sc)
		Visual.prop(self,2,Rect2(-23,-21,49,36))
		draw_set_transform(Vector2.ZERO,0,sc)
		for i in range(8):
			var q:=fposmod(u*2.6-i*.11,1.0)
			var p:=Vector2(70,32).lerp(Vector2(52+i%3*5,77),q)
			draw_line(p,p+Vector2(-1,5),Color(.65,.92,1,.85*sin(PI*u)),2.4,true)
