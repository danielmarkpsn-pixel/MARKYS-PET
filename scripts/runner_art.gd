extends RefCounted
# Original back-facing sprites, generated specifically for Encantics.
# Keep each cell center and planted-foot baseline stable across the gait.
const Design=preload("res://scripts/draco_design.gd")
const A_PATH:="res://assets/runner_rear_a.webp"
const B_PATH:="res://assets/runner_rear_b.webp"
const PROPS_PATH:="res://assets/runner_props.webp"
const CROUCH_PATH:="res://assets/runner_crouch.webp"
const JUMP_PATH:="res://assets/runner_jump.webp"
# Visible alpha bounds measured independently for each animation frame.
# Jump sprites use a row boundary at y=470 to avoid cropping raised ears.
const REAR_REGIONS={
	A_PATH:[Rect2(67,15,419,471),Rect2(586,25,362,457),Rect2(1088,16,379,468),Rect2(64,521,408,465),Rect2(555,516,365,470),Rect2(1126,527,346,457)],
	B_PATH:[Rect2(69,15,416,464),Rect2(585,24,365,456),Rect2(1089,17,348,464),Rect2(67,520,408,468),Rect2(562,514,358,472),Rect2(1089,526,317,461)],
	CROUCH_PATH:[Rect2(30,87,481,406),Rect2(523,95,493,407),Rect2(1040,108,458,394),Rect2(46,581,466,394),Rect2(512,582,476,398),Rect2(1028,580,473,400)],
	JUMP_PATH:[Rect2(53,18,450,427),Rect2(554,20,398,415),Rect2(1089,14,375,414),Rect2(28,501,465,420),Rect2(521,497,400,404),Rect2(1119,501,384,388)]
}
const CROUCH_PAWS:=[398.,407.,394.,380.,374.,375.]

static var atlases:Dictionary={}
static var cells:Dictionary={}
static func atlas(path:String)->Texture2D:
	if atlases.has(path): return atlases[path]
	if not ResourceLoader.exists(path): return null
	var tex:Texture2D=load(path)
	var regions:Array=[]
	if REAR_REGIONS.has(path):
		for i in range(6):
			var r:Rect2=REAR_REGIONS[path][i]
			var center:=Vector2((i%3)*512+256,(i/3)*512)
			var ground:float=r.end.y if path!=CROUCH_PATH else center.y+float(CROUCH_PAWS[i])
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
	var path:=JUMP_PATH if action=="jump" else CROUCH_PATH if action=="slide" else B_PATH if floori(phase*2.0)%2==1 else A_PATH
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

static func rear(canvas:CanvasItem,foot:Vector2,species:int,height:float,phase:float,alpha:=1.0,action:="run")->void:
	var info:=Design.form(species,1,"rear")
	var region:Rect2=info.region
	var h:=height*(.60 if action=="slide" else 1.0)
	var wh:=region.size*h/maxf(1.0,region.size.y)
	var rect:=Rect2(foot-Vector2(wh.x*.5,wh.y),wh)
	Design.draw(canvas,info,rect,phase*.71,phase,1.0 if action=="run" else .35,Color(1,1,1,alpha),0,0,Vector2.ZERO,species,1,"rear")

static func prop(canvas:CanvasItem,foot:Vector2,id:int,height:float,tint:=Color.WHITE)->bool:
	var tex:=atlas(PROPS_PATH)
	if tex==null: return false
	var region:Rect2=cells[PROPS_PATH][clampi(id,0,5)].region
	var wh:=region.size*(height/maxf(1.0,region.size.y))
	canvas.draw_texture_rect_region(tex,Rect2(foot-Vector2(wh.x*.5,wh.y),wh),region,tint)
	return true
