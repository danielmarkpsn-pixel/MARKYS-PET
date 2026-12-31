extends RefCounted
# Local per-resident cup continuity; this journal never awards currency.
const Cup=preload("res://scripts/competition_cup.gd")
const MAX_COUNT:=1000000
static func integer(v:Variant,low:int,high:int)->bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v)==floorf(float(v)) and v>=low and v<=high
static func clean_active(value:Variant)->Dictionary:
	if not value is Dictionary or not integer(value.get("level",0),1,3): return {}
	var order:Variant=value.get("order",null)
	var scores:Variant=value.get("scores",null)
	if not order is Array or order.size()!=3 or not Cup.PROOFS.all(func(k):return k in order): return {}
	if not scores is Array or scores.size()>3: return {}
	var result:Array=[]
	for score in scores:
		if not score is Array or score.size()!=4: return {}
		var row:Array=[]
		for v in score:
			if not integer(v,0,250): return {}
			row.append(int(v))
		result.append(row)
	return {"level":int(value.level),"order":order.duplicate(),"scores":result}
static func fresh(species:int,generation:int)->Dictionary:
	return {"species":species,"generation":generation,"played":0,"wins":0,"best":0,"last_rank":0,"last_points":0,"active":{}}
static func sanitize(value:Variant)->Dictionary:
	var result:Dictionary={}
	if not value is Dictionary: return result
	for i in range(6):
		var key:=str(i)
		var item:Variant=value.get(key,null)
		if not item is Dictionary or not integer(item.get("species",-1),0,5) or not integer(item.get("generation",0),1,MAX_COUNT): continue
		var row:=fresh(int(item.species),int(item.generation))
		for k in ["played","wins"]:
			if integer(item.get(k,0),0,MAX_COUNT): row[k]=int(item.get(k,0))
		row.wins=mini(int(row.wins),int(row.played))
		for k in ["best","last_points"]:
			if integer(item.get(k,0),0,15): row[k]=int(item.get(k,0))
		if integer(item.get("last_rank",0),0,4): row.last_rank=int(item.get("last_rank",0))
		row.active=clean_active(item.get("active",{}))
		result[key]=row
	return result
static func current(book:Dictionary,species:int,generation:int,slot:int)->Dictionary:
	var row:Dictionary=book.get(str(slot),{})
	if row.get("species",-1)!=species or row.get("generation",0)!=generation: return fresh(species,generation)
	return row.duplicate(true)
static func restore(book:Dictionary,species:int,generation:int,slot:int)->Cup:
	var cup:=Cup.new()
	var row:=current(book,species,generation,slot)
	var state:=clean_active(row.get("active",{}))
	if not state.is_empty():
		cup.begin(species,generation,slot,int(state.level),state.order)
		for scores in state.scores:
			cup.record_round(cup.next_key(),{"complete":true,"scores":scores})
	return cup
static func persist(book:Dictionary,cup:Cup,finalize:=false)->bool:
	if not integer(cup.owner_slot,0,5) or not integer(cup.owner_species,0,5) or not integer(cup.owner_generation,1,MAX_COUNT): return false
	var row:=current(book,cup.owner_species,cup.owner_generation,cup.owner_slot)
	var old:Dictionary=row.active
	var state:Dictionary={}
	if cup.running:
		var scores:Array=[]
		for record in cup.rows: scores.append(record.scores.duplicate())
		state=clean_active({"level":cup.level,"order":cup.round_keys,"scores":scores})
		if state.is_empty(): return false
	if finalize and cup.done() and (old.is_empty() or old.get("scores",[]).size()<3):
		var rank:int=Cup.placements(cup.totals)[0]
		row.played=mini(MAX_COUNT,int(row.played)+1)
		if rank==1: row.wins=mini(MAX_COUNT,int(row.wins)+1)
		row.best=maxi(int(row.best),cup.totals[0])
		row.last_points=cup.totals[0];row.last_rank=rank
	row.active=state
	book[str(cup.owner_slot)]=row
	return true
