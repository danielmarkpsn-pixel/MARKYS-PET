extends RefCounted
# Shared triage for home, the quick-care screen and all sanctuary residents.
# These are presentation thresholds; PetState remains the authority for decay.
const ROOMS := [1,2,0,3,2,4]
const NEED_LOW := [35.0,35.0,30.0,40.0,75.0,25.0]
const NEED_CRITICAL := [15.0,15.0,10.0,15.0,25.0,0.0]
const SHORT_NEEDS := ["Fome","Sujeira","Cansaço","Carinho","Saúde","Magia"]
const FAVORITE_GREETING := [
	"Uma chama quentinha só para você!",
	"Um abraço fresquinho e cheio de carinho.",
	"Um carinho suave, como folhas ao vento.",
	"Uma pluma de carinho lá nas nuvens!",
	"Um abraço que brilha como o sol.",
	"Um carinho tranquilo sob o luar."
]
const STAGE_HINTS := [
	"Está descobrindo o mundo com você.",
	"Adora brincar e receber atenção.",
	"Quer explorar e descobrir novidades.",
	"Gosta de decidir algumas coisas sozinho.",
	"Prefere carinho e momentos tranquilos."
]

static func priority(n:Array, diagnosis:String, sleeping:bool) -> int:
	if n[0]<15: return 0
	if n[1]<15: return 1
	if n[2]<15 and not sleeping: return 2
	if n[4]<60 or diagnosis!="healthy": return 4
	if n[0]<35: return 0
	if n[1]<35: return 1
	if n[2]<30 and not sleeping: return 2
	return -1

static func room_for(stat:int) -> int:
	return ROOMS[stat] if stat>=0 and stat<ROOMS.size() else 0

static func severity(stat:int, amount:float) -> int:
	if stat==4 and amount<=NEED_CRITICAL[stat]: return 2
	if amount<NEED_CRITICAL[stat]: return 2
	if amount<NEED_LOW[stat]: return 1
	return 0

static func warning(n:Array, diagnosis:String, sleeping:bool) -> String:
	var p:=priority(n,diagnosis,sleeping)
	if p<0: return ""
	if sleeping: return "Acorde seu Felidraco para cuidar dele!"
	if n[4]<=25:
		match p:
			0: return "URGENTE: saúde crítica! Alimente primeiro."
			1: return "URGENTE: saúde crítica! Dê um banho."
			2: return "URGENTE: saúde crítica! Hora de dormir."
			_: return "URGENTE: saúde crítica! Procure a poção."
	match p:
		0: return "Muita fome! Alimente seu Felidraco." if n[0]<15 else "Está com fome. Hora de comer!"
		1: return "Muito sujo! Leve seu Felidraco ao banho." if n[1]<15 else "Está sujo. Hora do banho!"
		2: return "Exausto! Seu Felidraco precisa dormir." if n[2]<15 else "Está com sono. Hora de descansar!"
		4: return "Seu Felidraco está doente. Precisa de cuidados." if n[4]<60 else "Em recuperação. Abra a ficha de saúde."
	return ""

