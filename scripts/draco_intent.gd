extends RefCounted
# Weighted, context-dependent spontaneous behavior. A decision is made only
# while grounded and unoccupied. No care/XP/rewards are triggered by intent.
const ACTIONS:=["element","walk","inspect","stretch","scan","greet"]
# Curiosity, sociability, serenity (six distinct elemental temperaments).
const TRAITS:=[
	[1.05,.85,.58],[.90,1.20,1.15],[1.42,.82,1.05],
	[1.24,1.02,.52],[1.08,1.40,.72],[1.08,.64,1.50]
]
static func weights(species:int,stage:int,bond:float,room:int,favorite:bool,prop_available:bool,previous:String,learned:Dictionary={},prop_key:String="")->Dictionary:
	var p:Array=TRAITS[clampi(species,0,5)]
	stage=clampi(stage,0,4)
	var trust:=clampf(bond/100.0,0,1)
	var lively:float=[.95,1.35,1.12,.90,.46][stage]
	var restful:float=[.82,.64,.84,1.0,1.70][stage]
	var curious:float=[1.12,1.20,1.35,.9,.68][stage]
	var room_interest:float=[.30,1.30,1.08,1.35,.92][clampi(room,0,4)]
	var w:Dictionary={
		"element":1.1*lively*(1.40 if favorite else .88),
		"walk":1.20*lively,
		"inspect":1.65*float(p[0])*curious*room_interest if prop_available else 0.0,
		"stretch":.92*float(p[2])*restful*(1.2 if room==0 else 1.0),
		"scan":.80*float(p[0])*restful,
		"greet":1.25*float(p[1])*trust*(.75 if stage==3 else 1.0) if trust>=.25 else 0.0
	}
	# Familiarity changes the odds, never restricts available actions.
	if learned.get("room","")==str(room):
		w.stretch*=1.23
		w.greet*=1.28
	if learned.get("food","")==prop_key and not prop_key.is_empty():
		w.inspect*=1.60
	match str(learned.get("contact","")):
		"cuddle": w.greet*=1.70
		"ball":
			w.walk*=1.30
			if prop_key=="ball": w.inspect*=1.65
		"tickle": w.stretch*=1.25; w.element*=1.26
		"magic": w.element*=1.55
	# Avoid consecutive identical actions even at a favorite room.
	if w.has(previous): w[previous]=0.0
	return w
static func pick(species:int,stage:int,bond:float,room:int,favorite:bool,prop_available:bool,previous:String,roll:float,learned:Dictionary={},prop_key:String="")->String:
	var w:=weights(species,stage,bond,room,favorite,prop_available,previous,learned,prop_key)
	var total:=0.0
	for k in ACTIONS: total+=float(w[k])
	if total<=0: return "walk"
	var value:=clampf(roll,0,.999999)*total
	for k in ACTIONS:
		value-=float(w[k])
		if value<0: return k
	return "walk"
