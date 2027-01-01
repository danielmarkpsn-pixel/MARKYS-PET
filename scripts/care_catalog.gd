extends RefCounted
# Central catalog: inventory, interaction art and descriptions share these keys.
const ITEMS := [
	{"key":"valley_fruit","name":"Fruta do vale","group":"food","form":"fruit","price":4,"color":"#e99060","effects":{0:22},"element":-1},
	{"key":"root_soup","name":"Caldo de raízes","group":"food","form":"bowl","price":7,"color":"#e8c078","effects":{0:32,4:4},"element":-1},
	{"key":"rune_cookie","name":"Biscoito rúnico","group":"food","form":"cookie","price":6,"color":"#dca96a","effects":{0:15,3:10},"element":-1},
	{"key":"crystal_nectar","name":"Néctar de cristal","group":"food","form":"bottle","price":8,"color":"#a5b8e8","effects":{0:20,5:14},"element":-1},
	{"key":"solar_pepper","name":"Pimenta solar","group":"food","form":"fruit","price":10,"color":"#f28c49","effects":{0:28,3:5},"element":0},
	{"key":"spring_berry","name":"Baga das fontes","group":"food","form":"fruit","price":10,"color":"#51cde5","effects":{0:28,3:5},"element":1},
	{"key":"forest_fruit","name":"Fruta da floresta","group":"food","form":"fruit","price":10,"color":"#8fc766","effects":{0:28,3:5},"element":2},
	{"key":"cloud_peach","name":"Pêssego das nuvens","group":"food","form":"fruit","price":10,"color":"#9ac9ee","effects":{0:28,3:5},"element":3},
	{"key":"gold_honey","name":"Mel dourado","group":"food","form":"bottle","price":10,"color":"#f4d36b","effects":{0:28,3:5},"element":4},
	{"key":"moon_berry","name":"Amora lunar","group":"food","form":"fruit","price":10,"color":"#ac89d7","effects":{0:28,3:5},"element":5},
	{"key":"flower_soap","name":"Sabão floral","group":"care","form":"soap","price":4,"color":"#acd7e4","effects":{1:100,3:8},"element":-1},
	{"key":"vital_elixir","name":"Elixir vital","group":"care","form":"bottle","price":10,"color":"#92dcaf","effects":{4:35},"element":-1,"treats":"weakness"},
	{"key":"nourishing_broth","name":"Caldo restaurador","group":"care","form":"bowl","price":10,"color":"#e9a777","effects":{0:32,4:14},"element":-1,"treats":"malnutrition"},
	{"key":"forest_balm","name":"Bálsamo da floresta","group":"care","form":"bottle","price":9,"color":"#a9d6a3","effects":{1:30,4:20},"element":-1,"treats":"grime_fever"},
	{"key":"rest_infusion","name":"Infusão de repouso","group":"care","form":"bottle","price":8,"color":"#b6a4e5","effects":{2:25,4:14},"element":-1,"treats":"exhaustion"}
]
const STARTER := {"valley_fruit":2,"flower_soap":1}
const STAT_LABELS := ["Comida","Higiene","Energia","Alegria","Saúde","Magia"]
const OPPOSITES := [1,0,3,2,5,4]
const DIAGNOSES := {
	"healthy":{"name":"Saudável","advice":"Mantenha as necessidades em dia.","room":0,"item":""},
	"malnutrition":{"name":"Fraqueza por fome","advice":"Alimente-o e cuide da saúde.","room":1,"item":"nourishing_broth"},
	"grime_fever":{"name":"Febre da sujeira","advice":"Dê um banho e trate a saúde.","room":2,"item":"forest_balm"},
	"exhaustion":{"name":"Exaustão mágica","advice":"Deixe-o descansar e trate a saúde.","room":0,"item":"rest_infusion"},
	"weakness":{"name":"Debilidade","advice":"Cuide das necessidades e da saúde.","room":2,"item":"vital_elixir"}
}
const DECOR := [
	{"key":"classic","name":"Bosque clássico","price":0,"color":"#e2c18a","desc":"Ambiente original"},
	{"key":"fireflies","name":"Vagalumes dourados","price":80,"color":"#f8d77e","desc":"Luzes mágicas flutuantes"},
	{"key":"moonlight","name":"Luar encantado","price":100,"color":"#b9b5f5","desc":"Brilho lunar e estrelas"},
	{"key":"bloom","name":"Primavera eterna","price":120,"color":"#eea9cd","desc":"Pétalas e flores flutuantes"}
]
const ACHIEVEMENTS := [
	{"key":"care","name":"Coração cuidador","desc":"Realize 20 cuidados","goal":20,"reward":25,"color":"#e4a4bf"},
	{"key":"food","name":"Chefe do santuário","desc":"Sirva 15 refeições","goal":15,"reward":25,"color":"#ebbf82"},
	{"key":"games","name":"Companheiros de diversão","desc":"Conclua 15 partidas","goal":15,"reward":35,"color":"#a9d5eb"},
	{"key":"bond","name":"Amizade verdadeira","desc":"Alcance vínculo 50 com um Felidraco","goal":50,"reward":40,"color":"#c8b5eb"},
	{"key":"elements","name":"Explorador elemental","desc":"Descubra os seis elementos","goal":6,"reward":60,"color":"#a4d0a2"},
	{"key":"journey","name":"Uma vida de histórias","desc":"Acompanhe uma jornada de 100h","goal":1,"reward":100,"color":"#efd187"}
]
static func item(key:String)->Dictionary:
	for d in ITEMS:
		if d.key==key: return d
	return {}
static func decor(key:String)->Dictionary:
	for d in DECOR:
		if d.key==key: return d
	return {}
static func taste(d:Dictionary,species:int)->int:
	var e:int=int(d.get("element",-1))
	if e<0: return 0
	if species==e: return 1
	return -1 if OPPOSITES[species]==e else 0
static func effect_text(d:Dictionary)->String:
	var parts:Array[String]=[]
	for stat in d.effects:
		parts.append("+%d %s" % [int(d.effects[stat]),STAT_LABELS[int(stat)]])
	return " · ".join(parts)
# Condition is a persistent diagnosis; treating the symptom alone is not enough.
static func diagnosis(n:Array,previous:String="healthy")->String:
	if n[4]>=75 and n[0]>=30 and n[1]>=30 and n[2]>=25: return "healthy"
	if n[4]<60:
		if n[0]<25: return "malnutrition"
		if n[1]<25: return "grime_fever"
		if n[2]<20: return "exhaustion"
		if previous=="healthy": return "weakness"
	if not DIAGNOSES.has(previous): return "healthy"
	return previous
