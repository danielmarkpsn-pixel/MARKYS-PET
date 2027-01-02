extends Control
class_name MagicArt

# Original procedural creature art with optional illustrated room atlas.
var species := 0
var room := 0
const GardenVisual=preload("res://scripts/garden_visual.gd")
var garden_plots:Array=[]
var garden_stamp:=0.0
var mode := "pet"
var cracks := 0
var birth_elapsed:=0.0
const Birth=preload("res://scripts/draco_birth_motion.gd")
const Pointer=preload("res://scripts/touch_pointer.gd")
var touch_pointer:=Pointer.new()
var sleeping := false
var sad := false
var stage := 0
var growth_fraction := 0.0
var reaction := ""
var reaction_until := 0.0
var reaction_is_face:=false
var reaction_start := 0.0
var effect := ""
var reveal_until := 0.0
var warm_until := 0.0
var mood := "happy"
var cosmetic_style := "none"
var stock_key:=""
var room_decor:="classic"
var day_phase:="day"
const StockIcon=preload("res://scripts/supply_icon.gd")
const ITEMS_ATLAS := preload("res://assets/items.webp")
const ITEM_INDEX := {"ball":0,"fruit":1,"banquet":1,"soap":2,"potion":3,"feather":4,"magic":5}
const FRUIT_BITES := preload("res://assets/fruit_bites.webp")
const MEAL_FOOD_1:=preload("res://assets/meal_food_1.webp")
const MEAL_FOOD_2:=preload("res://assets/meal_food_2.webp")
const Meal=preload("res://scripts/draco_meal.gd")
const CareMotion=preload("res://scripts/draco_care_motion.gd")
const RoomPhysics=preload("res://scripts/room_physics.gd")
const BallPlay=preload("res://scripts/draco_ball_play.gd")
const KickData=preload("res://scripts/kick_pose_data.gd")
const KickMotion=preload("res://scripts/kick_pose_motion.gd")
const ROOM_BALLS=preload("res://assets/room_balls_61.webp")
const BALL_REGIONS:=[Rect2(43,29,433,434),Rect2(543,31,434,432),Rect2(1045,30,446,435),Rect2(44,527,430,441),Rect2(552,523,433,442),Rect2(1084,580,388,310)]
var kick_motion:RefCounted
var kick_textures:Dictionary={}
var kick_texture_order:Array[String]=[]

const BathMotion=preload("res://scripts/bath_choreography.gd")
const CARE_SERVINGS=preload("res://assets/care_servings.webp")
const BIRTH_CRACKS=preload("res://assets/birth_cracks.webp")
const PANTRY=preload("res://assets/pantry.webp")
const BATH_PROPS=preload("res://assets/bath_props.webp")
# Pantry cabinet beside the Felidraco in the kitchen; the middle shelf is
# where the served item rests before it travels to the mouth.
const PANTRY_RECT:=Rect2(302,148,118,186)
const PANTRY_SHELF:=Vector2(361,246)
# Shower fixture mounted over the tub; the head rains on the Felidraco inside.
const SHOWER_RECT:=Rect2(14,34,142,142)
const SHOWER_HEAD:=Vector2(112,88)
const Mouth=preload("res://scripts/draco_mouth_motion.gd")

const Supplies=preload("res://scripts/care_catalog.gd")
var atlas: Texture2D
var pet_atlas: Texture2D
var egg_atlas: Texture2D
static var cached_eggs: Texture2D
static var egg_regions: Array[Rect2] = []
static var cached_pets: Texture2D
static var pet_regions: Array[Rect2] = []
var breath := 0.0
var t := 0.0
var small := false
var redraw_time := 0.0
var circle_points := PackedVector2Array()
var styles := {}
const INK := Color("#354152")
const GOLD := Color("#ffdcad")
const DATA = preload("res://scripts/pet_state.gd")
const Personality=preload("res://scripts/draco_personality.gd")
var trust:=0.0
const BOLD = preload("res://fonts/Nunito_700Bold.ttf")
const ATLAS_PATH := "res://assets/rooms.webp"
var speech_text:=""
var reduce_motion:=false
var show_speech_bubble:=true
var show_first_touch:=false
var speech_until:=0.0
func say(message:String,seconds:=4.8)->void:
	speech_text=message
	speech_until=t+seconds
	queue_redraw()
func draw_speech()->void:
	if not is_instance_valid(world) or speech_text.is_empty() or t>=speech_until:return
	var hp:Vector2=world.head_pos()
	var lines:=PackedStringArray()
	var row:=""
	for word in speech_text.split(" "):
		var next:=word if row.is_empty() else row+" "+word
		if BOLD.get_string_size(next,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x>203 and not row.is_empty():
			lines.append(row);row=word
		else:row=next
	if not row.is_empty():lines.append(row)
	var width:=0.0
	for ln in lines:width=maxf(width,BOLD.get_string_size(ln,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x)
	var wh:=Vector2(width+28,lines.size()*20+18)
	var pos:=Vector2(clampf(hp.x-wh.x*.5,8,432-wh.x),maxf(8,hp.y-world.head_radii().y-wh.y-13))
	var tail:=Vector2(clampf(hp.x,pos.x+17,pos.x+wh.x-17),pos.y+wh.y)
	poly([tail+Vector2(-8,-3),tail+Vector2(8,-3),tail+Vector2(0,12)],Color("#fff0d6"),Color("#b18d65"),1.4)
	rounded(Rect2(pos,wh),Color("#fff0d6"),Color("#b18d65"),13,2)
	for i in range(lines.size()):draw_string(BOLD,pos+Vector2(14,20+i*20),lines[i],HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("#49334c"))
const PET_ATLAS_PATH := "res://assets/pets.webp"
const EGG_ATLAS_PATH := "res://assets/eggs.webp"
const WorldScript=preload("res://scripts/pet_world.gd")
const RoomObjects=preload("res://scripts/room_interaction.gd")
const Motion=preload("res://scripts/draco_motion.gd")
const MotionFrames=preload("res://scripts/draco_motion_frames.gd")
const LifeMotion=preload("res://scripts/draco_life_motion.gd")
const PoseMotion=preload("res://scripts/draco_pose_motion.gd")
var pose_motion:PoseMotion
var life:LifeMotion
var pose_ready:=false
var smooth_bob:=0.0
var smooth_spin:=0.0
var smooth_shape:=Vector2.ONE
const WALK_ATLAS_PATH := "res://assets/walk.webp"
const SLEEP_ATLAS_PATH := "res://assets/sleep.webp"
static var walk_atlas: Texture2D
static var walk_regions: Array[Rect2]=[]
# A small lazy cache: icons and portraits do not load the movement atlases.
const WALK_NAMES:=[ "flamy","aqualy","leafy","sky","lumy","shadow" ]
const JUMP_NAMES:=[ "fire_water","nature_air","light_shadow" ]
static var motion_cache:Dictionary={}
static var motion_cache_order:Array[String]=[]
var walk_cycle_tex:Texture2D
var walk_cycle_regions:Array[Rect2]=[]
var jump_cycle_tex:Texture2D
var jump_cycle_regions:Array[Rect2]=[]
var motion_species:=-1
static var sleep_atlas: Texture2D
static var sleep_regions: Array[Rect2]=[]
static var emotion_atlas: Texture2D
static var emotion_regions: Array[Rect2]=[]
static var guardian_atlas: Texture2D
static var guardian_regions: Array[Rect2]=[]
static var realm_atlas: Texture2D
static var growth_atlas: Texture2D
static var growth_regions: Array[Rect2]=[]
static var balance_adult:Texture2D
static var balance_adult_regions:Array[Rect2]=[]
static var growth_rest:Texture2D
static var growth_rest_regions:Array[Rect2]=[]
static var growth_angry:Texture2D
static var growth_angry_regions:Array[Rect2]=[]
static var growth_dizzy:Texture2D
static var growth_dizzy_regions:Array[Rect2]=[]
static var baby_dizzy:Texture2D
static var baby_dizzy_regions:Array[Rect2]=[]
var world
var hunger := 80.0
var hygiene := 85.0
var energy := 85.0
var health := 100.0
var magic_power := 40.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(ATLAS_PATH): atlas=load(ATLAS_PATH)
	if ResourceLoader.exists(PET_ATLAS_PATH):
		if cached_pets==null:
			cached_pets=load(PET_ATLAS_PATH)
			var img:=cached_pets.get_image()
			var tile:=Vector2i(img.get_width()/3,img.get_height()/2)
			for i in range(6):
				var cell:=Rect2i(Vector2i(i%3,i/3)*tile,tile)
				var region:=img.get_region(cell).get_used_rect()
				if region.size.x<2 or region.size.y<2: region=Rect2i(Vector2i.ZERO,tile)
				pet_regions.append(Rect2(cell.position+region.position,region.size))
		pet_atlas=cached_pets
	if ResourceLoader.exists(EGG_ATLAS_PATH):
		if cached_eggs==null:
			cached_eggs=load(EGG_ATLAS_PATH)
			var img:=cached_eggs.get_image()
			var tile:=Vector2i(img.get_width()/3,img.get_height()/2)
			for i in range(6):
				var cell:=Rect2i(Vector2i(i%3,i/3)*tile,tile)
				var region:=img.get_region(cell).get_used_rect()
				if region.size.x<2 or region.size.y<2: region=Rect2i(Vector2i.ZERO,tile)
				egg_regions.append(Rect2(cell.position+region.position,region.size))
		egg_atlas=cached_eggs
	if ResourceLoader.exists(WALK_ATLAS_PATH) and walk_atlas==null:
		walk_atlas=load(WALK_ATLAS_PATH)
		walk_regions=split_atlas(walk_atlas,3,4)

	if ResourceLoader.exists(SLEEP_ATLAS_PATH) and sleep_atlas==null:
		sleep_atlas=load(SLEEP_ATLAS_PATH)
		sleep_regions=split_atlas(sleep_atlas,3,2)
	if ResourceLoader.exists("res://assets/emotions.webp") and emotion_atlas==null:
		emotion_atlas=load("res://assets/emotions.webp")
		emotion_regions=split_atlas(emotion_atlas,3,6)
	if ResourceLoader.exists("res://assets/guardians.webp") and guardian_atlas==null:
		guardian_atlas=load("res://assets/guardians.webp")
		guardian_regions=split_atlas(guardian_atlas,3,2)
	if ResourceLoader.exists("res://assets/realm.webp") and realm_atlas==null:
		realm_atlas=load("res://assets/realm.webp")
	if ResourceLoader.exists("res://assets/growth.webp") and growth_atlas==null:
		growth_atlas=load("res://assets/growth.webp")
		growth_regions=split_atlas(growth_atlas,3,6)
	if balance_adult==null:
		balance_adult=load("res://assets/balance_adult.webp")
		balance_adult_regions=split_atlas(balance_adult,3,6)
	if growth_rest==null:
		growth_rest=load("res://assets/balance_growth_rest.webp")
		growth_rest_regions=split_atlas(growth_rest,3,6)
	if growth_angry==null:
		growth_angry=load("res://assets/balance_growth_angry.webp")
		growth_angry_regions=split_atlas(growth_angry,3,6)
	if growth_dizzy==null:
		growth_dizzy=load("res://assets/balance_growth_dizzy.webp")
		growth_dizzy_regions=split_atlas(growth_dizzy,3,6)
	if baby_dizzy==null:
		baby_dizzy=load("res://assets/balance_baby_dizzy.webp")
		baby_dizzy_regions=split_atlas(baby_dizzy,3,2)
	for i in range(48):
		var angle:=TAU*i/48.0
		circle_points.append(Vector2(cos(angle),sin(angle)))

func split_atlas(tex: Texture2D, cols: int, rows: int) -> Array[Rect2]:
	var regions: Array[Rect2]=[]
	var img:=tex.get_image()
	var tile:=Vector2i(img.get_width()/cols,img.get_height()/rows)
	for i in range(cols*rows):
		var cell:=Rect2i(Vector2i(i%cols,i/cols)*tile,tile)
		var region:=img.get_region(cell).get_used_rect()
		if region.size.x<2 or region.size.y<2: region=Rect2i(Vector2i.ZERO,tile)
		regions.append(Rect2(cell.position+region.position,region.size))
	return regions

func get_motion_atlas(path:String)->Dictionary:
	if motion_cache.has(path):
		motion_cache_order.erase(path)
		motion_cache_order.append(path)
		return motion_cache[path]
	if not ResourceLoader.exists(path): return {}
	var tex:Texture2D=load(path)
	var regions:=MotionFrames.for_path(path)
	if regions.size()!=20: return {}
	var entry:Dictionary={"tex":tex,"regions":regions}
	motion_cache[path]=entry
	motion_cache_order.append(path)
	while motion_cache_order.size()>4:
		motion_cache.erase(motion_cache_order.pop_front())
	return entry

func load_movement()->void:
	if motion_species==species: return
	motion_species=species
	walk_cycle_tex=null
	jump_cycle_tex=null
	walk_cycle_regions.clear()
	jump_cycle_regions.clear()
	var walk:=get_motion_atlas("res://assets/motion_walk_"+WALK_NAMES[species]+".webp")
	if not walk.is_empty():
		walk_cycle_tex=walk.tex
		walk_cycle_regions.assign(walk.regions)
	var jump:=get_motion_atlas("res://assets/motion_jump_"+JUMP_NAMES[species/2]+".webp")
	if not jump.is_empty():
		jump_cycle_tex=jump.tex
		jump_cycle_regions.assign(jump.regions)

func motion_metrics()->Vector2:
	var h:=Motion.height(stage)
	var form:=form_sprite()
	var reg:Rect2=form.region
	var widest:=h*reg.size.x/maxf(1,reg.size.y)
	if walk_cycle_regions.size()==20:
		for i in range(4):
			reg=walk_cycle_regions[stage*4+i]
			widest=maxf(widest,h*reg.size.x/maxf(1,reg.size.y))
	return Vector2(minf(308.0,widest*growth_scale()*1.07),h*growth_scale())

func sync_movement_metrics()->void:
	if is_instance_valid(world):
		load_movement()
		var metrics:=motion_metrics()
		world.set_body_metrics(metrics.x,metrics.y)
		var strike:=kick_pose(3,false)
		world.kick_stance=clampf(float(strike.size.x)*growth_scale()*.44+RoomPhysics.RADIUS*.78,50.0,112.0)

func form_sprite() -> Dictionary:
	if stage>=4 and guardian_atlas!=null and guardian_regions.size()==6:
		return {"tex":guardian_atlas,"region":guardian_regions[species]}
	if stage in [0,2,3] and growth_atlas!=null and growth_regions.size()==18:
		var offset:=0 if stage==0 else 6 if stage==2 else 12
		return {"tex":growth_atlas,"region":growth_regions[species+offset]}
	return {"tex":pet_atlas,"region":pet_regions[species]}

func growth_scale() -> float:
	return .76+clampi(stage,0,4)*.11+clampf(growth_fraction,0,1)*.035

func enable_world() -> void:
	if is_instance_valid(world): return
	world=WorldScript.new()
	world.room=room
	world.species=species
	world.temperament_stage=stage
	world.bond=trust
	world.scale=size/Vector2(440,400)
	add_child(world)
	load_movement()
	sync_movement_metrics()
	mouse_filter=Control.MOUSE_FILTER_STOP

func reset_touch()->void:
	touch_pointer.reset()

func _gui_input(event:InputEvent)->void:
	if not is_instance_valid(world): return
	if event is InputEventScreenTouch and event.pressed and touch_pointer.finger!=-1 and event.index!=touch_pointer.finger:
		world.extra_tap(event.position*Vector2(440,400)/size)
		accept_event();return
	var ev:=touch_pointer.read(event,size,Vector2(440,400))
	if ev.is_empty(): return
	match ev.phase:
		"down": world.pointer_down(ev.position)
		"move": world.pointer_move(ev.position)
		"up": world.pointer_up(ev.position)
		"cancel":
			world.suspend_interaction()
			world.resume_interaction()
			reset_touch()
	accept_event()

func _process(delta: float) -> void:
	t += delta
	update_footsteps(delta)
	breath = sin(t*float(Personality.profile(species).breath))*(.008 if stage==4 else .012)
	if is_instance_valid(world) or mode in ["care_portrait","birth","newborn"]:
		advance_life(delta)
	redraw_time += delta
	if redraw_time >= (1.0/60.0 if is_instance_valid(world) else 1.0/30.0):
		redraw_time=0.0
		queue_redraw()

func oval(p: Vector2, r: Vector2, color: Color, border: Color = Color.TRANSPARENT, width := 2.5) -> void:
	if r.x<=.005 or r.y<=.005:return
	var pts := PackedVector2Array()
	for point in circle_points:
		pts.append(p + point*r)
	draw_colored_polygon(pts, color)
	if border.a > 0:
		pts.append(pts[0])
		draw_polyline(pts, border, width, true)

func poly(points: Array, color: Color, edge: Color = Color.TRANSPARENT, width := 3.0) -> void:
	var p := PackedVector2Array(points)
	draw_colored_polygon(p,color)
	if edge.a > 0:
		p.append(p[0])
		draw_polyline(p,edge,width,true)

func rounded(rect: Rect2, fill: Color, border: Color = Color.TRANSPARENT, radius := 15, w := 2) -> void:
	var key: String = str(fill)+str(border)+str(radius)+str(w)
	if not styles.has(key):
		var sb := StyleBoxFlat.new()
		sb.bg_color = fill
		sb.set_corner_radius_all(radius)
		sb.border_color = border
		sb.set_border_width_all(w if border.a > 0 else 0)
		styles[key]=sb
	draw_style_box(styles[key],rect)

func star(p: Vector2, radius: float, color: Color, points := 4) -> void:
	var a := []
	for i in range(points*2):
		var theta := -PI/2.0 + i*PI/points
		a.append(p+Vector2(cos(theta),sin(theta))*radius*(1.0 if i%2==0 else 0.28))
	poly(a,color)

func line(a: Vector2,b: Vector2,c: Color,w:=2.0) -> void:
	draw_line(a,b,c,w,true)

func gradient_rect(rect: Rect2, a: Color, b: Color) -> void:
	for i in range(36):
		var u := float(i)/35.0
		draw_rect(Rect2(rect.position.x,rect.position.y+rect.size.y*i/36.0,rect.size.x,rect.size.y/36.0+1),a.lerp(b,u))

func react(kind: String, message: String, face_duration:=0.0) -> void:
	effect=kind
	reaction=message
	reaction_start=t
	reaction_is_face=face_duration>0.0
	reaction_until=t+(face_duration if reaction_is_face else 2.1)

func heart(p: Vector2, radius: float, color: Color) -> void:
	var points: Array = []
	for i in range(36):
		var a := TAU*i/36.0
		points.append(p+Vector2(16*pow(sin(a),3),-(13*cos(a)-5*cos(2*a)-2*cos(3*a)-cos(4*a)))*radius/16)
	poly(points,color)

func sigil(p: Vector2, radius: float, color: Color) -> void:
	match species:
		0: poly([p+Vector2(0,-radius),p+Vector2(radius*.55,-radius*.2),p+Vector2(radius*.85,radius*.5),p+Vector2(0,radius),p+Vector2(-radius*.85,radius*.5),p+Vector2(-radius*.42,-radius*.2),p+Vector2(-radius*.15,radius*.3)],color)
		1:
			poly([p+Vector2(0,-radius),p+Vector2(radius*.8,radius*.25),p+Vector2(radius*.55,radius*.79),p+Vector2(0,radius),p+Vector2(-radius*.55,radius*.79),p+Vector2(-radius*.8,radius*.25)],color)
		2:
			oval(p,Vector2(radius*.62,radius),color)
			line(p+Vector2(-radius*.35,radius*.75),p+Vector2(radius*.35,-radius*.75),color.darkened(.3),2.5)
		3:
			for i in range(3):
				draw_arc(p+Vector2(0,i*radius*.5-radius*.5),radius*.7,PI*1.05,TAU*.98,22,color,2.5,true)
		4: star(p,radius,color,5)
		5:
			oval(p,Vector2(radius,radius),color)
			oval(p+Vector2(radius*.43,-radius*.35),Vector2(radius*.84,radius*.84),Color(DATA.SPECIES[species].color))

func elemental_trace(center:Vector2, progress:float, intensity:float=1.0)->void:
	var u:=clampf(progress,0,1)
	var a:=sin(PI*u)*intensity
	var light:=Color(DATA.SPECIES[species].light)
	light.a=a
	for i in range(5):
		var phase:=u*TAU+i*1.25
		var p:=center+Vector2(cos(phase)*44,sin(phase)*28-u*36)
		match species:
			0:
				p=center+Vector2((i-2)*14+sin(phase)*7,-u*64-i*7)
				star(p,3.0+i%2,Color(1,.66,.24,a),4)
			1:
				oval(p,Vector2(5+i,5+i),Color(.4,.83,1,a*.25),Color(.68,.94,1,a),1.5)
				oval(p-Vector2(2,2),Vector2(1.8,1.8),Color(1,1,1,a))
			2:
				var q:=p+Vector2(i*3,u*20)
				oval(q,Vector2(4,8),Color(.65,.89,.38,a))
				line(q-Vector2(2,-3),q+Vector2(2,-4),Color(.91,1,.58,a),1)
			3:
				p=center+Vector2(-55+u*105,i*10-30+sin(phase)*8)
				draw_arc(p,9+i*2,PI*.1,PI*.9,15,Color(.78,.94,1,a*.8),1.7,true)
			4:
				star(p,4+2*sin(phase),Color(1,.92,.53,a),4)
			5:
				if i==0:
					var moon:=center+Vector2(35,-24-u*33)
					draw_arc(moon,13,PI*.22,PI*1.78,24,Color(.83,.74,1,a),3,true)
				else: star(p,2.5,Color(.73,.64,1,a*.7),4)

func effects() -> void:
	var progress:=clampf((t-reaction_start)/2.1,0,1)
	var fade:=sin(PI*progress)
	var center:=Vector2(220,232)
	if is_instance_valid(world): center=world.visual_feet()-Vector2(0,95*growth_scale())
	if effect=="magic":
		elemental_trace(center,progress)
		return
	for i in range(5):
		var phase:=progress*TAU+i*1.26
		var p:=center+Vector2((i-2)*19+sin(phase)*7,-progress*48-i*5)
		match effect:
			"bath":
				p=center+Vector2(cos(phase)*(35+i*4),sin(phase)*35-progress*28)
				oval(p,Vector2(6+i,6+i),Color(.82,.97,1,fade*.30),Color(.95,1,1,fade),1.3)
			"cuddle","play","tickle":
				heart(p,5+i%2,Color(1,.56,.69,fade))
			"health":
				var r:=4.0
				line(p-Vector2(r,0),p+Vector2(r,0),Color(.65,1,.8,fade),2)
				line(p-Vector2(0,r),p+Vector2(0,r),Color(.65,1,.8,fade),2)
			"food":
				if progress<.75:
					p=center+Vector2((i-2)*8+sin(phase)*8,progress*20-i*2)
					oval(p,Vector2(2.5,2.2),Color(1,.71,.44,fade))
			_: pass

func ambient() -> void:
	var color:=Color(DATA.SPECIES[species].light)
	for i in range(13):
		var p:=Vector2(17+(i*73)%410,29+(i*47)%337+sin(t*.8+i)*14)
		color.a=0.15+0.35*pow((sin(t*1.5+i)+1.0)/2.0,3)
		star(p,2.3+(i%3)*.9,color)

func room_ambience()->void:
	if day_phase=="night": draw_rect(Rect2(0,0,440,400),Color(.10,.14,.34,.25))
	elif day_phase=="sunset": draw_rect(Rect2(0,0,440,400),Color(.65,.31,.12,.13))
	match room_decor:
		"fireflies":
			for i in range(18):
				var p:=Vector2(18+(i*89)%403+sin(t*1.4+i)*8,23+(i*61)%340+cos(t*.9+i)*13)
				var a:=.35+.3*sin(t*1.7+i)
				draw_circle(p,9,Color(1,.82,.32,a*.16))
				star(p,3.5,Color(1,.89,.45,a+.3),4)
		"moonlight":
			draw_rect(Rect2(0,0,440,400),Color(.21,.18,.52,.19))
			for i in range(15):
				var p:=Vector2(23+(i*67)%401,14+(i*43)%210)
				star(p,2.9+sin(t*1.5+i),Color(.77,.73,1,.75),4)
		"bloom":
			for i in range(14):
				var p:=Vector2(18+(i*71)%403+sin(t+i)*11,fposmod(i*59+t*11,390.0))
				oval(p,Vector2(4,7),Color(.96,.59,.74,.65))
				oval(p+Vector2(4,-3),Vector2(3,5),Color(1,.79,.84,.7))

func room_occluder(vertices:Array)->void:
	if atlas==null: return
	var tile:=Vector2(atlas.get_size())/Vector2(3,2)
	var part:=Rect2(Vector2(room%3,room/3)*tile+Vector2.ONE*2,tile-Vector2.ONE*4)
	var pts:=PackedVector2Array()
	var uv:=PackedVector2Array()
	for v in vertices:
		var q:Vector2=v
		pts.append(q)
		uv.append((part.position+part.size*q/Vector2(440,400))/Vector2(atlas.get_size()))
	draw_polygon(pts,PackedColorArray([Color.WHITE]),uv,atlas)

func draw_pantry()->void:
	# Illustrated pantry beside the Felidraco. Doors crossfade closed ->
	# half -> open; warm light spills out as they part. The served item
	# rests on the middle shelf and travels from there to the mouth.
	var open_u:float=world.pantry_open if is_instance_valid(world) else 0.0
	if open_u>.02:
		var glow:=Color(1,.82,.48,.16*open_u)
		oval(PANTRY_RECT.get_center()+Vector2(-14,6),Vector2(86,104),glow)
	var frame:=open_u*2.0
	var lower:=clampi(floori(frame),0,1)
	var blend:=clampf(frame-float(lower),0,1)
	for step in range(2):
		var idx:=lower+step
		var alpha:=1.0-blend if step==0 else blend
		if alpha<=.01: continue
		var region:=Rect2(Vector2(idx*512,0),Vector2(512,800))
		draw_texture_rect_region(PANTRY,PANTRY_RECT,region,Color(1,1,1,alpha))

func bath_prop(index:int,rect:Rect2,tint:Color=Color.WHITE)->void:
	var region:=Rect2(Vector2(index*512,0),Vector2(512,512))
	draw_texture_rect_region(BATH_PROPS,rect,region,tint)

func draw_shower_fixture()->void:
	# Brass-and-crystal shower mounted over the tub, always part of the
	# room; the water only runs while the Felidraco is inside being rinsed.
	bath_prop(0,SHOWER_RECT)

func draw_bath_splash()->void:
	if not is_instance_valid(world): return
	if world.splash_t>=0.0 and world.splash_t<.80:
		var u:float=world.splash_t/.80
		var grow:float=(.55+.75*smoothstep(0.0,.45,u))*lerpf(.72,1.0,world.splash_strength)
		var rect:=Rect2(Vector2(128,202)-Vector2(78,50)*grow,Vector2(156,100)*grow)
		bath_prop(1,rect,Color(1,1,1,.95*world.splash_strength*(1.0-smoothstep(.45,1.0,u))))
		# Rings stay on the water plane rather than following the creature.
		for i in range(3):
			var ring:=clampf(u-float(i)*.13,0,1)
			if ring<=0:continue
			var points:=PackedVector2Array()
			for j in range(41):
				var a:=float(j)*TAU/40.0
				points.append(Vector2(128,175)+Vector2(cos(a),sin(a)*.27)*(10+ring*72))
			draw_polyline(points,Color(.76,.98,1,.75*(1-ring)*world.splash_strength),1.8,true)
	if world.shake_t>=0.0:
		# Droplets fly off the coat in bursts while he shakes dry.
		var u:=clampf(world.shake_t/BathMotion.DRY_DURATION,0,1)
		var env:=sin(PI*u)
		var feet:Vector2=world.visual_feet()
		var center:=feet-Vector2(0,world.body_height*.52*world.visual_scale())
		var burst:=fposmod(world.shake_t*2.6,1.0)
		var size:=lerpf(120.0,215.0,burst)
		bath_prop(3,Rect2(center-Vector2(size,size)*.5,Vector2(size,size)),
			Color(1,1,1,.75*env*(1.0-burst*.55)))
		for i in range(14):
			var a:float=float(i)*TAU/14.0+world.shake_t*3.0
			var dist:=lerpf(38.0,105.0,burst)*(0.75+0.25*sin(float(i)*2.7))
			var drop:=center+Vector2(cos(a),sin(a)*.82)*dist+Vector2(0,burst*burst*36.0)
			oval(drop,Vector2(2.6,4.2),Color(.62,.90,1,.80*env*(1.0-burst)))

func draw_room_activity(foreground:bool)->void:
	var scene:Dictionary=world.scene_state
	var pulses:Dictionary=world.scene_pulses
	if foreground:
		# The actual painted furniture is composited in front of the Felidraco
		# when it overlaps that surface. It is no longer a single flat image.
		if room==0 and world.rest_progress>.58:
			room_occluder([Vector2(36,194),Vector2(76,198),Vector2(154,198),Vector2(219,192),Vector2(225,226),Vector2(38,238)])
		if room==2 and world.bath_rim_in_front():
			room_occluder([Vector2(24,177),Vector2(53,190),Vector2(103,195),Vector2(154,192),Vector2(197,178),Vector2(218,168),Vector2(211,204),Vector2(195,226),Vector2(153,240),Vector2(59,240),Vector2(30,221)])
		if room==3:
			room_occluder([Vector2(0,318),Vector2(18,328),Vector2(40,348),Vector2(57,373),Vector2(81,400),Vector2(0,400)])
			room_occluder([Vector2(440,314),Vector2(421,329),Vector2(405,350),Vector2(387,378),Vector2(370,400),Vector2(440,400)])
		# Counter/lip touches show depth. The water ripples originate at
		# actual tiles, and the character can pass in front of the furniture.
		if room==2: draw_bath_splash()

		if room==3 and not reduce_motion and float(pulses.get("flowers",0))>0.0:
			for i in range(10):
				var u:=1.0-float(pulses.flowers)/2.2
				var q:=Vector2(47,136)+Vector2(cos(i*1.7)*u*83,-20-u*66+sin(i)*25)
				star(q,2.8,Color(1,.82,.54,.8*(1-u)),4)
		return
	if room==0:
		if bool(scene.get("lamp",true)):
			var p:=RoomObjects.point(room,"lamp")
			for i in range(6): draw_circle(p,18+i*10,Color(1,.74,.36,.022))
		else: draw_rect(Rect2(0,0,440,400),Color(.08,.13,.25,.22))
		if bool(scene.get("window",false)) and not reduce_motion:
			for i in range(7):
				var q:=Vector2(210+fposmod(t*19+i*32,165),75+i*17)
				draw_line(q,q+Vector2(14,-4),Color(.9,.96,1,.24),1.2,true)
	elif room==1:
		draw_pantry()
		if bool(scene.get("hearth",true)):
			var p:=RoomObjects.point(room,"hearth")
			for i in range(4):
				var v:=.5 if reduce_motion else sin(t*4+i*2)*.5+.5
				draw_circle(p+Vector2(i*10-15,4),17+v*12,Color(1,.47,.12,.035+v*.02))
		var pulse:=float(pulses.get("cauldron",0))/2.2
		for i in range(0 if reduce_motion else 7):
			var u:=fposmod(t*.48+i*.17,1.0)
			var q:=Vector2(48+sin(t*1.4+i)*11,137-u*63)
			draw_circle(q,4+u*10,Color(.87,.77,1,(.065+.13*pulse)*(1-u)))
			if pulse>.01: star(q,2.4,Color(.93,.78,1,.8*pulse*(1-u)),4)
	elif room==2:
		draw_shower_fixture()
		for i in range(4):
			var u:=fposmod(t*.55+i*.26,1.0)
			var p:=Vector2(123,175)
			var points:=PackedVector2Array()
			for j in range(41):
				var a:=float(j)*TAU/40
				points.append(p+Vector2(cos(a),sin(a)*.26)*(15+u*65))
			draw_polyline(points,Color(.68,.94,1,.38*(1-u)),1.5,true)
		if bool(scene.get("faucet",false)):
			for i in range(11):
				var u:=fposmod(t*1.7+i*.1,1.0)
				var q:=Vector2(400-24*u,162+u*30)
				draw_line(q,q+Vector2(-2,8),Color(.71,.94,1,.75*(1-u*.5)),2,true)
		if float(pulses.get("mirror",0))>0:
			var a:=float(pulses.mirror)/2.2
			draw_line(Vector2(367,91),Vector2(405,58),Color(1,1,.9,.6*a),3,true)
	elif room==3:
		for i in range(GardenVisual.POTS.size()):
			var plot:Dictionary=garden_plots[i] if i<garden_plots.size() else {}
			var anchor:Vector2=GardenVisual.POTS[i]
			GardenVisual.paint(self,anchor,76,plot,garden_stamp)
			if GardenVisual.Garden.phase(plot,garden_stamp)=="thirsty":
				draw_circle(anchor-Vector2(0,66),4,Color("#87dbf4"))
		var strength:=.5+float(pulses.get("fountain",0))/2.2
		for i in range(12):
			var u:=fposmod(t*.95+i*.10,1.0)
			var q:=Vector2(397-9*u+sin(i)*5,112+u*79)
			draw_line(q,q+Vector2(0,8),Color(.74,.95,1,.45*strength*(1-u*.5)),1.8,true)
		for i in range(0 if reduce_motion else 9):
			var q:=Vector2(16+fposmod(t*11+i*51,414),98+sin(t*.65+i)*38)
			star(q,2.0,Color(.98,.89,.43,.38+sin(t*1.7+i)*.2),4)
	elif room==4:
		var p:=RoomObjects.point(room,"arcade")
		for i in range(0 if reduce_motion else 7):
			var q:=Vector2(349+i*8,138+sin(t*2+i)*7)
			star(q,2.2,Color(.86,.83,1,.24+.3*pow(sin(t*2+i),2)),4)
		if not reduce_motion and float(pulses.get("toys",0))>0:
			var q:=RoomObjects.point(room,"toys")
			star(q,7+sin(t*6)*3,Color(1,.91,.58,.8),5)
	# Subtle glint on the selected physical object, fades instead of an overlay button.
	for key in pulses:
		var v:=float(pulses[key])/2.2
		if v<=0: continue
		var p:=RoomObjects.point(room,key)
		star(p+Vector2(0,-19),3.2+4*v,Color(1,.93,.65,.8*v),4)

func _draw() -> void:
	if size.x < 1.0 or size.y < 1.0: return
	var sc := size/Vector2(440,400)
	draw_set_transform(Vector2.ZERO,0,sc)
	if mode=="care_portrait" and pet_atlas!=null and pet_regions.size()==6:
		# Live face, growth silhouette, grime, sleep and cosmetics in a compact
		# portrait; no simulated physics bodies are needed for quick care.
		var portrait_scale:=minf(size.x/240.0,size.y/250.0)
		var pose:=performance_pose()
		var shape:Vector2=pose.scale

		draw_set_transform(size/2.0+Vector2(0,10+float(pose.bob))*portrait_scale,float(pose.tilt),Vector2.ONE*portrait_scale*shape)
		sprite_pet()
		return
	if mode in ["pet_icon","care_portrait"] and pet_atlas!=null and pet_regions.size()==6:
		draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
		var form:=form_sprite()
		var region:Rect2=form.region
		var scl:=minf((size.x-5)/region.size.x,(size.y-5)/region.size.y)
		var target:=region.size*scl
		draw_texture_rect_region(form.tex,Rect2((size-target)/2+Vector2(0,sin(t*2.5)*1.5),target),region)
		return
	if mode in ["egg_icon","pet_icon","care_portrait"]:
		draw_set_transform(size/2.0,0,Vector2.ONE*minf(size.x/170.0,size.y/220.0))
		egg(Vector2.ZERO,0.8,false)
		return
	if mode=="farewell" and realm_atlas!=null:
		draw_texture_rect(realm_atlas,Rect2(0,0,440,400),false)
	elif atlas!=null:
		var cell:=5 if mode in ["egg","birth","newborn"] else clampi(room,0,4)
		var tile:=Vector2(atlas.get_size())/Vector2(3,2)
		var region:=Rect2(Vector2(cell%3, floori(float(cell)/3))*tile+Vector2.ONE*2,tile-Vector2.ONE*4)
		draw_texture_rect_region(atlas,Rect2(0,0,440,400),region)
		# Gentle interactive mood lighting overlays the original illustration.
		if room==0 and (sleeping or (is_instance_valid(world) and world.rest_progress>.01)):
			var rest_u:float=world.rest_progress if is_instance_valid(world) else 1.0
			draw_rect(Rect2(0,0,440,400),Color(0.10,0.13,0.30,0.46*rest_u))
	else:
		scene_background()
	if mode=="pet":
		room_ambience()
		if is_instance_valid(world): draw_room_activity(false)
	ambient()
	if mode in ["egg","birth","newborn"]:
		draw_nest(sc)

	else:
		var pose:=visual_body_pose()
		var bob:float=pose.bob
		var spin:float=pose.spin
		var squash:Vector2=pose.shape
		var scale_factor:float=pose.factor
		var anchor:Vector2=pose.anchor
		var direction:float=pose.direction
		if is_instance_valid(world):
			var feet:Vector2=world.visual_feet()
			# The shadow stays on the floor (or the bed), not the lifted sprite.
			var altitude:=float(world.bath_frame().get("lift",0.0)) if room==2 and world.bath_jump_t>=0.0 else maxf(0,WorldScript.FLOOR_Y-world.actor.position.y)
			var plane_y:float=RoomPhysics.plane(room,world.depth)
			var shadow_y:float=lerpf(plane_y,WorldScript.BED_CONTACT.y,smoothstep(0.0,1.0,world.rest_progress)) if room==0 else lerpf(plane_y,205.0,world.perch_progress) if room==2 else plane_y
			var shadow_alpha:=clampf(1-(altitude+maxf(0,-bob))/250,.17,1)
			for i in range(5):
				oval(Vector2(feet.x,shadow_y),Vector2((60-i*8)*shadow_alpha,13-i*1.5),Color(.04,.10,.13,.073*shadow_alpha))
		if mode=="pet" and is_instance_valid(world):
			if not reduce_motion:draw_footstep_trail()
			if world.prop_kind=="ball" and world.ball_depth>world.depth+.05 and world.drag!="prop":draw_prop(sc)
		draw_set_transform(anchor*sc,spin,sc*scale_factor*squash*Vector2(direction,1))
		if pet_atlas!=null and pet_regions.size()==6: sprite_pet()
		else: creature()
		draw_set_transform(Vector2.ZERO,0,sc)
	if mode=="pet" and is_instance_valid(world):
		draw_room_activity(true)
		if world.prop_kind!="ball" or world.ball_depth<=world.depth+.05 or world.drag=="prop":draw_prop(sc)
		draw_care_effects(sc)
		if world.pressed and world.head_touch and world.drag in ["pet_pending","stroke"] and world.petting_strength>.02:
			# Fine tactile feedback right under the real moving finger;
			# no cloud of generic hearts hiding the face.
			var strength:float=world.petting_strength
			draw_arc(world.pointer,9.0+4.0*strength,0,TAU,30,Color(1,.93,.72,.30*strength),1.3,true)
		if world.rest_progress>.02: draw_sleep_ritual(sc)
		if show_first_touch and not world.pressed and not world.is_airborne():
			# A still arc points to the actual head hit area without covering the face.
			draw_arc(world.head_pos(),33.0,-2.75,-.39,26,Color("#ffe5a6"),2.0,true)
		if show_speech_bubble: draw_speech()
	if mode=="pet" and is_instance_valid(world) and world.gesture_kind!="" and not reduce_motion:
		elemental_trace(world.visual_feet()-Vector2(0,83*growth_scale()),world.gesture_progress(),.75)
	if mode == "pet" and reaction_until > t and not reaction_is_face and not reduce_motion:
		effects()
	if reveal_until>t and not reduce_motion:
		var u:=clampf(1.0-(reveal_until-t)/1.4,0,1)
		for i in range(20):
			var a:=i*TAU/20
			var p:=Vector2(220,230)+Vector2(cos(a),sin(a))*(40+u*175)
			star(p,maxf(2,14*(1-u)),Color(1,.91,.63,1-u),5)
		draw_rect(Rect2(0,0,440,400),Color(1,.94,.75,pow(1-u,4)*.83))

func raw_body_pose()->Dictionary:
	var pose:=performance_pose()
	var bob:float=pose.bob
	var spin:float=pose.tilt
	var squash:Vector2=pose.scale
	if is_instance_valid(world):
		match world.movement_state():
			"drag":
				bob=0
				spin=clampf(world.throw_velocity.x/1900,-.30,.30)
				if world.swing_count>=3: spin+=sin(t*16)*.045
				squash=Vector2(.98,1.025)
			"airborne":
				bob=0
				spin=clampf(world.actor.velocity.x/1500,-.12,.12)-world.visual_facing*clampf(world.actor.velocity.y/2500,-.11,.11)
				var stretch:=clampf(absf(world.actor.velocity.y)/8500.0,0,.025)
				squash=Vector2(1-stretch*.55,1+stretch)
			"land":
				squash=Vector2(1+.018*world.land_pulse,1-.025*world.land_pulse)
				spin=clampf(world.accel_x/14000.0,-.035,.035)
			"crouch":
				squash=Vector2(1.008,.988)
				spin=-.02*world.visual_facing
			"rest":
				bob=0
				spin=0
				squash=Vector2(1.0,1.0+breath*.8)
			"walk":
				spin+=clampf(world.accel_x/10000.0,-.035,.035)
		if world.bath_jump_t>=0.0:
			var frame:Dictionary=world.bath_frame()
			spin=world.facing*.085*sin(TAU*float(frame.air))
			squash=Vector2(1.0+.02*float(frame.compression),1.0-.025*float(frame.compression))
		if world.turn_progress<1.0 and not world.is_airborne() and not world.balance.holds_body():
			spin+=world.turn_to*.038*sin(PI*world.turn_progress)
		squash=squash.clamp(Vector2(.96,.96),Vector2(1.04,1.04))
	return {"bob":bob,"spin":spin,"shape":squash}

func visual_body_pose()->Dictionary:
	var raw:=raw_body_pose()
	var bob:float=smooth_bob if pose_ready else raw.bob
	var spin:float=smooth_spin if pose_ready else raw.spin
	var squash:Vector2=smooth_shape if pose_ready else raw.shape
	var factor:=growth_scale()
	var anchor:=Vector2(220,237+bob)
	var direction:=1.0
	if is_instance_valid(world):
		factor*=world.visual_scale()
		direction=world.visual_facing*world.facing_width()
		anchor=world.visual_feet()-Vector2(0,91*factor*squash.y).rotated(spin)+Vector2(0,bob)
	return {"bob":bob,"spin":spin,"shape":squash,"factor":factor,"anchor":anchor,"direction":direction}

func advance_life(delta:float)->void:
	if life==null: life=LifeMotion.new()
	var look:=Vector2.ZERO
	var care:=""
	var progress:=0.0
	var gesture:=0.0
	var activity:=0.0
	var resting:=sleeping
	var meal:Dictionary={}
	var refusal:=0.0
	var expression:Dictionary={}
	var tracking:=false
	if is_instance_valid(world):
		resting=world.resting
		care=world.care_kind
		meal=world.meal_pose if world.meal_active() else {}
		expression=world.expression_frame() if not world.meal_active() else {}
		if world.watch_ball and world.expression_kind in ["ball_pass","ball_invite"] and not expression.is_empty():
			expression["look_mix"]=0.0
		if world.refusal_left>0: expression=world.refusal_frame()
		progress=world.care_progress()
		gesture=sin(PI*world.gesture_progress()) if world.gesture_kind!="" else 0.0
		activity=clampf(absf(world.actor.velocity.x)/180.0,0,1)
		var target:=Vector2.ZERO
		var attentive:=false
		if world.pressed:
			target=(world.ball_visual_position() if world.prop_kind=="ball" else world.prop.position) if world.drag=="prop" else world.pointer
			attentive=true
		elif world.pending_scene!="" or world.room_focus!="":
			target=RoomObjects.point(room,world.pending_scene if world.pending_scene!="" else world.room_focus)
			attentive=true
		elif care!="" or world.watch_ball or world.inspection_pending:
			target=world.ball_visual_position() if world.prop_kind=="ball" else world.prop.position
			attentive=true
		if attentive and not resting:
			tracking=true
			var face:Vector2=world.visual_feet()-Vector2(0,world.body_height*.66*world.visual_scale())
			var diff:Vector2=target-face
			look=Vector2(diff.x*world.visual_facing,diff.y)/Vector2(110,115)
	if mode in ["birth","newborn"]:
		# The newborn performs on the same face rig: blink, effort, the
		# look that finds the camera, yawn/stretch and greeting.
		expression=Birth.face(Birth.DURATION if mode=="newborn" else birth_elapsed,species)
		look=Vector2(0,.10);tracking=true;resting=false
	elif is_instance_valid(world) and world.shake_t>=0.0:
		# Shaking dry after the bath: eyes squeezed shut, happy mouth.
		var shake_u:=clampf(world.shake_t/BathMotion.DRY_DURATION,0,1)
		var shake_env:=sin(PI*shake_u)
		expression={"oral":.65*shake_env,"open":.30*shake_env,"eyes":.94*shake_env,
			"look":Vector2.ZERO,"look_mix":shake_env,"quiet":.35*shake_env,
			"body":{"bob":0.0,"tilt":0.0,"scale":Vector2.ONE}}
		tracking=true
	life.step(delta,species,stage,mood,resting,look,activity,care,progress,gesture,float(Personality.profile(species).breath),meal,refusal,expression,tracking)
	var raw:=raw_body_pose()
	# Balance is already choreographed by physical events; its safety and
	# recovery timings must stay exact. Other body gestures ease in/out.
	if not pose_ready or (is_instance_valid(world) and world.balance.holds_body()):
		smooth_bob=raw.bob
		smooth_spin=raw.spin
		smooth_shape=raw.shape
	else:
		var blend:=1.0-exp(-minf(delta,.10)*22.0)
		smooth_bob=lerpf(smooth_bob,float(raw.bob),blend)
		smooth_spin=lerpf(smooth_spin,float(raw.spin),blend)
		smooth_shape=smooth_shape.lerp(raw.shape,blend)
	pose_ready=true
	if is_instance_valid(world):
		var selected:=presentation_selection()
		if selected.source=="growth" and motion_plan().is_empty():
			var region:Rect2=selected.region
			var tex:Texture2D=selected.tex
			life.prepare(species,stage,region,Vector2(tex.get_size()))
			var h:float=selected.height
			var w:=h*region.size.x/region.size.y
			var loc:Vector2=Vector2(-w*.5,91-h)+life.mouth_uv()*Vector2(w,h)
			var body:=visual_body_pose()
			var shape:Vector2=body.shape
			var anchor:Vector2=body.anchor
			var factor:float=body.factor
			loc=anchor+(loc*shape*factor*Vector2(body.direction,1)).rotated(body.spin)
			world.set_art_mouth_offset(loc-world.visual_feet(),true)
			var head_l:Vector4=life.landmarks[3]
			var hp:=Vector2(head_l.x,head_l.y)
			var head_uv:=life.deformed(hp,life.influences(hp))
			var head_local:=Vector2(-w*.5,91-h)+head_uv*Vector2(w,h)
			var head_world:Vector2=anchor+(head_local*shape*factor*Vector2(body.direction,1)).rotated(body.spin)
			var radii:=Vector2(head_l.z*w,head_l.w*h)*shape*factor
			world.set_art_head(head_world-world.visual_feet(),radii,true)
		else:
			world.set_art_mouth_offset(Vector2.ZERO,false)
			world.set_art_head(Vector2.ZERO,Vector2(32,38),false)

func performance_pose()->Dictionary:
	var pulse:=sin(t*float(Personality.profile(species).breath))
	var pose:Dictionary={"bob":0.0,"tilt":0.0,"scale":Vector2(1.0-breath*.35,1.0+breath)}
	if is_instance_valid(world) and world.balance.holds_body():
		return world.balance.pose(species,stage)
	if is_instance_valid(world) and world.shake_t>=0.0:
		# Whole-body shake to dry off: fast roll that decays, feet planted.
		var shake_u:=clampf(world.shake_t/BathMotion.DRY_DURATION,0,1)
		var shake_env:=sin(PI*shake_u)
		var shake_wave:=sin(world.shake_t*30.0)*shake_env
		return {"bob":-1.6*absf(shake_wave),"tilt":.085*shake_wave,
			"scale":Vector2(1.0+.018*absf(shake_wave),1.0-.022*absf(shake_wave))}
	if is_instance_valid(world) and world.bath_crouch>0.0:
		# Anticipation crouch before the hop into (or out of) the tub.
		var c:float=world.bath_crouch
		return {"bob":3.2*c,"tilt":0.0,"scale":Vector2(1.0+.045*c,1.0-.055*c)}
	if sleeping and (not is_instance_valid(world) or world.resting):
		return {"bob":0.0,"tilt":0.0,"scale":Vector2(1.0,1.0+breath*.65)}
	if is_instance_valid(world) and world.refusal_left>0:
		return world.refusal_frame().body
	if is_instance_valid(world) and world.meal_active():
		var m:Dictionary=world.meal_pose
		var chew:float=m.get("chew",0.0)
		var contact:float=m.get("contact",0.0)
		var swallow:float=m.get("swallow",0.0)
		return {"bob":1.8*chew-2.0*swallow,"tilt":world.meal_side*(.035*contact-.024*swallow),"scale":Vector2(1.0+.012*chew,1.0+.018*swallow)}

	if is_instance_valid(world) and (world.expression_active() or world.stubborn_hold>0):
		var face:Dictionary=world.expression_frame()
		if not face.is_empty(): return face.body
	if is_instance_valid(world) and world.movement_state()=="walk":
		var gait_pose:=Personality.gait_pose(species,stage,world.gait)
		# The illustrated paws do the walking. A small body follow-through
		# complements the frame cycle without slipping or stretching the legs.
		if walk_cycle_regions.size()==20:
			gait_pose.bob=float(gait_pose.bob)*.18
			gait_pose.tilt=float(gait_pose.tilt)*.45
			gait_pose.scale=Vector2.ONE
		return gait_pose
	if is_instance_valid(world) and world.gesture_kind!="":
		return Personality.reaction_pose(species,stage,world.gesture_kind,world.gesture_progress(),trust)
	if reaction_until>t and not reaction_is_face:
		return Personality.reaction_pose(species,stage,effect,clampf((t-reaction_start)/2.1,0,1),trust)
	match mood:
		"angry": pose.tilt=-.018 if is_instance_valid(world) else sin(t*9)*.027
		"cry": pose.scale=Vector2(1.012,.979+breath*.45) if is_instance_valid(world) else Vector2(1.0+.013*sin(t*8),1.0-.026*sin(t*8))
		"tired","sick": pose.scale=Vector2(1.015,.975+breath*.5)
		"laugh": pose.bob=0.0 if is_instance_valid(world) else -absf(pulse)*float(Personality.profile(species).bounce)*.55
		"attention": pose.tilt=.018 if is_instance_valid(world) else sin(t*3)*.03
	return pose

func sprite_selection(rest_override:int=-1)->Dictionary:
	var form:=form_sprite()
	var tex:Texture2D=form.tex
	var region:Rect2=form.region
	var h:=Motion.height(stage)
	var is_resting:bool=bool(rest_override) if rest_override>=0 else world.resting if is_instance_valid(world) else sleeping
	var source:="growth"
	# True alternatives always belong to the same species and life stage.
	var prone:bool=is_instance_valid(world) and world.balance.ground_frame()
	var receiving_care:bool=is_instance_valid(world) and (world.care_kind!="" or world.refusal_left>0 or world.expression_active() or world.stubborn_hold>0) and not world.balance.holds_body()
	# A hungry draco can still be grumpy between meals. During actual care,
	# use the rigged original face (urgent mood tint/symptoms stay visible).
	var irritated:bool=(not is_instance_valid(world) and mood in ["angry","balance_angry"] and not receiving_care) or (is_instance_valid(world) and (world.balance.angry_frame() or (world.irritation_left>0 and not receiving_care)))
	var offset:=0 if stage==0 else 6 if stage==2 else 12
	if stage==4 and balance_adult!=null and (is_resting or prone or irritated):
		tex=balance_adult
		region=balance_adult_regions[species*3+(0 if is_resting else 1 if prone else 2)]
		source="sleep" if is_resting else "dizzy" if prone else "angry"
		if is_resting: h=135.0
		elif prone: h=170.0
	elif stage in [0,2,3] and (is_resting or prone or irritated):
		if is_resting:
			tex=growth_rest
			region=growth_rest_regions[species+offset]
			h=112.0 if stage==0 else 128.0 if stage==2 else 135.0
			source="sleep"
		elif prone:
			tex=growth_dizzy
			region=growth_dizzy_regions[species+offset]
			h=141.0 if stage==0 else 155.0 if stage==2 else 166.0
			source="dizzy"
		else:
			tex=growth_angry
			region=growth_angry_regions[species+offset]
			source="angry"
	elif stage==1:
		if is_resting and sleep_atlas!=null and sleep_regions.size()==6:
			tex=sleep_atlas
			region=sleep_regions[species]
			h=126.0
			source="sleep"
		elif prone:
			tex=baby_dizzy
			region=baby_dizzy_regions[species]
			h=155.0
			source="dizzy"
		elif irritated and emotion_atlas!=null and emotion_regions.size()==18:
			tex=emotion_atlas
			region=emotion_regions[species*3+1]
			source="angry"
		elif not is_resting and emotion_atlas!=null and emotion_regions.size()==18 and mood in ["laugh","cry","attention","sick"] and not is_instance_valid(world):
			tex=emotion_atlas
			region=emotion_regions[species*3+(0 if mood in ["laugh","attention"] else 2)]
			source="emotion"
	# Locomotion is selected by the actual actor phase, never by elapsed time.
	# Balance and sleeping still take precedence. The five rows are five ages.
	var frame_index:=-1
	if is_instance_valid(world) and not receiving_care and not is_resting and not prone and not world.balance.holds_body() and world.irritation_left<=0:
		var phase:String=world.movement_state()
		if phase=="walk" and walk_cycle_regions.size()==20:
			frame_index=stage*4+Motion.frame_index(world.gait)
			tex=walk_cycle_tex
			region=walk_cycle_regions[frame_index]
			# One shared scale for every phase in a row, with bounded frame
			# variation; independent normalization of each sprite causes pulsing.
			var reference_h:=0.0
			for i in range(4): reference_h+=walk_cycle_regions[stage*4+i].size.y*.25
			h=Motion.height(stage)*clampf(region.size.y/maxf(1,reference_h),.94,1.06)
			source="walk_cycle"
		elif phase in ["crouch","land","airborne","drag"] and jump_cycle_regions.size()==20:
			var pair:int=(species%2)*2
			var offset_jump:=0 if phase in ["crouch","land"] else 1
			frame_index=stage*4+pair+offset_jump
			tex=jump_cycle_tex
			region=jump_cycle_regions[frame_index]
			h=Motion.height(stage)*(.78 if offset_jump==0 else .94)
			source="crouch" if offset_jump==0 else "airborne"
		elif phase=="walk" and stage==1 and walk_regions.size()==12:
			tex=walk_atlas
			region=walk_regions[species+(floori(world.gait)%2)*6]
			source="walk"
		# Missing optional atlas: retain the original form of this exact
		# species and age instead of substituting a younger creature.

	if is_resting or prone:
		# Broad wings remain within the mattress / floor and never change age.
		var max_width:=200.0 if stage<=1 else 215.0 if stage==2 else 224.0
		if stage==4 and prone: max_width=215.0
		h=minf(h,max_width*region.size.y/maxf(1,region.size.x))
	if is_instance_valid(world) and not is_resting:
		h=minf(h,(world.room_margin-9.0)*2.0*region.size.y/(maxf(1,region.size.x)*growth_scale()*1.06))
	return {"tex":tex,"region":region,"height":h,"resting":is_resting,"source":source,"frame_index":frame_index}

func presentation_selection()->Dictionary:
	if is_instance_valid(world) and world.rest_progress>.001:
		return sprite_selection(1 if world.rest_progress>=.53 else 0)
	return sprite_selection()

# Presentation-only pose IDs: 0 idle, 1–4 stride, 5 preparation/contact,
# 6 airborne. Existing sprite_selection() continues to describe the actual
# simulation phase; this sampled drawing adds continuous in-betweens.
func motion_pose(id:int)->Dictionary:
	var form:=form_sprite()
	var tex:Texture2D=form.tex
	var region:Rect2=form.region
	var ratio:=1.0
	var key:="growth"
	if id in [1,2,3,4] and walk_cycle_regions.size()==20:
		tex=walk_cycle_tex
		region=walk_cycle_regions[stage*4+id-1]
		var mean:=0.0
		for i in range(4): mean+=walk_cycle_regions[stage*4+i].size.y*.25
		ratio=clampf(region.size.y/maxf(1,mean),.94,1.06)
		key="walk_cycle"
	elif id in [5,6] and jump_cycle_regions.size()==20:
		tex=jump_cycle_tex
		region=jump_cycle_regions[stage*4+(species%2)*2+id-5]
		ratio=.78 if id==5 else .94
		key="crouch" if id==5 else "airborne"
	var h:=Motion.height(stage)*ratio
	if is_instance_valid(world):
		h=minf(h,(world.room_margin-9.0)*2.0*region.size.y/(maxf(1,region.size.x)*growth_scale()*1.06))
	var base:=Vector2(h*region.size.x/region.size.y,h)
	return {"tex":tex,"region":region,"height":h,"resting":false,"source":key,"ratio":ratio,"size":base}

func motion_plan()->Dictionary:
	if not is_instance_valid(world) or not world.foreground or world.balance.holds_body() or world.irritation_left>0 or walk_cycle_regions.size()!=20 or jump_cycle_regions.size()!=20:
		return {}
	if world.bath_jump_t>=0.0:
		var frame:Dictionary=world.bath_frame()
		var phase:String=frame.phase
		if phase=="prepare":return PoseMotion.pair_plan(0,5,float(frame.compression))
		if phase=="airborne":
			var air:float=frame.air
			return PoseMotion.pair_plan(5,6,smoothstep(0.0,.22,air)*(1.0-smoothstep(.72,1.0,air)))
		return PoseMotion.pair_plan(5,0,smoothstep(BathMotion.LAND,1.0,world.bath_jump_t/world.bath_jump_dur))
	if world.rest_progress>.001:
		if world.rest_progress<.53: return PoseMotion.pair_plan(0,5,smoothstep(0.0,.53,world.rest_progress))
		return {}
	if world.care_kind!="" or world.refusal_left>0 or world.expression_active() or world.resting: return {}
	if world.drag=="pet":
		var lift:=clampf((WorldScript.FLOOR_Y-world.actor.position.y)/36.0,0,1)
		return PoseMotion.pair_plan(0,6,maxf(lift,clampf(world.drag_pose_time/.12,0,1)))
	if world.jump_queued:
		var u:float=1.0-world.jump_windup/maxf(.01,world.jump_prepare_duration)
		return PoseMotion.pair_plan(0,5,u)
	if world.is_airborne() or (world.was_airborne and not world.actor.is_on_floor()):
		var altitude:=maxf(0.0,WorldScript.FLOOR_Y-world.actor.position.y)
		if world.actor.velocity.y<0:
			return PoseMotion.pair_plan(5,6,clampf(world.air_time/.10,0,1))
		# Extend paws BEFORE contact, but never mistake a drawing for a floor
		# collision. The real body still controls altitude and landing.
		return PoseMotion.pair_plan(5,6,smoothstep(0.0,42.0,altitude))
	if world.land_recovery>.001:
		return PoseMotion.pair_plan(0,5,world.land_recovery)
	if world.walk_presence>.025:
		return PoseMotion.cycle_plan(world.gait,world.walk_presence)
	return {}

func kick_plan()->Dictionary:
	if not is_instance_valid(world) or not world.foreground:return {}
	if world.ball_phase=="prepare":
		var u:float=clampf(1-world.ball_phase_left/maxf(.01,world.ball_prepare_duration),0,1)
		if u<.28:return KickMotion.pair_plan(0,1,u/.28)
		if u<.75:return KickMotion.pair_plan(1,2,(u-.28)/.47)
		return KickMotion.pair_plan(2,3,(u-.75)/.25)
	if world.ball_strike_t>=0:
		var u:float=world.ball_strike_t
		if u<.18:return KickMotion.pair_plan(3,4,u/.18)
		return KickMotion.pair_plan(4,0,(u-.18)/(BallPlay.FOLLOW_SECONDS-.18))
	return {}

func kick_pose(id:int,load_texture:bool=true)->Dictionary:
	if id==0:return motion_pose(0)
	var entry:Dictionary=KickData.ATLAS[species][stage]
	var path:String=entry.path
	var tex:Texture2D
	if load_texture:
		if not kick_textures.has(path):kick_textures[path]=load(path)
		kick_texture_order.erase(path);kick_texture_order.append(path)
		while kick_texture_order.size()>3:kick_textures.erase(kick_texture_order.pop_front())
		tex=kick_textures[path]
	var region:Rect2=entry.regions[id-1]
	var ratio:float=entry.heights[id]
	var base_height:=Motion.height(stage)
	# One scale for the entire sequence, with a shared floor baseline.
	var max_width:=0.0
	for i in range(4):
		var r:Rect2=entry.regions[i]
		max_width=maxf(max_width,float(entry.heights[i+1])*r.size.x/r.size.y)
	if is_instance_valid(world):
		base_height=minf(base_height,(world.room_margin-9.0)*2.0/(maxf(1,max_width)*growth_scale()*1.06))
	var h:=base_height*ratio
	return {"tex":tex,"region":region,"height":h,"resting":false,"source":"kick","ratio":ratio,"size":Vector2(h*region.size.x/region.size.y,h)}

func kick_size(plan:Dictionary,base:Vector2)->Vector2:
	var result:=base
	for k in range(plan.targets.size()):
		var target:Vector2=kick_pose(int(plan.targets[k])).size
		result+=(target-base)*float(plan.weights[k])
	return result

func render_kick(plan:Dictionary,selected:Dictionary,rect:Rect2,tint:Color)->bool:
	if kick_motion==null:kick_motion=KickMotion.new()
	if not kick_motion.load_species(species):return false
	var tex:Texture2D=selected.tex
	kick_motion.prepare(selected.region,Vector2(tex.get_size()))
	var base:Vector2=selected.size
	var mesh:ArrayMesh=kick_motion.deform(species,stage,plan,base,rect.size,base.y/maxf(.01,float(selected.ratio)))
	draw_mesh(mesh,tex,Transform2D(0,rect.size,0,rect.position),tint)
	return true

func motion_blended_size(plan:Dictionary,base:Vector2)->Vector2:
	var result:=base
	for k in range(plan.targets.size()):
		var target_size:Vector2=motion_pose(int(plan.targets[k])).size
		result+=(target_size-base)*float(plan.weights[k])
	return result

func render_motion(plan:Dictionary,selected:Dictionary,rect:Rect2,modulate_color:Color)->bool:
	if pose_motion==null: pose_motion=PoseMotion.new()
	if not pose_motion.load_species(species): return false
	var tex:Texture2D=selected.tex
	pose_motion.prepare(selected.region,Vector2(tex.get_size()))
	var base_size:Vector2=selected.size
	var unit:float=base_size.y/maxf(.01,float(selected.ratio))
	var mesh:=pose_motion.deform(species,stage,plan,base_size,rect.size,unit)
	draw_mesh(mesh,tex,Transform2D(0.0,rect.size,0.0,rect.position),modulate_color)
	return true

var footstep_dust:Array[Dictionary]=[]
var last_gait_step:=0

func update_footsteps(delta:float)->void:
	if not is_instance_valid(world): return
	if world.footsteps!=last_gait_step:
		last_gait_step=world.footsteps
		if world.movement_state()=="walk" and room in [0,3,4]:
			footstep_dust.append({"pos":world.visual_feet()+Vector2(-world.visual_facing*15,0),"age":0.0,"dir":world.visual_facing})
	for i in range(footstep_dust.size()-1,-1,-1):
		footstep_dust[i].age+=delta
		if footstep_dust[i].age>=.42: footstep_dust.remove_at(i)
	if footstep_dust.size()>8: footstep_dust.pop_front()

func draw_footstep_trail()->void:
	# Puffs stay on the floor at the contact location, not attached to the Felidraco.
	for dust in footstep_dust:
		var u:float=float(dust.age)/.42
		var p:Vector2=dust.pos+Vector2(-float(dust.dir)*u*8,-u*4)
		oval(p,Vector2(4+u*7,2+u*2),Color(.88,.81,.68,.19*(1-u)))

func draw_living_sprite(tex:Texture2D,region:Rect2,rect:Rect2,modulate_color:Color,source:String)->void:
	# Only the matching original standing illustration is rigged. Drawn
	# action poses remain intact, so the wrong face is never mapped onto
	# a sleeping, airborne or angry character.
	if source=="growth" and life!=null and (is_instance_valid(world) or mode=="care_portrait"):
		life.prepare(species,stage,region,Vector2(tex.get_size()))
		draw_mesh(life.update_mesh(),tex,Transform2D(0.0,rect.size,0.0,rect.position),modulate_color)
	else:
		draw_texture_rect_region(tex,rect,region,modulate_color)

func sprite_pet() -> void:
	var selected:=presentation_selection()
	var strike:=kick_plan()
	var plan:=motion_plan() if strike.is_empty() else {}
	if not strike.is_empty():
		selected=kick_pose(int(strike.pose))
	elif not plan.is_empty():
		selected=motion_pose(int(plan.pose))
	var tex:Texture2D=selected.tex
	var region:Rect2=selected.region
	var h:float=selected.height
	var is_resting:bool=selected.resting
	if is_resting and is_instance_valid(world) and world.rest_progress<1.0:
		var crouch_height:float=motion_pose(5).height
		h=lerpf(minf(crouch_height,h*1.12),h,smoothstep(.53,1.0,world.rest_progress))
	var w:=h*region.size.x/region.size.y
	if not strike.is_empty():
		var blended:=kick_size(strike,Vector2(w,h))
		w=blended.x;h=blended.y
	elif not plan.is_empty():
		var blended:=motion_blended_size(plan,Vector2(w,h))
		w=blended.x
		h=blended.y
	var rect:=Rect2(-w/2,-h+91,w,h)
	if not is_instance_valid(world):
		for i in range(6):
			oval(Vector2(0,84),Vector2(w*(.42-i*.038),17-i*1.6),Color(.05,.12,.16,.065))
	var modulate_color:=Color.WHITE
	if mood in ["angry","balance_angry"]: modulate_color=Color("#f9e1e0")
	if is_resting: modulate_color=Color("#cfdefa")
	if mood in ["sad","cry","sick"] or health<45: modulate_color=Color("#c3c7bd") if mood=="sick" else Color("#d5d3de")
	elif mood=="tired": modulate_color=Color("#e0dcdf")
	# A wet coat has a subtle cooler sheen until the shake finishes.
	if is_instance_valid(world) and room==2 and world.bath_wet>0.01:
		modulate_color=modulate_color.lerp(Color("#d3edf0"),world.bath_wet*.19)
	# Growth and magical power physically alter the aura.
	var sparks:=stage+floori(magic_power/30)
	if sparks>0 and not is_resting and not reduce_motion:
		var light:=Color(DATA.SPECIES[species].light)
		for i in range(sparks):
			var a:=TAU*i/sparks+t*.6
			light.a=.20+.14*sin(t*3+i)
			sigil(Vector2(cos(a)*w*.62,sin(a)*h*.43+91-h*.5),3+stage*2,light)
	if not strike.is_empty():
		if not render_kick(strike,selected,rect,modulate_color):draw_texture_rect_region(tex,rect,region,modulate_color)
	elif plan.is_empty() or not render_motion(plan,selected,rect,modulate_color):
		draw_living_sprite(tex,region,rect,modulate_color,selected.source)
		if selected.source=="growth": draw_oral_cavity(rect,modulate_color)
	if cosmetic_style!="none" and not is_resting: draw_cosmetic(w,h)
	# Dirt really accumulates on the lower coat and is removed as hygiene rises.
	var grime:=clampi(ceili((88-hygiene)/7.0),0,13)
	for i in range(grime):
		var p:=Vector2((float((i*17)%45)-22.0)*w/90.0,91-h*(.12+float((i*13)%30)/100.0))
		var c:=Color(.37,.24,.16,clampf((88-hygiene)/90.0,.17,.57))
		if is_instance_valid(world) and world.prop_kind in ["soap","stock_wash"]:
			var zone:=CareMotion.coat_zone(Vector2(p.x/w,(p.y-91+h)/h))
			if zone>=0: c.a*=1.0-.94*float(world.wash_zones[zone])*world.wash_rinse_progress()
		oval(p,Vector2(7+(i%3)*2,5+(i%2)*2),c)
		oval(p+Vector2(5,-5),Vector2(3,3),c)
	if hygiene<24:
		# Visible dust clouds and flies orbit the coat as dirt accumulates.
		for i in range(4):
			var angle:=t*2.4+i*TAU/4
			var p:=Vector2(cos(angle)*w*.55,91-h*.48+sin(angle*1.4)*h*.33)
			oval(p,Vector2(3.5,2.5),Color("#453e38"))
			oval(p+Vector2(-3,-2),Vector2(3,2),Color(.84,.89,.78,.65))
			oval(p+Vector2(3,-2),Vector2(3,2),Color(.84,.89,.78,.65))
	if mood=="sick":
		for i in range(3):
			var q:=Vector2(w*.35+12*sin(t*2+i),77-h-i*13)
			draw_circle(q,4+i,Color(.74,.83,.52,.62))
		if not is_resting and not is_instance_valid(world): draw_string(BOLD,Vector2(-15,84-h),"+",HORIZONTAL_ALIGNMENT_LEFT,-1,23,Color("#fbadad"))
	elif is_resting:
		if not is_instance_valid(world):
			draw_string(BOLD,Vector2(w*.40,38-h),"Z",HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("#fff8dd"))
	elif mood in ["sad","cry"]:
		# Follow the two illustrated lower eyelids instead of dropping tears
		# from fixed, unrelated screen coordinates across different ages.
		for i in range(2):
			var u:=fposmod(t*1.35+i*.47,1)
			var origin:=Vector2(w*.20*(1 if i==0 else -1),81-h*.64)
			if selected.source=="growth" and life!=null and life.landmarks.size()==8:
				var eye:Vector4=life.landmarks[i]
				var uv:=Vector2(eye.x,eye.y+eye.w*.60)
				origin=rect.position+life.deformed(uv,life.influences(uv))*rect.size
			var p:=origin+Vector2((1 if i==0 else -1)*u*2,u*minf(h*.24,37))
			var alpha:=smoothstep(0.0,.14,u)*(1.0-smoothstep(.66,1.0,u))
			oval(p,Vector2(2.8,5.8),Color(.56,.89,1,alpha*.9),Color(1,1,1,alpha*.4),.8)
	elif selected.source=="dizzy":
		# Orbiting elemental stars communicate dizziness without injury.
		for i in range(3):
			var angle:=t*5.0+i*TAU/3
			star(Vector2(cos(angle)*w*.31,65-h+sin(angle)*10),7,Color("#ffe5a2"),5)
	elif mood=="balance_angry" or (mood=="angry" and not is_instance_valid(world)):
		var p:=Vector2(w*.4,95-h+sin(t*8)*3)
		for i in range(4):
			var a:=i*PI/2
			line(p+Vector2.from_angle(a)*4,p+Vector2.from_angle(a)*12,Color("#e88c95"),3)
	elif mood=="attention" and not is_instance_valid(world):
		draw_string(BOLD,Vector2(w*.4,75-h-sin(t*7)*4),"!",HORIZONTAL_ALIGNMENT_LEFT,-1,35,Color("#fbd88e"))
	elif mood=="laugh" and not is_instance_valid(world):
		for i in range(3):
			heart(Vector2(w*.4+i*11,75-h-i*9+sin(t*5+i)*4),7,Color("#fbb5cb"))
	elif reaction_until>t and effect=="cuddle":
		heart(Vector2(w*.35,72-h),11,Color("#fbb5cb"))

func draw_cosmetic(w:float,h:float) -> void:
	var item:Dictionary=DATA.COSMETICS[0]
	for candidate in DATA.COSMETICS:
		if candidate.key==cosmetic_style: item=candidate; break
	var col:=Color(item.color)
	var top:=Vector2(0,91-h)
	if cosmetic_style=="halo":
		var center:=top+Vector2(0,-9+sin(t*2)*3)
		for j in range(3):
			var pts:=PackedVector2Array()
			for i in range(49):
				var a:=TAU*i/48
				pts.append(center+Vector2(cos(a)*(35+j*4),sin(a)*(9+j)))
			draw_polyline(pts,Color(col.r,col.g,col.b,.82-j*.20),2.5,true)
		star(center+Vector2(35,0),6,Color("#fff7d5"),4)
	else:
		for i in range(7):
			var a:=t*.9+TAU*i/7
			var p:=Vector2(cos(a)*(w*.58+10),91-h*.52+sin(a)*h*.46)
			var r:=5+2*sin(t*3+i)
			match cosmetic_style:
				"crystal":
					poly([p+Vector2(0,-r*2),p+Vector2(r,0),p+Vector2(0,r*2),p+Vector2(-r,0)],col,Color("#ebffff"),1.3)
				"petals":
					for j in range(5):
						oval(p+Vector2.from_angle(TAU*j/5)*r,Vector2(r*.75,r*.75),Color(col.r,col.g,col.b,.85))
					oval(p,Vector2(3,3),Color("#fff3bd"))
				"stars":
					star(p,r*1.6,col,5)
					star(p+Vector2(6,-7),2.5,Color("#fff5c9"),4)
				"flames":
					poly([p+Vector2(0,-r*2),p+Vector2(r,-r*.3),p+Vector2(r*.7,r),p+Vector2(-r*.7,r),p+Vector2(-r,-r*.3)],col)
					star(p,r*.6,Color("#fff4bb"),4)

func draw_sleep_ritual(sc: Vector2) -> void:
	# The extra: lights low, fireflies, floating Zzz and a dream bubble
	# showing what the draco dreams about (its element, the ball, a star).
	var u:float=world.rest_progress
	if u<=0.02: return
	draw_set_transform(Vector2.ZERO,0,sc)
	for i in range(16):
		var p:=Vector2(24+(i*83)%392+sin(t*.7+i*1.7)*10,36+(i*53)%300+cos(t*.5+i)*9)
		var a:=(.25+.35*pow((sin(t*1.3+i*2.1)+1.0)/2.0,2))*u
		draw_circle(p,8,Color(1,.84,.38,a*.35))
		star(p,2.6,Color(1,.90,.50,a),4)
	var feet:Vector2=world.visual_feet()
	for i in range(3):
		var phase:=fposmod(t*.28+i/3.0,1.0)
		var zp:=feet+Vector2(38+phase*34,-118-phase*64+sin(t*1.6+i)*4)
		var zsize:=15.0+phase*17.0
		draw_string(BOLD,zp,"Z",HORIZONTAL_ALIGNMENT_CENTER,-1,int(zsize),Color(.86,.88,1,(1.0-phase)*.9*u))
	# A rare dream, starting only after settling; the preferred object
	# belongs to this individual (not a fixed repeating ball/shape sequence).
	var cycle:=fposmod(world.rest_time,22.0)
	if world.rest_time>7 and cycle>9 and cycle<15.0:
		var fade:=clampf(minf(cycle-9,15.0-cycle)/.9,0,1)*u
		var side:float=1 if feet.x<220 else -1
		var bp:=Vector2(clampf(feet.x+side*94,55,385),maxf(48,feet.y-137))
		for j in range(3):
			draw_circle(feet+Vector2(side*(40+j*13),-95-j*13),4.0+j*2.0,Color(1,1,1,.25*fade))
		oval(bp,Vector2(39,33),Color(.16,.23,.37,.54*fade),Color(1,.95,.80,.38*fade),1.5)
		var icon:int=0 if world.learned_habits.get("contact","")=="ball" else 1 if world.learned_habits.get("food","")!="" else 5
		draw_texture_rect_region(ITEMS_ATLAS,Rect2(bp-Vector2(25,25),Vector2(50,50)),Rect2(Vector2(icon%3,icon/3)*256.0,Vector2(256,256)),Color(1,1,1,fade))
	draw_set_transform(Vector2.ZERO,0,sc)

func draw_oral_cavity(rect:Rect2,tint:Color)->void:
	# Four Felidracos use ONLY the original texture, already deformed by the
	# facial rig. The two whose original mouth is a closed smile reveal
	# just the inside of their mouth as their own lower jaw moves.
	if life==null or life.mouth_profile.is_empty() or species not in [2,5]: return
	var aperture:float=life.mouth_open*life.meal_strength
	if aperture<.035: return
	var outline:=Mouth.cavity_points(life.mouth_profile,aperture)
	if outline.size()!=34: return
	var points:=PackedVector2Array()
	for p in outline:
		points.append(rect.position+life.deformed(p,life.influences(p))*rect.size)
	# The cavity is drawn without any skin, fur, lips or nose texture.
	var dark:=Color("#391b22") if species==2 else Color("#2d142f")
	var inner:=Color("#6d3339") if species==2 else Color("#54233f")
	var colors:=PackedColorArray()
	for i in range(points.size()):
		var shade:Color=dark if i<17 else dark.lerp(inner,.52)
		colors.append(shade*tint)
	draw_polygon(points,colors)
	if aperture>.18:
		# Tiny tongue follows the curved inner lower jaw, never the cheeks.
		var tongue:=PackedVector2Array()
		for i in range(4,13):
			var center:float=1.0-absf(float(i)-8.0)/4.0
			tongue.append(points[i].lerp(points[33-i],.97-.40*sqrt(center)))
		for i in range(12,3,-1): tongue.append(points[i].lerp(points[33-i],.98))
		var tc:=PackedColorArray()
		for j in range(tongue.size()): tc.append((Color("#e48691") if j<9 else Color("#ad4a68"))*tint)
		draw_polygon(tongue,tc)
	if aperture>.48:
		# Small playful canine tips are inside the cavity only.
		for i in [4,12]:
			var tooth:=PackedVector2Array([points[i-1],points[i+1],points[i].lerp(points[33-i],.13)])
			draw_colored_polygon(tooth,Color("#fff3de")*tint)

func paint_serving(side:float,row:int,frame:int,tint:Color=Color.WHITE)->void:
	var region:=Rect2(Vector2(clampi(frame,0,3),row)*192.0,Vector2(192,192))
	draw_texture_rect_region(CARE_SERVINGS,Rect2(Vector2(-side,-side)*.5,Vector2(side,side)),region,tint)

func paint_fruit(side:float,food:String)->void:
	var bite:=0
	if is_instance_valid(world) and world.meal_active(): bite=clampi(int(world.meal_pose.get("bites",0)),0,3)
	if food=="rune_cookie": paint_serving(side,0,bite);return
	var index:=Meal.FOODS.find(food)
	if index>=0:
		var tex:Texture2D=MEAL_FOOD_1 if index<3 else MEAL_FOOD_2
		var region:=Rect2(Vector2(bite,index%3)*181.0,Vector2(181,181))
		draw_texture_rect_region(tex,Rect2(Vector2(-side,-side)*.5,Vector2(side,side)),region)
	else:
		var region:=Rect2(Vector2(bite*256,0),Vector2(256,256))
		draw_texture_rect_region(FRUIT_BITES,Rect2(Vector2(-side,-side)*.5,Vector2(side,side)),region)

func care_item_scale()->float:
	if not is_instance_valid(world) or not world.meal_active(): return 1.0
	# An appropriately sized serving does not hide the face between bites.
	return clampf(world.visual_scale(),.70,1.12)*.76

func draw_care_effects(sc: Vector2) -> void:
	if not is_instance_valid(world): return
	var u:float=world.care_progress()
	var foot:Vector2=world.visual_feet()
	draw_set_transform(Vector2.ZERO,0,sc)
	if world.prop_kind in ["soap","stock_wash"] and world.scrub>0:
		var rinse:float=world.wash_rinse_progress()
		for zone in range(4):
			var density:float=world.wash_zones[zone]
			if density<.025: continue
			var center:Vector2=CareMotion.ZONES[zone]
			for i in range(7):
				var born:float=smoothstep(float(i)/8.0,minf(1,float(i)/8+.21),density)
				var alpha:float=born*(1-smoothstep(float(i)*.035,.72+float(i)*.035,rinse))
				if alpha<.02: continue
				var angle:=float(i)*2.4+zone*.8
				var local:=center+Vector2(cos(angle)*.095,sin(angle)*.078)*sqrt(float(i)/7.0)
				var p:Vector2=world.coat_world(local)+Vector2(sin(t*2+i)*1.3,rinse*rinse*30.0)
				var rad:float=(3.2+float(i%4)*1.6)*world.visual_scale()*lerpf(.55,1.0,born)
				draw_circle(p,rad,Color(.84,.95,1,.50*alpha))
				draw_arc(p,rad,0,TAU,24,Color(.93,1,1,.80*alpha),1.2,true)
				draw_circle(p+Vector2(-rad*.28,-rad*.33),rad*.25,Color(1,1,1,.92*alpha))
		# Illustrated foam piled on the coat and tub rim while scrubbing,
		# washing away as the rinse progresses.
		var foam_u:=clampf(world.scrub/160.0,0,1)*(1.0-rinse)
		if foam_u>.03 and world.perch_progress>.3:
			var foam_w:=lerpf(70.0,150.0,foam_u)
			bath_prop(2,Rect2(Vector2(128,208)-Vector2(foam_w,foam_w*.42),Vector2(foam_w*2,foam_w*.84)),
				Color(1,1,1,.88*foam_u))
			var crown:Vector2=world.head_pos()-Vector2(0,world.head_radii().y*.72)
			bath_prop(2,Rect2(crown-Vector2(34,20),Vector2(68,40)),Color(1,1,1,.80*foam_u))
		if world.shower_on():
			# The mounted shower rains over the Felidraco inside the tub:
			# streams leave the illustrated head, strike the coat and
			# burst into droplets and ripples on the water.
			var width:float=world.body_width*world.visual_scale()
			var wet:=sin(PI*clampf(rinse,0.02,0.98)) if rinse>0.0 else .72
			var end_y:float=foot.y-4
			for i in range(27):
				var f:=fposmod(t*3.4+i*.107,1.0)
				var spread:=(float(i%7)-3.0)/3.0
				var start:=SHOWER_HEAD+Vector2(spread*17.0,4.0+absf(spread)*3.0)
				var landing:=Vector2(foot.x+spread*width*.34,end_y)
				var p:=start.lerp(landing,f)
				p.x+=sin(f*PI)*spread*7.0
				draw_line(p,p+Vector2(spread*2.2,11+f*10),Color(.78,.96,1.0,.85*wet),2.4,true)
				if f>.80: oval(landing,Vector2(4+9*f,1.9),Color(.72,.95,1,.45*wet))
			for i in range(6):
				var f:=fposmod(t*2.2+i*.19,1.0)
				var q:=Vector2(foot.x+(i%3-1)*width*.30,foot.y-14-f*26.0)
				draw_circle(q,2.2+f*2.6,Color(.84,.97,1,.38*wet*(1.0-f)))
		elif rinse<=0.0:
			var p:=Vector2(clampf(foot.x-62,12,304),maxf(13,world.head_pos().y-world.head_radii().y-18))
			for zone in range(4):
				var r:=Rect2(p+Vector2(zone*31,0),Vector2(28,9))
				rounded(r,Color("#183c4a"),Color("#e4fcf4"),4,1)
				rounded(Rect2(r.position+Vector2.ONE,Vector2(maxf(1,26*float(world.wash_zones[zone])),7)),Color("#b6f2e6"),Color.TRANSPARENT,3)
	if world.meal_active() and not world.meal_liquid:
		var crumb:float=world.meal_pose.get("crumb",0.0)
		if crumb>0.0:
			var mouth:Vector2=world.mouth_pos()
			var age:=1.0-crumb
			var col:=Color(Supplies.item(world.meal_food).get("color","#edb570"))
			col.a=crumb*.92
			for i in range(5):
				var p:=mouth+Vector2(sin(i*2.7)*18.0*age,age*age*25.0)
				draw_circle(p,1.1+float(i%3)*.55,col)
	elif world.care_kind=="magic":
		# Every elemental creature channels its own visual signature.
		var power:=sin(PI*u)
		var crystal:Vector2=world.prop.position
		var c:=Color(DATA.SPECIES[species].light)
		c.a=power*.76
		var toward:Vector2=world.head_pos()-Vector2(0,8)
		for i in range(4):
			var f:=fposmod(u*2.0+i*.24,1.0)
			var p:=crystal.lerp(toward,f)+Vector2(sin(f*PI)*12*(1 if i%2==0 else -1),0)
			sigil(p,2.3+2.4*power,c)
		elemental_trace(toward,u,.85)
	draw_set_transform(Vector2.ZERO,0,sc)

func paint_item(kind: String, side: float, squash := 0.0) -> void:
	var i:int=int(ITEM_INDEX.get(kind,0))
	var region:=Rect2(Vector2(i%3,i/3)*256.0,Vector2(256,256))
	var w:=side*(1.0+.22*squash)
	var h:=side*(1.0-.26*squash)
	draw_texture_rect_region(ITEMS_ATLAS,Rect2(Vector2(-w,-h)/2.0+Vector2(0,side*.13*squash),Vector2(w,h)),region)

func draw_prop(sc: Vector2) -> void:
	if world.prop_kind=="": return
	# Stock resting inside the closed pantry is not drawn over the doors.
	if world.stock_hidden: return
	if world.serve_kind!="":
		# A dotted golden trail makes the item's path out of the pantry
		# and across to the Felidraco easy to follow.
		draw_set_transform(Vector2.ZERO,0,sc)
		for i in range(9):
			var f:=float(i)/8.0
			var q:=PANTRY_SHELF.lerp(world.prop.position,f)-Vector2(0,sin(f*PI)*26.0)
			var c:=Color(1,.88,.55,.30+.45*f)
			star(q,2.2+2.6*f,c,4)
	if world.meal_active() and not world.meal_pose.get("visible",true): return
	var p:Vector2=world.ball_visual_position() if world.prop_kind=="ball" else world.prop.position
	var dragging:bool=world.drag=="prop"
	var kind:String=world.prop_kind
	var alt:=maxf(0,WorldScript.FLOOR_Y-p.y)
	if kind=="ball":
		var size_factor:=RoomPhysics.scale_at(room,world.ball_depth)
		var ground:Vector2=world.ball_ground_point()
		var height:=maxf(0,ground.y-p.y-RoomPhysics.RADIUS*size_factor)
		for i in range(3):
			oval(ground,Vector2(24-i*4,7-i*1.4)*size_factor*maxf(.34,1-height/165),Color(.07,.10,.09,.09*maxf(.35,1-height/200)))
		# Short contact effects live on the actual ground rather than following the toy.
		if not reduce_motion and world.ball_surface_age>=0 and world.ball_surface_kind=="floor":
			var u:float=world.ball_surface_age/.36
			if room==3 and RoomPhysics.material(room,world.prop.position.x,world.ball_depth).step=="grass":
				var side:=20+u*34
				draw_texture_rect_region(ROOM_BALLS,Rect2(world.ball_surface_point-Vector2(side*.5,side*.85),Vector2(side,side)),BALL_REGIONS[5],Color(1,1,1,.7*(1-u)))
			for i in range(5):
				var side:=1.0 if i%2==0 else -1.0
				var q:Vector2=world.ball_surface_point+Vector2(side*(3+i*2)*u*2,-sin(u*PI)*(3+i))
				oval(q,Vector2(2.4,1.5)*(1+u),Color(.65,.78,.42,.44*(1-u)) if room==3 else Color(.9,.84,.70,.35*(1-u)))
	else:
		oval(Vector2(p.x,WorldScript.FLOOR_Y),Vector2(19*maxf(.3,1-alt/220),5),Color(.1,.14,.13,.19))
	if kind=="ball" and world.ball_phase=="invite" and not dragging:
		# The next playable touch target is visible without covering the pet.
		var shimmer:=.5+.5*sin(world.motion_clock*4.0)
		draw_arc(p,25+shimmer*3,0,TAU,36,Color(1,.90,.61,.28+.3*shimmer),1.8,true)
	if world.prop.freeze and not dragging and world.care_kind=="" and world.prop_return_duration<=0 and world.refusal_left<=0:
		draw_arc(p,24+sin(t*3)*2,0,TAU,32,Color("#ffebbbbd"),2.2,true)
	var item_scale:=sc*lerpf(.35,1.0,smoothstep(0.0,1.0,world.prop_spawn))
	if kind=="ball":item_scale*=RoomPhysics.scale_at(room,world.ball_depth)
	if world.meal_active() and not world.meal_liquid and world.meal_side<0: item_scale.x=-item_scale.x
	draw_set_transform(p*sc,world.prop.rotation,item_scale)
	match kind:
		"stock_food","stock_treatment","stock_wash":
			if kind=="stock_wash": paint_item("soap",48.0)
			elif world.stock_liquid:
				var level:int=world.meal_pose.get("liquid_level",0) if world.meal_active() else 0
				var row:=1 if world.stock_form=="bowl" else 2
				var tint:=Color.WHITE if row==1 else Color.WHITE.lerp(Color(Supplies.item(stock_key).get("color","#9cd9d7")),.22)
				paint_serving((58.0 if row==1 else 56.0)*care_item_scale(),row,level,tint)
			else: paint_fruit(50.0*care_item_scale(),world.meal_food)
		"ball":
			var compression:float=world.ball_squash
			var vertical:bool=world.ball_squash_axis=="vertical"
			var shape:=Vector2(1+.22*compression,1-.26*compression) if vertical else Vector2(1-.26*compression,1+.22*compression)
			var shift:=Vector2(0,5.4*compression) if vertical else Vector2(signf(p.x-220)*5.4*compression,0) if world.ball_squash_axis=="horizontal" else Vector2.ZERO
			# Deform along the world collision normal, then rotate the artwork
			# inside that envelope so the seams roll without the squash spinning.
			var transform:=Transform2D(0.0,item_scale*shape,0.0,p*sc+shift*item_scale)*Transform2D(world.prop.rotation,Vector2.ZERO)
			draw_set_transform_matrix(transform)
			draw_texture_rect_region(ROOM_BALLS,Rect2(-21,-21,42,42),BALL_REGIONS[clampi(room,0,4)])
		"fruit":
			paint_fruit(48.0*care_item_scale(),world.meal_food)
		"banquet":
			paint_fruit(54.0*care_item_scale(),world.meal_food)
		"soap":
			paint_item("soap",48.0)
		"potion":
			paint_serving(56.0*care_item_scale(),2,int(world.meal_pose.get("liquid_level",0)),Color("#d9ffe4"))
		"feather":
			paint_item("feather",52.0)
		"magic":
			paint_item("magic",52.0)
	draw_set_transform(Vector2.ZERO,0,sc)

func scene_background() -> void:
	var wall := Color("#cfae9c")
	var floor := Color("#bc8868")
	if room == 1: wall=Color("#d8b99b"); floor=Color("#bd8c68")
	elif room == 2: wall=Color("#96c9ce"); floor=Color("#78a9b5")
	elif room == 3: wall=Color("#90b5c0"); floor=Color("#507d62")
	elif room == 4: wall=Color("#a499c4"); floor=Color("#9a789f")
	if mode == "egg": wall=Color("#77989a"); floor=Color("#997655")
	gradient_rect(Rect2(0,0,440,280),wall.lightened(0.22),wall.darkened(0.10))
	gradient_rect(Rect2(0,280,440,120),floor.lightened(0.13),floor.darkened(0.15))
	if room == 3 and mode != "egg":
		garden()
	else:
		line(Vector2(0,279),Vector2(440,279),floor.darkened(.16),8)
		for i in range(-2,9):
			line(Vector2(220+(i-3)*59,280),Vector2(220+(i-3)*110,400),floor.darkened(.13),2)
		window(Vector2(220,113), sleeping and room == 0)
		for x in [28,412]:
			line(Vector2(x,0),Vector2(x,276),wall.darkened(.14),5)
		if mode=="egg":
			for i in range(9):
				star(Vector2(40+(i*89)%366,42+(i*53)%165),5+sin(t*2+i)*2,GOLD)
			oval(Vector2(220,330),Vector2(139,47),Color("#544d5966"))
			oval(Vector2(220,326),Vector2(135,41),Color("#d3a46f"),Color("#7a5c45"),4)
			for i in range(6): oval(Vector2(220,327),Vector2(124-i*12,37-i*5),Color.TRANSPARENT,Color("#9c744b"),2)
		else:
			match room:
				0: bedroom()
				1: kitchen()
				2: bathroom()
				4: playroom()
			oval(Vector2(220,338),Vector2(143,45),Color("#35415240"))
			oval(Vector2(220,332),Vector2(139,41),Color("#e9d0ad"),Color("#805e58"),3)
			oval(Vector2(220,332),Vector2(119,31),Color("#b99b95"),Color("#f7e5c4"),3)
			oval(Vector2(220,332),Vector2(94,22),Color("#d9b7aa"),Color("#e8d1ad"),2)

func window(p: Vector2, night: bool) -> void:
	rounded(Rect2(p-Vector2(68,80),Vector2(136,160)),Color("#73595c"),Color("#e9c5a6"),36,5)
	rounded(Rect2(p-Vector2(57,69),Vector2(114,138)),Color("#30496b") if night else Color("#77b9ca"),Color("#563e50"),28)
	if night:
		oval(p+Vector2(24,-34),Vector2(16,16),Color("#ffe8b4"))
		oval(p+Vector2(32,-39),Vector2(13,13),Color("#30496b"))
		for i in range(6): star(p+Vector2(-40+(i*17)%80,-43+(i*29)%80),3,GOLD)
	else:
		oval(p+Vector2(28,-35),Vector2(17,17),Color("#ffe3a0"))
		for x in [-36,-15,5]:
			oval(p+Vector2(x,-8),Vector2(20,9),Color("#d8f5ed"))
		poly([p+Vector2(-55,64),p+Vector2(-55,27),p+Vector2(-24,8),p+Vector2(8,46),p+Vector2(37,13),p+Vector2(55,25),p+Vector2(55,64)],Color("#608e82"))
	line(p-Vector2(0,68),p+Vector2(0,68),Color("#745960"),6)
	line(p-Vector2(56,0),p+Vector2(56,0),Color("#745960"),6)
	rounded(Rect2(p+Vector2(-83,76),Vector2(166,13)),Color("#805b58"),Color("#ddbc94"),5)
	line(p+Vector2(-76,-79),p+Vector2(76,-79),Color("#836467"),5)
	for side in [-1,1]:
		poly([p+Vector2(side*75,-76),p+Vector2(side*44,-76),p+Vector2(side*44,-26),p+Vector2(side*62,36),p+Vector2(side*85,69),p+Vector2(side*93,69),p+Vector2(side*82,0)],Color("#a17187"),Color("#735469"))
		line(p+Vector2(side*58,33),p+Vector2(side*85,32),Color("#e5c399"),5)

func plant(x: float,y: float) -> void:
	rounded(Rect2(x-23,y-10,46,48),Color("#ba775e"),Color("#734f50"),9)
	for i in range(5):
		var a := -PI + (i+1)*PI/6.0
		var e := Vector2(x,y-8)+Vector2(cos(a)*44,sin(a)*53)
		line(Vector2(x,y),e,Color("#52795a"),4)
		oval(e,Vector2(13,19),Color("#7ea477"),Color("#52795a"),2)

func bedroom() -> void:
	rounded(Rect2(26,185,111,105),Color("#705365"),Color("#513e53"),15,3)
	rounded(Rect2(34,194,96,85),Color("#eccfc4"),Color("#b18a8e"),11)
	rounded(Rect2(39,203,62,27),Color("#f9e6d5"),Color("#b8a3a4"),12)
	rounded(Rect2(35,235,94,44),Color("#9c7fa0"),Color("#755a83"),12)
	for x in [52,89,115]: star(Vector2(x,251),6,Color("#f5d5a3"))
	rounded(Rect2(25,278,113,14),Color("#765463"),Color("#63445b"),4)
	rounded(Rect2(343,210,63,83),Color("#97736a"),Color("#72555a"),8,3)
	for y in [220,253]:
		rounded(Rect2(349,y,51,30),Color("#b79288"),Color("#806567"),5)
		oval(Vector2(375,y+15),Vector2(6,4),GOLD)
	line(Vector2(374,209),Vector2(374,170),Color("#745965"),5)
	poly([Vector2(351,174),Vector2(361,135),Vector2(388,135),Vector2(399,174)],Color("#f3d298"),Color("#ae8176"))
	star(Vector2(375,153),8,Color("#fff1c7"))

func kitchen() -> void:
	rounded(Rect2(13,181,121,112),Color("#8d756e"),Color("#674d4c"),9)
	rounded(Rect2(8,176,131,22),Color("#efd5a8"),Color("#9d765c"),7)
	for x in [22,80]:
		rounded(Rect2(x,204,48,70),Color("#cfa88a"),Color("#97765e"),6)
		oval(Vector2(x+26,237),Vector2(5,5),Color("#735d51"))
	oval(Vector2(64,181),Vector2(42,10),Color("#624d60"))
	oval(Vector2(64,171),Vector2(31,19),Color("#676370"),Color("#454357"),3)
	oval(Vector2(64,158),Vector2(30,9),Color("#67b79c"),Color("#454357"),3)
	line(Vector2(38,175),Vector2(20,166),Color("#554c61"),6)
	rounded(Rect2(322,174,106,119),Color("#9b8070"),Color("#674d4c"),10)
	rounded(Rect2(317,167,115,18),Color("#efd5a8"),Color("#9d765c"),6)
	for x in [338,370,397]:
		rounded(Rect2(x,139,19,29),Color("#b4c6b5"),Color("#7b8881"),5)
		rounded(Rect2(x+1,134,17,6),GOLD,Color("#ab977d"),3)
	rounded(Rect2(333,201,84,74),Color("#d0a888"),Color("#99795f"),6)
	oval(Vector2(374,236),Vector2(8,5),Color("#765c53"))

func bathroom() -> void:
	for y in range(22,275,38):
		for x in range(0,440,55):
			draw_rect(Rect2(x,y,54,36),Color("#eef9fa15"),false,1.2)
	rounded(Rect2(19,204,120,85),Color("#eff5e5"),Color("#5e929f"),23,4)
	oval(Vector2(79,208),Vector2(59,20),Color("#cee7e6"),Color("#5e929f"),4)
	oval(Vector2(79,209),Vector2(48,13),Color("#7ec3d3"))
	line(Vector2(35,197),Vector2(35,172),Color("#768c9d"),5)
	draw_arc(Vector2(48,172),13,PI,TAU,20,Color("#768c9d"),5,true)
	for i in range(8):
		var p:=Vector2(41+(i*27)%76,198-(i%3)*11-sin(t*1.3+i)*5)
		oval(p,Vector2(9,9),Color("#dff8f4b0"),Color("#effffa"),1)
	rounded(Rect2(337,217,67,66),Color("#729aa8"),Color("#527985"),10)
	oval(Vector2(371,216),Vector2(44,17),Color("#f3eedc"),Color("#7895a0"),3)
	oval(Vector2(371,216),Vector2(26,9),Color("#acd8de"))
	oval(Vector2(371,157),Vector2(32,42),Color("#accad9"),Color("#f6e2b8"),5)
	line(Vector2(356,144),Vector2(376,131),Color("#f0ffff"),3)
	plant(401,275)

func garden() -> void:
	gradient_rect(Rect2(0,0,440,285),Color("#6ca9c6"),Color("#daf0d0"))
	oval(Vector2(348,61),Vector2(34,34),Color("#ffedb5"))
	for x in [42,100,258]: oval(Vector2(x,53+sin(x)*9),Vector2(49,16),Color("#e2f7eb"))
	for i in range(5):
		var x := float(i*99-20)
		oval(Vector2(x,225),Vector2(95,96),Color("#8db899"),Color("#769f8c"))
	gradient_rect(Rect2(0,265,440,135),Color("#85b58a"),Color("#4c876c"))
	oval(Vector2(218,333),Vector2(142,55),Color("#dbc2a2"),Color("#abc093"),5)
	for x in [29,402]:
		rounded(Rect2(x-13,152,26,141),Color("#967860"),Color("#6e6554"),7)
		for i in range(4): oval(Vector2(x+(i-1)*23,136+(i%2)*20),Vector2(42,54),Color("#76a785"),Color("#557f70"),2)
	for i in range(13):
		var x:=float((i*43+14)%440)
		var y:=284.0+(i*29)%105
		for k in range(4): oval(Vector2(x,y)+Vector2(cos(k*PI/2),sin(k*PI/2))*5,Vector2(4,4),Color("#f4d2db"))
		oval(Vector2(x,y),Vector2(3,3),Color("#ffe2a3"))
	for i in range(8): star(Vector2(20+(i*59)%410,68+(i*61)%215+sin(t+i)*5),3.0,GOLD)

func playroom() -> void:
	rounded(Rect2(22,170,113,115),Color("#796987"),Color("#62536e"),9)
	for y in [177,226]:
		rounded(Rect2(29,y,100,46),Color("#b99cbd"),Color("#84728d"),4)
	for x in [42,74,107]: rounded(Rect2(x,185,17,31),Color("#e3b47d"),Color("#ae885f"),4)
	oval(Vector2(73,250),Vector2(30,13),Color("#e0c2a8"),Color("#ab8e91"),3)
	rounded(Rect2(330,188,85,100),Color("#6c728e"),Color("#454961"),12)
	rounded(Rect2(337,196,71,48),Color("#374c68"),Color("#c2b4cb"),5)
	for i in range(4): star(Vector2(347+(i*17),217+(i%2)*8),5,Color("#f3d9a0"))
	oval(Vector2(355,262),Vector2(8,8),Color("#d58d97"))
	oval(Vector2(388,262),Vector2(8,8),Color("#a3d0be"))
	plant(409,283)

func crack_overlay(center:Vector2,wh:Vector2,level:int)->void:
	# Illustrated crack stages (birth_cracks.webp), tinted toward the
	# species light. Each stage fades in on its beat; never code lines.
	if level<=0: return
	var beats:=[0.0,Birth.CRACK_AT,Birth.CRACK2_AT,Birth.CRACK3_AT]
	var alpha:=1.0
	if mode=="birth":
		alpha=smoothstep(beats[level],beats[level]+.30,birth_elapsed)
		if alpha<=.01: return
	var tint:=Color(DATA.SPECIES[species].light).lerp(Color.WHITE,.55)
	tint.a=alpha
	var region:=Rect2(Vector2((level-1)*384,0),Vector2(384,384))
	draw_texture_rect_region(BIRTH_CRACKS,Rect2(center-wh*.5,wh),region,tint)

func shell_fragment(region:Rect2,upper:bool,center:Vector2,wh:Vector2,angle:float,sc:Vector2)->void:
	var seam:Array=Birth.SEAM
	var points:Array=seam.duplicate()
	if upper:
		points.reverse()
		points.push_front(Vector2(1,0))
		points.push_front(Vector2(0,0))
	else:
		points.append(Vector2(1,1))
		points.append(Vector2(0,1))
	var vertices:=PackedVector2Array()
	var uv:=PackedVector2Array()
	var tex_size:=Vector2(egg_atlas.get_size())
	for q in points:
		vertices.append((Vector2(q)-Vector2(.5,.5))*wh)
		uv.append((region.position+Vector2(q)*region.size)/tex_size)
	draw_set_transform(center*sc,angle,sc)
	draw_polygon(vertices,PackedColorArray([Color.WHITE]),uv,egg_atlas)
	# Only draw the rim across the egg's opaque width.
	var rim:=PackedVector2Array()
	for i in range(1,seam.size()-1):rim.append((Vector2(seam[i])-Vector2(.5,.5))*wh)
	draw_polyline(rim,Color(1,.96,.86,.9),2.4,true)

func draw_nest(sc:Vector2)->void:
	var nest:=Birth.NEST
	var region:Rect2=egg_regions[species] if egg_regions.size()==6 else Rect2()
	var h:=152.0
	var wh:=Vector2(h*region.size.x/maxf(1,region.size.y),h)
	var clock:float=Birth.DURATION if mode=="newborn" else birth_elapsed
	var pose:=Birth.sample(clock,species)
	var center:=nest-Vector2(0,h*.5)
	draw_set_transform(Vector2.ZERO,0,sc)
	oval(nest+Vector2(0,1),Vector2(wh.x*.43,9),Color(.21,.12,.05,.20))
	if mode=="egg" or clock<Birth.SPLIT_AT:
		var strength:float=clock if mode=="birth" else maxf(0,warm_until-t)
		var tilt:float=pose.tilt if mode=="birth" else sin(t*9.0)*.025*(float(cracks)/3.0+minf(strength,.8))
		draw_set_transform(nest*sc,tilt,sc)
		var before:=cracks
		if mode=="birth": cracks=pose.cracks
		egg(Vector2(0,-h*.5),h/128.0,true)
		cracks=before
		if mode=="egg" and warm_until>t and not reduce_motion:
			for i in range(6):
				var u:=1.0-clampf((warm_until-t)/1.2,0,1)
				var q:=Vector2(cos(i*TAU/6)*(wh.x*.48+8*u),-h*.55+sin(i*TAU/6)*h*.47-12*u)
				star(q,3.3*(1-u)+1.3,Color(1,.88,.55,1-u),4)
		draw_set_transform(Vector2.ZERO,0,sc)
		return
	# The cap is pushed up and tips aside. The cup remains on the nest,
	# occluding the baby's lower body until it jumps physically across the rim.
	var split:float=pose.split
	var light:=Color(DATA.SPECIES[species].light)
	for i in range(5):
		var falloff:=1.0-float(i)/6.0
		light.a=.043*split*falloff
		oval(nest-Vector2(0,55),Vector2(80-i*8,76-i*8),light)
	var baby_region:Rect2=growth_regions[species] if growth_regions.size()>=6 else pet_regions[species]
	var baby_tex:Texture2D=growth_atlas if growth_regions.size()>=6 else pet_atlas
	var baby_h:=140.0
	var baby_size:=Vector2(baby_h*baby_region.size.x/maxf(1,baby_region.size.y),baby_h)
	var feet:Vector2=pose.baby_feet
	var shape:Vector2=pose.baby_scale
	var glow_tint:=Color(DATA.SPECIES[species].light).lerp(Color.WHITE,.45)
	glow_tint.a=split*.65*(1.0-float(pose.leap))
	var interior_rect:=Rect2(center+Vector2(-wh.x*.40,-h*.19),Vector2(wh.x*.8,h*.60))
	draw_texture_rect_region(BIRTH_CRACKS,interior_rect,Rect2(Vector2(3*384,0),Vector2(384,384)),glow_tint)
	# The broken cap follows an arc, then lies to the left of the egg.
	var cap_center:=center+Vector2(-wh.x*.58*split,-h*.38*sin(PI*split)+h*.37*split)
	var cap_tilt:=-1.05*split
	var draw_baby:=func()->void:
		draw_set_transform(Vector2.ZERO,0,sc)
		var contact:float=pose.ground_contact
		oval(Vector2(feet.x,nest.y+8),Vector2(23+contact*9,5+contact*2),Color(.12,.08,.06,lerpf(.09,.29,contact)*float(pose.baby_alpha)))
		draw_set_transform(feet*sc,float(pose.baby_tilt),sc*shape)
		var rect:=Rect2(-baby_size.x*.5,-baby_h,baby_size.x,baby_h)
		if life!=null and growth_regions.size()>=6:
			life.prepare(species,0,baby_region,Vector2(baby_tex.get_size()))
			draw_mesh(life.update_mesh(),baby_tex,
				Transform2D(0.0,rect.size,0.0,rect.position),
				Color(1,1,1,pose.baby_alpha))
		else:
			draw_texture_rect_region(baby_tex,rect,baby_region,Color(1,1,1,pose.baby_alpha))
	shell_fragment(region,true,cap_center,wh,cap_tilt,sc)
	if float(pose.leap)>.18:
		shell_fragment(region,false,center,wh,0.0,sc)
		draw_baby.call()
	else:
		draw_baby.call()
		shell_fragment(region,false,center,wh,0.0,sc)
	draw_set_transform(Vector2.ZERO,0,sc)
	# Shell chips and light motes drift out as the cap breaks free.
	var u:=clampf((clock-Birth.SPLIT_AT)/.80,0,1)
	if u<1.0 and not reduce_motion:
		for i in range(8):
			var direction:=Vector2(cos(i*1.7),-absf(sin(i*1.7))-.3)
			var q:=Vector2(center.x,center.y-h*.18)+direction*(16+48*u)+Vector2(0,54*u*u)
			var c:=Color(DATA.SPECIES[species].light).lerp(Color.WHITE,.4)
			c.a=1.0-u
			star(q,3.4*(1.0-u)+1.2,c,4)

func egg(center: Vector2, scale_factor: float, crack_detail: bool) -> void:
	var base := Color(DATA.SPECIES[species].color)
	var light := Color(DATA.SPECIES[species].light)
	var dark := Color(DATA.SPECIES[species].dark)
	var p := center+Vector2(sin(t*3)*2,0)
	if crack_detail and cracks>0: p.x+=sin(t*12)*cracks
	if egg_atlas!=null and egg_regions.size()==6:
		var region:=egg_regions[species]
		var h:=128*scale_factor
		var w:=h*region.size.x/region.size.y
		draw_texture_rect_region(egg_atlas,Rect2(p-Vector2(w,h)/2,Vector2(w,h)),region)
		if cracks>0 and crack_detail: crack_overlay(p,Vector2(w,h),cracks)
		return
	oval(p,Vector2(48,65)*scale_factor,dark)
	oval(p+Vector2(0,-3)*scale_factor,Vector2(45,62)*scale_factor,base)
	oval(p+Vector2(-6,-10)*scale_factor,Vector2(36,48)*scale_factor,base.lightened(.18))
	oval(p+Vector2(-13,-25)*scale_factor,Vector2(18,22)*scale_factor,light.lightened(.2))
	oval(p+Vector2(7,4)*scale_factor,Vector2(27,30)*scale_factor,base.darkened(.08),light,2)
	sigil(p+Vector2(7,4)*scale_factor,19*scale_factor,light)
	star(p+Vector2(-24,20)*scale_factor,9*scale_factor,light)
	star(p+Vector2(22,-31)*scale_factor,6*scale_factor,light)
	if cracks>0 and crack_detail:
		crack_overlay(p,Vector2(96,130)*scale_factor,cracks)

func creature() -> void:
	var base := Color(DATA.SPECIES[species].color)
	var light := Color(DATA.SPECIES[species].light)
	var dark := Color(DATA.SPECIES[species].dark)
	var outline := dark.darkened(.24)
	oval(Vector2(0,102),Vector2(94,18),Color("#162d3a38"))
	oval(Vector2(0,102),Vector2(70,12),Color("#17273245"))
	# Curved tail, layered shading.
	oval(Vector2(70,44),Vector2(49,23),dark,outline)
	oval(Vector2(68,39),Vector2(46,19),base)
	match species:
		0:
			poly([Vector2(105,41),Vector2(122,13),Vector2(130,30),Vector2(144,34),Vector2(127,59)],light,outline)
			wings(base,dark,light,outline)
		1:
			poly([Vector2(106,43),Vector2(137,15),Vector2(126,43),Vector2(138,66)],light,outline)
			fins(base,dark,light,outline)
		2:
			poly([Vector2(105,44),Vector2(134,13),Vector2(152,28),Vector2(143,56)],light,outline)
		3:
			wings(base,Color("#7196b3"),Color("#f4fcff"),outline)
			oval(Vector2(112,42),Vector2(25,24),light,outline)
		4:
			oval(Vector2(110,40),Vector2(30,22),base,outline)
			oval(Vector2(126,35),Vector2(16,17),light,outline)
		5:
			oval(Vector2(111,38),Vector2(22,17),dark,outline)
			star(Vector2(130,28),13,light,5)
	# A magical aura becomes visible with each evolution.
	if stage>0:
		for i in range(stage*4):
			var a:=t*.7+i*TAU/(stage*4)
			star(Vector2(cos(a)*120,sin(a)*117-20),4+stage*2,light)
	# Body and paws.
	oval(Vector2(0,39),Vector2(73,66),dark,outline,3)
	oval(Vector2(0,34),Vector2(69,62),base)
	oval(Vector2(-12,24),Vector2(50,44),base.lightened(.10))
	oval(Vector2(0,48),Vector2(43,42),light,outline,2)
	oval(Vector2(-47,81),Vector2(28,19),base,outline,3)
	oval(Vector2(47,81),Vector2(28,19),base,outline,3)
	for s in [-1,1]:
		for i in range(3):
			line(Vector2(s*46+(i-1)*8,91),Vector2(s*46+(i-1)*8,97),dark,2)
		oval(Vector2(s*57,48),Vector2(15,23),base,outline,3)
	# Different species' silhouettes.
	match species:
		0:
			for s in [-1,1]:
				poly([Vector2(s*45,-90),Vector2(s*66,-132),Vector2(s*74,-96),Vector2(s*70,-70)],light,outline)
				poly([Vector2(s*66,-48),Vector2(s*100,-66),Vector2(s*87,-28),Vector2(s*65,-22)],base,outline)
		1:
			fins(base,dark,light,outline)
			oval(Vector2(0,-98),Vector2(14,23),light,outline)
		2:
			for s in [-1,1]:
				poly([Vector2(s*34,-78),Vector2(s*77,-146),Vector2(s*99,-105),Vector2(s*72,-67)],base,outline)
				line(Vector2(s*44,-87),Vector2(s*83,-130),light,4)
			poly([Vector2(-12,-100),Vector2(-3,-143),Vector2(26,-128),Vector2(15,-96)],light,outline)
		3:
			for s in [-1,1]:
				oval(Vector2(s*58,-75),Vector2(29,35),light,outline)
				oval(Vector2(s*64,-77),Vector2(17,22),base)
			oval(Vector2(1,-96),Vector2(28,25),light,outline)
		4,5:
			for s in [-1,1]:
				poly([Vector2(s*30,-77),Vector2(s*69,-138),Vector2(s*86,-65)],base,outline)
				poly([Vector2(s*44,-81),Vector2(s*66,-116),Vector2(s*74,-76)],light)
	# Main head.
	oval(Vector2(0,-43),Vector2(84,65),dark,outline,3)
	oval(Vector2(0,-48),Vector2(80,62),base)
	oval(Vector2(-9,-59),Vector2(65,48),base.lightened(.17))
	oval(Vector2(-26,-81),Vector2(31,11),light.lightened(.18))
	if species == 0:
		for x in [-19,0,19]: oval(Vector2(x,-93+abs(x)*.16),Vector2(6,8),dark)
	elif species == 4: star(Vector2(0,-85),13,Color("#fff5c6"),5)
	elif species == 5:
		oval(Vector2(0,-85),Vector2(11,12),light)
		oval(Vector2(5,-89),Vector2(10,10),base.lightened(.12))
	elif species == 1:
		oval(Vector2(0,-86),Vector2(9,13),light)
	elif species == 2: star(Vector2(0,-83),11,light,5)
	elif species == 3: star(Vector2(0,-84),10,Color("#fffef0"))
	# Expressive eyes with blink and sleep.
	var blink := fmod(t+1.7,5.2)>4.96
	var excited:=reaction_until>t and effect in ["cuddle","play","magic","bath"]
	var chewing:=reaction_until>t and effect=="food"
	for s in [-1,1]:
		var e:=Vector2(s*34,-48)
		if sleeping or blink or (excited and fmod(t*5,1.0)>.63):
			draw_arc(e,20,PI+0.18,TAU-0.18,24,outline,5,true)
		else:
			oval(e,Vector2(23,30),Color("#fffaf0"),outline,3)
			oval(e+Vector2(2,4),Vector2(16,23),dark.darkened(.42))
			oval(e+Vector2(2,6),Vector2(11,17),Color("#273346"))
			oval(e+Vector2(-4,-8),Vector2(7,8),Color.WHITE)
			oval(e+Vector2(9,13),Vector2(3,4),Color("#e6f8f3"))
			if sad: line(e+Vector2(-15,-32),e+Vector2(9,-39),outline,4)
			if mood=="tired": line(e+Vector2(-19,-10),e+Vector2(19,-10),base.darkened(.18),5)
		oval(e+Vector2(s*14,29),Vector2(13,7),Color("#eaa093b0"))
	oval(Vector2(0,-5),Vector2(39,24),light,outline,2)
	oval(Vector2(0,-15),Vector2(9,6),outline)
	if sleeping: oval(Vector2(0,5),Vector2(6,7),outline)
	elif chewing: oval(Vector2(0,5),Vector2(10,4+abs(sin(t*20))*7),outline)
	elif excited:
		oval(Vector2(0,5),Vector2(17,12),outline)
		oval(Vector2(0,9),Vector2(10,5),Color("#e18f9f"))
	elif sad: draw_arc(Vector2(0,14),13,PI,TAU,25,outline,3,true)
	else:
		draw_arc(Vector2(0,-4),15,0.15,PI-0.15,25,outline,3,true)
		oval(Vector2(0,8),Vector2(7,3),Color("#d68f93"))
	if sleeping:
		for i in range(3):
			draw_string(BOLD,Vector2(85+i*11,-92-i*18+sin(t*2+i)*4),"Z",HORIZONTAL_ALIGNMENT_LEFT,-1,17+i*4,Color("#fdf2d6"))

func wings(base: Color,dark: Color,light: Color,outline: Color) -> void:
	for s in [-1,1]:
		poly([Vector2(s*36,23),Vector2(s*107,-36),Vector2(s*122,17),Vector2(s*104,13),Vector2(s*104,43),Vector2(s*85,34),Vector2(s*66,57)],dark,outline)
		poly([Vector2(s*48,25),Vector2(s*103,-24),Vector2(s*108,11),Vector2(s*94,5),Vector2(s*92,32),Vector2(s*82,25),Vector2(s*62,45)],light)
		line(Vector2(s*62,35),Vector2(s*103,-20),base,3)

func fins(base: Color,dark: Color,light: Color,outline: Color) -> void:
	for s in [-1,1]:
		poly([Vector2(s*62,-64),Vector2(s*108,-91),Vector2(s*106,-58),Vector2(s*120,-40),Vector2(s*103,-23),Vector2(s*75,-15)],base,outline)
		for y in [-77,-43,-24]:
			line(Vector2(s*70,-37),Vector2(s*101,y),light,3)
