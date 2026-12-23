extends Control
# Draws six original magic emblems without relying on platform emoji fonts.
var species:=0
var tint:=Color.WHITE

func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func _draw()->void:
	paint(self,size/2,minf(size.x,size.y)*.43,species,tint)

static func shape(node:CanvasItem,p:Vector2,r:float,coords:Array,color:Color)->void:
	var points:=PackedVector2Array()
	for q in coords: points.append(p+Vector2(q)*r)
	node.draw_colored_polygon(points,color)

static func paint(node:CanvasItem,p:Vector2,r:float,index:int,color:Color)->void:
	match index:
		0: # flame
			shape(node,p,r,[Vector2(0,-1),Vector2(.36,-.48),Vector2(.77,-.12),Vector2(.8,.42),Vector2(.37,.85),Vector2(-.25,.92),Vector2(-.77,.48),Vector2(-.75,-.04),Vector2(-.36,.16),Vector2(-.3,-.45)],color)
			shape(node,p,r,[Vector2(.01,-.24),Vector2(.36,.32),Vector2(.18,.7),Vector2(-.23,.65),Vector2(-.34,.33)],color.lightened(.62))
		1: # water
			shape(node,p,r,[Vector2(0,-1),Vector2(.65,-.1),Vector2(.78,.35),Vector2(.48,.78),Vector2(0,.96),Vector2(-.49,.77),Vector2(-.76,.35),Vector2(-.63,-.14)],color)
			node.draw_arc(p+Vector2(-.05,.21)*r,r*.43,PI*.85,PI*1.5,18,color.lightened(.7),maxf(1.4,r*.12),true)
		2: # leaf
			shape(node,p,r,[Vector2(.9,-.88),Vector2(.72,.17),Vector2(.21,.71),Vector2(-.49,.76),Vector2(-.86,.34),Vector2(-.66,-.24),Vector2(-.12,-.68)],color)
			node.draw_line(p+Vector2(-.78,.93)*r,p+Vector2(.59,-.53)*r,color.lightened(.72),maxf(1.5,r*.11),true)
		3: # feather/wind
			shape(node,p,r,[Vector2(.75,-.94),Vector2(.93,-.45),Vector2(.44,.14),Vector2(.62,.19),Vector2(-.24,.79),Vector2(-.71,.67),Vector2(-.76,.21),Vector2(-.45,-.43),Vector2(-.31,-.2)],color)
			node.draw_line(p+Vector2(-.88,.97)*r,p+Vector2(.58,-.67)*r,color.lightened(.68),maxf(1.5,r*.10),true)
		4: # sun
			var points:=PackedVector2Array()
			for i in range(16):
				var a:=TAU*i/16-PI/2
				points.append(p+Vector2.from_angle(a)*r*(1.0 if i%2==0 else .53))
			node.draw_colored_polygon(points,color)
			node.draw_circle(p,r*.35,color.lightened(.6))
		_: # crescent (non-intersecting silhouette)
			shape(node,p,r,[Vector2(.35,-.85),Vector2(-.16,-.96),Vector2(-.68,-.71),Vector2(-.91,-.16),Vector2(-.82,.43),Vector2(-.43,.86),Vector2(.15,.95),Vector2(.66,.69),Vector2(.89,.32),Vector2(.44,.47),Vector2(.03,.31),Vector2(-.19,-.04),Vector2(-.19,-.46),Vector2(.05,-.72)],color)
			node.draw_circle(p+Vector2(.55,-.47)*r,r*.11,color.lightened(.7))
