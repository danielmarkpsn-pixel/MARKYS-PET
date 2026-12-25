extends RefCounted
# A disposable offline sandbox: never connects, simulates no real friends and
# has no PetState reference. A portrait is a chosen design, not pet progress.
const GESTURES:={"wave":["Olá!","play"],"heart":["Que carinho!","cuddle"],"sparkle":["Magia para você!","magic"]}
const ROOMS:=["Quarto","Cozinha","Banho","Jardim"]
var species:=0
var room:=3
var sample:=4
var last_gesture:=""
var gesture_at:=-10000

func reset()->void:
	species=0
	room=3
	sample=4
	last_gesture=""
	gesture_at=-10000

func choose_species(value:int)->bool:
	if value<0 or value>=6: return false
	species=value
	return true

func choose_room(value:int)->bool:
	if value<0 or value>=4: return false
	room=value
	return true

func choose_sample(value:int)->bool:
	if value<0 or value>=6: return false
	sample=value
	last_gesture=""
	gesture_at=-10000
	return true

func sample_room()->int:
	return [3,1,3,0,3,2][sample]

func react(kind:String,now:int)->bool:
	if not GESTURES.has(kind) or now-gesture_at<1500: return false
	last_gesture=kind
	gesture_at=now
	return true
