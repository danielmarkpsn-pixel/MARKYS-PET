extends RefCounted
# Atlas cells are authored for this camera, not borrowed from generic arenas.
const WORLD_PATH:="res://assets/dash_landscapes.webp"
const OBJECT_PATH:="res://assets/dash_objects.webp"
const Fallback=preload("res://scripts/arcade_art.gd")
const RearArt=preload("res://scripts/runner_art.gd")
static var world:Texture2D
static var props:Texture2D
static var loaded:=false
static var regions:Array[Rect2]=[]
# Measured visible silhouettes, not the whole cell (which contains very
# faint glow). Otherwise fire and the crystal are tiny inside empty space.
const CORE:=[Rect2(2,149,371,287),Rect2(13,309,358,107),Rect2(6,289,378,129),Rect2(0,163,382,261),Rect2(115,113,151,273),Rect2(34,85,309,324),Rect2(40,104,319,269),Rect2(49,29,263,418)]

static func prepare()->void:
	if loaded: return
	loaded=true
	if ResourceLoader.exists(WORLD_PATH): world=load(WORLD_PATH)
	if not ResourceLoader.exists(OBJECT_PATH): return
	props=load(OBJECT_PATH)
	var cell_size:=Vector2(props.get_size())/Vector2(4,2)
	for i in range(8):
		var local:Rect2=CORE[i]
		var bounds:=local.grow(5).intersection(Rect2(Vector2.ZERO,Vector2(384,512)))
		var factor:=cell_size/Vector2(384,512)
		regions.append(Rect2(Vector2(i%4,i/4)*cell_size+bounds.position*factor,bounds.size*factor))

static func background(canvas:CanvasItem,rect:Rect2,zone:int,alpha:=1.0)->void:
	prepare()
	if world==null:
		Fallback.scenario(canvas,rect,[1,4,5][zone],alpha)
		return
	var tile:=Vector2(world.get_size())/Vector2(3,2)
	var source:=Rect2(Vector2(zone,0)*tile+Vector2(2,2),tile-Vector2(4,4))
	# The painted skyline was authored at ~38% of its cell. Match it to
	# the runner lens near y=190, and extend only the quiet floor at bottom.
	var height:=rect.size.y*.70
	var top:=Rect2(rect.position,Vector2(rect.size.x,height))
	canvas.draw_texture_rect_region(world,top,source,Color(1,1,1,alpha))
	var tail:=Rect2(Vector2(source.position.x,source.end.y-18),Vector2(source.size.x,18))
	canvas.draw_texture_rect_region(world,Rect2(rect.position+Vector2(0,height),Vector2(rect.size.x,rect.size.y-height)),tail,Color(1,1,1,alpha))

static func road(canvas:CanvasItem,points:PackedVector2Array,zone:int,v_far:float,v_near:float,reverse:bool,tint:Color)->void:
	prepare()
	if world==null:
		canvas.draw_colored_polygon(points,Color("#9d8a6b").lerp(tint,.35))
		return
	var left:=float(zone)/3.0+.002
	var right:=float(zone+1)/3.0-.002
	# Mirrored longitudinal repeats share the exact border pixels. This
	# avoids the full-width seams that used to flash toward the camera.
	if reverse:
		v_far=1.0-v_far
		v_near=1.0-v_near
	var top:=.502
	var bottom:=.998
	var a:=lerpf(top,bottom,clampf(v_far,0,1))
	var b:=lerpf(top,bottom,clampf(v_near,0,1))
	var uv:=PackedVector2Array([Vector2(left,a),Vector2(right,a),Vector2(right,b),Vector2(left,b)])
	canvas.draw_polygon(points,PackedColorArray([tint,tint,tint,tint]),uv,world)

static func prop(canvas:CanvasItem,foot:Vector2,id:int,height:float,max_width:float,tint:=Color.WHITE)->bool:
	prepare()
	if props==null:
		return RearArt.prop(canvas,foot,5 if id==7 else id,height,tint) if id<5 or id==7 else false
	var r:=regions[clampi(id,0,7)]
	var factor:=minf(height/maxf(1.0,r.size.y),max_width/maxf(1.0,r.size.x))
	var extent:=r.size*factor
	# The arch must visually span a whole playable lane and have a
	# genuinely open passage when the Felidraco ducks.
	if id==3: extent=Vector2(max_width,height)
	canvas.draw_texture_rect_region(props,Rect2(foot-Vector2(extent.x*.5,extent.y),extent),r,tint)
	return true
