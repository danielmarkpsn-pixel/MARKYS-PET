extends RefCounted
const BG_PATH:="res://assets/trials_realms.webp"
const PROP_PATH:="res://assets/trials_props.webp"
const REGIONS:=[Rect2(9,31,652,462),Rect2(700,1,588,520),Rect2(5,524,695,673),Rect2(710,616,581,501)]
static var bg:Texture2D
static var atlas:Texture2D
static func background(index:int)->Texture2D:
	if bg==null:bg=load(BG_PATH)
	var t:=AtlasTexture.new();t.atlas=bg;t.region=Rect2(index*512+2,2,508,1020)
	return t
static func prop(canvas:CanvasItem,index:int,bounds:Rect2,tint:=Color.WHITE)->Rect2:
	if atlas==null:atlas=load(PROP_PATH)
	if atlas==null:return bounds
	var r:Rect2=REGIONS[index]
	var wh:=r.size*minf(bounds.size.x/r.size.x,bounds.size.y/r.size.y)
	var rect:=Rect2(bounds.get_center()-wh*.5,wh)
	canvas.draw_texture_rect_region(atlas,rect,r,tint)
	return rect
static func background_region(canvas:CanvasItem,index:int,target:Rect2,vertical:float)->void:
	if bg==null:bg=load(BG_PATH)
	if bg==null:return
	var h:=clampf(508.0*target.size.y/target.size.x,450,1018)
	var y:=lerpf(2,1020-h,clampf(vertical,0,1))
	canvas.draw_texture_rect_region(bg,target,Rect2(index*512+2,y,508,h))


# Six-by-eight texture patches share exact edges and UVs. Only the wings and
# tail flex; the central saddle strip and the riders remain on fixed anchors.
static func mother(canvas:CanvasItem,at:Rect2,clock:float)->void:
	if atlas==null:atlas=load(PROP_PATH)
	if atlas==null:return
	var region:Rect2=REGIONS[2]
	var wh:=region.size*minf(at.size.x/region.size.x,at.size.y/region.size.y)
	var pos:=at.get_center()-wh*.5
	var points:Array[Vector2]=[]
	var uv:Array[Vector2]=[]
	for j in range(9):
		for i in range(7):
			var n:=Vector2(i/6.0,j/8.0)
			var wing:=smoothstep(.13,.44,absf(n.x-.5))*(1.0-smoothstep(.64,.82,n.y))*smoothstep(.06,.23,n.y)
			var tail:=smoothstep(.63,1.0,n.y)*(1.0-smoothstep(.04,.19,absf(n.x-.5)))
			var deflection:=Vector2(sin(clock*2.4+n.y*3.0)*tail*6.0, sin(clock*3.9+absf(n.x-.5)*2.5)*wing*15.0)
			points.append(pos+n*wh+deflection)
			uv.append((region.position+n*region.size)/atlas.get_size())
	for j in range(8):
		for i in range(6):
			var index:=j*7+i
			var a:=index;var b:=index+1;var c:=index+8;var d:=index+7
			canvas.draw_polygon(PackedVector2Array([points[a],points[b],points[c],points[d]]),PackedColorArray([Color.WHITE]),PackedVector2Array([uv[a],uv[b],uv[c],uv[d]]),atlas)
