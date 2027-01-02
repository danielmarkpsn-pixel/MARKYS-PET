extends RefCounted
# Nine individually painted props; distinct material silhouettes replace
# generic discs/text markers. Regions follow the actual atlas boundaries.
const PATH:="res://assets/expedition_props_59.webp"
const REGIONS:=[Rect2(0,0,418,391),Rect2(418,0,418,391),Rect2(836,0,418,391),Rect2(0,391,418,389),Rect2(418,391,418,389),Rect2(836,391,418,389),Rect2(0,780,418,474),Rect2(418,780,418,474),Rect2(836,780,418,474)]
static var texture:Texture2D
static var crops:Dictionary={}
static func icon(index:int)->Texture2D:
 var i:=clampi(index,0,8)
 if crops.has(i):return crops[i]
 if texture==null:texture=load(PATH)
 if texture==null:return null
 var item:=AtlasTexture.new();item.atlas=texture
 var ref:Rect2=REGIONS[i]
 var scale:=Vector2(texture.get_size())/Vector2(1254,1254)
 item.region=Rect2(ref.position*scale,ref.size*scale)
 item.filter_clip=true
 crops[i]=item
 return item
static func paint(canvas:CanvasItem,index:int,bounds:Rect2,tint:=Color.WHITE)->void:
 var tex:=icon(index)
 if tex==null:return
 var wh:=Vector2(tex.get_size())*minf(bounds.size.x/tex.get_width(),bounds.size.y/tex.get_height())
 canvas.draw_texture_rect(tex,Rect2(bounds.get_center()-wh*.5,wh),false,tint)
static func trophy(mode:String)->int:
 return 8 if mode=="mountain" else 6 if mode=="vault" else 7
