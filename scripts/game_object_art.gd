extends RefCounted
# Illustrated minigame objects (lote 1 da varredura de genéricos, 2027-01-01).
# Each sprite is generated kingdom art with a clean transparent cutout; the
# games keep their original simulation, hitboxes and timing — only the
# drawing of these objects changed.
const PATHS:={
	"wings_ring":"res://assets/object_wings_ring.webp",
	"portal":"res://assets/object_portal.webp",
	"rune_circle":"res://assets/object_rune_circle.webp",
	"storm_zone":"res://assets/object_storm_zone.webp",
	"explosion":"res://assets/object_explosion.webp",
	"shield":"res://assets/object_shield.webp",
	"heart":"res://assets/object_heart.webp",
	"orb":"res://assets/object_orb.webp",
	"eclipse_court":"res://assets/object_eclipse_court.webp",
	"volcanic_track":"res://assets/object_volcanic_track.webp",
}
static var cache:={}

static func texture(name:String)->Texture2D:
	if not cache.has(name): cache[name]=load(PATHS[name])
	return cache[name]

# Draws the sprite centered on p, fitted inside a box of the given size.
static func centered(canvas:CanvasItem,name:String,p:Vector2,box:Vector2,tint:=Color.WHITE)->void:
	var tex:=texture(name)
	var s:=minf(box.x/float(tex.get_width()),box.y/float(tex.get_height()))
	var size:=Vector2(tex.get_width(),tex.get_height())*s
	canvas.draw_texture_rect(tex,Rect2(p-size*.5,size),false,tint)

# Draws the sprite stretched over the exact rect (court/track surfaces).
static func cover(canvas:CanvasItem,name:String,rect:Rect2,tint:=Color.WHITE)->void:
	canvas.draw_texture_rect(texture(name),rect,false,tint)
