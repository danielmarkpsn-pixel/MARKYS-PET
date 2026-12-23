extends Control
# Five original touch games with distinct rules, live scoring and difficulty.
signal scored(points: int)
signal cue(kind: String)
signal completed
const DATA=preload("res://scripts/pet_state.gd")
const SYMBOL=preload("res://scripts/element_symbol.gd")
const FONT=preload("res://fonts/Nunito_700Bold.ttf")
const PETS=preload("res://assets/pets.webp")
const GROWTH=preload("res://assets/growth.webp")
const GUARDIANS=preload("res://assets/guardians.webp")
const ROOMS=preload("res://assets/rooms.webp")
const COLORS=[Color("#f3c67d"),Color("#8bd8cc"),Color("#c69ee9"),Color("#f09bab"),Color("#8cc3ed"),Color("#a6d783")]
static var portrait_regions:Array[Rect2]=[]
static var draco_regions:Dictionary={}
static var style_cache:Dictionary={}
var accent:=Color.WHITE
var element_name:=""
var relic_name:=""
var mode: String="catch"
var species:=0
var growth_stage:=0
var draco_texture:Texture2D
var draco_region:Rect2
var score:=0
var active:=true
var rng:=RandomNumberGenerator.new()
var elapsed:=0.0
var spawn:=0.0
var objects:Array[Dictionary]=[]
var player_x:=214.0
var player_y:=405.0
var vy:=0.0
var next_x:=214.0
var lives:=3
var flash:=0.0
var flash_good:=true
var cards:Array[int]=[]
var found:Array[int]=[]
var open_cards:Array[int]=[]
var resolve_time:=0.0
var melody:Array[int]=[]
var melody_pos:=0
var show_index:=-1
var note_time:=0.0
var playing_sequence:=true
var selected_note:=-1
var runner_scroll:=0.0

func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_STOP
	clip_contents=true
	rng.randomize()
	accent=Color(DATA.SPECIES[species].color)
	element_name=DATA.SPECIES[species].element
	relic_name=DATA.PROFILES[species].relic
	if portrait_regions.is_empty():
		var image:=PETS.get_image()
		var p_tile:=Vector2i(PETS.get_size()/Vector2(3,2))
		for i in range(6):
			var p_cell:=Rect2i(Vector2i(i%3,i/3)*p_tile,p_tile)
			var p_used:=image.get_region(p_cell).get_used_rect()
			portrait_regions.append(Rect2(p_cell.position+p_used.position,p_used.size) if p_used.size.x>2 else Rect2(p_cell))
	var index:=species
	var rows:=2
	draco_texture=PETS
	if growth_stage>=4: draco_texture=GUARDIANS
	elif growth_stage in [0,2,3]:
		draco_texture=GROWTH
		rows=6
		index+=0 if growth_stage==0 else 6 if growth_stage==2 else 12
	var tile:=Vector2i(draco_texture.get_size()/Vector2(3,rows))
	var cell:=Rect2i(Vector2i(index%3,index/3)*tile,tile)
	var region_key:=draco_texture.resource_path+":"+str(index)
	if not draco_regions.has(region_key):
		var used:=draco_texture.get_image().get_region(cell).get_used_rect()
		draco_regions[region_key]=Rect2(cell.position+used.position,used.size) if used.size.x>2 and used.size.y>2 else Rect2(cell)
	draco_region=draco_regions[region_key]
	if mode=="memory":
		for i in range(6):
			cards.append(i)
			cards.append(i)
		cards.shuffle()
	elif mode=="rhythm":
		melody=[rng.randi_range(0,3),rng.randi_range(0,3)]
		start_sequence()

func start_sequence() -> void:
	playing_sequence=true
	show_index=-1
	melody_pos=0
	note_time=.65
	selected_note=-1

func award(amount: int=1) -> void:
	if not active: return
	score=mini(20,score+amount)
	flash=.3
	flash_good=true
	scored.emit(score)
	cue.emit("win")
	if score>=20:
		active=false
		completed.emit()

func miss() -> void:
	flash=.35
	flash_good=false
	cue.emit("miss")

func fail_life() -> void:
	miss()
	lives-=1
	if lives<=0:
		active=false
		completed.emit()

func _process(delta:float) -> void:
	if not active: return
	# Small integration steps prevent missed catches/collisions on slower devices.
	var remaining:=minf(delta,.25)
	while remaining>0.00001 and active:
		var step:=minf(remaining,1.0/60.0)
		remaining-=step
		simulate(step)
	queue_redraw()

func simulate(delta:float) -> void:
	elapsed+=delta
	flash=maxf(0,flash-delta)
	match mode:
		"catch":
			player_x=move_toward(player_x,next_x,delta*670)
			spawn-=delta
			if spawn<=0:
				spawn=maxf(.40,.92-elapsed*.012)
				objects.append({"x":rng.randf_range(28,400),"y":-25.0,"speed":rng.randf_range(125,175)+elapsed*2.7,"bad":rng.randf()<.20})
			for i in range(objects.size()-1,-1,-1):
				if not active: break
				var ob:=objects[i]
				ob.y+=float(ob.speed)*delta
				if absf(float(ob.x)-player_x)<46 and absf(float(ob.y)-player_y)<34:
					objects.remove_at(i)
					if ob.bad: fail_life()
					else: award()
				elif ob.y>465: objects.remove_at(i)
		"runner":
			vy+=980*delta
			player_y=minf(405,player_y+vy*delta)
			if player_y>=405: vy=0
			runner_scroll+=delta*(180+elapsed*3)
			spawn-=delta
			if spawn<=0:
				spawn=rng.randf_range(1.45,2.1)
				objects.append({"x":460.0,"height":rng.randf_range(34,69),"scored":false})
			for i in range(objects.size()-1,-1,-1):
				if not active: break
				var ob:=objects[i]
				ob.x-=delta*(175+elapsed*3.4)
				if not ob.scored and absf(float(ob.x)-90)<41 and player_y>405-float(ob.height)+8:
					ob.scored=true
					fail_life()
				elif not ob.scored and ob.x<45:
					ob.scored=true
					award(2)
				if ob.x< -40: objects.remove_at(i)
		"memory":
			if resolve_time>0:
				resolve_time-=delta
				if resolve_time<=0: open_cards.clear()
		"rhythm":
			note_time-=delta
			if playing_sequence and note_time<=0:
				# A dark gap separates repeated notes of the same color.
				if selected_note>=0:
					selected_note=-1
					note_time=.18
				else:
					show_index+=1
					if show_index>=melody.size():
						playing_sequence=false
						selected_note=-1
					else:
						selected_note=melody[show_index]
						note_time=.48
						cue.emit("note_"+str(selected_note))
			elif not playing_sequence and note_time<=0: selected_note=-1

func _gui_input(event: InputEvent) -> void:
	if not active: return
	var p:Vector2
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		p=event.position*Vector2(428,470)/size
		press_at(p)
		accept_event()
	elif event is InputEventMouseMotion and event.button_mask&MOUSE_BUTTON_MASK_LEFT and mode=="catch":
		p=event.position*Vector2(428,470)/size
		next_x=clampf(p.x,40,388)
		accept_event()

func press_at(p:Vector2) -> void:
	if not active: return
	match mode:
		"catch": next_x=clampf(p.x,40,388)
		"runner":
			if player_y>=404: vy=-510; cue.emit("jump")
		"memory":
			for i in range(12):
				if card_rect(i).has_point(p): flip(i); break
		"rhythm":
			if playing_sequence: return
			for i in range(4):
				if pad_rect(i).has_point(p): tap_note(i); break
	queue_redraw()

func card_rect(i:int) -> Rect2:
	return Rect2(14+(i%3)*137,55+floori(float(i)/3)*98,126,87)

func pad_rect(i:int) -> Rect2:
	return Rect2(24+(i%2)*194,120+floori(float(i)/2)*142,186,132)

func flip(i:int) -> void:
	if not active or i<0 or i>=cards.size() or i in found or i in open_cards or open_cards.size()>=2: return
	open_cards.append(i)
	cue.emit("jump")
	if open_cards.size()==2:
		if cards[open_cards[0]]==cards[open_cards[1]]:
			found.append_array(open_cards)
			open_cards.clear()
			award(5 if found.size()==12 else 3)
		else:
			resolve_time=.85
			miss()

func tap_note(i:int) -> void:
	if not active or playing_sequence or i<0 or i>3 or melody_pos>=melody.size(): return
	selected_note=i
	note_time=.22
	cue.emit("note_"+str(i))
	if i==melody[melody_pos]:
		melody_pos+=1
		if melody_pos>=melody.size():
			award(melody.size())
			if active:
				melody.append(rng.randi_range(0,3))
				start_sequence()
	else:
		miss()
		start_sequence()

func box(rect:Rect2,color:Color,border:=Color.TRANSPARENT,radius:=14) -> void:
	var key:=color.to_html(true)+":"+border.to_html(true)+":"+str(radius)
	if not style_cache.has(key):
		if style_cache.size()>=256: style_cache.clear()
		var style:=StyleBoxFlat.new()
		style.bg_color=color
		style.set_corner_radius_all(radius)
		style.border_color=border
		style.set_border_width_all(2 if border.a>0 else 0)
		style_cache[key]=style
	draw_style_box(style_cache[key],rect)

func title_at(message:String,rect:Rect2,color:Color=Color("#fff1d9"),fs:int=18) -> void:
	draw_string(FONT,Vector2(rect.position.x,rect.position.y+rect.size.y/2+fs*.35),message,HORIZONTAL_ALIGNMENT_CENTER,rect.size.x,fs,color)

func star_at(p:Vector2,r:float,c:Color,points:=5) -> void:
	var pts:=PackedVector2Array()
	for i in range(points*2):
		var a:float=-PI/2+TAU*i/(points*2)
		pts.append(p+Vector2.from_angle(a)*r*(1.0 if i%2==0 else .46))
	draw_colored_polygon(pts,c)

func draco(p:Vector2,height:float) -> void:
	var wh:=Vector2(draco_region.size.x/draco_region.size.y*height,height)
	draw_texture_rect_region(draco_texture,Rect2(p-Vector2(wh.x/2,wh.y),wh),draco_region,Color.WHITE)

func portrait(p:Vector2,index:int,h:float)->void:
	var r:=portrait_regions[index]
	var sz:=r.size*(h/r.size.y)
	draw_texture_rect_region(PETS,Rect2(p-Vector2(sz.x/2,sz.y/2),sz),r)

func tau_angle(i:int)->float:
	return TAU*i/3+elapsed*.7

func _draw() -> void:
	if size.x<=0 or size.y<=0: return
	draw_set_transform(Vector2.ZERO,0,size/Vector2(428,470))
	box(Rect2(0,0,428,470),Color("#152e3b").lerp(accent.darkened(.81),.38),accent.darkened(.36),20)
	if mode in ["catch","runner"]:
		var tile:=Vector2(ROOMS.get_size())/Vector2(3,2)
		draw_texture_rect_region(ROOMS,Rect2(2,2,424,466),Rect2(Vector2(0,1)*tile+Vector2(2,2),tile-Vector2(4,4)))
		draw_rect(Rect2(2,2,424,466),Color("#0f23366b").lerp(Color(accent.r*.22,accent.g*.22,accent.b*.22,.50),.40))
		for i in range(3):
			draw_circle(Vector2(22+i*27,22),9,Color("#ee8ca8") if i<lives else Color("#3e5363"))
		if mode=="catch":
			for ob in objects:
				var p:=Vector2(ob.x,ob.y)
				draw_circle(p,22,Color("#261e35ba") if ob.bad else Color(accent.r,accent.g,accent.b,.34))
				if ob.bad:
					star_at(p,17,Color("#d3a1ea"),4)
					draw_line(p-Vector2(8,8),p+Vector2(8,8),Color("#802e55"),3,true)
					draw_line(p+Vector2(8,-8),p+Vector2(-8,8),Color("#802e55"),3,true)
				else: SYMBOL.paint(self,p,17,species,accent.lightened(.23))
			# The catch zone is a magic aura behind the pet, never a bar across its face.
			var center:=Vector2(player_x,player_y)
			draw_circle(center,45,Color(accent.r,accent.g,accent.b,.16))
			draw_arc(center,44,0,TAU,42,Color(accent.r,accent.g,accent.b,.68),2.5,true)
			draw_arc(center,39,PI*.20,PI*.80,26,accent.lightened(.35),3,true)
			draco(Vector2(player_x,player_y+32),106)
			for i in range(3):
				var pos:=center+Vector2.from_angle(tau_angle(i))*43
				star_at(pos,4,accent.lightened(.4),4)
			title_at("Pegue as essências de "+element_name+"; evite as cruzes",Rect2(5,440,418,26),Color.WHITE,13)
		else:
			draw_rect(Rect2(2,405,424,63),Color("#384d45"))
			for i in range(8):
				var x:=fposmod(i*64-runner_scroll,480.0)-25
				draw_line(Vector2(x,418),Vector2(x-20,460),Color("#70895b"),3)
			for ob in objects:
				var x:float=ob.x
				var h:float=ob.height
				var points:=PackedVector2Array([Vector2(x-23,405),Vector2(x-18,405-h*.6),Vector2(x,405-h),Vector2(x+21,405-h*.5),Vector2(x+25,405)])
				draw_colored_polygon(points,accent.darkened(.50))
				draw_line(Vector2(x,405-h+3),Vector2(x-8,397),accent.lightened(.5),3)
			draco(Vector2(90,player_y),99)
			title_at("Toque para pular os cristais",Rect2(5,435,418,34),Color.WHITE,15)
	elif mode=="memory":
		title_at("Encontre os seis pares de Dracos",Rect2(0,8,428,38),accent.lightened(.35),19)
		for i in range(cards.size()):
			var r:=card_rect(i)
			var face_up:=i in found or i in open_cards
			var cc:=Color(DATA.SPECIES[cards[i]].color)
			box(r,Color("#315763").lerp(accent.darkened(.7),.24) if not face_up else cc.darkened(.64),accent.darkened(.2) if not face_up else cc,14)
			if face_up:
				portrait(r.get_center()-Vector2(0,12),cards[i],48)
				title_at(DATA.SPECIES[cards[i]].element,Rect2(r.position+Vector2(0,56),Vector2(r.size.x,25)),Color.WHITE,14)
			else: SYMBOL.paint(self,r.get_center(),21,species,accent.lightened(.18))
	elif mode=="rhythm":
		title_at("Observe a sequência" if playing_sequence else "Sua vez! %d/%d" % [melody_pos,melody.size()],Rect2(4,15,420,40),accent.lightened(.35),23)
		for i in range(melody.size()):
			draw_circle(Vector2(214+(i-(melody.size()-1)/2.0)*18,73),6,Color(DATA.SPECIES[(species+melody[i])%6].color) if i<melody_pos else Color("#52747a"))
		for i in range(4):
			var r:=pad_rect(i)
			var lit:=selected_note==i
			var idx:=(species+i)%6
			var col:=Color(DATA.SPECIES[idx].color)
			box(r,col if lit else col.darkened(.68),col,20)
			SYMBOL.paint(self,r.get_center()-Vector2(0,11),30,idx,Color.WHITE if lit else col)
			title_at(DATA.SPECIES[idx].element,Rect2(r.position+Vector2(0,91),Vector2(r.size.x,29)),Color.WHITE,15)
		title_at("Repita as luzes na mesma ordem",Rect2(4,412,420,44),Color("#b8d4ca"),17)
	if flash>0:
		draw_rect(Rect2(3,3,422,464),Color(0.75,1,.7,flash*.25) if flash_good else Color(1,.3,.35,flash*.35),false,4)
