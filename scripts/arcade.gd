extends Control
const Pointer=preload("res://scripts/touch_pointer.gd")
const Games=preload("res://scripts/game_catalog.gd")
var pointer:=Pointer.new()
var difficulty:=1
var arena_skin:=-1
const RealmBlend=preload("res://scripts/arena_realm_blend.gd")
var realm_blend:=RealmBlend.new()
func set_arena_level(level:int)->void:
	if realm_blend.target<0:realm_blend.reset(arena_skin if arena_skin>=0 else Games.realm(mode,difficulty))
	arena_skin=Games.realm(mode,level)
	realm_blend.change(arena_skin)
	queue_redraw()

# Five original touch games with distinct rules, live scoring and difficulty.
signal scored(points: int)
signal cue(kind: String)
signal completed
const DATA=preload("res://scripts/pet_state.gd")
const ArenaArt=preload("res://scripts/arcade_art.gd")
const Props=preload("res://scripts/arcade_prop_art.gd")
const Frames=preload("res://scripts/draco_motion_frames.gd")
const Pose=preload("res://scripts/draco_pose_motion.gd")
const Motion=preload("res://scripts/draco_motion.gd")
const Personality=preload("res://scripts/draco_personality.gd")
const WALK_NAMES=["flamy","aqualy","leafy","sky","lumy","shadow"]
const JUMP_NAMES=["fire_water","nature_air","light_shadow"]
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
var runner_windup:=0.0
var runner_land:=0.0
var runner_air:=0.0
var hero_gait:=0.0
var hero_presence:=0.0
var hero_facing:=1.0
var hero_turn:=1.0
var hero_lean:=0.0
var hero_pose:=Pose.new()
var hero_walk:Texture2D
var hero_jump:Texture2D
var hero_walk_regions:Array[Rect2]=[]
var hero_jump_regions:Array[Rect2]=[]
var catch_chain:=0
var catch_spawned:=0
var catch_anchor:=Vector2.ZERO
var catch_from:=214.0
var catch_dragged:=false
var catch_relative:=false
var last_bad:=false
var last_drop_x:=214.0
var classic_sparks:Array[Dictionary]=[]
var card_flip:Array[float]=[]
var runner_spawned:=0
var runner_gem:=0
var runner_notice:=""
var runner_notice_left:=0.0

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
	if mode in ["catch","runner"]:
		var wp:="res://assets/motion_walk_"+str(WALK_NAMES[species])+".webp"
		var jp:="res://assets/motion_jump_"+str(JUMP_NAMES[species/2])+".webp"
		hero_walk=load(wp);hero_jump=load(jp)
		hero_walk_regions=Frames.for_path(wp);hero_jump_regions=Frames.for_path(jp)
	if mode=="memory":
		for i in range(6):
			cards.append(i)
			cards.append(i)
		cards.shuffle()
		card_flip.resize(12);card_flip.fill(0.0)
	elif mode=="rhythm":
		melody=[]
		for i in range(difficulty+1): melody.append(rng.randi_range(0,3))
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
	realm_blend.advance(delta)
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
	runner_notice_left=maxf(0,runner_notice_left-delta)
	for i in range(classic_sparks.size()-1,-1,-1):
		var particle:=classic_sparks[i];particle.life-=delta
		particle.pos+=particle.vel*delta;particle.vel.y+=delta*65
		if particle.life<=0: classic_sparks.remove_at(i)
	match mode:
		"catch":
			var old:=player_x
			player_x=move_toward(player_x,next_x,delta*840)
			var travel:=player_x-old
			hero_gait+=absf(travel)/Motion.stride(17.0,growth_stage)
			hero_presence=move_toward(hero_presence,clampf(absf(travel)/maxf(.001,delta)/230.0,0,1),delta*5)
			if absf(travel)>.25: hero_facing=signf(travel)
			hero_turn=lerpf(hero_turn,hero_facing,1-exp(-delta*16))
			hero_lean=lerpf(hero_lean,clampf(travel/maxf(.001,delta)*.00022,-.13,.13),1-exp(-delta*14))
			spawn-=delta
			if spawn<=0:
				spawn=maxf(.31,.96-elapsed*.012-(difficulty-1)*.11)
				catch_spawned+=1
				var bad:=catch_spawned>4 and not last_bad and rng.randf()<(.23+(difficulty-1)*.06)
				var x:=rng.randf_range(28,400)
				# A hazardous drop cannot sit on top of the previous good path.
				if bad and absf(x-last_drop_x)<65: x=clampf(last_drop_x+(-95 if last_drop_x>214 else 95),28,400)
				last_bad=bad;last_drop_x=x
				objects.append({"x":x,"y":-25.0,"speed":rng.randf_range(125,175)+elapsed*2.7+(difficulty-1)*32,"bad":bad,"element":(species+rng.randi_range(0,5))%6})
			for i in range(objects.size()-1,-1,-1):
				if not active: break
				var ob:=objects[i]
				ob.y+=float(ob.speed)*delta
				# Hitbox generosa pro cristal bom, apertada pro perigo: errar
				# por pouco pega o prêmio e escapa da punição.
				var reach:=Vector2(32,26) if ob.bad else Vector2(58,42)
				if absf(float(ob.x)-player_x)<reach.x and absf(float(ob.y)-player_y)<reach.y:
					objects.remove_at(i)
					classic_burst(Vector2(ob.x,ob.y),Color("#ffb3ab") if ob.bad else accent.lightened(.4))
					if ob.bad: catch_chain=0;fail_life()
					else: catch_chain+=1;award()
				elif ob.y>465:
					if not ob.bad: catch_chain=0
					objects.remove_at(i)
		"runner":
			var speed:=175+elapsed*3.4
			if runner_windup>0:
				runner_windup=maxf(0,runner_windup-delta)
				if runner_windup<=0: vy=-515;runner_air=0;cue.emit("jump")
			elif player_y<405 or vy<0:
				runner_air+=delta;vy+=980*delta
				player_y=minf(405,player_y+vy*delta)
				if player_y>=405:
					vy=0;runner_land=.16
					classic_burst(Vector2(90,405),Color("#d9c8a0"),5)
			runner_land=maxf(0,runner_land-delta)
			if player_y>=405 and runner_windup<=0: hero_gait+=speed*delta/Motion.stride(18.0,growth_stage)
			runner_scroll+=delta*speed
			spawn-=delta
			if spawn<=0:
				spawn=rng.randf_range(1.48,2.05)
				runner_spawned+=1
				var kind:String=["rock","root","thorn"][rng.randi_range(0,2)]
				var h:=rng.randf_range(35,64) if kind!="root" else rng.randf_range(26,43)
				objects.append({"x":460.0,"height":h,"kind":kind,"scored":false})
				# Gems above selected obstacles reward well-timed jumps, not
				# just surviving automatic scrolling.
				if runner_spawned%3==0: objects.append({"x":460.0,"y":268.0,"kind":"gem","height":0.0,"scored":false})
			for i in range(objects.size()-1,-1,-1):
				if not active: break
				var ob:=objects[i]
				ob.x-=delta*speed
				if ob.get("kind","rock")=="gem":
					if not ob.scored and absf(float(ob.x)-90)<29 and absf(float(ob.y)-(player_y-49))<36:
						ob.scored=true;runner_gem+=1
						classic_burst(Vector2(ob.x,ob.y),Color("#ffdf90"))
						runner_notice="Cristal aéreo +1";runner_notice_left=.8
						award()
				elif not ob.scored and absf(float(ob.x)-90)<29 and player_y>405-float(ob.height)+8:
					ob.scored=true;fail_life()
					runner_notice="Cuidado!";runner_notice_left=.8
				elif not ob.scored and ob.x<45:
					ob.scored=true;award(2)
					runner_notice="Salto limpo +2";runner_notice_left=.75
				if ob.x< -40: objects.remove_at(i)
		"memory":
			if resolve_time>0:
				resolve_time-=delta
				if resolve_time<=0: open_cards.clear()
			for i in range(card_flip.size()):
				var goal:=1.0 if i in found or i in open_cards else 0.0
				card_flip[i]=move_toward(card_flip[i],goal,delta*6.4)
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
						note_time=.48-(difficulty-1)*.085
						cue.emit("note_"+str(selected_note))
			elif not playing_sequence and note_time<=0: selected_note=-1

func clear_gesture()->void:
	pointer.reset();catch_dragged=false

func _gui_input(event:InputEvent)->void:
	if not active or not is_processing(): return
	var ev:=pointer.read(event,size,Vector2(428,470))
	if ev.is_empty(): return
	handle_pointer(ev.phase,ev.position)
	accept_event()

func handle_pointer(phase:String,p:Vector2)->void:
	if mode=="catch":
		# Toque longe: o Felidraco corre pra lá na hora. Toque perto dele:
		# arrasto relativo (ganho 1.25), o dedo não precisa ficar em cima
		# do Felidraco cobrindo a queda dos cristais.
		match phase:
			"down":
				catch_anchor=p;catch_dragged=false
				catch_relative=absf(p.x-player_x)<=90
				if not catch_relative: press_at(p)
				catch_from=next_x
			"move":
				if absf(p.x-catch_anchor.x)>8: catch_dragged=true
				if catch_dragged: next_x=clampf(catch_from+(p.x-catch_anchor.x)*1.25,30,398) if catch_relative else clampf(p.x,30,398)
			"up":
				if not catch_dragged: press_at(p)
		return
	if phase=="down": press_at(p)

func press_at(p:Vector2) -> void:
	if not active: return
	match mode:
		"catch": next_x=clampf(p.x,30,398)
		"runner":
			if player_y>=404 and runner_windup<=0 and vy==0: runner_windup=.065
		"memory":
			for i in range(12):
				if card_rect(i).has_point(p): flip(i); break
		"rhythm":
			if playing_sequence: return
			for i in range(4):
				if pad_rect(i).has_point(p): tap_note(i); break
	queue_redraw()

func card_rect(i:int) -> Rect2:
	return Rect2(15+(i%4)*101,55+floori(float(i)/4)*129,95,121)

func pad_rect(i:int) -> Rect2:
	return Rect2(24+(i%2)*194,120+floori(float(i)/2)*142,186,132)

func flip(i:int) -> void:
	if not active or i<0 or i>=cards.size() or i in found or i in open_cards or open_cards.size()>=2: return
	open_cards.append(i)
	cue.emit("card_flip")
	if open_cards.size()==2:
		if cards[open_cards[0]]==cards[open_cards[1]]:
			found.append_array(open_cards)
			open_cards.clear()
			award(5 if found.size()==12 else 3)
		else:
			resolve_time=.85-(difficulty-1)*.18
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

func classic_burst(p:Vector2,c:Color,count:int=10)->void:
	for i in range(count):
		classic_sparks.append({"pos":p,"vel":Vector2.from_angle(rng.randf_range(0,TAU))*rng.randf_range(30,95),"life":rng.randf_range(.28,.55),"c":c})
	while classic_sparks.size()>70: classic_sparks.pop_front()

func hero_info(id:int,h:float)->Dictionary:
	var region:=draco_region
	var tex:=draco_texture
	var ratio:=1.0
	if id in [1,2,3,4] and hero_walk_regions.size()==20:
		region=hero_walk_regions[growth_stage*4+id-1];tex=hero_walk
	elif id in [5,6] and hero_jump_regions.size()==20:
		region=hero_jump_regions[growth_stage*4+(species%2)*2+id-5];tex=hero_jump
		ratio=.77 if id==5 else .94
	var height:=h*ratio
	return {"region":region,"tex":tex,"size":Vector2(height*region.size.x/region.size.y,height),"ratio":ratio}

func animated_draco(foot:Vector2,h:float)->void:
	if hero_walk_regions.size()!=20 or hero_jump_regions.size()!=20:
		draco(foot,h);return
	var plan:=Pose.cycle_plan(hero_gait,hero_presence if mode=="catch" else 1.0)
	if mode=="runner":
		if runner_windup>0: plan=Pose.pair_plan(0,5,1-runner_windup/.065)
		elif player_y<405 or vy<0:
			var lift:=smoothstep(0,42,405-player_y)
			plan=Pose.pair_plan(5,6,minf(lift,runner_air/.10) if vy<0 else lift)
		elif runner_land>0: plan=Pose.pair_plan(0,5,runner_land/.16)
	var info:=hero_info(plan.pose,h)
	var target:Vector2=info.size
	for i in range(plan.targets.size()): target+=(hero_info(plan.targets[i],h).size-info.size)*float(plan.weights[i])
	var tex:Texture2D=info.tex
	hero_pose.prepare(info.region,Vector2(tex.get_size()))
	var mesh:=hero_pose.deform(species,growth_stage,plan,info.size,target,h)
	var sc:=size/Vector2(428,470)
	var facing:=signf(hero_turn) if mode=="catch" else 1.0
	var width:=.70+.30*absf(hero_turn) if mode=="catch" else 1.0
	var col:=Color(1,1,1,.52) if flash>0 and not flash_good and int(elapsed*18)%2==0 else Color.WHITE
	draw_set_transform(foot*sc,hero_lean if mode=="catch" else 0.0,sc*Vector2(facing*width,1))
	draw_mesh(mesh,tex,Transform2D(0.0,target,0.0,Vector2(-target.x*.5,-target.y)),col)
	draw_set_transform(Vector2.ZERO,0,sc)

func runner_obstacle(ob:Dictionary)->void:
	var x:float=ob.x;var h:float=ob.height
	var kind:String=ob.get("kind","rock")
	if kind=="gem":
		if not ob.scored: ArenaArt.gem(self,Vector2(x,float(ob.y)+sin(elapsed*5)*3),15,(species+4)%6)
		return
	var base:=Vector2(x,405)
	draw_circle(base+Vector2(0,3),22,Color("#3b262840"))
	if kind=="root":
		var brown:=Color("#674635")
		box(Rect2(x-23,405-h,46,h),brown,Color("#3e2e28"),9)
		for j in range(3): draw_arc(Vector2(x-18+j*18,403-h*.4),h*.45,PI,TAU,15,Color("#bd9967"),2,true)
		draw_line(Vector2(x-21,405-h),Vector2(x+13,405-h+4),Color("#a6b264"),4,true)
	elif kind=="thorn":
		for j in range(3):
			var p:=base+Vector2((j-1)*15,0)
			draw_colored_polygon(PackedVector2Array([p+Vector2(-11,0),p+Vector2(-5,-h*.75),p+Vector2(0,-h),p+Vector2(9,-h*.25),p+Vector2(13,0)]),Color("#4b5a60"))
			draw_line(p+Vector2(-5,-h*.75),p+Vector2(0,-h),Color("#e0a1b8"),3,true)
	else:
		var verts:=PackedVector2Array([base+Vector2(-24,0),base+Vector2(-21,-h*.50),base+Vector2(-8,-h*.90),base+Vector2(12,-h),base+Vector2(24,-h*.46),base+Vector2(21,0)])
		draw_colored_polygon(verts,Color("#505868"))
		draw_colored_polygon(PackedVector2Array([verts[1],verts[2],verts[3],base+Vector2(0,-h*.38)]),Color("#8990a1"))
		draw_line(verts[2],verts[3],Color("#c0c8ce"),2,true)
		ArenaArt.gem(self,base+Vector2(4,-h*.49),minf(10,h*.24),(species+5)%6)

func portrait(p:Vector2,index:int,h:float)->void:
	var r:=portrait_regions[index]
	var sz:=r.size*(h/r.size.y)
	draw_texture_rect_region(PETS,Rect2(p-Vector2(sz.x/2,sz.y/2),sz),r)

func tau_angle(i:int)->float:
	return TAU*i/3+elapsed*.7

func _draw() -> void:
	if size.x<=0 or size.y<=0: return
	draw_set_transform(Vector2.ZERO,0,size/Vector2(428,470))
	var bg_index:int=1 if mode=="catch" else 2 if mode=="runner" else 3 if mode=="rhythm" else 0
	realm_blend.draw(self,Rect2(0,0,428,470),arena_skin if arena_skin>=0 else Games.realm(mode,difficulty))
	draw_rect(Rect2(1,1,426,468),Color("#10182a25"))
	if mode in ["catch","runner"]:
		box(Rect2(8,9,150,35),Color("#1c2b3ade"),Color("#d2b676"),12)
		for i in range(3):
			var p:=Vector2(29+i*31,26)
			star_at(p,10,Color("#f6a4b2") if i<lives else Color("#4e516c"),5)
		if mode=="catch":
			if catch_chain>=2: title_at("Combo ×%d"%catch_chain,Rect2(230,7,188,38),Color("#ffedac"),18)
			for ob in objects:
				var p:=Vector2(ob.x,ob.y)
				for j in range(3):
					draw_circle(p-Vector2(0,13+j*9),5-j,Color(1,.91,.60,.22-float(j)*.05) if not ob.bad else Color(.73,.51,.81,.16))
				if ob.bad:
					for k in range(8): star_at(p+Vector2.from_angle(k*TAU/8)*14,8,Color("#6a5078"),3)
					draw_circle(p,15,Color("#3b345b"))
					draw_line(p-Vector2(7,7),p+Vector2(7,7),Color("#ffb0a3"),3,true)
					draw_line(p+Vector2(7,-7),p-Vector2(7,-7),Color("#ffb0a3"),3,true)
				else: ArenaArt.gem(self,p,18,ob.get("element",species))
			var aura:=Vector2(player_x,player_y)
			draw_arc(aura,43,PI*.1,PI*.9,28,Color("#ffdf9c99"),3,true)
			animated_draco(Vector2(player_x,player_y+24),104)
			box(Rect2(8,436,412,28),Color("#142334d9"),Color.TRANSPARENT,8)
			title_at("Arraste o Felidraco · apanhe os cristais",Rect2(8,437,412,25),Color.WHITE,13)
		else:
			# Ground moves at exactly the speed of the obstacles. The illustrated
			# forest stays behind the running lane, preserving the horizon.
			for i in range(11):
				var x:=fposmod(i*48-runner_scroll,528.0)-42
				draw_line(Vector2(x,410+i%3*7),Vector2(x+16,408+i%3*7),Color("#936d4688"),3,true)
			for ob in objects: runner_obstacle(ob)
			var altitude:=405-player_y
			var shadow:=maxf(.30,1-altitude/180)
			draw_set_transform(Vector2(90,405)*(size/Vector2(428,470)),0,Vector2(1,.22)*(size/Vector2(428,470)))
			draw_circle(Vector2.ZERO,39*shadow,Color("#1f201b50"))
			draw_set_transform(Vector2.ZERO,0,size/Vector2(428,470))
			animated_draco(Vector2(90,player_y),99)
			if runner_notice_left>0: title_at(runner_notice,Rect2(163,8,250,38),Color("#ffebaa"),17)
			box(Rect2(8,436,412,28),Color("#172331e8"),Color.TRANSPARENT,8)
			title_at("Toque para saltar · alcance os cristais no ar",Rect2(8,437,412,25),Color.WHITE,13)
	elif mode=="memory":
		box(Rect2(8,7,412,40),Color("#132a36e8"),Color("#b6a46a"),11)
		title_at("%d / 6 pares de Felidracos"%(found.size()/2),Rect2(9,8,410,38),Color("#ffe8a1"),21)
		for i in range(cards.size()):
			var r:=card_rect(i)
			var angle:=card_flip[i] if i<card_flip.size() else 0.0
			var shown:=angle>.5
			var width:=maxf(.055,absf(cos(angle*PI)))
			r=Rect2(r.get_center()-Vector2(r.size.x*width,r.size.y)*.5,Vector2(r.size.x*width,r.size.y))
			var cc:=Color(DATA.SPECIES[cards[i]].color)
			box(r,cc.darkened(.70) if shown else Color("#193d43"),cc if shown else Color("#b99b69"),11)
			if width>.45:
				if shown:
					var face_h:=minf(67,r.size.x*.72)
					portrait(r.get_center()-Vector2(0,9),cards[i],face_h)
					title_at(DATA.SPECIES[cards[i]].element,Rect2(r.position+Vector2(0,r.size.y-26),Vector2(r.size.x,23)),Color.WHITE,13)
				else:
					Props.prop(self,r.grow(-3),Props.CARD)
			if i in found and width>.8: star_at(r.position+Vector2(11,11),7,Color("#ffd77f"),4)
	elif mode=="rhythm":
		box(Rect2(12,11,404,73),Color("#211e4be9"),Color("#bfa16b"),12)
		title_at("Observe a sequência" if playing_sequence else "Sua vez! %d/%d"%[melody_pos,melody.size()],Rect2(12,12,404,37),Color("#ffebaf"),23)
		for i in range(melody.size()):
			draw_circle(Vector2(214+(i-(melody.size()-1)/2.0)*20,64),6,Color(DATA.SPECIES[(species+melody[i])%6].color) if i<melody_pos else Color("#9285b0"))
		for i in range(4):
			var r:=pad_rect(i)
			var lit:=selected_note==i
			var idx:=(species+i)%6
			var col:=Color(DATA.SPECIES[idx].color)
			var c:=r.get_center()-Vector2(0,9)
			box(r,Color("#33284fda") if not lit else col.darkened(.20),col.lightened(.25),19)
			Props.prop(self,Rect2(c-Vector2.ONE*47,Vector2.ONE*94),Props.MEDALLION,Color.WHITE if lit else Color(.78,.82,.94))
			draw_circle(c,38,Color(col.r,col.g,col.b,.12 if not lit else .34))
			ArenaArt.gem(self,c,30 if not lit else 37,idx,3 if lit else 0)
			if lit: draw_arc(c,46,0,TAU,60,Color("#ffedb7"),3,true)
			title_at(DATA.SPECIES[idx].element,Rect2(r.position+Vector2(0,98),Vector2(r.size.x,25)),Color.WHITE,15)
		box(Rect2(14,412,400,48),Color("#211b41e4"),Color("#ab9374"),12)
		title_at("Repita as luzes na mesma ordem",Rect2(14,414,400,40),Color("#fff0cc"),16)
	for particle in classic_sparks:
		var c:Color=particle.c;c.a=clampf(particle.life*3,0,1)
		star_at(particle.pos,2+particle.life*5,c,4)
	if flash>0: draw_rect(Rect2(2,2,424,466),Color(.75,1,.7,flash*.23) if flash_good else Color(1,.3,.35,flash*.35),false,4)
	draw_set_transform(Vector2.ZERO)
