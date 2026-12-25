extends Control

# Hand-drawn interface symbols, independent of emoji fonts on Android/iOS.
var kind := "magic"
var tint := Color("#f7ddb0")
var fill := Color.TRANSPARENT

func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var sc := minf(size.x,size.y)/32.0
	draw_set_transform(size/2.0-Vector2(16,16)*sc,0,Vector2.ONE*sc)
	if fill.a>0:
		draw_circle(Vector2(16,16),15,fill)
	match kind:
		"bed":
			stroke([Vector2(4,7),Vector2(4,26),Vector2(28,26),Vector2(28,20),Vector2(27,17),Vector2(4,17)])
			stroke([Vector2(6,15),Vector2(6,11),Vector2(13,11),Vector2(15,14),Vector2(15,17)])
			stroke([Vector2(28,26),Vector2(28,29)])
		"food":
			draw_arc(Vector2(16,17),9,0.0,PI,30,tint,2.6,true)
			stroke([Vector2(7,17),Vector2(25,17)])
			stroke([Vector2(13,10),Vector2(13,5)])
			stroke([Vector2(19,10),Vector2(19,4)])
			stroke([Vector2(11,28),Vector2(21,28)])
		"bath":
			stroke([Vector2(3,17),Vector2(6,25),Vector2(26,25),Vector2(29,17),Vector2(3,17)])
			stroke([Vector2(8,16),Vector2(8,8),Vector2(12,5),Vector2(17,7)])
			draw_arc(Vector2(21,8),4,0,TAU,24,tint,2.1,true)
			draw_arc(Vector2(26,13),2.7,0,TAU,18,tint,1.8,true)
			stroke([Vector2(8,25),Vector2(7,29)])
			stroke([Vector2(24,25),Vector2(25,29)])
		"garden":
			stroke([Vector2(16,28),Vector2(16,14),Vector2(24,7)])
			stroke([Vector2(16,20),Vector2(7,10)])
			draw_arc(Vector2(21,10),6,PI*.05,PI*1.65,24,tint,2.3,true)
			draw_arc(Vector2(10,13),6,PI*.9,PI*2.6,24,tint,2.3,true)
			stroke([Vector2(10,28),Vector2(22,28)])
		"game":
			stroke([Vector2(5,10),Vector2(26,10),Vector2(29,24),Vector2(25,26),Vector2(20,21),Vector2(12,21),Vector2(7,26),Vector2(3,24),Vector2(5,10)])
			stroke([Vector2(8,15),Vector2(16,15)])
			stroke([Vector2(12,11),Vector2(12,19)])
			draw_circle(Vector2(23,14),2.1,tint)
			draw_circle(Vector2(26,18),2.1,tint)
		"mic":
			draw_arc(Vector2(16,8),5,PI,TAU,22,tint,2.4,true)
			draw_arc(Vector2(16,15),5,0,PI,22,tint,2.4,true)
			stroke([Vector2(11,8),Vector2(11,15)])
			stroke([Vector2(21,8),Vector2(21,15)])
			draw_arc(Vector2(16,15),9,0,PI,28,tint,2.2,true)
			stroke([Vector2(16,24),Vector2(16,29),Vector2(10,29),Vector2(22,29)])
		"wave":
			stroke([Vector2(12,27),Vector2(7,20),Vector2(6,16),Vector2(9,15),Vector2(12,19),Vector2(12,7),Vector2(15,7),Vector2(16,15),Vector2(17,4),Vector2(20,5),Vector2(20,15),Vector2(22,7),Vector2(25,8),Vector2(24,17),Vector2(27,12),Vector2(29,14),Vector2(27,23),Vector2(21,28),Vector2(12,27)])
			draw_arc(Vector2(6,9),4,PI*.8,PI*1.6,12,tint,1.7,true)
		"hearts":
			heart(Vector2(16,15),10)
		"health":
			stroke([Vector2(12,5),Vector2(20,5),Vector2(20,12),Vector2(27,12),Vector2(27,20),Vector2(20,20),Vector2(20,27),Vector2(12,27),Vector2(12,20),Vector2(5,20),Vector2(5,12),Vector2(12,12),Vector2(12,5)])
		"moon":
			draw_arc(Vector2(16,16),11,PI*.18,PI*1.75,44,tint,2.5,true)
			draw_arc(Vector2(23,12),10,PI*.70,PI*1.7,38,tint,2.5,true)
		"coin":
			draw_arc(Vector2(16,16),11,0,TAU,40,tint,2.3,true)
			stroke([Vector2(10,22),Vector2(10,10),Vector2(16,18),Vector2(22,10),Vector2(22,22)])
		"gear":
			draw_arc(Vector2(16,16),9,0,TAU,36,tint,2.4,true)
			draw_arc(Vector2(16,16),4,0,TAU,24,tint,2.2,true)
			for i in range(8):
				var a:=TAU*i/8
				draw_line(Vector2(16,16)+Vector2.from_angle(a)*10,Vector2(16,16)+Vector2.from_angle(a)*14,tint,3,true)
		_:
			diamond(Vector2(16,16),12)
			diamond(Vector2(26,6),4)
			diamond(Vector2(5,25),3)

func stroke(points: Array) -> void:
	draw_polyline(PackedVector2Array(points),tint,2.4,true)

func diamond(p:Vector2,r:float) -> void:
	stroke([p+Vector2(0,-r),p+Vector2(r*.37,-r*.37),p+Vector2(r,0),p+Vector2(r*.37,r*.37),p+Vector2(0,r),p+Vector2(-r*.37,r*.37),p+Vector2(-r,0),p+Vector2(-r*.37,-r*.37),p+Vector2(0,-r)])

func heart(p:Vector2,r:float) -> void:
	var pts:=PackedVector2Array()
	for i in range(41):
		var a:=TAU*i/40
		pts.append(p+Vector2(16*pow(sin(a),3),-(13*cos(a)-5*cos(2*a)-2*cos(3*a)-cos(4*a)))*r/16)
	draw_polyline(pts,tint,2.5,true)
