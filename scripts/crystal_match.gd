extends Control
const Pointer=preload("res://scripts/touch_pointer.gd")
const Games=preload("res://scripts/game_catalog.gd")
var pointer:=Pointer.new()
var difficulty:=1
var arena_skin:=-1
const State=preload("res://scripts/crystal_match_state.gd")
const Art=preload("res://scripts/arcade_art.gd")
const Props=preload("res://scripts/arcade_prop_art.gd")
const FONT=preload("res://fonts/Nunito_700Bold.ttf")
const TITLE=preload("res://fonts/Fraunces_700Bold.ttf")
const W:=428.0
const H:=470.0
const TOP:=67.0
const STEP:=54.0
const LEFT:=25.0
const GOLD:=Color("#ffdf93")
const PAPER:=Color("#fff6de")
signal scored(points:int)
signal cue(kind:String)
signal completed
var mode:="match"
var species:=0
var growth_stage:=0
var fixed_seed:=-1
var state:=State.new()
var chosen:=-1
var pressed:=-1
var drag_origin:=Vector2.ZERO
var drag_consumed:=false
var buffer_cell:=-1
var buffer_other:=-1
var buffer_age:=0.0
var finish_emitted:=false
var elapsed:=0.0
var score:int:
	get: return state.points
var active:bool:
	get: return state.active
	set(value): state.active=value
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_STOP
	clip_contents=true
	state.start(fixed_seed if fixed_seed>=0 else int(Time.get_ticks_usec())+randi(),difficulty)
func center(i:int)->Vector2: return Vector2(LEFT+(i%State.N+.5)*STEP,TOP+(i/State.N+.5)*STEP)
func cell(p:Vector2)->int:
	# Margem de 14px fora do tabuleiro: cristal da borda não exige
	# dedo cirúrgico, o toque gruda na célula da ponta.
	var q:=(p-Vector2(LEFT,TOP))/STEP
	if q.x<-.26 or q.y<-.26 or q.x>=State.N+.26 or q.y>=State.N+.26: return -1
	return clampi(floori(q.y),0,State.N-1)*State.N+clampi(floori(q.x),0,State.N-1)
func press_at(p:Vector2)->void:
	var i:=cell(p)
	if i<0 or state.phase!="idle" or not active: return
	if chosen==i: chosen=-1
	elif state.neighbor(chosen,i):
		state.request_swap(chosen,i);chosen=-1;cue.emit("crystal_swap")
	else: chosen=i
	queue_redraw()
func clear_gesture()->void:
	pressed=-1;chosen=-1;drag_consumed=false;buffer_cell=-1;buffer_other=-1;pointer.reset()
func begin_drag(p:Vector2)->void:
	pressed=cell(p) if active else -1
	drag_origin=p;drag_consumed=false
	# Já havia um cristal escolhido e tocou no vizinho: troca na hora,
	# no press, sem esperar soltar o dedo.
	if state.phase=="idle" and pressed>=0 and state.neighbor(chosen,pressed):
		if state.request_swap(chosen,pressed): cue.emit("crystal_swap")
		chosen=-1;drag_consumed=true
func move_drag(p:Vector2,force:bool=false)->void:
	if pressed<0 or drag_consumed: return
	var d:=p-drag_origin
	var main:=maxf(absf(d.x),absf(d.y))
	if main<16.0: return
	# Diagonal ambígua espera o dedo decidir (ao soltar, vale o eixo maior).
	if not force and minf(absf(d.x),absf(d.y))/main>.8 and main<30.0: return
	# Even a long fast swipe is a single adjacent exchange. Direction
	# locks once, not by where the finger happens to leave the board.
	drag_consumed=true
	var other:=pressed+(1 if d.x>0 else -1) if absf(d.x)>absf(d.y) else pressed+(State.N if d.y>0 else -State.N)
	if state.phase!="idle":
		# Arrastou durante a animação: guarda e executa quando liberar.
		buffer_cell=pressed;buffer_other=other;buffer_age=0
	elif state.neighbor(pressed,other) and state.request_swap(pressed,other): cue.emit("crystal_swap")
	chosen=-1
func end_drag(p:Vector2)->void:
	if pressed>=0 and not drag_consumed:
		move_drag(p,true)
		if not drag_consumed and cell(p)==pressed:
			if state.phase=="idle": press_at(p)
			else: buffer_cell=pressed;buffer_other=-1;buffer_age=0
	pressed=-1;drag_consumed=false
func _gui_input(event:InputEvent)->void:
	if not active or not is_processing(): return
	var ev:=pointer.read(event,size,Vector2(W,H))
	if ev.is_empty(): return
	match ev.phase:
		"down": begin_drag(ev.position)
		"move": move_drag(ev.position)
		"up": end_drag(ev.position)
		"cancel": clear_gesture()
	accept_event()
func _process(delta:float)->void:
	if finish_emitted: return
	elapsed+=delta
	var previous:=state.points
	var old_phase:=state.phase
	state.advance(minf(delta,.10))
	if buffer_cell>=0:
		buffer_age+=delta
		if buffer_age>.7: buffer_cell=-1;buffer_other=-1
		elif state.phase=="idle" and active:
			var cell_id:=buffer_cell
			var other:=buffer_other
			buffer_cell=-1;buffer_other=-1
			if other>=0:
				if state.neighbor(cell_id,other) and state.request_swap(cell_id,other): cue.emit("crystal_swap")
				chosen=-1
			else: press_at(center(cell_id))
	if state.points!=previous: scored.emit(state.points);cue.emit("win")
	if old_phase=="swap" and state.phase=="back": cue.emit("miss")
	if not state.active:
		finish_emitted=true;completed.emit()
	queue_redraw()
func txt(s:String,r:Rect2,fs:int,c:Color=PAPER,font:Font=FONT)->void:
	draw_string(font,r.position+Vector2(0,r.size.y*.5+fs*.34),s,HORIZONTAL_ALIGNMENT_CENTER,r.size.x,fs,c)
func box(r:Rect2,bg:Color,border:Color,radius:int)->void:
	var style:=StyleBoxFlat.new();style.bg_color=bg;style.border_color=border
	style.set_border_width_all(2);style.set_corner_radius_all(radius)
	draw_style_box(style,r)
func _draw()->void:
	if size.x<1 or size.y<1 or state.board.size()!=State.N*State.N: return
	draw_set_transform(Vector2.ZERO,0,size/Vector2(W,H))
	Art.scenario(self,Rect2(0,0,W,H),arena_skin if arena_skin>=0 else Games.realm(mode,difficulty))
	box(Rect2(9,6,410,51),Color("#1b2443ed"),Color("#bd995e"),12)
	txt("Cascata ×%d"%state.combo if state.combo>1 else "Meta",Rect2(13,10,162,43),17,GOLD)
	txt("%d / %d cristais"%[mini(state.cleared,state.goal),state.goal],Rect2(176,10,238,43),17,PAPER)
	box(Rect2(LEFT-4,TOP-4,STEP*State.N+8,STEP*State.N+8),Color("#142332e8"),Color("#d7b674"),10)
	for i in range(state.board.size()):
		var c:=center(i)
		var selected:=i==chosen or i==pressed
		var socket:=Rect2(c-Vector2.ONE*(STEP/2-2),Vector2.ONE*(STEP-4))
		Props.prop(self,socket,Props.TILE,Color.WHITE if selected else Color(.73,.81,.92))
		if selected:draw_rect(socket.grow(-1),GOLD,false,2.0)
	for i in range(state.board.size()):
		var p:=center(i)
		var fade:=1.0
		var radius:=21.5
		var u:=smoothstep(0,1,state.progress())
		if state.phase in ["swap","back"]:
			if i==state.first: p=p.lerp(center(state.second),u)
			elif i==state.second: p=p.lerp(center(state.first),u)
		if state.phase=="clear" and i in state.pending:
			fade=1.0-u;radius*=1+.22*sin(u*PI)
			draw_circle(p,26+8*u,Color(1,.9,.54,.24*(1-u)))
		if state.phase=="fall":
			p.y-=state.drops[i]*STEP*(1-u)
			if p.y<TOP+STEP*.25: continue
		Art.gem(self,p,radius,state.board[i],state.powers[i],fade)
	if state.phase=="clear":
		for i in state.effects:
			var p:=center(i);var k:int=state.powers[i]
			var c:=Color(1,.89,.53,(1-state.progress())*.9)
			if k==1: draw_line(Vector2(LEFT,p.y),Vector2(LEFT+STEP*State.N,p.y),c,7,true)
			elif k==2: draw_line(Vector2(p.x,TOP),Vector2(p.x,TOP+STEP*State.N),c,7,true)
			else: draw_circle(p,STEP*(.4+state.progress()*1.4),Color(c.r,c.g,c.b,c.a*.32))
	if state.phase=="renew": draw_rect(Rect2(LEFT,TOP,STEP*State.N,STEP*State.N),Color(1,.9,.6,(1-state.progress())*.32))
	box(Rect2(8,451,412,17),Color("#19223ee8"),Color.TRANSPARENT,5)
	txt(state.notice if not state.notice.is_empty() else "Troque cristais vizinhos.",Rect2(9,450,410,18),12,PAPER)
	draw_set_transform(Vector2.ZERO)
