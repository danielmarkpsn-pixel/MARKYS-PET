extends RefCounted
# Original back-facing sprites, generated specifically for Encantics.
# Keep each cell center and planted-foot baseline stable across the gait.
const A_PATH:="res://assets/runner_rear_a.webp"
const B_PATH:="res://assets/runner_rear_b.webp"
const PROPS_PATH:="res://assets/runner_props.webp"
static var atlases:Dictionary={}
static var cells:Dictionary={}
static func atlas(path:String)->Texture2D:
	if atlases.has(path): return atlases[path]
	if not ResourceLoader.exists(path): return null
	var tex:Texture2D=load(path)
	var img:=tex.get_image()
	var tile:=Vector2i(img.get_size()/Vector2i(3,2))
	var regions:Array=[]
	for i in range(6):
		var cell:=Rect2i(Vector2i(i%3,i/3)*tile,tile)
		var used:=img.get_region(cell).get_used_rect()
		if not used.has_area(): used=Rect2i(Vector2i.ZERO,tile)
		regions.append({"region":Rect2(cell.position+used.position,used.size),"center_offset":float(used.get_center().x-tile.x*.5)})
	atlases[path]=tex
	cells[path]=regions
	return tex

static func rear(canvas:CanvasItem,foot:Vector2,species:int,height:float,phase:float,alpha:=1.0)->void:
	var path:=B_PATH if floori(phase*2.0)%2==1 and ResourceLoader.exists(B_PATH) else A_PATH
	var tex:=atlas(path)
	if not tex: return
	var cell:Dictionary=cells[path][clampi(species,0,5)]
	var region:Rect2=cell.region
	var factor:=height/maxf(1.0,region.size.y)
	var wh:=region.size*factor
	var pos:=foot+Vector2(float(cell.center_offset)*factor-wh.x*.5,-wh.y)
	canvas.draw_texture_rect_region(tex,Rect2(pos,wh),region,Color(1,1,1,alpha))

static func prop(canvas:CanvasItem,foot:Vector2,id:int,height:float,tint:=Color.WHITE)->bool:
	var tex:=atlas(PROPS_PATH)
	if tex==null: return false
	var region:Rect2=cells[PROPS_PATH][clampi(id,0,5)].region
	var wh:=region.size*(height/maxf(1.0,region.size.y))
	canvas.draw_texture_rect_region(tex,Rect2(foot-Vector2(wh.x*.5,wh.y),wh),region,tint)
	return true
