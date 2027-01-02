extends RefCounted
# Original back-facing sprites, generated specifically for Encantics.
# Keep each cell center and planted-foot baseline stable across the gait.
const A_PATH:="res://assets/runner_rear_a.webp"
const B_PATH:="res://assets/runner_rear_b.webp"
const PROPS_PATH:="res://assets/runner_props.webp"
const CROUCH_PATH:="res://assets/runner_crouch.webp"
const IDLE_PATH:="res://assets/runner_idle_59.webp"
const STRIDE_PATH:="res://assets/runner_stride_59.webp"
const APEX_PATH:="res://assets/runner_airborne_59.webp"
const JUMP_PATH:="res://assets/runner_jump.webp"
# Visible alpha bounds measured independently for each animation frame.
# Jump sprites use a row boundary at y=470 to avoid cropping raised ears.
const REAR_REGIONS={
	IDLE_PATH:[Rect2(146,7,282,467),Rect2(583,14,373,470),Rect2(1081,12,357,462),Rect2(112,512,321,464),Rect2(617,511,305,456),Rect2(1119,520,294,448)],
	STRIDE_PATH:[Rect2(100,21,309,432),Rect2(594,31,335,422),Rect2(1098,26,322,427),Rect2(94,535,329,421),Rect2(563,534,333,421),Rect2(1083,537,320,419)],
	A_PATH:[Rect2(67,15,419,471),Rect2(586,25,362,457),Rect2(1088,16,379,468),Rect2(64,521,408,465),Rect2(555,516,365,470),Rect2(1126,527,346,457)],
	B_PATH:[Rect2(69,15,416,464),Rect2(585,24,365,456),Rect2(1089,17,348,464),Rect2(67,520,408,468),Rect2(562,514,358,472),Rect2(1089,526,317,461)],
	CROUCH_PATH:[Rect2(30,87,481,406),Rect2(523,95,493,407),Rect2(1040,108,458,394),Rect2(46,581,466,394),Rect2(512,582,476,398),Rect2(1028,580,473,400)],
	JUMP_PATH:[Rect2(53,18,450,427),Rect2(554,20,398,415),Rect2(1089,14,375,414),Rect2(28,501,465,420),Rect2(521,497,400,404),Rect2(1119,501,384,388)]
}
# Trimmed tile strips avoid the neighboring wing silhouette where two
# generated source bounding boxes overlap. Pivot is the feet, not the tail.
const APEX_PARTS:=[
 [Rect2(46,8,530,463)],[Rect2(576,8,419,468)],[Rect2(1066,7,353,479)],
 [Rect2(12,489,607,281),Rect2(12,770,506,222)],
 [Rect2(620,490,293,280),Rect2(522,770,391,229)],
 [Rect2(1056,502,343,484)]]
const APEX_PIVOTS:=[Vector2(314,374),Vector2(786,370),Vector2(1270,354),Vector2(318,843),Vector2(791,829),Vector2(1269,819)]
const CROUCH_PAWS:=[398.,407.,394.,380.,374.,375.]

static var atlases:Dictionary={}
static var cells:Dictionary={}
static func atlas(path:String)->Texture2D:
	if atlases.has(path): return atlases[path]
	if not ResourceLoader.exists(path): return null
	var tex:Texture2D=load(path)
	var regions:Array=[]
	if path==APEX_PATH:pass
	elif REAR_REGIONS.has(path):
		for i in range(6):
			var r:Rect2=REAR_REGIONS[path][i]
			var center:=Vector2((i%3)*512+256,(i/3)*512)
			var ground:float=r.end.y if path!=CROUCH_PATH else center.y+float(CROUCH_PAWS[i])
			if path==IDLE_PATH:ground=float([448,448,448,962,962,962][i])
			regions.append({"region":r,"center_offset":r.get_center().x-center.x,"paw_y":ground-r.position.y})
	else:
		var img:=tex.get_image()
		var tile:=Vector2i(img.get_size()/Vector2i(3,2))
		for i in range(6):
			var cell:=Rect2i(Vector2i(i%3,i/3)*tile,tile)
			var used:=img.get_region(cell).get_used_rect()
			if not used.has_area(): used=Rect2i(Vector2i.ZERO,tile)
			regions.append({"region":Rect2(cell.position+used.position,used.size),"center_offset":float(used.get_center().x-tile.x*.5),"paw_y":float(used.size.y)})
	atlases[path]=tex
	cells[path]=regions
	return tex

static func frame_info(species:int,height:float,phase:float,action:="run")->Dictionary:
	# A planted-foot reference scale is shared between all four action
	# poses. Tucked legs and folded wings change the actual silhouette,
	# never the size of the entire character.
	var index:=clampi(species,0,5)
	var paths:=[A_PATH,STRIDE_PATH,B_PATH,STRIDE_PATH]
	var path:String=JUMP_PATH if action=="jump" else CROUCH_PATH if action=="slide" else IDLE_PATH if action=="idle" else paths[posmod(floori(phase*4.0),4)]
	var tex:=atlas(path)
	if tex==null:
		path=A_PATH;tex=atlas(path)
	if tex==null or atlas(A_PATH)==null:return {}
	var cell:Dictionary=cells[path][index]
	var region:Rect2=cell.region
	var base:Rect2=cells[A_PATH][index].region
	var factor:=height/maxf(1.0,base.size.y)
	var wh:=region.size*factor
	var pos:=Vector2(float(cell.center_offset)*factor-wh.x*.5,-float(cell.paw_y)*factor)
	return {"tex":tex,"path":path,"region":region,"rect":Rect2(pos,wh),"scale":factor}

static func apex(canvas:CanvasItem,foot:Vector2,species:int,height:float,alpha:=1.0)->bool:
	var tex:=atlas(APEX_PATH)
	if tex==null or atlas(A_PATH)==null:return false
	var i:=clampi(species,0,5)
	var base:Rect2=cells[A_PATH][i].region
	var factor:=height/maxf(1,base.size.y)
	var pivot:Vector2=APEX_PIVOTS[i]
	for source in APEX_PARTS[i]:
		var r:Rect2=source
		canvas.draw_texture_rect_region(tex,Rect2(foot+(r.position-pivot)*factor,r.size*factor),r,Color(1,1,1,alpha),false,true)
	return true

static func rear(canvas:CanvasItem,foot:Vector2,species:int,height:float,phase:float,alpha:=1.0,action:="run")->void:
	if action=="apex":
		if apex(canvas,foot,species,height,alpha):return
		action="jump"
	var frame:=frame_info(species,height,phase,action)
	if frame.is_empty():return
	var rect:Rect2=frame.rect
	rect.position+=foot
	canvas.draw_texture_rect_region(frame.tex,rect,frame.region,Color(1,1,1,alpha))

static func prop(canvas:CanvasItem,foot:Vector2,id:int,height:float,tint:=Color.WHITE)->bool:
	var tex:=atlas(PROPS_PATH)
	if tex==null: return false
	var region:Rect2=cells[PROPS_PATH][clampi(id,0,5)].region
	var wh:=region.size*(height/maxf(1.0,region.size.y))
	canvas.draw_texture_rect_region(tex,Rect2(foot-Vector2(wh.x*.5,wh.y),wh),region,tint)
	return true
