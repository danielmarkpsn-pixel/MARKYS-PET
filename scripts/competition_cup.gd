extends RefCounted
# A short offline competition. No wagers, timers between rounds or extra payout.
const PROOFS:=["rune_claim","orb_match","storm_circle"]
const AWARDS:=[5,3,2,1]
var running:=false
var level:=1
var cursor:=0
var round_keys:Array[String]=[]
var totals:Array[int]=[0,0,0,0]
var rows:Array[Dictionary]=[]
var owner_species:=-1
var owner_generation:=-1
var owner_slot:=-1
func begin(species:int,generation:int,slot:int,which:int,order:Array=PROOFS)->void:
	owner_species=species;owner_generation=generation;owner_slot=slot
	level=clampi(which,1,3);cursor=0;running=true
	round_keys.assign(order if order.size()==3 and PROOFS.all(func(k):return k in order) else PROOFS)
	totals.assign([0,0,0,0]);rows.clear()
func owns(species:int,generation:int,slot:int)->bool:
	return running and species==owner_species and generation==owner_generation and slot==owner_slot
func next_key()->String:
	return round_keys[cursor] if running and cursor<round_keys.size() else ""
func cancel()->void: running=false
static func placements(scores:Array)->Array[int]:
	var result:Array[int]=[]
	for s in scores:
		var rank:=1
		for other in scores:
			if int(other)>int(s): rank+=1
		result.append(rank)
	return result
func record_round(key:String,result:Dictionary)->bool:
	if key!=next_key() or not bool(result.get("complete",false)): return false
	var scores:Array=result.get("scores",[])
	if scores.size()!=4: return false
	var ranks:=placements(scores)
	var awarded:Array[int]=[]
	for i in range(4):
		var amount:int=AWARDS[ranks[i]-1]
		totals[i]+=amount;awarded.append(amount)
	rows.append({"key":key,"scores":scores.duplicate(),"ranks":ranks,"points":awarded})
	cursor+=1
	return true
func done()->bool: return running and cursor>=round_keys.size()
