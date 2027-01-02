extends Control
# Avaliação única de todos os jogos: de 0 a 3 estrelas.
const GOLD:=Color("#ffd45e")
const GOLD_LIGHT:=Color("#fff2b0")
const RIM:=Color("#8a4f14")
const SOCKET:=Color("#2a2144")
var count:=0
var animate:=false
var t:=0.0

func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	set_process(animate and DisplayServer.get_name()!="headless")

func _process(delta:float)->void:
	t+=delta
	queue_redraw()
	if t>1.4: set_process(false)

static func star(c:Vector2,r:float,inner:=0.52)->PackedVector2Array:
	var pts:=PackedVector2Array()
	for i in range(10):
		pts.append(c+Vector2.from_angle(-PI*.5+i*PI/5.0)*(r if i%2==0 else r*inner))
	return pts

func _draw()->void:
	var r:=minf(size.x/6.4,size.y*.46)
	for i in range(3):
		var side:=i-1
		var big:=1.0 if side!=0 else 1.22
		var c:=Vector2(size.x*.5+side*r*2.05,size.y*.5+(r*.16 if side!=0 else -r*.06))
		var rr:=r*big*.95
		draw_colored_polygon(star(c+Vector2(0,rr*.12),rr*1.16),Color(.04,.02,.09,.55))
		draw_colored_polygon(star(c,rr*1.12),RIM if i<count else Color("#6d6190"))
		draw_colored_polygon(star(c,rr*.94),SOCKET)
		if i>=count: continue
		var k:=1.0
		if animate and is_processing():
			var u:=clampf((t-.18-i*.22)/.34,0,1)
			if u<=0: continue
			# Entra crescendo, passa um pouco do tamanho e assenta.
			k=1.0+2.7*pow(u-1.0,3)+1.7*pow(u-1.0,2)
		var s:=maxf(.05,rr*.94*k)
		draw_colored_polygon(star(c,s),GOLD)
		draw_colored_polygon(star(c-Vector2(0,s*.08),s*.62),GOLD_LIGHT)
		draw_circle(c+Vector2(-s*.18,-s*.28),s*.09,Color.WHITE)
