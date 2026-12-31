extends Control
signal tapped(index:int)
const Pointer=preload("res://scripts/touch_pointer.gd")
var pointer:=Pointer.new()
const Art=preload("res://scripts/arcade_art.gd")
const Props=preload("res://scripts/arcade_prop_art.gd")
const FONT=preload("res://fonts/Nunito_700Bold.ttf")
const Pet=preload("res://scripts/pet_state.gd")
var species:=0
var arena_skin:=0
const RealmBlend=preload("res://scripts/arena_realm_blend.gd")
const Games=preload("res://scripts/game_catalog.gd")
var realm_blend:=RealmBlend.new()
func set_arena_level(level:int)->void:
	if realm_blend.target<0:realm_blend.reset(arena_skin)
	arena_skin=Games.realm("stars",level)
	realm_blend.change(arena_skin)
	queue_redraw()

var target:=-1
var remaining:=0.0
var window:=1.1
var chain:=0
var clock:=0.0
var last_hit:=-1
var hit_left:=0.0
var miss_left:=0.0
var missed:=-1
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_STOP
	clip_contents=true
func cell_rect(i:int)->Rect2:
	return Rect2(25+(i%3)*128,52+(i/3)*128,122,122)
func clear_gesture()->void:
	pointer.reset()
func press_at(p:Vector2)->void:
	for i in range(9):
		if cell_rect(i).has_point(p): tapped.emit(i);return
func _gui_input(event:InputEvent)->void:
	var ev:=pointer.read(event,size,Vector2(428,470))
	if ev.is_empty(): return
	if ev.phase=="down": press_at(ev.position)
	accept_event()
func set_target(i:int,seconds:float)->void:
	target=i;remaining=seconds;window=seconds
	queue_redraw()
func hit(i:int,good:bool)->void:
	if good: chain+=1;last_hit=i;hit_left=.42
	else: chain=0;missed=i;miss_left=.26
	queue_redraw()
func advance(delta:float,time_left:float)->void:
	clock+=delta;remaining=time_left
	realm_blend.advance(delta)
	hit_left=maxf(0,hit_left-delta);miss_left=maxf(0,miss_left-delta)
	queue_redraw()
func txt(message:String,r:Rect2,c:Color,fs:int)->void:
	draw_string(FONT,r.position+Vector2(0,r.size.y*.5+fs*.35),message,HORIZONTAL_ALIGNMENT_CENTER,r.size.x,fs,c)
func _draw()->void:
	if size.x<1 or size.y<1: return
	draw_set_transform(Vector2.ZERO,0,size/Vector2(428,470))
	realm_blend.draw(self,Rect2(0,0,428,470),arena_skin)
	var accent:=Color(Pet.SPECIES[species].color)
	draw_rect(Rect2(0,0,428,470),Color(0,.045,.07,.10))
	txt("Sequência ×%d"%chain if chain>1 else "Encontre o cristal luminoso",Rect2(12,8,404,37),Color("#ffebb0"),17)
	for i in range(9):
		var p:=cell_rect(i).get_center()
		var active:=i==target
		draw_circle(p+Vector2(0,5),48,Color("#061e28a0"))
		Props.prop(self,Rect2(p-Vector2.ONE*48,Vector2.ONE*96),Props.MEDALLION,Color.WHITE if active else Color(.72,.79,.83))
		if active:draw_arc(p,43,0,TAU,48,Color("#ffdf9b"),2,true)
		if active:
			var phase:=clampf(remaining/maxf(.01,window),0,1)
			draw_circle(p,46,Color(accent.r,accent.g,accent.b,.13+.10*sin(clock*7)))
			draw_arc(p,51,-PI/2,-PI/2+TAU*phase,64,Color("#fff0a2"),4,true)
			var bob:=sin(clock*6)*3
			Art.gem(self,p+Vector2(0,bob),31,species,0)
		else:
			# Empty carved sockets instead of nine identical system buttons.
			draw_circle(p,12,Color("#143236"))
			draw_arc(p,14,0,TAU,24,Color("#89a78d72"),1.5,true)
		if last_hit==i and hit_left>0:
			var u:=1-hit_left/.42
			draw_arc(p,29+28*u,0,TAU,32,Color(1,.92,.55,1-u),3,true)
			for k in range(7):
				var q:=p+Vector2.from_angle(k*TAU/7)*(23+35*u)
				draw_circle(q,3*(1-u)+1,Color(1,.94,.68,1-u))
		if missed==i and miss_left>0: draw_arc(p,49,0,TAU,40,Color(1,.37,.34,miss_left/.26),3,true)
	txt("Toque antes que o círculo se feche",Rect2(12,438,404,26),Color("#e9f5d6"),14)
	draw_set_transform(Vector2.ZERO)
