extends RefCounted
# Six original maps. Route budget, persistent crystals and the portal form a
# turn-based expedition; no timer, purchases, random loot or network needed.
const N:=6
const COUNT:=36
const REGION_COUNT:=6
const VARIANTS:=4
const ELEMENTS:="FWNALS"
const TERRAIN_NAMES:=["Espinhos","Água","Raízes","Vendaval","Névoa","Sombras"]
const TALENTS:=["Chama gentil","Passo aquático","Caminho das raízes","Asa ligeira","Luz-guia","Passo lunar"]
const REGION_DATA:=[
	{"name":"Vale das lanternas","relic":"Lanterna da amizade","color":"#efc46e","steps":22,"prize":30,"item":"valley_fruit","map":["@..F*.",".#..#.",".*N..+","..#W..","F...#*","...A.O"]},
	{"name":"Lago dos sussurros","relic":"Pérola das fontes","color":"#71c9df","steps":22,"prize":36,"item":"spring_berry","map":["@W..*.","..#W..","*W..#.","#..N.+","..W.*.","...#.O"]},
	{"name":"Bosque das raízes","relic":"Semente ancestral","color":"#9ad27d","steps":24,"prize":42,"item":"forest_fruit","map":["@.N#*.","..N.N.","#.*.#.","..#N.+","*N..N.","..#..O"]},
	{"name":"Ilhas do vento","relic":"Pluma das alturas","color":"#b8c9f0","steps":22,"prize":48,"item":"cloud_peach","map":["@A.#*.","..A.A.","*.#.A.","A..+.#",".#A.*.",".....O"]},
	{"name":"Templo da aurora","relic":"Fragmento de aurora","color":"#f4d77f","steps":22,"prize":54,"item":"gold_honey","map":["@L.#*.","..L.L.","*L..#.",".#L..+","..#.*L","..L..O"]},
	{"name":"Gruta da lua","relic":"Lua de obsidiana","color":"#b49ce6","steps":21,"prize":60,"item":"moon_berry","map":["@S.#*.","..S.S.","*#..S.","S..#.+",".S..*S","..#..O"]}
]
const CHAPTERS:=[
	{"name":"Primeiro laço","desc":"Conheça o lar e divirta-se.","goals":[["meal",1,"Sirva uma refeição","food"],["care",3,"Realize três cuidados","routine"],["bronze",1,"Ganhe bronze em um jogo","arcade"]],"coins":35},
	{"name":"Pequenos exploradores","desc":"Descubra o mundo fora do lar.","goals":[["regions",2,"Conclua duas trilhas","trail"],["bronze",3,"Ganhe bronze em três jogos","arcade"],["bond",5,"Alcance vínculo 5","routine"]],"coins":55},
	{"name":"Guardiões do jardim","desc":"Cultive e aperfeiçoe suas habilidades.","goals":[["regions",4,"Conclua quatro trilhas","trail"],["harvest",2,"Faça duas colheitas","garden"],["silver",3,"Ganhe prata em três jogos","arcade"]],"coins":80},
	{"name":"Lendas de Encantics","desc":"Complete o atlas das seis relíquias.","goals":[["regions",6,"Encontre as seis relíquias","trail"],["gold",3,"Obtenha três ouros nas trilhas","trail"],["discovery",2,"Descubra dois elementos","collection"]],"coins":120}
]

static func board(region:int,variant:int)->String:
	if region<0 or region>=REGION_COUNT or variant<0 or variant>=VARIANTS: return ""
	var source:String="".join(REGION_DATA[region].map)
	var out:=""
	for y in range(N):
		for x in range(N):
			var sx:=N-1-x if variant%2==1 else x
			var sy:=N-1-y if variant>=2 else y
			out+=source[sy*N+sx]
	return out

static func adjacent(a:int,b:int)->bool:
	if a<0 or a>=COUNT or b<0 or b>=COUNT: return false
	return absi(a%N-b%N)+absi(a/N-b/N)==1

static func neighbors(a:int)->Array[int]:
	var out:Array[int]=[]
	for b in [a-1,a+1,a-N,a+N]:
		if adjacent(a,b): out.append(b)
	return out

static func tile_cost(tile:String,species:int)->int:
	if tile=="#": return 0
	var element:=ELEMENTS.find(tile)
	return (1 if element==species else 2) if element>=0 else 1

static func rune_bit(layout:String,index:int)->int:
	if index<0 or index>=COUNT or layout[index]!="*": return 0
	var bit:=0
	for i in range(index):
		if layout[i]=="*": bit+=1
	return 1<<bit

static func rune_count(bits:int)->int:
	var total:=0
	for i in range(3):
		if bits&(1<<i): total+=1
	return total

static func empty_progress()->Dictionary:
	return {"medals":[0,0,0,0,0,0],"clears":[0,0,0,0,0,0],"chapter":0,"harvests":0,"active":{}}

static func fresh_run(region:int,variant:int,slot:int,generation:int,species:int)->Dictionary:
	var layout:=board(region,variant)
	if layout.length()!=COUNT or layout.count("*")!=3 or slot<0 or slot>=6 or generation<1 or species<0 or species>=6: return {}
	return {"region":region,"variant":variant,"slot":slot,"generation":generation,"species":species,
		"pos":layout.find("@"),"steps":int(REGION_DATA[region].steps),"runes":0,"chest":false,"boost":false,"moves":0}

static func number(value:Variant,min_value:int,max_value:int)->bool:
	return (value is int or value is float) and is_finite(float(value)) and value>=min_value and value<=max_value and float(value)==floorf(float(value))

static func sanitize(value:Variant)->Dictionary:
	var data:=empty_progress()
	if not value is Dictionary: return data
	for key in ["medals","clears"]:
		var list:Variant=value.get(key,[])
		if list is Array and list.size()==REGION_COUNT:
			for i in range(REGION_COUNT):
				if number(list[i],0,3 if key=="medals" else 1000000): data[key][i]=int(list[i])
	# A medal represents at least one completed route and only contiguous
	# unlocks can be retained. This also bounds migration of malformed saves.
	for i in range(REGION_COUNT):
		if data.medals[i]<=0 or (i>0 and data.medals[i-1]<=0):
			data.medals[i]=0; data.clears[i]=0
		else: data.clears[i]=maxi(1,data.clears[i])
	for k in ["chapter","harvests"]:
		if number(value.get(k),0,CHAPTERS.size() if k=="chapter" else 1000000): data[k]=int(value[k])
	var r:Variant=value.get("active",{})
	if not r is Dictionary or r.is_empty(): return data
	var limits:Dictionary={"region":5,"variant":3,"slot":5,"generation":1000000,"species":5,"pos":35,"steps":33,"runes":7,"moves":33}
	var clean:Dictionary={}
	for k in limits:
		if not number(r.get(k),1 if k=="generation" else 0,limits[k]): return data
		clean[k]=int(r[k])
	for k in ["chest","boost"]:
		if not r.get(k) is bool: return data
		clean[k]=r[k]
	var layout:=board(clean.region,clean.variant)
	if (clean.region>0 and data.medals[clean.region-1]==0) or layout[clean.pos]=="#" or (layout[clean.pos]=="O" and clean.runes==7): return data
	if clean.steps>int(REGION_DATA[clean.region].steps)+(4 if clean.boost else 0): return data
	data.active=clean
	return data

static func medal(run:Dictionary)->int:
	return 3 if run.chest and int(run.steps)>=3 else 2 if run.chest or int(run.steps)>=3 else 1

# Deterministic shortest path through the remaining required runes, ignoring
# optional chest. At most 36*8 states. Returns the next tile AND route cost.
# A tiny Dijkstra avoids misleading hints across expensive terrain.
static func route(run:Dictionary,include_chest:bool=false)->Dictionary:
	if run.is_empty(): return {}
	var layout:=board(run.region,run.variant)
	var start:int=int(run.pos)*16+int(run.runes)+(8 if run.chest else 0)
	var distances:Dictionary={start:0}
	var previous:Dictionary={}
	var frontier:Array[int]=[start]
	while not frontier.is_empty():
		var best:=0
		for i in range(1,frontier.size()):
			if int(distances[frontier[i]])<int(distances[frontier[best]]): best=i
		var state:int=frontier.pop_at(best)
		var pos:int=state/16
		var bits:int=state%16
		if layout[pos]=="O" and bits&7==7 and (not include_chest or bits&8==8):
			var end:=state
			var path:Array[int]=[]
			while end!=start:
				path.push_front(end/16)
				end=previous[end]
			return {"path":path,"cost":int(distances[state])}
		for target in neighbors(pos):
			var cost:=tile_cost(layout[target],run.species)
			if cost<=0: continue
			var next_bits:int=bits|rune_bit(layout,target)|(8 if layout[target]=="+" else 0)
			if layout[target]=="O" and next_bits&7!=7: continue
			if layout[target]=="O" and include_chest and next_bits&8!=8: continue
			var next_state:int=target*16+next_bits
			var dist:int=int(distances[state])+cost
			if dist>=int(distances.get(next_state,100000)): continue
			distances[next_state]=dist
			previous[next_state]=state
			if next_state not in frontier: frontier.append(next_state)
	return {}
