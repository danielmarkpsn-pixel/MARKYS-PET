extends "res://scripts/arcade.gd"
# Five original stations. All scoring uses the original economy's 0..20 cap.
# These modes use taps, not physics bodies or platform-specific gestures.
const RUNE_N:=5
const FUSION_N:=4
const MOSAIC_N:=6
const POT_CAP:=4
const REALM=preload("res://assets/realm.webp")
const NEW_BG:=Color("#20163f")
const PAPER:=Color("#fcf1db")
const SUB:=Color("#d3c6ec")
const POT_TEMPLATES: Array = [
	[[0,1,2,3],[1,2,3,0],[2,3,0,1],[3,0,1,2],[],[]],
	[[0,1,0,2],[2,3,3,1],[1,0,2,3],[3,2,1,0],[],[]],
	[[0,0,1,2],[1,2,3,0],[3,1,2,1],[2,3,0,3],[],[]],
	[[0,0,1,1],[1,1,0,0],[2,2,3,3],[3,3,2,2],[],[]],
]
const PIECES: Array = [
	[Vector2i(0,0)], [Vector2i(0,0),Vector2i(1,0)],
	[Vector2i(0,0),Vector2i(0,1)], [Vector2i(0,0),Vector2i(1,0),Vector2i(0,1)],
	[Vector2i(0,0),Vector2i(1,0),Vector2i(2,0)],
	[Vector2i(0,0),Vector2i(0,1),Vector2i(0,2)],
	[Vector2i(0,0),Vector2i(1,0),Vector2i(0,1),Vector2i(1,1)],
	[Vector2i(0,0),Vector2i(1,0),Vector2i(1,1)],
]
var runes:Array[int]=[]
var crystal:Array[int]=[]
var vessels:Array=[]
var sealed:Array[int]=[]
var mosaic:Array[int]=[]
var pieces:Array=[]
var cell_selected:=-1
var piece_selected:=0
var mosaic_drag:=false
var mosaic_drag_origin:=Vector2.ZERO
var mosaic_drag_pos:=Vector2.ZERO
var mosaic_drag_anchor:=-1
var vessel_selected:=-1
var alchemy_origin:=Vector2.ZERO
var alchemy_from:=-1
var alchemy_drag:=false
var portal_target:=0
var portal_phase:=0.0
var portal_speed:=.67
var portal_streak:=0
var chain:=0
var last_gain:=0
var banner:=""
var banner_time:=0.0
var sparks:Array[Dictionary]=[]
var pulse:=0.0
var reshuffles:=0
var moves:=0
var recipe_map:Array[int]=[]
var falling:Dictionary={}
var transition:=0.0
var transfer_from:=-1
var transfer_to:=-1
var transfer_index:=0
var transfer_amount:=0
var fusion_from:=-1
var fusion_to:=-1
var fusion_tier:=0

func _ready()->void:
	super._ready()
	match mode:
		"runes": init_runes()
		"alchemy": init_alchemy()
		"mosaic": init_mosaic()
		"fusion": init_fusion()
		"portals": next_portal()
	queue_redraw()

func simulate(delta:float)->void:
	elapsed+=delta
	transition=maxf(0,transition-delta)
	flash=maxf(0,flash-delta)
	banner_time=maxf(0,banner_time-delta)
	pulse=maxf(0,pulse-delta)
	for i in range(sparks.size()-1,-1,-1):
		var particle:=sparks[i]
		particle.t-=delta
		particle.pos+=particle.vel*delta
		particle.vel.y+=delta*80
		if particle.t<=0: sparks.remove_at(i)
	if mode=="portals":
		portal_phase+=delta*portal_speed
		if portal_phase>=1.0:
			chain=0
			portal_streak=0
			fail_life()
			say("O portal escapou!",false)
			if active: next_portal()

func say(msg:String,good:bool=true)->void:
	banner=msg
	banner_time=1.55
	if not good:
		flash=.18
		flash_good=false

func burst(p:Vector2,color:Color,amount:int=12)->void:
	for i in range(amount):
		var a:=rng.randf_range(0,TAU)
		sparks.append({"pos":p,"vel":Vector2.from_angle(a)*rng.randf_range(35,120),"t":rng.randf_range(.36,.58),"color":color})
	while sparks.size()>80: sparks.pop_front()

func win_at(points:int,p:Vector2,msg:String)->void:
	last_gain=mini(points,20-score)
	say(msg+"  +"+str(last_gain))
	burst(p,accent.lightened(.3),15)
	award(points)

func match_neighbors(i:int,n:int)->Array[int]:
	var out:Array[int]=[]
	if i%n>0: out.append(i-1)
	if i%n<n-1: out.append(i+1)
	if i>=n: out.append(i-n)
	if i<n*(n-1): out.append(i+n)
	return out

func grid_cell(i:int,n:int,top:float,step:float,gap:float=4.0)->Rect2:
	var start:=(428.0-n*step)/2
	return Rect2(start+(i%n)*step+gap/2,top+floori(float(i)/n)*step+gap/2,step-gap,step-gap)

func cell_at(p:Vector2,n:int,top:float,step:float)->int:
	for i in range(n*n):
		if grid_cell(i,n,top,step,0).has_point(p): return i
	return -1

# JARDIM DE RUNAS — choose connected clusters, then regrow symbols.
func init_runes()->void:
	runes.clear()
	for i in range(RUNE_N*RUNE_N): runes.append(rng.randi_range(0,4))
	ensure_runes()

func rune_group(index:int)->Array[int]:
	var group:Array[int]=[]
	if index<0 or index>=runes.size() or runes[index]<0: return group
	group.append(index)
	var cursor:=0
	while cursor<group.size():
		for neighbor in match_neighbors(group[cursor],RUNE_N):
			if not neighbor in group and runes[neighbor]==runes[index]: group.append(neighbor)
		cursor+=1
	return group

func ensure_runes()->void:
	for i in range(runes.size()):
		if rune_group(i).size()>=3: return
	var start:=rng.randi_range(0,RUNE_N*(RUNE_N-1)-2)
	if start%RUNE_N==RUNE_N-1: start-=1
	var value:=rng.randi_range(0,4)
	runes[start]=value
	runes[start+1]=value
	runes[start+RUNE_N]=value
	reshuffles+=1

func tap_rune(i:int)->void:
	if not active or i<0: return
	var group:=rune_group(i)
	if group.size()<3:
		chain=0
		cell_selected=i
		miss()
		say("Junte pelo menos três runas",false)
		return
	chain+=1
	moves+=1
	cell_selected=-1
	var amount:=mini(5,1+int((group.size()-3)/2)+(1 if chain%3==0 else 0))
	for k in group:
		burst(grid_cell(k,RUNE_N,82,69).get_center(),rune_color(runes[k]),4)
		runes[k]=-1
	# Stable gravity by column: no new symbols until existing ones settle.
	for x in range(RUNE_N):
		var col:Array[int]=[]
		var origins:Array[int]=[]
		for y in range(RUNE_N-1,-1,-1):
			if runes[y*RUNE_N+x]>=0:
				col.append(runes[y*RUNE_N+x]);origins.append(y)
		for y in range(RUNE_N):
			var row:=RUNE_N-1-y
			var index:=row*RUNE_N+x
			runes[index]=col[y] if y<col.size() else rng.randi_range(0,4)
			falling[index]=row-(origins[y] if y<origins.size() else -1-(y-origins.size()))
	transition=.34
	ensure_runes()
	win_at(amount,grid_cell(i,RUNE_N,82,69).get_center(),"Sequência ×%d!" % chain if chain>1 else "%d runas!" % group.size())

func rune_color(i:int)->Color:
	return Color(DATA.SPECIES[(species+i)%6].color)

# OFICINA ALQUÍMICA — all templates have four units of each of four colors.
# Finished vessels seal themselves and cannot be emptied for repeat scoring.
func init_alchemy()->void:
	vessels=POT_TEMPLATES[3 if difficulty==1 else 0 if difficulty==3 else rng.randi_range(1,2)].duplicate(true)
	recipe_map=[species,(species+1)%6,(species+2)%6,(species+3)%6]
	for i in range(vessels.size()-1,0,-1):
		var j:=rng.randi_range(0,i)
		var old:Array=vessels[i]
		vessels[i]=vessels[j]
		vessels[j]=old
	sealed.clear()
	vessel_selected=-1
	moves=0

func pour_amount(from:int,to:int)->int:
	if from<0 or to<0 or from==to or from>=vessels.size() or to>=vessels.size(): return 0
	if from in sealed or to in sealed: return 0
	var src:Array=vessels[from]
	var dst:Array=vessels[to]
	if src.is_empty() or dst.size()>=POT_CAP: return 0
	var top:int=src.back()
	if not dst.is_empty() and dst.back()!=top: return 0
	var count:=0
	for i in range(src.size()-1,-1,-1):
		if src[i]!=top: break
		count+=1
	return mini(count,POT_CAP-dst.size())

func is_pure(v:Array)->bool:
	if v.size()!=POT_CAP: return false
	for value in v:
		if value!=v[0]: return false
	return true

func tap_vessel(i:int)->void:
	if not active or i<0 or i>=vessels.size() or i in sealed: return
	if vessel_selected==i: vessel_selected=-1; return
	if vessel_selected<0:
		if not vessels[i].is_empty(): vessel_selected=i; cue.emit("flask_pick")
		return
	var from:=vessel_selected
	var amount:=pour_amount(from,i)
	if amount==0:
		say("Use um frasco vazio ou da mesma essência",false)
		vessel_selected=i if not vessels[i].is_empty() else -1
		miss()
		return
	transfer_from=from
	transfer_to=i
	transfer_index=recipe_map[vessels[from].back()]
	transfer_amount=amount
	transition=.42
	for j in range(amount): vessels[i].append(vessels[from].pop_back())
	moves+=1
	vessel_selected=-1
	pulse=.45
	cue.emit("pour")
	if is_pure(vessels[i]):
		sealed.append(i)
		win_at(5,vessel_rect(i).get_center(),"Essência purificada!")
	else:
		burst(vessel_rect(i).get_center(),Color(DATA.SPECIES[recipe_map[vessels[i].back()]].color),7)
		say("Transferiu %d essência%s" % [amount,"s" if amount>1 else ""])

func vessel_rect(i:int)->Rect2:
	return Rect2(25+(i%3)*135,70+floori(float(i)/3)*169,108,149)

# MOSAICO CELESTE — a 6×6 board divided into nine distinct 2×2 sanctuaries.
# Complete sanctuaries instead of lines. Pick and rotate any of three shapes.
func init_mosaic()->void:
	mosaic.resize(MOSAIC_N*MOSAIC_N)
	mosaic.fill(-1)
	pieces=[]
	for i in range(3): pieces.append(new_piece())
	piece_selected=0

func can_place(shape:Array,anchor:int)->bool:
	if anchor<0 or anchor>=mosaic.size() or shape.is_empty(): return false
	var xy:=Vector2i(anchor%MOSAIC_N,anchor/MOSAIC_N)
	for offset in shape:
		var p:Vector2i=xy+offset
		if p.x<0 or p.y<0 or p.x>=MOSAIC_N or p.y>=MOSAIC_N or mosaic[p.y*MOSAIC_N+p.x]>=0: return false
	return true

func can_fit(shape:Array)->bool:
	for i in range(mosaic.size()):
		if can_place(shape,i): return true
	return false

func new_piece()->Dictionary:
	var candidates:Array=[]
	for shape in PIECES:
		if mosaic.count(-1)>12 and shape.size()<difficulty: continue
		if can_fit(shape): candidates.append(shape)
	var choice:Array=candidates[rng.randi_range(0,candidates.size()-1)] if not candidates.is_empty() else PIECES[0]
	return {"shape":choice.duplicate(),"color":rng.randi_range(0,5)}

func rotate_piece()->void:
	if not active or piece_selected<0: return
	var shape:Array=pieces[piece_selected].shape
	var h:=0
	for q in shape: h=maxi(h,q.y)
	var rotated:Array=[]
	for q in shape: rotated.append(Vector2i(h-q.y,q.x))
	pieces[piece_selected].shape=rotated
	cue.emit("piece_turn")

func tap_mosaic(anchor:int)->void:
	if not active or anchor<0 or piece_selected<0: return
	var shape:Array=pieces[piece_selected].shape
	if not can_place(shape,anchor):
		say("A peça não cabe aqui",false); miss(); return
	var xy:=Vector2i(anchor%MOSAIC_N,anchor/MOSAIC_N)
	for q in shape:
		var p:=xy+Vector2i(q)
		mosaic[p.y*MOSAIC_N+p.x]=pieces[piece_selected].color
	moves+=1
	var completed_zones:=0
	for y in range(0,MOSAIC_N,2):
		for x in range(0,MOSAIC_N,2):
			var part:Array[int]=[y*MOSAIC_N+x,y*MOSAIC_N+x+1,(y+1)*MOSAIC_N+x,(y+1)*MOSAIC_N+x+1]
			var full:=true
			for i in part:
				if mosaic[i]<0: full=false; break
			if full:
				completed_zones+=1
				for i in part:
					burst(grid_cell(i,MOSAIC_N,55,52).get_center(),Color(DATA.SPECIES[mosaic[i]].color),5)
					mosaic[i]=-1
	pieces[piece_selected]=new_piece()
	var has_fit:=false
	for piece in pieces:
		if can_fit(piece.shape): has_fit=true; break
	if not has_fit: pieces[piece_selected]={"shape":[Vector2i.ZERO],"color":species}
	if completed_zones>0:
		chain+=1
		win_at(completed_zones*2,grid_cell(anchor,MOSAIC_N,55,52).get_center(),"%d santuário%s!" % [completed_zones,"s" if completed_zones>1 else ""])
	else:
		chain=0
		cue.emit("piece_place")

# FUSÃO DE CRISTAIS — merge touching, equal tiers into a new elemental relic.
# Spawn a low-tier gem in the vacated slot; no slide-to-edge recreation.
func init_fusion()->void:
	crystal.clear()
	for i in range(FUSION_N*FUSION_N): crystal.append(rng.randi_range(1,2))
	ensure_fusion()

func ensure_fusion()->void:
	for i in range(crystal.size()):
		for j in match_neighbors(i,FUSION_N):
			if crystal[i]==crystal[j]: return
	# An intentional free recharge, always one playable pair.
	var a:=rng.randi_range(0,crystal.size()-1)
	var neighbors:=match_neighbors(a,FUSION_N)
	var b:int=neighbors[rng.randi_range(0,neighbors.size()-1)]
	crystal[a]=1
	crystal[b]=1
	reshuffles+=1
	say("Novos cristais chegaram!")

func tap_crystal(i:int)->void:
	if not active or i<0 or i>=crystal.size(): return
	if i==cell_selected: cell_selected=-1; return
	if cell_selected<0:
		cell_selected=i; cue.emit("jump"); return
	var a:=cell_selected
	if not i in match_neighbors(a,FUSION_N) or crystal[a]!=crystal[i]:
		cell_selected=i
		say("Escolha cristais iguais e vizinhos",false)
		miss()
		return
	var tier:=crystal[i]+1
	fusion_from=a;fusion_to=i;fusion_tier=tier-1;transition=.28
	crystal[i]=tier if tier<5 else rng.randi_range(1,2)
	crystal[a]=rng.randi_range(1,2)
	cell_selected=-1
	moves+=1
	ensure_fusion()
	win_at(tier-1,grid_cell(i,FUSION_N,90,82).get_center(),"Relíquia elemental!" if tier>=5 else "Cristal de poder %d" % tier)

# DANÇA DOS PORTAIS — timing, not chasing targets or copying Stack.
func next_portal()->void:
	var previous:=portal_target
	portal_target=rng.randi_range(0,2)
	if portal_target==previous: portal_target=(portal_target+1)%3
	portal_phase=0
	portal_speed=minf(1.18,.60+float(score)*.015+(difficulty-1)*.10)

func portal_pos(i:int)->Vector2:
	return Vector2(80+i*134,215)

func portal_window()->float:
	return .22-(difficulty-1)*.02

func tap_portal(p:Vector2)->void:
	if not active: return
	# Vence o portal mais perto do dedo (antes o da esquerda ganhava o
	# empate na zona entre dois portais).
	var hit:=-1
	var hit_d:=72.0
	for i in range(3):
		var d:=p.distance_to(portal_pos(i))
		if d<=hit_d: hit_d=d;hit=i
	if hit<0: return
	var diff:=absf(portal_phase-.65)
	if hit==portal_target and diff<=portal_window():
		portal_streak+=1
		chain=portal_streak
		moves+=1
		var perfect:=diff<=.10-(difficulty-1)*.01
		win_at(2 if perfect else 1,portal_pos(hit),"Perfeito! ×%d" % chain if perfect else "Boa sincronia!")
	elif hit==portal_target and diff<=portal_window()+.14:
		# Quase: acertou o portal e errou o tempo por pouco. Sem perder
		# vida — cedo demais espera o mesmo portal, tarde demais passa
		# pro próximo. Só a sequência zera.
		portal_streak=0
		chain=0
		say("Quase! Espere os anéis se tocarem",false)
		if portal_phase>.65 and active: next_portal()
		return
	else:
		portal_streak=0
		chain=0
		fail_life()
		say("Espere os dois anéis se tocarem",false)
	if active: next_portal()

func clear_gesture()->void:
	mosaic_drag=false;mosaic_drag_anchor=-1
	alchemy_from=-1;alchemy_drag=false
	pointer.reset()
	queue_redraw()

func mosaic_drag_begin(p:Vector2)->bool:
	# Folga de toque: bandeja pequena pra dedo de criança; vence a peça mais perto.
	var best:=-1;var best_d:=INF
	for i in range(pieces.size()):
		if piece_rect(i).grow(12).has_point(p):
			var d:=p.distance_to(piece_rect(i).get_center())
			if d<best_d: best_d=d;best=i
	for i in [best] if best>=0 else []:
		if true:
			piece_selected=i;mosaic_drag=true;mosaic_drag_origin=p;mosaic_drag_pos=p;mosaic_drag_anchor=-1
			cue.emit("jump");queue_redraw();return true
	return false

func mosaic_drag_move(p:Vector2)->void:
	if not mosaic_drag: return
	mosaic_drag_pos=p
	# Anchor slightly above the fingertip, so the held shape is visible.
	mosaic_drag_anchor=cell_at(p-Vector2(0,46),MOSAIC_N,55,52)  # peça acima do dedo, visível
	queue_redraw()

func mosaic_drag_end(p:Vector2)->void:
	if not mosaic_drag: return
	mosaic_drag_move(p)
	var i:=mosaic_drag_anchor
	# Snap generoso: se não cabe onde soltou, procura a âncora válida mais
	# perto (vizinhança 3x3). Soltar fora de lugar não pune: só cancela.
	if i>=0 and piece_selected>=0 and not can_place(pieces[piece_selected].shape,i):
		var xy:=Vector2i(i%MOSAIC_N,i/MOSAIC_N);var found:=-1;var found_d:=INF
		for dy in range(-1,2):
			for dx in range(-1,2):
				var q:=xy+Vector2i(dx,dy)
				if q.x<0 or q.y<0 or q.x>=MOSAIC_N or q.y>=MOSAIC_N: continue
				var cand:=q.y*MOSAIC_N+q.x
				if can_place(pieces[piece_selected].shape,cand) and Vector2(dx,dy).length()<found_d:
					found_d=Vector2(dx,dy).length();found=cand
		i=found
	clear_gesture()
	if i>=0: tap_mosaic(i)
	queue_redraw()

func vessel_at(p:Vector2)->int:
	for i in range(vessels.size()):
		if vessel_rect(i).grow(14).has_point(p): return i
	return -1

func handle_pointer(phase:String,p:Vector2)->void:
	if phase=="cancel":
		clear_gesture();return
	if mode=="mosaic":
		if phase=="down":
			if not mosaic_drag_begin(p): press_at(p)
		elif phase=="move" and mosaic_drag: mosaic_drag_move(p)
		elif phase=="up" and mosaic_drag: mosaic_drag_end(p)
		return
	if transition>0 and mode in ["runes","alchemy","fusion"]: return
	if mode=="alchemy":
		if phase=="down":
			alchemy_origin=p;alchemy_from=vessel_at(p);alchemy_drag=false
		elif phase=="move" and alchemy_from>=0 and p.distance_to(alchemy_origin)>12:
			alchemy_drag=true
			if not vessels[alchemy_from].is_empty() and not alchemy_from in sealed: vessel_selected=alchemy_from
			queue_redraw()
		elif phase=="up":
			var dest:=vessel_at(p)
			if alchemy_from>=0 and dest>=0 and dest!=alchemy_from and (alchemy_drag or p.distance_to(alchemy_origin)>12):
				vessel_selected=alchemy_from if not vessels[alchemy_from].is_empty() and not alchemy_from in sealed else -1
				if vessel_selected>=0: tap_vessel(dest)
			elif not alchemy_drag: press_at(p)
			alchemy_from=-1;alchemy_drag=false
		return
	super.handle_pointer(phase,p)

func press_at(p:Vector2)->void:
	if not active: return
	match mode:
		"runes": tap_rune(cell_at(p,RUNE_N,82,69))
		"alchemy":
			for i in range(vessels.size()):
				if vessel_rect(i).grow(14).has_point(p): tap_vessel(i); break
			if Rect2(146,414,136,38).has_point(p):
				# Restarting discards the unfinished score; no farming sealed vessels.
				score=0
				scored.emit(0)
				init_alchemy()
				say("Nova receita!")
		"mosaic":
			if Rect2(342,382,68,66).has_point(p): rotate_piece()
			elif p.y>=382:
				for i in range(3):
					if piece_rect(i).has_point(p): piece_selected=i; cue.emit("jump")
			else: tap_mosaic(cell_at(p,MOSAIC_N,55,52))
		"fusion": tap_crystal(cell_at(p,FUSION_N,90,82))
		"portals": tap_portal(p)
	queue_redraw()

func piece_rect(i:int)->Rect2:
	return Rect2(18+i*107,383,101,66)

func _draw()->void:
	if size.x<=0 or size.y<=0: return
	draw_set_transform(Vector2.ZERO,0,size/Vector2(428,470))
	box(Rect2(0,0,428,470),NEW_BG.lerp(accent.darkened(.86),.35),accent.darkened(.26),20)
	# Original illustrated arenas, subdued beneath their game pieces.
	var bg_room:int={"runes":0,"alchemy":3,"mosaic":1,"fusion":0,"portals":3}[mode]
	realm_blend.draw(self,Rect2(4,4,420,462),arena_skin if arena_skin>=0 else Games.realm(mode,difficulty),.83 if mode=="portals" else .76)
	draw_rect(Rect2(4,4,420,462),Color(NEW_BG.r,NEW_BG.g,NEW_BG.b,.23))
	for i in range(18):
		var p:=Vector2(13+fposmod(i*97.3,402),12+fposmod(i*61.2,445))
		var a:=.14+.06*sin(elapsed*2+i)
		draw_circle(p,1.4,Color(accent.r,accent.g,accent.b,a))
	match mode:
		"runes": draw_runes()
		"alchemy": draw_alchemy()
		"mosaic": draw_mosaic()
		"fusion": draw_fusion()
		"portals": draw_portals()
	for particle in sparks:
		var c:Color=particle.color
		c.a=clampf(float(particle.t)*2.0,0,1)
		star_at(particle.pos,3+float(particle.t)*6,c,4)
	if banner_time>0:
		var b:=Rect2(33,9,362,36) if mode!="mosaic" else Rect2(34,8,360,36)
		box(b,NEW_BG.lightened(.12),accent.darkened(.18),12)
		title_at(banner,b,accent.lightened(.4),15)
	if flash>0:
		draw_rect(Rect2(3,3,422,464),Color(0.75,1,.7,flash*.36) if flash_good else Color(1,.3,.35,flash*.4),false,3)

func draw_token(r:Rect2,index:int,c:Color,selected:bool=false,rank:int=0)->void:
	Props.prop(self,r,Props.TILE,Color.WHITE if selected else Color(.80,.86,.95))
	draw_circle(r.get_center(),r.size.x*.35,Color(c.r,c.g,c.b,.18))
	var p:=r.get_center()-Vector2(0,5 if rank>0 else 0)
	if rank==0: SYMBOL.paint(self,p,r.size.x*.27,index,c.lightened(.21))
	else:
		ArenaArt.gem(self,p,r.size.x*.30,index,1 if rank>=4 else 0)
		title_at(str(rank),Rect2(r.position.x,r.end.y-22,r.size.x,20),PAPER,16)
	if selected: draw_rect(r.grow(-2),PAPER,false,2.5)

func draw_runes()->void:
	title_at("Runas em grupos de 3+",Rect2(5,8,418,32),PAPER,20)
	title_at("Sequência %d  ·  %d jogadas" % [chain,moves],Rect2(5,41,418,30),SUB,14)
	for i in range(runes.size()):
		var r:=grid_cell(i,RUNE_N,82,69)
		if transition>0:
			r.position.y-=float(falling.get(i,0))*69.0*pow(transition/.34,2)
		if r.position.y>=60: draw_token(r,(species+runes[i])%6,rune_color(runes[i]),i==cell_selected)
	title_at("Toque em um grupo conectado",Rect2(5,434,418,29),SUB,15)

func draw_alchemy()->void:
	title_at("Purifique quatro essências",Rect2(4,8,420,32),PAPER,20)
	title_at("%d/4 frascos selados · %d transferências" % [sealed.size(),moves],Rect2(4,40,420,25),SUB,14)
	for i in range(vessels.size()):
		var r:=vessel_rect(i)
		var selected:=i==vessel_selected
		var locked:=i in sealed
		var y:=r.position.y-(5 if selected else 0)
		var glass:=Props.prop(self,Rect2(r.position.x+15,y+3,78,133),Props.FLASK)
		var legal:=vessel_selected>=0 and pour_amount(vessel_selected,i)>0
		if selected or legal:
			draw_arc(glass.get_center(),35,PI*.12,PI*.88,22,PAPER if selected else Color("#aef3bd"),2.6,true)
		var shown:int=vessels[i].size()
		if i==transfer_to and transition>0: shown-=ceili(transfer_amount*transition/.42)
		# Four layers fill the actual tapered interior, with a meniscus,
		# keeping the same visible capacity and touch hitbox.
		for j in range(shown):
			var idx:int=recipe_map[vessels[i][j]]
			var c:=Color(DATA.SPECIES[idx].color)
			var bottom:=glass.end.y-12.0-j*18.5
			var top:=bottom-18.5
			var low_width:=lerpf(glass.size.x*.34,glass.size.x*.18,float(j)/4.0)
			var high_width:=lerpf(glass.size.x*.34,glass.size.x*.18,float(j+1)/4.0)
			var x:=glass.get_center().x
			draw_colored_polygon(PackedVector2Array([Vector2(x-low_width,bottom),Vector2(x+low_width,bottom),Vector2(x+high_width,top),Vector2(x-high_width,top)]),c.darkened(.18))
			draw_line(Vector2(x-high_width,top),Vector2(x+high_width,top),c.lightened(.36),1.6,true)
			SYMBOL.paint(self,Vector2(x,(bottom+top)*.5),6.2,idx,c.lightened(.66))
		if shown>0:draw_line(glass.position+Vector2(glass.size.x*.29,44),glass.position+Vector2(glass.size.x*.20,glass.size.y-19),Color(1,1,1,.29),1.7,true)
		if locked:
			box(Rect2(glass.position.x+4,y,glass.size.x-8,16),Color("#c8a363"),Color("#ffe1a3"),6)
			star_at(Vector2(glass.get_center().x,y+8),5,PAPER,4)
		title_at("Selado" if locked else str(i+1),Rect2(r.position.x,r.end.y-11,r.size.x,16),Color("#efd293") if locked else SUB,13)
	if transition>0 and transfer_from>=0 and transfer_to>=0:
		var a:=vessel_rect(transfer_from).position+Vector2(54,12)
		var b:=vessel_rect(transfer_to).position+Vector2(54,45)
		var c:=Color(DATA.SPECIES[transfer_index].color)
		for j in range(8):
			var u:=clampf(1.0-transition/.42-float(j)*.045,0,1)
			var pos:=a.lerp(b,u)-Vector2(0,sin(u*PI)*58)
			draw_circle(pos,5.0-float(j)*.26,c.lightened(.25))
	title_at("Só misture essências iguais",Rect2(5,394,418,20),SUB,13)
	box(Rect2(146,414,136,38),Color("#3d2f6b"),accent.darkened(.28),9)
	title_at("Recomeçar",Rect2(146,414,136,38),PAPER,13)

func draw_mosaic()->void:
	title_at("Preencha os santuários 2×2",Rect2(5,8,418,32),PAPER,19)
	for i in range(mosaic.size()):
		var r:=grid_cell(i,MOSAIC_N,55,52,4)
		var zone:=int((i%MOSAIC_N)/2)+3*int((i/MOSAIC_N)/2)
		var color:=accent.darkened(.69) if zone%2==0 else Color("#33265c")
		if mosaic[i]>=0: draw_token(r,mosaic[i],Color(DATA.SPECIES[mosaic[i]].color))
		else:
			var fits:=piece_selected>=0 and can_place(pieces[piece_selected].shape,i)
			Props.prop(self,r,Props.TILE,Color(.7,.80,.94) if fits else Color(.44,.50,.65))
			if fits: draw_circle(r.get_center(),2.6,Color(accent.r,accent.g,accent.b,.62))
	for y in range(3):
		for x in range(3):
			draw_rect(Rect2(58+x*104+1,55+y*104+1,102,102),Color(accent.r,accent.g,accent.b,.42),false,2)
	if mosaic_drag and mosaic_drag_anchor>=0:
		var valid:=can_place(pieces[piece_selected].shape,mosaic_drag_anchor)
		var base:=Vector2i(mosaic_drag_anchor%MOSAIC_N,mosaic_drag_anchor/MOSAIC_N)
		for q in pieces[piece_selected].shape:
			var xy:=base+Vector2i(q)
			if xy.x<0 or xy.y<0 or xy.x>=MOSAIC_N or xy.y>=MOSAIC_N: continue
			var ghost:=grid_cell(xy.y*MOSAIC_N+xy.x,MOSAIC_N,55,52,7)
			var c:=Color("#89efcf88") if valid else Color("#f28f8f88")
			box(ghost,c,Color("#ddfff2") if valid else Color("#ffadad"),7)

	for i in range(pieces.size()):
		var r:=piece_rect(i)
		box(r,Color("#453373") if piece_selected==i else Color("#2c2150"),accent.lightened(.3) if piece_selected==i else Color("#7763ad"),10)
		var shape:Array=pieces[i].shape
		var c:=Color(DATA.SPECIES[pieces[i].color].color)
		var w:=1
		var h:=1
		for q in shape: w=maxi(w,q.x+1); h=maxi(h,q.y+1)
		var scale_cell:=17.0
		var origin:=r.get_center()-Vector2(w,h)*scale_cell/2
		for q in shape:
			var cell:=Rect2(origin+Vector2(q)*scale_cell,Vector2.ONE*(scale_cell-2))
			if not (mosaic_drag and piece_selected==i): box(cell,c.darkened(.2),c,4)
	if mosaic_drag and mosaic_drag_anchor<0:
		for q in pieces[piece_selected].shape:
			var pos:=mosaic_drag_pos-Vector2(17,32)+Vector2(q)*19.0
			box(Rect2(pos,Vector2(17,17)),Color("#8bdfc5ba"),Color("#e5fff1"),4)
	box(Rect2(342,382,68,66),Color("#453373"),accent.darkened(.1),10)
	draw_arc(Vector2(376,411),13,-PI*.9,PI*.76,24,PAPER,2.5,true)
	star_at(Vector2(365,403),4,PAPER,3)
	title_at("Girar",Rect2(342,430,68,17),PAPER,12)
	title_at("Arraste uma peça ou selecione e toque",Rect2(3,449,422,18),SUB,11)

func draw_fusion()->void:
	title_at("Cristais do mesmo poder",Rect2(5,8,418,32),PAPER,21)
	title_at("Selecione um cristal e o vizinho igual",Rect2(5,43,418,29),SUB,14)
	for i in range(crystal.size()):
		var tier:int=crystal[i]
		var c:=Color(DATA.SPECIES[(species+tier-1)%6].color)
		draw_token(grid_cell(i,FUSION_N,90,82),(species+tier-1)%6,c,i==cell_selected,tier)
	if transition>0 and fusion_from>=0 and fusion_to>=0:
		var a:=grid_cell(fusion_from,FUSION_N,90,82).get_center()
		var b:=grid_cell(fusion_to,FUSION_N,90,82).get_center()
		var u:=1.0-transition/.28
		ArenaArt.gem(self,a.lerp(b,smoothstep(0,1,u)),24.0*(1.0-u*.4),(species+fusion_tier-1)%6,0,1.0-u)
	title_at("Do poder 1 ao 5 · transforme pares em relíquias",Rect2(4,428,420,30),SUB,13)

func draw_portals()->void:
	title_at("Sincronize os anéis mágicos",Rect2(4,8,420,32),PAPER,22)
	for i in range(3):
		draw_circle(Vector2(184+i*30,59),9,Color("#ef9ab2") if i<lives else Color("#4a3f73"))
	title_at("Acertos em sequência: %d" % portal_streak,Rect2(4,77,420,27),SUB,15)
	for i in range(3):
		var center:=portal_pos(i)
		var idx:=(species+i)%6
		var c:=Color(DATA.SPECIES[idx].color)
		Props.prop(self,Rect2(center-Vector2.ONE*64,Vector2.ONE*128),Props.MEDALLION,Color.WHITE if i==portal_target else Color(.72,.76,.86))
		for k in range(12):
			var angle:=TAU*float(k)/12+elapsed*.12
			var pos:=center+Vector2.from_angle(angle)*60
			draw_circle(pos,2.7,c.lightened(.25))
		draw_arc(center,43,0,TAU,68,c,4,true)
		draw_arc(center,49,0,TAU,60,Color(c.r,c.g,c.b,.23),2,true)
		SYMBOL.paint(self,center,21,idx,c.lightened(.3))
		if i==portal_target:
			var radius:=76-portal_phase*51
			draw_arc(center,radius,0,TAU,80,PAPER,3.5,true)
			draw_arc(center,57,-PI/2,-PI/2+TAU*portal_phase,40,c.lightened(.35),3,true)
			if absf(portal_phase-.65)<=.10-(difficulty-1)*.01:
				draw_arc(center,45,0,TAU,68,Color("#fff8b0"),5,true)
			title_at("AGORA" if absf(portal_phase-.65)<=portal_window() else "PREPARE",Rect2(center.x-63,302,126,27),c.lightened(.45),13)
		else: title_at("Aguarde",Rect2(center.x-61,302,122,27),SUB,12)
	draco(Vector2(214,426),90)
	title_at("Toque no portal quando os anéis coincidirem",Rect2(3,436,422,29),SUB,13)
