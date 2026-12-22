extends Control
class_name MagicArt

# Original procedural creature art with optional illustrated room atlas.
var species := 0
var room := 0
var mode := "pet"
var cracks := 0
var sleeping := false
var sad := false
var stage := 0
var reaction := ""
var reaction_until := 0.0
var reaction_start := 0.0
var effect := ""
var reveal_until := 0.0
var mood := "happy"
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
const BOLD = preload("res://fonts/Nunito_700Bold.ttf")
const ATLAS_PATH := "res://assets/rooms.webp"
const PET_ATLAS_PATH := "res://assets/pets.webp"
const EGG_ATLAS_PATH := "res://assets/eggs.webp"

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
	for i in range(48):
		var angle:=TAU*i/48.0
		circle_points.append(Vector2(cos(angle),sin(angle)))

func _process(delta: float) -> void:
	t += delta
	breath = sin(t*2.8)*0.025
	redraw_time += delta
	if redraw_time >= 1.0/30.0:
		redraw_time=0.0
		queue_redraw()

func oval(p: Vector2, r: Vector2, color: Color, border: Color = Color.TRANSPARENT, width := 2.5) -> void:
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

func react(kind: String, message: String) -> void:
	effect=kind
	reaction=message
	reaction_start=t
	reaction_until=t+2.1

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

func effects() -> void:
	var progress:=clampf((t-reaction_start)/2.1,0,1)
	var fade:=1.0-progress
	var color:=Color(DATA.SPECIES[species].light)
	color.a=fade
	for i in range(12):
		var a:=i*TAU/12+t*.9
		var p:=Vector2(220+cos(a)*(66+progress*105),232+sin(a)*(58+progress*68)-progress*34)
		var r:=maxf(2,7+sin(i+t*7)*3)
		match effect:
			"bath":
				oval(p,Vector2(r+4,r+4),Color(.82,.97,1,fade*.38),Color(.95,1,1,fade),1.5)
				oval(p+Vector2(-3,-3),Vector2(2,2),Color(1,1,1,fade))
			"cuddle","play": heart(p,r+3,Color(1,.56,.69,fade))
			"health":
				line(p-Vector2(r,0),p+Vector2(r,0),Color(.65,1,.8,fade),3)
				line(p-Vector2(0,r),p+Vector2(0,r),Color(.65,1,.8,fade),3)
			"food":
				oval(p,Vector2(r,r),Color(1,.65,.36,fade))
				line(p-Vector2(0,r),p-Vector2(3,r+4),Color(.54,.86,.52,fade),2)
			"magic": sigil(p,r+3,color)
			_: star(p,r,color)
	if effect=="food" and progress<.52:
		var p:=Vector2(218,235)-Vector2(0,30*(1-progress))
		oval(p,Vector2(18,15),Color("#e98a66"),Color("#80494a"),2)
		oval(p+Vector2(-5,-6),Vector2(5,4),Color("#ffd49f"))
		line(p-Vector2(0,15),p-Vector2(-5,22),Color("#4c815b"),3)

func ambient() -> void:
	var color:=Color(DATA.SPECIES[species].light)
	for i in range(13):
		var p:=Vector2(17+(i*73)%410,29+(i*47)%337+sin(t*.8+i)*14)
		color.a=0.15+0.35*pow((sin(t*1.5+i)+1.0)/2.0,3)
		star(p,2.3+(i%3)*.9,color)

func _draw() -> void:
	if size.x < 1.0 or size.y < 1.0: return
	var sc := size/Vector2(440,400)
	draw_set_transform(Vector2.ZERO,0,sc)
	if mode == "pet_icon" and pet_atlas!=null and pet_regions.size()==6:
		draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
		var region:=pet_regions[species]
		var scl:=minf((size.x-5)/region.size.x,(size.y-5)/region.size.y)
		var target:=region.size*scl
		draw_texture_rect_region(pet_atlas,Rect2((size-target)/2+Vector2(0,sin(t*2.5)*1.5),target),region)
		return
	if mode in ["egg_icon","pet_icon"]:
		draw_set_transform(size/2.0,0,Vector2.ONE*minf(size.x/170.0,size.y/220.0))
		egg(Vector2.ZERO,0.8,false)
		return
	if atlas!=null:
		var cell:=5 if mode=="egg" else clampi(room,0,4)
		var tile:=Vector2(atlas.get_size())/Vector2(3,2)
		var region:=Rect2(Vector2(cell%3, floori(float(cell)/3))*tile+Vector2.ONE*2,tile-Vector2.ONE*4)
		draw_texture_rect_region(atlas,Rect2(0,0,440,400),region)
		# Gentle interactive mood lighting overlays the original illustration.
		if sleeping and room==0: draw_rect(Rect2(0,0,440,400),Color("#26365755"))
	else:
		scene_background()
	ambient()
	if mode == "egg":
		draw_set_transform(Vector2(220,180)*sc,0,sc)
		for i in range(5):
			oval(Vector2(0,87),Vector2(68-i*8,14-i*1.6),Color(.26,.16,.17,.08))
		egg(Vector2(0,-9),1.48,true)
		draw_set_transform(Vector2.ZERO,0,sc)
	else:
		var bob := sin(t*2.6)*3.0
		var spin:=0.0
		var squash:=Vector2(1.0-breath*.4,1.0+breath)
		if reaction_until > t:
			bob -= abs(sin((t-reaction_start)*9))*18
			spin=sin((t-reaction_start)*10)*.045
			squash=Vector2(1.0+sin(t*13)*.025,1.0-sin(t*13)*.035)
		if sleeping:
			bob=sin(t*1.4)*2.0+13
			spin=.09
			squash=Vector2(1.05,.91+breath)
		var scale_factor := 1.03 + stage * 0.085
		draw_set_transform(Vector2(220,237+bob)*sc,spin,sc*scale_factor*squash)
		if pet_atlas!=null and pet_regions.size()==6: sprite_pet()
		else: creature()
		draw_set_transform(Vector2.ZERO,0,sc)
	if mode == "pet" and reaction_until > t:
		effects()
		rounded(Rect2(61,11,318,40),Color("#162c369e"),Color("#ffe4b6a0"),16)
		draw_string(BOLD,Vector2(69,37),reaction,HORIZONTAL_ALIGNMENT_CENTER,302,14,Color("#fff1d7"))
	if reveal_until>t:
		var u:=clampf(1.0-(reveal_until-t)/1.4,0,1)
		for i in range(20):
			var a:=i*TAU/20
			var p:=Vector2(220,230)+Vector2(cos(a),sin(a))*(40+u*175)
			star(p,maxf(2,14*(1-u)),Color(1,.91,.63,1-u),5)
		draw_rect(Rect2(0,0,440,400),Color(1,.94,.75,pow(1-u,4)*.83))

func sprite_pet() -> void:
	# Trim transparent margins, preserve aspect ratio and ground the baby on the rug.
	var region:=pet_regions[species]
	var h:=202.0
	var w:=h*region.size.x/region.size.y
	var rect:=Rect2(-w/2,-h+91,w,h)
	for i in range(6):
		oval(Vector2(0,84),Vector2(w*(.42-i*.038),17-i*1.6),Color(.05,.12,.16,.065))
	var modulate_color:=Color.WHITE
	if sleeping: modulate_color=Color("#cfdefa")
	if mood=="sad": modulate_color=Color("#dfdce6")
	# A bigger youngster/adult gains visible elemental aura, not just size.
	if stage>0:
		var light:=Color(DATA.SPECIES[species].light)
		for i in range(stage*6):
			var a:=TAU*i/(stage*6)+t*.6
			light.a=.65+.32*sin(t*3+i)
			sigil(Vector2(cos(a)*w*.66,sin(a)*97-17),4+stage*2,light)
	draw_texture_rect_region(pet_atlas,rect,region,modulate_color)
	if sleeping:
		for i in range(3):
			draw_string(BOLD,Vector2(w*.46+i*10,-100-i*19+sin(t*2+i)*5),"Z",HORIZONTAL_ALIGNMENT_LEFT,-1,16+i*4,Color("#fff8dd"))
	elif mood=="sad":
		# Weathered, floating tear cue makes the mood legible even on a small screen.
		var p:=Vector2(w*.42,-43+sin(t*2)*8)
		oval(p,Vector2(5,9),Color("#8fe2f0d9"),Color("#ffffff"),1)
	elif reaction_until>t and effect=="cuddle":
		heart(Vector2(w*.42,-88-sin(t*3)*6),11,Color("#fbb5cb"))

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
		if cracks>0 and crack_detail:
			var q: Array=[Vector2(-.36,-.08),Vector2(-.23,-.16),Vector2(-.15,.03),Vector2(.02,-.12),Vector2(.10,.05),Vector2(.22,-.12),Vector2(.35,-.06)]
			var pts:=PackedVector2Array()
			var glows:=PackedVector2Array()
			for j in range(mini(q.size(),cracks*2+1)):
				var pt:Vector2=p+q[j]*Vector2(w,h)
				pts.append(pt)
				glows.append(pt+Vector2(0,2.2))
			draw_polyline(glows,light,3.5,true)
			draw_polyline(pts,dark.darkened(.38),2.4,true)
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
		var q: Array = [Vector2(-41,-8),Vector2(-24,-18),Vector2(-18,2),Vector2(0,-17),Vector2(12,4),Vector2(24,-14),Vector2(42,-6)]
		var pts := PackedVector2Array()
		for j in range(mini(q.size(),cracks*2+1)): pts.append(p+q[j]*scale_factor)
		draw_polyline(pts,dark.darkened(.3),3*scale_factor,true)
		for i in range(cracks): star(p+Vector2((i-1)*58,-77)*scale_factor,8,GOLD)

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
