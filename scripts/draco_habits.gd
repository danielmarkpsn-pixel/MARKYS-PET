extends RefCounted
# Local, per-individual memory of positive experiences, not player profiling.
# One observation per completed experience. Small rolling evidence makes a
# habit reversible: new experiences can replace an old preference.
const KEYS:={
	"food":["valley_fruit","root_soup","rune_cookie","crystal_nectar","solar_pepper","spring_berry","forest_fruit","cloud_peach","gold_honey","moon_berry"],
	"game":["stars","catch","runner","memory","rhythm","runes","alchemy","mosaic","fusion","portals","dash","match","islands","wings","hurdles","blasts","lanterns","rune_claim","orb_match","storm_circle"],
	"contact":["cuddle","tickle","ball","magic"],
	"room":["0","1","2","3","4"]
}
const WINDOW:=32
const EVIDENCE:=5
const CONTACT_NAMES:={"cuddle":"Carinho na cabeça","tickle":"Cócegas","ball":"Brincar de bola","magic":"Cristal mágico"}

static func sanitize(value:Variant)->Dictionary:
	var result:Dictionary={}
	if not value is Dictionary: return result
	for group in KEYS:
		var source:Variant=value.get(group,{})
		if not source is Dictionary: continue
		var row:Dictionary={}
		for key in KEYS[group]:
			var number:Variant=source.get(key,0)
			if not (number is int or number is float) or not is_finite(float(number)): continue
			var count:=int(clampf(float(number),0,WINDOW))
			if count>0: row[key]=count
		# Prevent imported/corrupt data from creating an unbounded memory.
		while total(row)>WINDOW:
			for key in row.keys():
				row[key]=int(row[key])>>1
				if row[key]<=0: row.erase(key)
		if not row.is_empty(): result[group]=row
	return result

static func total(row:Dictionary)->int:
	var sum:=0
	for v in row.values(): sum+=int(v)
	return sum

static func observe(memory:Dictionary,group:String,key:String)->bool:
	if not KEYS.has(group) or not key in KEYS[group]: return false
	var row:Dictionary=memory.get(group,{}).duplicate()
	if total(row)>=WINDOW:
		for k in row.keys():
			row[k]=int(row[k])>>1
			if row[k]<=0: row.erase(k)
	row[key]=mini(WINDOW,int(row.get(key,0))+1)
	memory[group]=row
	return true

static func preference(memory:Dictionary,group:String)->String:
	if not KEYS.has(group): return ""
	var row:Dictionary=memory.get(group,{})
	var leader:=""
	var first:=0
	var second:=0
	for key in KEYS[group]:
		var n:=int(row.get(key,0))
		if n>first:
			second=first
			first=n
			leader=key
		elif n>second: second=n
	if first<EVIDENCE or first-second<2 or float(first)<float(total(row))*.52: return ""
	return leader

static func tendencies(memory:Dictionary)->Dictionary:
	var learned:Dictionary={}
	for group in KEYS:
		var key:=preference(memory,group)
		if not key.is_empty(): learned[group]=key
	return learned
