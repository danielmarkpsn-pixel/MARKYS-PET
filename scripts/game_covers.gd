extends RefCounted
# Capas ilustradas próprias por minijogo (amostra 2027-01-01).
# Expansível: gerar a capa, salvar em assets/cover_<key>.webp e
# adicionar a linha aqui. Jogo sem capa usa o cenário+ícone antigos.
const COVERS := {
	"islands": preload("res://assets/cover_islands.webp"),
	"wings": preload("res://assets/cover_wings.webp"),
	"blasts": preload("res://assets/cover_blasts.webp"),
	"match": preload("res://assets/cover_match.webp"),
	"hurdles": preload("res://assets/cover_hurdles.webp"),
	"lanterns": preload("res://assets/cover_lanterns.webp"),
	"rune_claim": preload("res://assets/cover_rune_claim.webp"),
	"orb_match": preload("res://assets/cover_orb_match.webp"),
	"storm_circle": preload("res://assets/cover_storm_circle.webp"),
}
static func has_cover(key:String)->bool:
	return COVERS.has(key)
static func cover(key:String)->Texture2D:
	return COVERS.get(key)
