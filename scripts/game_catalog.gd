extends RefCounted
# All the arcade stations, including the daily rotation and medal album.
const HISTORICAL := ["stars","catch","runner","memory","rhythm","runes","alchemy","mosaic","fusion","portals","dash","match","islands","wings","hurdles","blasts","lanterns","rune_claim","orb_match","storm_circle"]
const ORDER := ["stars","catch","memory","rhythm","alchemy","mosaic","portals","dash","match","islands","wings","hurdles","blasts","lanterns","rune_claim","orb_match","storm_circle"]
const RETIRED := {"runner":"dash","runes":"match","fusion":"match"}
const LEVEL_NAMES := ["Explorador","Aventureiro","Guardião"]
const CLASSICS := ["stars","catch","memory","rhythm"]
const NEW_GAMES := ["alchemy","mosaic","portals"]
const ADVENTURES:=["islands","wings","hurdles","blasts","lanterns"]
const COMPETITIONS:=["rune_claim","orb_match","storm_circle"]
const FEATURED:=["dash","match","memory","alchemy","mosaic","islands","wings","blasts","rhythm"]
const PAGES:=[["dash","match"],["memory","alchemy","mosaic"],["islands","wings"],["blasts","rhythm"],[]]
# Name, category & duration, actionable instruction, original icon, time, color.
const INFO := {
	"stars":["Caça às Estrelas","Reflexo · 20 s","Toque na essência antes que mude!","★",20,"#efbd65"],
	"catch":["Chuva de Estrelas","Destreza · 30 s","Arraste o Felidraco; evite as cruzes.","✦",30,"#5bbdcb"],
	"runner":["Bosque Saltitante","Corrida · 35 s","Toque para pular os cristais.","▲",35,"#83bd65"],
	"memory":["Pares Encantados","Memória · 60 s","Revele cartas e encontre seis pares.","◆",60,"#b3cbe2"],
	"rhythm":["Melodia dos Felidracos","Memória musical · 45 s","Observe as luzes e repita a sequência.","♫",45,"#ab91ca"],
	"runes":["Jardim de Runas","Combinação · 45 s","Toque em grupos de 3 ou mais runas.","✿",45,"#83bd65"],
	"alchemy":["Oficina Alquímica","Lógica · sem pressa","Arraste de um frasco a outro para separar essências.","◉",0,"#5bbdcb"],
	"mosaic":["Mosaico Celeste","Estratégia · sem pressa","Arraste as peças e complete santuários 2×2.","▦",0,"#efbd65"],
	"fusion":["Fusão de Cristais","Combinação · 60 s","Una dois cristais iguais que se tocam.","◇",60,"#ab91ca"],
	"portals":["Dança dos Portais","Precisão · 40 s","Toque quando os anéis se encontrarem.","◎",40,"#f2964e"],
	"match":["Cristais do Reino","Combinação · por jogadas","Troque peças vizinhas. Combine 3 ou mais cristais!","✧",0,"#ddba72"],
	"islands":["Ilhas do Céu","Saltos · 60 s","Arraste o dedo no ar; pouse nas ilhas flutuantes.","↑",60,"#9fc5ef"],
	"wings":["Asas de Aurora","Voo · 60 s","Toque para bater as asas e atravesse os anéis.","◌",60,"#b4a5ff"],
	"hurdles":["Trilha Vulcânica","Obstáculos · 55 s","Toque para saltar pedras, espinhos e fogo.","▲",55,"#f59d6c"],
	"blasts":["Rajadas Elementais","Mira · 42 s","Toque e solte para lançar magia nos alvos. Evite os marcados.","◎",42,"#efc779"],
	"lanterns":["Festival das Lanternas","Coleta · 60 s","Guie o Felidraco, recolha lanternas e leve três ao altar.","✦",60,"#e8a7d4"],
	"rune_claim":["Domínio das Runas","Território · 4 Felidracos","Toque ou arraste para andar. Fique nas runas para dominá-las; rivais interrompem a conquista.","◈",48,"#a3e9bd"],
	"orb_match":["Orbe do Eclipse","Duplas · 2 × 2","Guie seu Felidraco. Perto do orbe, deslize para chutar. Marque no gol de cima com sua dupla.","◎",54,"#8edbd5"],
	"storm_circle":["Refúgio da Tempestade","Desvio · 4 Felidracos","Toque no chão para fugir dos círculos de magia. Fique seguro para acumular pontos.","✦",45,"#c9b0f5"],
	"dash":["Disparada dos Cristais","Corrida infinita","Deslize, pule e recolha cristais!","◇",0,"#8fe3c0"],
}
static func medal(points:int)->int:
	return 3 if points>=20 else 2 if points>=12 else 1 if points>=5 else 0
static func medal_name(points:int)->String:
	return ["Sem estrelas","1 estrela","2 estrelas","3 estrelas"][medal(points)]
static func medal_color(points:int)->Color:
	return [Color("#95b8bc"),Color("#d5a37a"),Color("#c3d8e5"),Color("#f8d983")][medal(points)]

# The endless run has raw crystal/distance scores; medals stay compatible
# with the original 20-point economy and the book of quests.
static func dash_points(crystals:int)->int:
	return clampi(floori(float(crystals)/3.0),0,20)

# Access is based on existing elemental records, so old saves remain valid.
static func max_level(best:int)->int: return 3 if best>=12 else 2 if best>=5 else 1
static func level_name(level:int)->String: return LEVEL_NAMES[clampi(level,1,3)-1]
static func duration(game:String,level:int)->float:
	var base:float=float(INFO[game][4])
	if base<=0: return 0.0
	return maxf(15.0,base*[1.0,.91,.82][clampi(level,1,3)-1])
static func mastery_goal(tier:int)->int: return [0,3,5,FEATURED.size()+COMPETITIONS.size()][clampi(tier,0,3)]
static func realm(game:String,level:int)->int:
	var routes:Dictionary={"stars":[0,3,5],"catch":[1,4,5],"memory":[3,0,2],"rhythm":[0,5,3],"alchemy":[2,1,5],"mosaic":[3,2,5],"portals":[5,3,0],"match":[5,1,3],"dash":[1,4,5],"islands":[1,0,5],"wings":[0,4,3],"hurdles":[4,2,5],"blasts":[3,5,0],"lanterns":[4,3,1],"rune_claim":[0,3,2],"orb_match":[1,0,3],"storm_circle":[2,3,0]}
	return int(routes.get(game,[0,1,2])[clampi(level,1,3)-1])

# Tutorials are game-specific, teach the real touch gesture and success rule.
const LIVE_LEVELS:=["stars","catch","rhythm","portals","dash","islands","wings","hurdles","blasts","lanterns"]
const TUTORIALS:={
	"stars":["Espere uma estrela acender no tabuleiro.","Toque na estrela luminosa antes que ela desapareça. Evite tocar nas apagadas.","Cada acerto vale um ponto. A velocidade aumenta a partir de 5 e 12 pontos."],
	"catch":["Arraste seu Felidraco de um lado para o outro na parte inferior.","Intercepte as estrelas que caem. Desvie das cruzes perigosas.","Cada estrela segura rende pontos; com mais pontos, os objetos descem mais rápido."],
	"memory":["Toque em uma carta para revelar sua runa.","Toque em outra carta. Duas runas iguais permanecem reveladas.","Memorize as posições e encontre os seis pares antes de acabar o tempo."],
	"rhythm":["Observe os símbolos que piscam e escute a sequência.","Quando a demonstração acabar, toque nos símbolos na mesma ordem.","A sequência fica mais longa quando você acerta. Não toque durante a demonstração."],
	"alchemy":["Escolha um frasco com essência no topo.","Arraste para um frasco vazio ou com a mesma essência no topo.","Separe todas as essências em frascos de uma só cor, respeitando a capacidade."],
	"mosaic":["Escolha uma peça na bandeja inferior e arraste para o tabuleiro.","Encaixe a peça em espaços livres. Ela não pode sobrepor outra.","Complete quadrados de 2 × 2 para liberar espaços e ganhar pontos."],
	"portals":["Observe os anéis e a área que está marcada.","Toque no instante em que o anel móvel coincide com a marca.","A precisão vale pontos; o ritmo acelera durante a partida."],
	"dash":["Deslize ← ou → para trocar entre as três faixas.","Toque ou deslize ↑ para pular; deslize ↓ para passar sob arcos.","Colete cristais, escudos e ímãs. Evite obstáculos e preserve as três vidas."],
	"match":["Toque em dois cristais vizinhos ou deslize um cristal para trocar.","Forme linhas de três ou mais cristais iguais. Combinações maiores criam magia.","Alcance a meta antes que as jogadas acabem. O próximo nível muda a meta."],
	"islands":["Toque para começar e deslize o dedo na horizontal para orientar o salto.","A criatura quica nas plataformas se pousar por cima delas.","Chegue cada vez mais alto; evite cair abaixo da tela."],
	"wings":["Toque para bater as asas e subir; solte para descer.","Atravesse o centro dos anéis e não bata nas bordas.","Cada anel atravessado vale um ponto. Os próximos espaços ficam menores."],
	"hurdles":["Toque para iniciar a corrida. Observe a pista à frente.","Toque para saltar antes de alcançar uma pedra, fogo ou espinhos.","Ultrapasse obstáculos sem tocar neles. A corrida acelera com a pontuação."],
	"blasts":["Toque no alvo e solte para lançar a rajada elemental.","A rajada viaja até o alvo: mire considerando o movimento.","Acerte os alvos mágicos; evite os marcados como perigosos."],
	"lanterns":["Toque no cenário ou arraste o dedo para guiar o Felidraco.","Recolha até três lanternas e desvie das luzes traiçoeiras.","Volte ao altar para depositar as lanternas e ganhar pontos."],
	"rune_claim":["Toque ou arraste no chão para conduzir seu Felidraco.","Fique sobre uma runa até completar a conquista; rivais podem contestar.","Domine várias runas antes do fim do tempo e compare a pontuação."],
	"orb_match":["Guie o Felidraco pelo campo até o orbe encantado.","Quando estiver perto do orbe, deslize na direção do chute.","Faça gols no lado de cima com seu parceiro e proteja o gol de baixo."],
	"storm_circle":["Toque no chão para caminhar e observe os círculos marcados.","Saia das zonas de magia antes da explosão. Procure os escudos.","Fique seguro e desvie das áreas para acumular pontos até o fim."]
}

const PHASE_NAMES:={
	"stars":["Vale dos desejos","Jardim astral","Templo das estrelas"],
	"catch":["Chuva tranquila","Céu das faíscas","Tempestade mágica"],
	"memory":["Bosque dos pares","Santuário das runas","Câmara dos ecos"],
	"rhythm":["Primeira melodia","Coro das asas","Sinfonia elemental"],
	"alchemy":["Ervas das fontes","Misturas lunares","Essências raras"],
	"mosaic":["Pátio celeste","Jardim dos signos","Observatório"],
	"portals":["Portão do vale","Passagem lunar","Portal ancestral"],
	"dash":["Cascatas","Bosque âmbar","Cavernas"],
	"match":["Cristais do vale","Gruta luminosa","Templo arcano"],
	"islands":["Ilhas baixas","Mirantes do vento","Cume das nuvens"],
	"wings":["Brisa da aurora","Correntes de vento","Horizonte dourado"],
	"hurdles":["Trilha de cinzas","Caldeira","Coração vulcânico"],
	"blasts":["Campo de mira","Alvos errantes","Santuário elemental"],
	"lanterns":["Praça das luzes","Jardim dos espíritos","Festival lunar"],
	"rune_claim":["Pátio de runas","Círculo místico","Santuário antigo"],
	"orb_match":["Campo das fontes","Pátio solar","Estádio arcano"],
	"storm_circle":["Clareira","Tempestade","Olho do ciclone"]
}
static func phase_name(game:String,level:int)->String:
	return str(PHASE_NAMES.get(game,LEVEL_NAMES)[clampi(level,1,3)-1])
static func next_objective(game:String,level:int,points:int)->String:
	if level>=3:return "Fase final · "+str(maxi(0,20-points))+" p/ 3 estrelas" if points<20 else "Fase final concluída"
	return "%d pts até a fase %d"%[maxi(0,(5 if level==1 else 12)-points),level+1]
