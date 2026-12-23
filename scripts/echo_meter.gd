extends Control
# Small live visualizer with a native drawing and real capture/playback level.
const GOLD:=Color("#f4cf8a")
var accent:=GOLD
var state:="idle"
var level:=0.0
var progress:=0.0
var t:=0.0
func _ready()->void: mouse_filter=Control.MOUSE_FILTER_IGNORE
func _process(delta:float)->void:
	t+=delta
	queue_redraw()
func _draw()->void:
	if size.x<10: return
	var width:=size.x-24
	var col:=Color("#f39b93") if state=="recording" else accent if state=="playing" or state=="ready" else Color("#66878b")
	for i in range(35):
		var x:=12+width*i/34.0
		var v:=.09
		if state in ["recording","playing"]:
			v=clampf(level*(.47+.53*absf(sin(i*.64+t*9+sin(i*1.8)))),.07,1.0)
		elif state=="ready":
			v=.16+.19*absf(sin(i*.7))
		var h:=maxf(3,v*(size.y-15))
		draw_line(Vector2(x,(size.y-h)/2),Vector2(x,(size.y+h)/2),col,4.0,true)
	if state=="recording":
		draw_line(Vector2(10,size.y-3),Vector2(10+(size.x-20)*clampf(progress,0,1),size.y-3),col,3,true)
