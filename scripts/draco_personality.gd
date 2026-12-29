extends RefCounted
# The element changes locomotion, idle rhythm, signatures and the voice;
# age and trust change how the same individual expresses those traits.
const ELEMENTS := [
	{"motion":"brasa","speed":1.15,"accel":650.0,"stride":17.0,"bounce":8.0,"lean":.050,"pause":2.7,"range":117.0,"room":4,"chase":1.0,"attention":24.0,"gesture":1.55,"breath":3.6,"voice":[1.00,.94,.31,.13,8.3,.09],
	 "idle":"Solta uma brasinha alegre.","walk":"Passinhos de brasa","stages":["Esquentando o ninho.","Corre atrás de tudo!","Explora sem perder a chama.","Move-se no próprio ritmo.","A chama queima mais tranquila."]},
	{"motion":"onda","speed":.91,"accel":390.0,"stride":23.0,"bounce":3.9,"lean":.035,"pause":3.9,"range":87.0,"room":2,"chase":.84,"attention":20.0,"gesture":1.8,"breath":2.3,"voice":[1.13,1.12,.13,.08,5.7,.055],
	 "idle":"Faz uma ondinha no ar.","walk":"Passo ondulante","stages":["Procura o calor do colo.","Balança as barbatanas ao brincar.","Segue curioso como a maré.","Às vezes prefere ficar quieto.","Gosta de descanso e companhia."]},
	{"motion":"flor","speed":.80,"accel":460.0,"stride":20.0,"bounce":4.6,"lean":.028,"pause":4.9,"range":77.0,"room":3,"chase":.72,"attention":34.0,"gesture":2.05,"breath":1.9,"voice":[1.04,1.16,.19,.07,4.4,.045],
	 "idle":"Uma folhinha dança na sua crista.","walk":"Passo de folha","stages":["Espia tudo com curiosidade.","Adora explorar o jardim.","Fareja os cantinhos do lar.","Escolhe os próprios caminhos.","Se espreguiça entre as folhas."]},
	{"motion":"pluma","speed":1.22,"accel":475.0,"stride":27.0,"bounce":10.8,"lean":.060,"pause":2.3,"range":141.0,"room":3,"chase":.96,"attention":22.0,"gesture":1.6,"breath":3.2,"voice":[1.31,.83,.10,.16,10.1,.10],
	 "idle":"Sacode as asas como uma pluma.","walk":"Saltinhos de vento","stages":["Testa as pequenas asas.","Não para nos cantinhos!","Procura o próximo passeio.","Às vezes quer voar sozinho.","Balança as asas sem pressa."]},
	{"motion":"luz","speed":1.07,"accel":590.0,"stride":18.5,"bounce":7.1,"lean":.040,"pause":3.1,"range":105.0,"room":4,"chase":.91,"attention":19.0,"gesture":1.75,"breath":3.0,"voice":[1.17,.93,.25,.10,7.4,.065],
	 "idle":"Acende uma estrelinha dourada.","walk":"Passo cintilante","stages":["Descobre o próprio brilho.","Faz estrelinhas ao brincar.","Enche o lar de luz.","Brilha quando quer, não por ordem.","Sua luz ficou serena."]},
	{"motion":"lua","speed":.74,"accel":315.0,"stride":25.0,"bounce":2.6,"lean":.022,"pause":6.2,"range":68.0,"room":0,"chase":.62,"attention":41.0,"gesture":2.25,"breath":1.6,"voice":[.87,1.24,.34,.20,3.9,.052],
	 "idle":"Observa uma lua pequenina.","walk":"Passo silencioso","stages":["Espia antes de se aproximar.","Brinca nos cantos mais calmos.","Gosta de investigar a penumbra.","Precisa de espaço às vezes.","Aprecia a quietude do luar."]}
]
const REQUESTS := {
	"sniff":["Fareja com o focinho quentinho.","Inspeciona o objeto com calma.","Aproxima o nariz, muito curioso.","Investiga com as asas bem quietas.","Espia de pertinho, curioso.","Fareja de mansinho."],
	"stretch":["Estica as patinhas de brasa.","Se alonga como uma onda.","Desperta o corpo entre as folhas.","Se espreguiça e abre as asas.","Estica o corpo para o alto.","Se alonga sem pressa."],
	"scan":["Observa o cantinho ao redor.","Segue os detalhes com os olhos.","Investiga o ambiente.","Olha de um lado para o outro.","Espia os brilhos do lar.","Observa tudo em silêncio."],
	"greet":["Reconheceu você e se aconchega.","Faz um aceno carinhoso.","Inclina a cabeça com carinho.","Cumprimenta com alegria.","Se alegra com sua companhia.","Faz um pequeno cumprimento."],
	"sway":["Opa! Minha chama está balançando!","Que ondulação é essa?","Minhas folhas estão bambas!","Nem minhas asas seguram!","Minha luz está oscilando!","O chão está se mexendo?"],
	"fall":["Ai, minhas patinhas!","Ops, escorreguei!","Tombinho entre as folhas!","Ui! Pousei de bumbum!","Opa! Caí!","Que susto!"],
	"dizzy":["Estou vendo faíscas girando...","Até as ondas estão girando...","As flores estão rodando...","O céu deu uma volta...","Quantas estrelinhas!","Duas luas? Três?"],
	"rise":["Deixe-me firmar as patas.","Pronto, voltando à superfície.","Vou me levantar devagar.","Asas no lugar... pronto!","Recuperando meu brilho.","Só mais um instantinho."],
	"balance_angry":["Hmpf! Não me sacuda assim!","Hmpf! Quero uma maré tranquila!","Minhas folhas não gostaram!","Ei! Minhas asas, por favor!","Minha luz não é brinquedo de sacudir!","Hmpf! Prefiro a calmaria."],
	"food":["Minha chama está fraquinha. Comida?","Minha barriguinha fez uma onda!","Preciso de uma frutinha.","As asas pesam quando tenho fome.","Um lanchinho faria meu brilho voltar!","Queria uma frutinha da lua."],
	"dirty":["Minha brasa está coberta de poeira.","Quero um banho de água fresquinha.","Tem terra demais nas minhas folhas.","Minhas plumas precisam de banho.","A poeira escondeu meu brilho!","Minhas escamas estão empoeiradas."],
	"tired":["Vou deixar a chama descansar.","Quero me encolher e cochilar.","Hora de repousar entre folhas.","Minhas asas pedem descanso.","Minha luz está piscando de sono.","Que soninho... quero o meu canto."],
	"sick":["Minha chama está muito fraquinha.","Não consigo nadar nas minhas ondas.","Minhas folhas perderam o viço.","As asas estão pesadas...","Meu brilho está apagando.","Não estou me sentindo bem..."],
	"cry":["Snif... minha chama está triste.","Snif... queria um abraço.","Queria ficar pertinho de você.","Queria companhia para voar.","Minha estrelinha está triste.","Posso ficar pertinho?"],
	"attention":["Ei! Vamos correr como faíscas?","Vem fazer uma ondinha comigo!","Vamos descobrir algo no jardim?","Ei! Olha minhas asas!","Olha aqui! Vamos brincar?","Vem ficar um pouquinho comigo?"],
	"adult_attention":["Fique aqui comigo um pouquinho.","Vamos aproveitar a calmaria?","Vem descansar entre as folhas.","Gosto de ter sua companhia.","Fique perto da minha luz.","Divida um instante de silêncio."],
	"tickle":["Hihi! Até a chama balançou!","Hihihi! Que cócegas nas barbatanas!","Hihi! Minhas folhas tremem!","Hihihi! Minhas asas!","Hihi! Estou cintilando!","Hihi... minha cauda!"],
	"bath":["Ah, minhas escamas estão limpas!","Splish! Água fresquinha!","Minhas folhinhas estão limpas!","Plumas limpinhas, prontas para voar!","Voltei a brilhar!","Escamas frescas como o luar."],
	"health":["Minha chama está mais forte.","Minha maré voltou a fluir.","Minhas folhas ganharam viço.","Minhas asas estão mais leves.","Meu brilho está voltando.","Me sinto leve como o luar."],
	"favorite":["Pimenta solar! Minha chama adora!","Baga das fontes! Que fresquinha!","Fruta da floresta! Meu xodó!","Pêssego das nuvens! Oba!","Mel dourado! Meu favorito!","Amora lunar! Que delícia!"],
	"disliked":["Uh... não aqueceu minha chama.","Hmm... não é o sabor da minha maré.","Essa fruta não é do meu bosque.","Esse sabor é meio pesado.","Hmm... não fez meu brilho piscar.","Prefiro o sabor das amoras lunares."],
	"magic":["Minha brasa virou uma centelha!","Uma pequena onda de magia!","A magia brotou como uma folha.","Uh! Uma rajada de magia!","Uma estrelinha nasceu do cristal.","A lua ganhou um novo brilho."],
	"eat":["Nhac! Esquentou a barriguinha!","Nhac! Que fruta refrescante!","Mmm... sabor da floresta!","Nhac! Leve como uma nuvem!","Mmm! Um lanchinho dourado!","Mmm... adoro frutas ao luar."],
	"ball":["Chute de brasinha!","Peguei a bola na onda!","Uma bolinha no caminho!","Um chute de vento!","A bola virou uma estrelinha!","Peguei a bola em silêncio."],
	"stubborn":["Hm! Eu escolho onde pisar.","Ainda não... vou no meu ritmo.","Quero decidir meu caminho.","Não quero pousar aí agora!","Vou brilhar quando eu quiser.","Preciso do meu espaço agora."],
	"sleep":["Minha chama vai descansar.","Vou flutuar nos sonhos.","Vou sonhar com o bosque.","Vou pousar nas nuvens.","Vou apagar a luz devagar.","Vou dormir sob a lua."],
	"wake":["A chama acordou!","Olha, a maré acordou!","Bom dia, bosque!","Minhas asas acordaram!","Bom dia, estrelinha!","A lua acordou devagar."],
	"shy":["Posso chegar mais perto?","Posso ficar no seu colo?","Deixa eu conhecer sua mão.","Ainda estou me acostumando.","Um carinho devagar, tá?","Vou chegar no meu tempo."],
	"bond":["Sua companhia aquece a minha chama.","Gosto de ficar na sua maré.","Seu carinho é meu cantinho favorito.","Perto de você eu me sinto livre.","Você ilumina meus dias.","Com você, até a noite fica leve."]
}

static func profile(species:int) -> Dictionary:
	return ELEMENTS[clampi(species,0,5)]

static func text(kind:String,species:int)->String:
	var options:Array=REQUESTS.get(kind,[])
	return options[clampi(species,0,5)] if options.size()==6 else ""

static func stage_hint(species:int,stage:int)->String:
	return profile(species).stages[clampi(stage,0,4)]

static func attention_seconds(species:int,stage:int,bond:float)->float:
	return float(profile(species).attention)*[.95,.80,1.05,1.3,2.5][clampi(stage,0,4)]*lerpf(1.15,.86,clampf(bond/100.0,0,1))

static func idle_seconds(species:int,stage:int,bond:float,room:int,variation:float)->float:
	var p:=profile(species)
	var age:float=[1.18,.81,1.0,1.18,2.0][clampi(stage,0,4)]
	var comfort:=.88 if room==int(p.room) else 1.12
	return float(p.pause)*age*comfort*lerpf(1.15,.9,clampf(bond/100.0,0,1))*lerpf(.82,1.24,clampf(variation,0,1))

static func chase_seconds(species:int,stage:int)->float:
	return float(profile(species).chase)*[5.0,8.0,7.0,6.0,3.2][clampi(stage,0,4)]

static func hesitation(species:int,bond:float)->float:
	return lerpf(2.15,0.95,clampf(bond/100.0,0,1))*(1.1 if species==5 else .9 if species==1 else 1.0)

static func can_idle(needs:Array,sleeping:bool,condition:String)->bool:
	return not sleeping and condition=="healthy" and needs[0]>=28 and needs[1]>=25 and needs[2]>=33 and needs[4]>=65

# Pure bounded pose. The anchor stays at the feet; no teleporting or changing
# collision bodies. The same silhouette is retained at every age.
static func gait_pose(species:int,stage:int,gait:float)->Dictionary:
	var p:=profile(species)
	var beat:=sin(gait*PI)
	var light:float=[.85,1.0,.90,.76,.55][clampi(stage,0,4)]
	var lift:float=absf(beat)*float(p.bounce)*light
	var sway:float=beat*float(p.lean)*light
	if species==1: lift=(.5+.5*sin(gait*PI))*float(p.bounce)*light
	if species==3: lift=pow(absf(beat),.62)*float(p.bounce)*light
	return {"bob":-lift,"tilt":sway,"scale":Vector2(1.0+.022*beat*light,1.0-.033*beat*light)}

static func reaction_pose(species:int,stage:int,kind:String,progress:float,bond:float=0.0)->Dictionary:
	var u:=clampf(progress,0,1)
	var envelope:=sin(PI*u)
	var p:=profile(species)
	var age:float=[.85,1.0,.85,.72,.5][clampi(stage,0,4)]
	var bounce:float=float(p.bounce)*age
	var bob:=0.0
	var tilt:=0.0
	var squash:=Vector2.ONE
	match kind:
		"food":
			var chew:=sin(u*TAU*4)*envelope
			squash=Vector2(1.0+.035*chew,1.0-.045*chew)
			tilt=.035*chew
		"bath":
			tilt=sin(u*TAU*3)*envelope*.085
			squash=Vector2(1.0+.035*envelope,1.0-.025*envelope)
		"cuddle":
			tilt=sin(u*PI)*float(p.lean)*(1.1+clampf(bond/100,0,1))
			squash=Vector2(1.0+.045*envelope,1.0-.05*envelope)
		"tickle","play":
			bob=-absf(sin(u*TAU*3))*envelope*bounce*1.35
			tilt=sin(u*TAU*3)*envelope*.075*age
		"magic","health":
			bob=-bounce*.7*envelope
			squash=Vector2(1.0-.025*envelope,1.0+.06*envelope)
		"wake":
			squash=Vector2(1.0-.055*envelope,1.0+.105*envelope)
			tilt=-.035*envelope
		"brasa":
			bob=-absf(sin(u*TAU*2))*envelope*bounce
			squash=Vector2(1.0+.06*envelope,1.0-.05*envelope)
		"onda":
			tilt=sin(u*TAU)*envelope*.11*age
			bob=-envelope*bounce*.6
		"flor":
			tilt=-envelope*.055*age
			squash=Vector2(1.0+.045*envelope,1.0-.07*envelope)
		"pluma":
			bob=-envelope*bounce*1.7
			tilt=sin(u*TAU)*envelope*.07
		"luz":
			bob=-absf(sin(u*TAU))*envelope*bounce*1.2
			squash=Vector2(1.0-.03*envelope,1.0+.07*envelope)
		"lua":
			tilt=-envelope*.055
			squash=Vector2(1.0+.06*envelope,1.0-.09*envelope)
	return {"bob":bob,"tilt":tilt,"scale":squash}
