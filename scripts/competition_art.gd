extends RefCounted
# Original competition environments. All tiles have clear playable ground.
const ATLAS=preload("res://assets/competition_realms.webp")
static func preview(index:int)->Texture2D:
	index=posmod(index,4)
	var tile:=ATLAS.get_size()/Vector2(2,2)
	var tex:=AtlasTexture.new()
	tex.atlas=ATLAS
	tex.region=Rect2(Vector2(index%2,floori(index/2.0))*tile+Vector2.ONE*2,tile-Vector2.ONE*4)
	return tex
