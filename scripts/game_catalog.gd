extends RefCounted
# All the arcade stations, including the daily rotation and medal album.
const ORDER := ["stars","catch","runner","memory","rhythm","runes","alchemy","mosaic","fusion","portals","dash","match"]
const CLASSICS := ["stars","catch","runner","memory","rhythm"]
const NEW_GAMES := ["runes","alchemy","mosaic","fusion","portals"]
# Name, category & duration, actionable instruction, original icon, time, color.
const INFO := {
	"stars":["Caça às Estrelas","Reflexo · 20 s","Toque na essência antes que mude!","★",20,"#efbd65"],
	"catch":["Chuva de Estrelas","Destreza · 30 s","Arraste o Draco; evite as cruzes.","✦",30,"#5bbdcb"],
	"runner":["Bosque Saltitante","Corrida · 35 s","Toque para pular os cristais.","▲",35,"#83bd65"],
	"memory":["Pares Encantados","Memória · 60 s","Revele cartas e encontre seis pares.","◆",60,"#b3cbe2"],
	"rhythm":["Melodia dos Dracos","Memória musical · 45 s","Observe as luzes e repita a sequência.","♫",45,"#ab91ca"],
	"runes":["Jardim de Runas","Combinação · 45 s","Toque em grupos de 3 ou mais runas.","✿",45,"#83bd65"],
	"alchemy":["Oficina Alquímica","Lógica · sem pressa","Toque em dois frascos para separar as essências.","◉",0,"#5bbdcb"],
	"mosaic":["Mosaico Celeste","Estratégia · sem pressa","Escolha uma peça e complete santuários 2×2.","▦",0,"#efbd65"],
	"fusion":["Fusão de Cristais","Combinação · 60 s","Una dois cristais iguais que se tocam.","◇",60,"#ab91ca"],
	"portals":["Dança dos Portais","Precisão · 40 s","Toque quando os anéis se encontrarem.","◎",40,"#f2964e"],
	"match":["Cristais do Reino","Combinação · 18 jogadas","Troque peças vizinhas. Combine 3 ou mais cristais!","✧",0,"#ddba72"],
	"dash":["Disparada dos Cristais","Corrida infinita","Deslize, pule e recolha cristais!","◇",0,"#8fe3c0"],
}
static func medal(points:int)->int:
	return 3 if points>=20 else 2 if points>=12 else 1 if points>=5 else 0
static func medal_name(points:int)->String:
	return ["Sem medalha","Bronze","Prata","Ouro"][medal(points)]
static func medal_color(points:int)->Color:
	return [Color("#95b8bc"),Color("#d5a37a"),Color("#c3d8e5"),Color("#f8d983")][medal(points)]

# The endless run has raw crystal/distance scores; medals stay compatible
# with the original 20-point economy and the book of quests.
static func dash_points(crystals:int)->int:
	return clampi(floori(float(crystals)/3.0),0,20)
