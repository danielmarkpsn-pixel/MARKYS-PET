extends RefCounted
# Each crop has illustrated sprouts, flowers and fruit, with a constant soil baseline.
const A=preload("res://assets/garden_plants_a_60.webp")
const B=preload("res://assets/garden_plants_b_60.webp")
const ITEMS=["valley_fruit","solar_pepper","spring_berry","forest_fruit","cloud_peach","gold_honey","moon_berry","crystal_nectar"]
const POTS=[Vector2(130,250),Vector2(220,240),Vector2(310,250)]
const Garden=preload("res://scripts/garden_catalog.gd")
const PROPS=preload("res://assets/garden_props_60.webp")
static func stage(plot:Dictionary,stamp:float)->int:
	if plot.is_empty(): return -1
	var p:=Garden.progress(plot,stamp)
	if p<.05:return 0
	if float(plot.watered)<0:return 1
	return 2 if p<.77 else 3
static func stage_name(plot:Dictionary,stamp:float)->String:
	if Garden.phase(plot,stamp)=="thirsty":return "Com sede"
	if Garden.phase(plot,stamp)=="ripe":return "Maduro"
	return ["Vazio","Semente","Brotando","Em flor","Frutificando"][stage(plot,stamp)+1]
static func prop(node:CanvasItem,index:int,rect:Rect2,tint:Color=Color.WHITE)->void:
	var regions:=[Rect2(100,105,465,385),Rect2(730,60,395,450),Rect2(20,700,590,430),Rect2(695,630,505,540)]
	node.draw_texture_rect_region(PROPS,rect,regions[index],tint)
static func paint(node:CanvasItem,feet:Vector2,height:float,plot:Dictionary,stamp:float,alpha:float=1.0)->void:
	var s:=stage(plot,stamp)
	var tint:=Color(1,1,1,alpha)
	if s<=0:
		prop(node,0,Rect2(feet-Vector2(height*.235,height*.39),Vector2(height*.47,height*.39)),tint)
		if s==0:
			node.draw_circle(feet-Vector2(0,height*.32),height*.025,Color(.89,.68,.35,alpha))
		return
	var idx:=ITEMS.find(str(plot.get("item","")))
	if idx<0:return
	var tex:Texture2D=A if idx<4 else B
	var col:=idx%4
	var row:=s-1
	var ys:Array= [0,315,666,1086] if idx<4 else [0,302,690,1086]
	var xs:Array=[0,375,725,1075,1448]
	var centers:Array=[200,550,900,1250]
	var bottoms:Array=[309,660,1055] if idx<4 else [294,681,1070]
	var reg:=Rect2(xs[col],ys[row],xs[col+1]-xs[col],ys[row+1]-ys[row])
	var scale:=height/410.0
	var origin:=feet-Vector2((centers[col]-xs[col])*scale,(bottoms[row]-ys[row])*scale)
	if Garden.phase(plot,stamp)=="thirsty":tint=Color(.86,.79,.66,alpha)
	node.draw_texture_rect_region(tex,Rect2(origin,reg.size*scale),reg,tint)
