extends RefCounted
# Original transparent sprite atlas. The bounds were measured on each
# individual cell's visible alpha; keep a tiny padding to preserve antialiasing.
const GEMS_PATH:="res://assets/elemental_crystals.webp"
const PROPS_PATH:="res://assets/arcade_props_47.webp"
static var gem_atlas:Texture2D
static var prop_atlas:Texture2D
const GEM_REGIONS:=[Rect2(85,22,346,470),Rect2(624,21,287,459),Rect2(1095,21,355,471),Rect2(80,529,349,460),Rect2(570,566,388,390),Rect2(1075,529,397,465)]
const PROP_REGIONS:=[Rect2(171,37,189,453),Rect2(607,26,323,464),Rect2(1029,178,488,215),Rect2(38,606,448,318),Rect2(569,557,396,391),Rect2(1066,542,416,422)]
enum {FLASK,CARD,ISLAND,ALTAR,TILE,MEDALLION}
static func fitted(r:Rect2,region:Rect2)->Rect2:
	var scale_factor:=minf(r.size.x/region.size.x,r.size.y/region.size.y)
	var actual:=region.size*scale_factor
	return Rect2(r.get_center()-actual*.5,actual)
static func crystal(canvas:CanvasItem,p:Vector2,radius:float,id:int,tint:=Color.WHITE)->void:
	var source:Rect2=GEM_REGIONS[posmod(id,6)]
	var bounds:=Rect2(p-Vector2.ONE*radius,Vector2.ONE*radius*2.0)
	if gem_atlas==null:gem_atlas=load(GEMS_PATH)
	canvas.draw_texture_rect_region(gem_atlas,fitted(bounds,source),source,tint)
static func prop(canvas:CanvasItem,bounds:Rect2,id:int,tint:=Color.WHITE)->Rect2:
	var source:Rect2=PROP_REGIONS[clampi(id,0,5)]
	var target:=fitted(bounds,source)
	if prop_atlas==null:prop_atlas=load(PROPS_PATH)
	canvas.draw_texture_rect_region(prop_atlas,target,source,tint)
	return target
