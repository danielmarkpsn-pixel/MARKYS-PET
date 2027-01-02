extends RefCounted
const Rig=preload("res://scripts/draco_motion_library.gd")
const BG_PATH:="res://assets/trials_realms.webp"
const PROP_PATH:="res://assets/trials_props.webp"
const REGIONS:=[Rect2(9,31,652,462),Rect2(700,1,588,520),Rect2(5,524,695,673),Rect2(710,616,581,501)]
static var expedition_atlas:Texture2D
static var stage_atlas:Texture2D
static var sky:Texture2D
static var bg:Texture2D
static var atlas:Texture2D
static func background(index:int,phase:=1)->Texture2D:
	if phase>1:
		var source:Texture2D
		if phase>=4:
			if expedition_atlas==null:expedition_atlas=load("res://assets/expedition_realms_59.webp")
			source=expedition_atlas
		else:
			if stage_atlas==null:stage_atlas=load("res://assets/trials_stages_58.webp")
			source=stage_atlas
		if source!=null:
			var tile:=Vector2(source.get_size())/Vector2(3,2)
			var region:=AtlasTexture.new();region.atlas=source
			region.region=Rect2(Vector2(index,(phase-2)%2)*tile+Vector2.ONE*2,tile-Vector2.ONE*4)
			region.filter_clip=true
			return region
	if index==2:
		if sky==null:sky=load("res://assets/trials_sky_51.webp")
		return sky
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
static func background_region(canvas:CanvasItem,index:int,target:Rect2,vertical:float,phase:=1,opacity:=1.0)->void:
	if phase>=4:
		var tex:=background(index,phase)
		if tex!=null:
			var wh:=Vector2(tex.get_size())
			var h:=minf(wh.y,wh.x*target.size.y/target.size.x)
			var w:=h*target.size.x/target.size.y
			canvas.draw_texture_rect_region(tex,target,Rect2(Vector2((wh.x-w)*.5,clampf(vertical,0,1)*(wh.y-h)),Vector2(w,h)),Color(1,1,1,opacity))
			return
	if phase>1:
		if stage_atlas==null:stage_atlas=load("res://assets/trials_stages_58.webp")
		if stage_atlas!=null:
			var tile:=Vector2(stage_atlas.get_size())/Vector2(3,2)
			var origin:=Vector2(index,phase-2)*tile
			var h:=minf(tile.y-4,(tile.x-4)*target.size.y/target.size.x)
			var w:=h*target.size.x/target.size.y
			canvas.draw_texture_rect_region(stage_atlas,target,Rect2(origin+Vector2((tile.x-w)*.5,2+clampf(vertical,0,1)*(tile.y-h-4)),Vector2(w,h)),Color(1,1,1,opacity))
			return
	if index==2:
		if sky==null:sky=load("res://assets/trials_sky_51.webp")
		var h:=870.0
		var w:=h*target.size.x/target.size.y
		canvas.draw_texture_rect_region(sky,target,Rect2((1024-w)*.5+sin(vertical*TAU)*36,clampf(vertical,0,1)*(1000-h),w,h),Color(1,1,1,opacity))
		return
	if bg==null:bg=load(BG_PATH)
	if bg==null:return
	var h:=clampf(508.0*target.size.y/target.size.x,450,1018)
	var y:=lerpf(2,1020-h,clampf(vertical,0,1))
	canvas.draw_texture_rect_region(bg,target,Rect2(index*512+2,y,508,h),Color(1,1,1,opacity))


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
	var pose:=Rig.sample("flight",clock*.63)
	for j in range(9):
		for i in range(7):
			var n:=Vector2(i/6.0,j/8.0)
			var wing:=smoothstep(.13,.44,absf(n.x-.5))*(1.0-smoothstep(.64,.82,n.y))*smoothstep(.06,.23,n.y)
			var tail:=smoothstep(.63,1.0,n.y)*(1.0-smoothstep(.04,.19,absf(n.x-.5)))
			var deflection:=Vector2(pose[2]*tail*32.0, (pose[3] if n.x<.5 else pose[4])*wing*24.0)
			points.append(pos+n*wh+deflection)
			uv.append((region.position+n*region.size)/atlas.get_size())
	for j in range(8):
		for i in range(6):
			var index:=j*7+i
			var a:=index;var b:=index+1;var c:=index+8;var d:=index+7
			canvas.draw_polygon(PackedVector2Array([points[a],points[b],points[c],points[d]]),PackedColorArray([Color.WHITE]),PackedVector2Array([uv[a],uv[b],uv[c],uv[d]]),atlas)

# Articulated texture patches: the guardian breathes at rest, plants alternating
# forelegs and flexes its body as it hauls the chain. Collar stays at the anchor.
static func guardian(canvas:CanvasItem,index:int,bounds:Rect2,clock:float,phase:String)->void:
	if atlas==null:atlas=load(PROP_PATH)
	var r:Rect2=REGIONS[index]
	var wh:=r.size*minf(bounds.size.x/r.size.x,bounds.size.y/r.size.y)
	var origin:=bounds.get_center()-wh*.5
	var points:Array[Vector2]=[]
	var uv:Array[Vector2]=[]
	for j in range(9):
		for i in range(9):
			var n:=Vector2(i/8.0,j/8.0)
			var foot:=smoothstep(.62,.97,n.y)
			var breath:=sin(clock*2.2)*2.0*sin(PI*n.y)
			var stride:=sin(clock*12+n.x*8.0)*foot*(6.5 if phase=="sweep" else .0)
			var tail:=smoothstep(.64,.98,n.x)*sin(clock*4.5+n.y*3)*5.0
			points.append(origin+n*wh+Vector2(stride,breath+tail+absf(stride)*.48))
			uv.append((r.position+n*r.size)/atlas.get_size())
	for j in range(8):
		for i in range(8):
			var a:=j*9+i
			canvas.draw_polygon(PackedVector2Array([points[a],points[a+1],points[a+10],points[a+9]]),PackedColorArray([Color.WHITE]),PackedVector2Array([uv[a],uv[a+1],uv[a+10],uv[a+9]]),atlas)
