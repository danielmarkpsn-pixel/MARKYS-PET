extends Control
# An original hand-drawn rune board over the existing Encantics realm art.
signal tile_pressed(index:int)
const T=preload("res://scripts/trail_catalog.gd")
const Pet=preload("res://scripts/pet_state.gd")
const Art=preload("res://scripts/art.gd")
const Symbol=preload("res://scripts/element_symbol.gd")
const REALM=preload("res://assets/realm.webp")
const FONT=preload("res://fonts/Nunito_700Bold.ttf")
const GOLD:=Color("#ffdc91")
const PAPER:=Color("#fff4d4")
const STEP:=67.0
const OFFSET:=Vector2(9,9)
var run:Dictionary={}
var species:=0
var stage:=0
var marker:Control
var hint:=-1
var clock:=0.0
var tap_time:=0.0
var motion:Tween
var tile_styles:Dictionary={}

func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_STOP
	clip_contents=true
	marker=Art.new()
	marker.mode="pet_icon"
	marker.species=species
	marker.stage=stage
	marker.size=Vector2(62,62)
	marker.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(marker)
	if not run.is_empty(): marker.position=cell(int(run.pos)).get_center()-marker.size/2
	queue_redraw()

func cell(i:int)->Rect2:
	return Rect2(OFFSET+Vector2(i%T.N,i/T.N)*STEP+Vector2(2,2),Vector2.ONE*(STEP-4))

func set_run(value:Dictionary,animate:bool=true)->void:
	run=value.duplicate(true)
	hint=-1
	if not is_instance_valid(marker) or run.is_empty(): return
	var dest:=cell(int(run.pos)).get_center()-marker.size/2
	if motion!=null and motion.is_valid(): motion.kill()
	if animate and DisplayServer.get_name()!="headless":
		motion=create_tween()
		motion.tween_property(marker,"position",dest,.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tap_time=.16
	else: marker.position=dest
	queue_redraw()

func _process(delta:float)->void:
	clock+=delta
	tap_time=maxf(0,tap_time-delta)
	queue_redraw()

func _gui_input(event:InputEvent)->void:
	if run.is_empty() or tap_time>0: return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		var pos:Vector2=event.position
		for i in range(T.COUNT):
			if cell(i).has_point(pos):
				tile_pressed.emit(i)
				accept_event()
				return

func rounded(rect:Rect2,fill:Color,border:Color,radius:=8,width:=1)->void:
	var key:=str(fill)+str(border)+str(radius)+str(width)
	if not tile_styles.has(key):
		var style:=StyleBoxFlat.new()
		style.bg_color=fill
		style.border_color=border
		style.set_corner_radius_all(radius)
		style.set_border_width_all(width)
		tile_styles[key]=style
	draw_style_box(tile_styles[key],rect)

func text_at(rect:Rect2,value:String,color:Color,fs:int=12)->void:
	draw_string(FONT,Vector2(rect.position.x,rect.position.y+rect.size.y*.5+fs*.35),value,HORIZONTAL_ALIGNMENT_CENTER,rect.size.x,fs,color)

func crystal(p:Vector2,col:Color)->void:
	draw_colored_polygon(PackedVector2Array([p+Vector2(0,-18),p+Vector2(13,-4),p+Vector2(8,12),p+Vector2(0,19),p+Vector2(-8,12),p+Vector2(-13,-4)]),col)
	draw_colored_polygon(PackedVector2Array([p+Vector2(0,-18),p+Vector2(0,18),p+Vector2(-13,-4)]),col.lightened(.36))
	draw_line(p+Vector2(0,-18),p+Vector2(0,18),PAPER,1.2,true)
	draw_line(p+Vector2(-13,-4),p+Vector2(13,-4),col.lightened(.65),1.1,true)
	draw_circle(p+Vector2(15,-18),2.5,PAPER)

func draw_chest(p:Vector2)->void:
	var wood:=Color("#b87b4b")
	rounded(Rect2(p-Vector2(19,12),Vector2(38,27)),wood.darkened(.25),GOLD,5,2)
	rounded(Rect2(p-Vector2(19,14),Vector2(38,15)),wood,GOLD,5,2)
	draw_rect(Rect2(p-Vector2(12,14),Vector2(4,28)),GOLD)
	draw_rect(Rect2(p+Vector2(8,-14),Vector2(4,28)),GOLD)
	rounded(Rect2(p-Vector2(5,2),Vector2(10,10)),GOLD,Color("#815133"),2,1)
	draw_circle(p+Vector2(0,3),1.8,Color("#704d39"))

func _draw()->void:
	if run.is_empty(): return
	var layout:=T.board(run.region,run.variant)
	var accent:=Color(T.REGION_DATA[run.region].color)
	var area:=Rect2(Vector2.ZERO,Vector2(420,420))
	draw_texture_rect(REALM,area,false,Color(.48,.43,.57,1))
	rounded(area,Color("#1c122b55"),accent.darkened(.3),12,2)
	var player:int=run.pos
	for i in range(T.COUNT):
		var rect:=cell(i)
		var tile:String=layout[i]
		var center:=rect.get_center()
		var elem:=T.ELEMENTS.find(tile)
		var cost:=T.tile_cost(tile,species)
		var adjacent:=T.adjacent(player,i) and cost>0 and (tile!="O" or int(run.runes)==7) and cost<=int(run.steps)
		var fill:=Color("#2d3047ee")
		var edge:=Color("#6e607c")
		if tile=="#":
			fill=Color("#151728ed"); edge=Color("#3b3952")
		elif elem>=0:
			var col:=Color(Pet.SPECIES[elem].color)
			fill=col.darkened(.75); edge=col.darkened(.32)
		elif tile=="@": fill=Color("#344a44")
		elif tile=="O": fill=Color("#2f3959") if int(run.runes)==7 else Color("#2b2447")
		elif tile=="*" or tile=="+": fill=Color("#51423e")
		if adjacent: edge=accent.lightened(.24)
		if i==player: fill=accent.darkened(.64); edge=PAPER
		rounded(rect,fill,edge,9,2 if adjacent or player==i else 1)
		if tile=="#":
			for n in range(3):
				var p:=center+Vector2(-14+n*13,3+sin(i*2.0+n*3.2)*6)
				draw_colored_polygon(PackedVector2Array([p+Vector2(-8,8),p+Vector2(-10,-2),p+Vector2(-4,-13),p+Vector2(7,-10),p+Vector2(10,2),p+Vector2(8,8)]),Color("#46415b").lightened(n*.05))
				draw_line(p+Vector2(-4,-13),p+Vector2(0,5),Color("#756b81"),1.0,true)
		elif tile=="O":
			var open:=int(run.runes)==7
			var col:=GOLD if open else Color("#9f95ba")
			draw_arc(center,22,0,TAU,40,col,3,true)
			draw_arc(center,16,clock*.65,clock*.65+TAU*.76,32,col.lightened(.2),2,true)
			if not open:
				rounded(Rect2(center-Vector2(9,2),Vector2(18,14)),Color("#706183"),col,3,1)
				draw_arc(center-Vector2(0,3),6,PI,TAU,16,col,2,true)
			else: crystal(center,accent)
		elif tile=="*" and int(run.runes)&T.rune_bit(layout,i)==0:
			var float_y:=sin(clock*2.8+i)*1.6
			draw_circle(center,22,Color(accent,.16))
			crystal(center+Vector2(0,float_y),GOLD)
		elif tile=="+" and not run.chest:
			draw_chest(center)
		elif elem>=0:
			var col:=Color(Pet.SPECIES[elem].color)
			Symbol.paint(self,center,20,elem,col.lightened(.15))
			text_at(Rect2(rect.end-Vector2(17,18),Vector2(15,16)),str(cost),PAPER,12)
		elif tile=="@" and player!=i:
			draw_arc(center,13,0,TAU,24,accent.darkened(.05),2,true)
			draw_circle(center,4,accent)
		else:
			draw_circle(center,2.5,Color("#9285a5"))
		if hint==i:
			draw_rect(rect.grow(-3),GOLD,false,3)
			draw_circle(rect.position+Vector2(9,9),4,GOLD)
		if adjacent and i!=player:
			draw_circle(rect.end-Vector2(8,8),3,accent.lightened(.38))
