extends Control
# Elemental emblems: the illustrated crystals from elemental_crystals.webp
# (flame, drop, leaf, wind, sun, moon), replacing the code-drawn polygons.
# Same paint() signature the menus, trails, coop and alchemy already call.
const Props = preload("res://scripts/arcade_prop_art.gd")
var species:=0
var tint:=Color.WHITE

func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func _draw()->void:
	paint(self,size/2,minf(size.x,size.y)*.5,species,tint)

static func paint(node:CanvasItem,p:Vector2,r:float,index:int,color:Color)->void:
	# The crystal already carries the element color; the old tint only
	# dims it (locked trail, unselected tab) via luminance.
	var dim:=clampf(color.get_luminance()*1.7,.32,1.0)
	Props.crystal(node,p,r,index,Color(dim,dim,dim,color.a))
