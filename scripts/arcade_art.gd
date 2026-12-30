extends RefCounted
# Four original illustrated realms; shared visual language, different arenas.
const SCENES=preload("res://assets/arcade_realms_41.webp")
const ATLAS=preload("res://assets/arcade_realms.webp")
const Pet=preload("res://scripts/pet_state.gd")
const SYMBOL=preload("res://scripts/element_symbol.gd")
static func background(canvas:CanvasItem,rect:Rect2,index:int,opacity:=1.0)->void:
	var tile:=Vector2(ATLAS.get_size())*.5
	var region:=Rect2(Vector2(index%2,index/2)*tile+Vector2.ONE,tile-Vector2(2,2))
	canvas.draw_texture_rect_region(ATLAS,rect,region,Color(1,1,1,opacity))
static func scenario_region(index:int)->Rect2:
	index=posmod(index,6)
	var tile:=Vector2(SCENES.get_size())/Vector2(3,2)
	return Rect2(Vector2(index%3,index/3)*tile+Vector2.ONE*2,tile-Vector2.ONE*4)

static func scenario(canvas:CanvasItem,rect:Rect2,index:int,opacity:=1.0)->void:
	var region:=scenario_region(index)
	# Crop to fit rather than stretching the landscapes across different boards.
	var ratio:=rect.size.x/rect.size.y
	var use:=Vector2(minf(region.size.x,region.size.y*ratio),minf(region.size.y,region.size.x/ratio))
	region=Rect2(region.get_center()-use*.5,use)
	canvas.draw_texture_rect_region(SCENES,rect,region,Color(1,1,1,opacity))

static func preview(index:int)->AtlasTexture:
	var tex:=AtlasTexture.new()
	tex.atlas=SCENES
	tex.region=scenario_region(index)
	return tex

static func gem(canvas:CanvasItem,p:Vector2,r:float,index:int,magic:=0,alpha:=1.0)->void:
	index=posmod(index,6)
	var c:=Color(Pet.SPECIES[index].color);c.a=alpha
	var bright:=c.lightened(.42);var dark:=c.darkened(.42)
	# Silhouettes distinguish the elements without relying only on color.
	var outlines:Array=[
		[Vector2(0,-1),Vector2(.84,-.32),Vector2(.63,.63),Vector2(0,1),Vector2(-.63,.63),Vector2(-.84,-.32)],
		[Vector2(0,-1),Vector2(.72,-.17),Vector2(.88,.46),Vector2(.44,.94),Vector2(-.44,.94),Vector2(-.88,.46),Vector2(-.72,-.17)],
		[Vector2(-.68,-.74),Vector2(.60,-.84),Vector2(1,-.08),Vector2(.55,.83),Vector2(-.55,.83),Vector2(-1,-.08)],
		[Vector2(0,-.95),Vector2(.97,0),Vector2(0,.95),Vector2(-.97,0)],
		[Vector2(0,-1),Vector2(.73,-.71),Vector2(1,0),Vector2(.73,.71),Vector2(0,1),Vector2(-.73,.71),Vector2(-1,0),Vector2(-.73,-.71)],
		[Vector2(-.58,-.93),Vector2(.58,-.93),Vector2(.88,-.28),Vector2(.72,.65),Vector2(0,.99),Vector2(-.72,.65),Vector2(-.88,-.28)]
	]
	var vertices:=PackedVector2Array()
	for v in outlines[index]: vertices.append(p+Vector2(v)*r)
	canvas.draw_circle(p+Vector2(0,r*.12),r*.92,Color(0.035,.03,.08,.34*alpha))
	canvas.draw_colored_polygon(vertices,dark)
	for j in range(vertices.size()):
		var a:=vertices[j];var b:=vertices[(j+1)%vertices.size()]
		var shade:=bright if (a.y+b.y)*.5<p.y-r*.15 else c if a.x+b.x<2*p.x else dark.lightened(.18)
		canvas.draw_colored_polygon(PackedVector2Array([a,b,p+Vector2(.14,-.16)*r]),shade)
	var outline:=vertices.duplicate();outline.append(vertices[0])
	canvas.draw_polyline(outline,Color(bright.r,bright.g,bright.b,.86*alpha),maxf(1,r*.065),true)
	SYMBOL.paint(canvas,p,r*.38,index,Color(1,.96,.83,alpha*.97))
	if magic>0:
		canvas.draw_arc(p,r*1.06,0,TAU,36,Color(1,.96,.63,alpha),2,true)
		if magic==1 or magic==3: canvas.draw_line(p-Vector2(r*.85,0),p+Vector2(r*.85,0),Color(1,.95,.66,alpha),2,true)
		if magic==2 or magic==3: canvas.draw_line(p-Vector2(0,r*.85),p+Vector2(0,r*.85),Color(1,.95,.66,alpha),2,true)
