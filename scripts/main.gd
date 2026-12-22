extends Control

const Pet = preload("res://scripts/pet_state.gd")
const Art = preload("res://scripts/art.gd")
const Glyph = preload("res://scripts/glyph.gd")
const Arcade = preload("res://scripts/arcade.gd")
const Voice = preload("res://scripts/draco_voice.gd")
const GAME_INFO := {
	"stars":["Caça às estrelas","Reflexo • 20 segundos","Toque na estrela antes que ela mude!","★"],
	"catch":["Chuva de estrelas","Destreza • 30 segundos","Arraste o Draco e desvie das estrelas roxas.","✦"],
	"runner":["Bosque saltitante","Corrida • 35 segundos","Toque para pular e evitar os cristais.","▲"],
	"memory":["Pares encantados","Memória • 60 segundos","Revele as cartas e combine os seis pares.","◆"],
	"rhythm":["Melodia dos Dracos","Ritmo • 45 segundos","Observe as luzes e repita a sequência.","♫"],
}
const GAME_ORDER := ["stars","catch","runner","memory","rhythm"]
const MOOD_LABELS := {"happy":"Contente","sleep":"Dormindo","tired":"Com sono","angry":"Emburrado","cry":"Tristinho","attention":"Quer atenção","laugh":"Dando risada","cuddle":"Carinhoso"}
const MOOD_MESSAGES := {"tired":"Estou com soninho...","angry":"Quero cuidados!","cry":"Não estou me sentindo bem...","attention":"Ei! Brinca comigo!","sleep":"Zzz..."}
const REG = preload("res://fonts/Nunito_400Regular.ttf")
const BOLD = preload("res://fonts/Nunito_700Bold.ttf")
const DISPLAY_FONT = preload("res://fonts/Fraunces_700Bold.ttf")
const BG := Color("#112931")
const PANEL := Color("#24454b")
const PANEL_DARK := Color("#193941")
const CREAM := Color("#f9edd9")
const MUTED := Color("#b7cbc8")
const GOLD := Color("#f4cf8a")
const TEAL := Color("#a5ddc3")
const ROOM_NAMES := ["Quarto","Cozinha","Banho","Jardim","Jogos"]
const ROOM_GLYPHS := ["bed","food","bath","garden","game"]
const STAT_GLYPHS := ["food","bath","moon","hearts","health","magic"]
const CARE_EFFECTS := ["food","bath","sleep","play","health","magic"]
const STAT_COLORS := [Color("#e7aa6d"),Color("#87c8dc"),Color("#b8a7de"),Color("#e6a3b7"),Color("#8ed1ae"),Color("#c6a8df")]
var pet = Pet.new()
var screen := "select"
var room := 0
var selected := 0
var cracks := 0
var content: Control
var art: Control
var status_label: Label
var coin_label: Label
var level_label: Label
var stage_label: Label
var xp_fill: Panel
var bars: Array[Panel] = []
var values: Array[Label] = []
var action_buttons: Array[Button] = []
var name_field: LineEdit
var elapsed := 0.0
var save_tick := 0.0
var game_left := 0.0
var game_kind := "stars"
var arcade
var game_reward := 0
var mood_label: Label
var mood_current := ""
var mood_elapsed := 0.0
var attention_elapsed := 0.0
var voice_next := 0.0
var emotion_override := ""
var emotion_until := 0.0
var tickle_ready := 0.0
var voice_player: AudioStreamPlayer
var game_hits := 0
var game_target := -1
var game_cells: Array[Button] = []
var game_timer_label: Label
var game_score_label: Label
var last_game_target := -1
var game_next := 0.0
var sound_player: AudioStreamPlayer
var tune := AudioStreamWAV.new()
var rng := RandomNumberGenerator.new()
var status := ""
var cuddle_ready := 0.0
var active_tick := 0.0
var sleep_button: Button
const INCUBATION_SECONDS := 180.0
var incubation_elapsed := 0.0
var incubation_species := -1
var incubation_save_tick := 0.0
var incubation_label: Label
var incubation_fill: Panel
var incubation_hint: Label
var app_active := true
var collection_notice := ""
var wardrobe_notice := ""
var daily_notice := ""
var photo_pose := "happy"
var photo_notice := ""
var photo_art: Control
var photo_label: Label

func now() -> float:
	return Time.get_unix_time_from_system()

func _ready() -> void:
	rng.randomize()
	sound_player = AudioStreamPlayer.new()
	add_child(sound_player)
	voice_player=AudioStreamPlayer.new()
	voice_player.volume_db=-5
	add_child(voice_player)
	tune.format = AudioStreamWAV.FORMAT_16_BITS
	tune.mix_rate = 22050
	var bytes := PackedByteArray()
	bytes.resize(22050 / 5 * 2)
	for i in range(bytes.size()/2):
		var f := float(i)/22050.0
		var v := int(sin(TAU*(550.0*f+420.0*f*f))*exp(-f*16)*6500)
		bytes.encode_s16(i*2,v)
	tune.data = bytes
	sound_player.stream = tune
	sound_player.volume_db = -7
	if pet.load_save(now()):
		screen = "house"
		status = "Que bom que você voltou, %s!" % pet.pet_name
		load_incubation()
		redraw()
	else:
		load_incubation()
		redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		app_active=false
		if is_instance_valid(arcade): arcade.set_process(false)
		if is_instance_valid(voice_player): voice_player.stop()
		if incubation_species>=0: save_incubation()
		if pet.born:
			pet.advance(now())
			pet.save()
	if what == NOTIFICATION_APPLICATION_RESUMED:
		app_active=true
		if is_instance_valid(arcade): arcade.set_process(true)
		if pet.born:
			pet.advance(now())
			pet.save()
			refresh_stats()

func _process(delta: float) -> void:
	elapsed += delta
	if app_active and screen=="hatch": advance_incubation(delta)
	if app_active and pet.born and screen=="house" and is_instance_valid(art) and is_instance_valid(art.world):
		if not pet.sleeping: attention_elapsed+=delta
		mood_elapsed+=delta
		if mood_elapsed>=.5:
			mood_elapsed=0
			update_mood()
		active_tick+=delta
		if active_tick>=1.0:
			active_tick-=1.0
			if pet.sleeping and art.world.resting:
				pet.needs[2]=minf(100.0,float(pet.needs[2])+.75)
			elif not pet.sleeping:
				pet.needs[0]=maxf(0,float(pet.needs[0])-.065)
				pet.needs[1]=maxf(0,float(pet.needs[1])-.025)
				pet.needs[2]=maxf(0,float(pet.needs[2])-.065)
			refresh_stats()
	if pet.born:
		save_tick += delta
		if save_tick >= 10.0:
			save_tick = 0.0
			pet.advance(now())
			pet.save()
			refresh_stats()
	if screen == "game" and app_active:
		game_left = maxf(0.0,game_left-delta)
		if game_left <= 0.0:
			finish_game()
			return
		if game_kind=="stars":
			game_next -= delta
			if game_next <= 0.0: choose_target()
		if is_instance_valid(game_timer_label):
			game_timer_label.text = "%02d s" % ceili(game_left)

func palette() -> Color:
	return Color(Pet.SPECIES[selected].color)

func panel(rect: Rect2, color: Color, radius := 18, border := Color.TRANSPARENT, shadow := false) -> Panel:
	var p := Panel.new()
	p.position = rect.position
	p.size = rect.size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.border_color = border
	style.set_border_width_all(1 if border.a > 0 else 0)
	if shadow:
		style.shadow_color=Color("#0b1d2860")
		style.shadow_size=5
		style.shadow_offset=Vector2(0,4)
	p.add_theme_stylebox_override("panel",style)
	content.add_child(p)
	return p

func label(rect: Rect2, line: String, fs := 18, color := CREAM, font: Font = REG, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.position=rect.position
	l.size=rect.size
	l.text=line
	l.add_theme_font_override("font",font)
	l.add_theme_font_size_override("font_size",fs)
	l.add_theme_color_override("font_color",color)
	l.horizontal_alignment=align
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	l.clip_text=true
	l.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	content.add_child(l)
	return l

func button(rect: Rect2, title: String, callback: Callable, fill := TEAL, font_color := BG, fs := 19, radius := 16) -> Button:
	var b := Button.new()
	b.position=rect.position
	b.size=rect.size
	b.text=title
	b.focus_mode=Control.FOCUS_NONE
	b.add_theme_font_override("font",BOLD)
	b.add_theme_font_size_override("font_size",fs)
	for state in ["normal","hover","pressed","disabled"]:
		var s := StyleBoxFlat.new()
		s.bg_color=fill if state=="normal" else fill.lightened(.09) if state=="hover" else fill.darkened(.10) if state=="pressed" else Color("#3d5359")
		s.set_corner_radius_all(radius)
		s.border_color=fill.lightened(.25)
		s.set_border_width_all(1 if state!="disabled" else 0)
		s.shadow_color=Color("#0b1d2870")
		s.shadow_size=3 if state!="pressed" else 0
		s.shadow_offset=Vector2(0,3)
		b.add_theme_stylebox_override(state,s)
	b.add_theme_color_override("font_color",font_color)
	b.add_theme_color_override("font_hover_color",font_color)
	b.add_theme_color_override("font_pressed_color",font_color)
	b.add_theme_color_override("font_disabled_color",MUTED)
	b.pressed.connect(callback)
	content.add_child(b)
	return b

func glyph(rect: Rect2, kind: String, tint: Color=GOLD, fill: Color=Color.TRANSPARENT) -> Control:
	var g:=Glyph.new()
	g.position=rect.position
	g.size=rect.size
	g.kind=kind
	g.tint=tint
	g.fill=fill
	content.add_child(g)
	return g

func room_hotspot(rect: Rect2, kind: String, callback: Callable) -> void:
	button(rect,"",callback,Color("#163540c9"),CREAM,14,24)
	glyph(Rect2(rect.position+Vector2(9,9),rect.size-Vector2(18,18)),kind,GOLD)

func make_art(rect: Rect2, spec: int, mode: String, which_room: int = 0) -> Control:
	var a := Art.new()
	a.position=rect.position
	a.size=rect.size
	a.species=spec
	a.mode=mode
	a.room=which_room
	a.clip_contents=true
	content.add_child(a)
	return a

func redraw() -> void:
	if is_instance_valid(content):
		remove_child(content)
		content.queue_free()
	content = Control.new()
	content.size=Vector2(480,900)
	add_child(content)
	bars.clear()
	values.clear()
	action_buttons.clear()
	game_cells.clear()
	arcade=null
	mood_label=null
	photo_art=null
	photo_label=null
	art=null
	status_label=null
	coin_label=null
	level_label=null
	stage_label=null
	xp_fill=null
	sleep_button=null
	incubation_label=null
	incubation_fill=null
	incubation_hint=null
	if DisplayServer.get_name()!="headless":
		DisplayServer.screen_set_keep_on(screen=="hatch")
	panel(Rect2(0,0,480,900),BG,0)
	# Dark layered backdrop and thin gilded outline.
	panel(Rect2(9,10,462,880),Color("#19343d"),27,Color("#78806d"))
	panel(Rect2(16,17,448,866),BG,23,Color("#476268"))
	match screen:
		"select": draw_select()
		"hatch": draw_hatch()
		"name": draw_name()
		"house": draw_house()
		"game": draw_game()
		"arcade_menu": draw_arcade_menu()
		"settings": draw_settings()
		"result": draw_result()
		"collection": draw_collection()
		"wardrobe": draw_wardrobe()
		"daily": draw_daily()
		"photo": draw_photo()

func brand(subtitle: String) -> void:
	label(Rect2(26,39,428,72),"Encantics",47,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	glyph(Rect2(30,63,26,26),"magic",GOLD)
	glyph(Rect2(424,63,26,26),"magic",GOLD)
	label(Rect2(35,120,410,24),subtitle,16,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)

func footer(line: String) -> void:
	label(Rect2(25,852,430,25),line,13,MUTED,REG,HORIZONTAL_ALIGNMENT_CENTER)

func draw_select() -> void:
	brand("O DESPERTAR DOS DRACOS")
	label(Rect2(25,158,430,44),"Escolha seu ovo",27,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(25,195,430,26),"Seis Dracos elementais. Escolha seu ovo.",16,MUTED,REG,HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(6):
		var x:=30+(i%2)*215
		var y:=242+floori(float(i)/2.0)*169
		var is_selected:=i==selected
		var col:=Color(Pet.SPECIES[i].color)
		panel(Rect2(x,y,205,155),PANEL if is_selected else PANEL_DARK,20,col if is_selected else Color("#345059"),true)
		var icon := make_art(Rect2(x+8,y+5,90,108),i,"pet_icon")
		icon.small=true
		label(Rect2(x+93,y+22,105,30),Pet.SPECIES[i].element,17,col,BOLD)
		label(Rect2(x+93,y+53,105,25),Pet.SPECIES[i].name,16,CREAM,BOLD)
		label(Rect2(x+8,y+115,189,24),"ESCOLHIDO" if is_selected else "Toque para escolher",12,GOLD if is_selected else MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		var hit:=Button.new()
		hit.position=Vector2(x,y)
		hit.size=Vector2(205,155)
		hit.flat=true
		hit.focus_mode=Control.FOCUS_NONE
		var transparent_style:=StyleBoxEmpty.new()
		for s in ["normal","hover","pressed","focus"]: hit.add_theme_stylebox_override(s,transparent_style)
		hit.pressed.connect(func(): selected=i; ping(); redraw())
		content.add_child(hit)
	button(Rect2(32,759,416,64),"Retomar incubação" if incubation_species==selected and incubation_elapsed>0 else "Incubar ovo",start_incubation,palette(),BG,22)
	footer("Sua jornada começa aqui.")

func incubation_path() -> String:
	return pet.save_path+".egg"

func save_incubation() -> void:
	if incubation_species<0: return
	var path:=incubation_path()
	var f:=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if f==null: return
	f.store_string(JSON.stringify({"species":incubation_species,"elapsed":incubation_elapsed}))
	f.close()
	DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".tmp"),ProjectSettings.globalize_path(path))

func load_incubation() -> void:
	if not FileAccess.file_exists(incubation_path()): return
	var f:=FileAccess.open(incubation_path(),FileAccess.READ)
	if f==null: return
	var d=JSON.parse_string(f.get_as_text())
	if not d is Dictionary: return
	incubation_species=clampi(int(d.get("species",0)),0,5)
	if pet.born and pet.owns(incubation_species):
		incubation_species=-1
		DirAccess.remove_absolute(ProjectSettings.globalize_path(incubation_path()))
		return
	selected=incubation_species
	incubation_elapsed=clampf(float(d.get("elapsed",0)),0,INCUBATION_SECONDS)
	cracks=clampi(floori(incubation_elapsed/INCUBATION_SECONDS*3),0,3)
	screen="name" if incubation_elapsed>=INCUBATION_SECONDS else "hatch"

func start_incubation() -> void:
	if pet.born and (pet.owns(selected) or pet.coins<Pet.EGG_PRICE):
		collection_notice="Você já tem esse Draco." if pet.owns(selected) else "Jogue para conseguir mais moedas."
		screen="collection"
		redraw()
		return
	if incubation_species!=selected:
		incubation_species=selected
		incubation_elapsed=0
	incubation_save_tick=0
	cracks=clampi(floori(incubation_elapsed/INCUBATION_SECONDS*3),0,3)
	screen="name" if incubation_elapsed>=INCUBATION_SECONDS else "hatch"
	save_incubation()
	ping()
	redraw()

func advance_incubation(seconds: float) -> void:
	if not app_active or screen!="hatch" or seconds<=0: return
	incubation_elapsed=minf(INCUBATION_SECONDS,incubation_elapsed+seconds)
	incubation_save_tick+=seconds
	cracks=clampi(floori(incubation_elapsed/INCUBATION_SECONDS*3),0,3)
	if is_instance_valid(art): art.cracks=cracks
	if is_instance_valid(incubation_label):
		var remaining:=maxi(0,ceili(INCUBATION_SECONDS-incubation_elapsed))
		incubation_label.text="%02d:%02d" % [remaining/60,remaining%60]
		incubation_fill.size.x=400*incubation_elapsed/INCUBATION_SECONDS
	if incubation_save_tick>=5.0:
		incubation_save_tick=0
		save_incubation()
	if incubation_elapsed>=INCUBATION_SECONDS:
		save_incubation()
		screen="name"
		ping()
		redraw()

func draw_hatch() -> void:
	brand("O DESPERTAR DOS DRACOS")
	label(Rect2(20,151,440,41),"Ovo de "+Pet.SPECIES[selected].element,28,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	panel(Rect2(20,214,440,400),PANEL,14,Color("#597476"))
	art=make_art(Rect2(20,214,440,400),selected,"egg")
	art.cracks=cracks
	incubation_hint=label(Rect2(30,623,420,31),"Mantenha Encantics aberto para incubar",16,CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var remaining:=maxi(0,ceili(INCUBATION_SECONDS-incubation_elapsed))
	incubation_label=label(Rect2(30,661,420,49),"%02d:%02d" % [remaining/60,remaining%60],34,GOLD,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	panel(Rect2(40,719,400,12),Color("#38545c"),6)
	incubation_fill=panel(Rect2(40,719,maxf(1,400*incubation_elapsed/INCUBATION_SECONDS),12),palette(),6)
	button(Rect2(32,759,416,64),"Aquecer o ovo",hatch,palette(),BG,21)
	footer("O tempo pausa fora do aplicativo.")
	button(Rect2(24,31,77,32),"Voltar",func(): save_incubation(); screen="collection" if pet.born else "select"; redraw(),PANEL,CREAM,13,10)
	var tap:=Button.new()
	tap.position=Vector2(20,214)
	tap.size=Vector2(440,400)
	tap.flat=true
	tap.focus_mode=Control.FOCUS_NONE
	for s in ["normal","hover","pressed","focus"]: tap.add_theme_stylebox_override(s,StyleBoxEmpty.new())
	tap.pressed.connect(hatch)
	content.add_child(tap)

func hatch() -> void:
	if screen!="hatch": return
	ping()
	if is_instance_valid(art): art.warm_until=art.t+1.2
	if is_instance_valid(incubation_hint): incubation_hint.text="O ovo sentiu o calor do seu carinho!"

func draw_name() -> void:
	brand("UMA NOVA AMIZADE")
	label(Rect2(25,150,430,44),"Seu Draco nasceu!",31,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	art=make_art(Rect2(20,211,440,400),selected,"pet",3)
	art.reveal_until=art.t+1.4
	label(Rect2(28,626,424,34),Pet.SPECIES[selected].kind,21,palette(),BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(32,663,416,31),"Como seu Draco vai se chamar?",17,MUTED,BOLD)
	name_field=LineEdit.new()
	name_field.position=Vector2(32,700)
	name_field.size=Vector2(416,55)
	name_field.add_theme_font_override("font",BOLD)
	name_field.add_theme_font_size_override("font_size",22)
	name_field.max_length=18
	name_field.text=Pet.SPECIES[selected].name
	name_field.placeholder_text="Nome do seu Draco"
	var s:=StyleBoxFlat.new()
	s.bg_color=PANEL
	s.border_color=TEAL
	s.set_border_width_all(2)
	s.set_corner_radius_all(14)
	s.content_margin_left=17
	name_field.add_theme_stylebox_override("normal",s)
	content.add_child(name_field)
	name_field.text_submitted.connect(func(_s): adopt())
	button(Rect2(32,770,416,62),"Ir para casa",adopt,palette(),BG,21)
	footer("Cuide do seu Draco e desperte sua magia.")

func adopt() -> void:
	if screen!="name": return
	if pet.born:
		if not pet.adopt_extra(selected,name_field.text,now()):
			collection_notice="Você precisa de %d moedas para receber este Draco." % Pet.EGG_PRICE
			screen="collection"
			redraw()
			return
	else: pet.start(selected,name_field.text,now())
	if pet.save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(incubation_path()))
		incubation_species=-1
		incubation_elapsed=0
	attention_elapsed=0
	emotion_until=0
	mood_current=""
	screen="house"
	status="Bem-vindo ao seu novo lar!"
	room=0
	ping()
	redraw()

func draw_house() -> void:
	label(Rect2(25,26,304,39),pet.pet_name,28,CREAM,DISPLAY_FONT)
	stage_label=label(Rect2(26,64,177,24),"%s · %s" % [Pet.SPECIES[pet.species].element,pet.stage()],15,MUTED,BOLD)
	panel(Rect2(334,27,89,35),Color("#3e4b46"),14,Color("#9e936b"))
	glyph(Rect2(340,35,19,19),"coin",GOLD)
	coin_label=label(Rect2(363,27,53,35),str(pet.coins),18,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(422,27,37,35),"",func(): screen="settings"; redraw(),PANEL,CREAM,18,12)
	glyph(Rect2(429,32,24,24),"gear",GOLD)
	button(Rect2(208,65,83,25),"Coleção",open_collection,PANEL,CREAM,12,8)
	button(Rect2(296,65,77,25),"Diário",open_daily,PANEL,CREAM,12,8)
	button(Rect2(378,65,80,25),"Foto",open_photo,PANEL,CREAM,12,8)
	level_label=label(Rect2(26,90,430,20),"Nível %d   •   %d / 100 XP" % [pet.level(),pet.xp%100],13,TEAL,BOLD)
	panel(Rect2(26,114,428,7),Color("#35525b"),4)
	xp_fill=panel(Rect2(26,114,428*float(pet.xp%100)/100.0,7),TEAL,4)
	for i in range(6):
		var x:=25+(i%3)*145
		var y:=137+floori(float(i)/3.0)*50
		panel(Rect2(x,y,140,46),PANEL,12)
		glyph(Rect2(x+6,y+4,17,17),STAT_GLYPHS[i],STAT_COLORS[i])
		label(Rect2(x+27,y+4,67,20),Pet.STAT_NAMES[i],12,CREAM,BOLD)
		var value:=label(Rect2(x+91,y+4,43,20),"%d%%" % roundi(pet.needs[i]),12,STAT_COLORS[i],BOLD,HORIZONTAL_ALIGNMENT_RIGHT)
		values.append(value)
		panel(Rect2(x+8,y+28,124,7),Color("#36535b"),4)
		var bar:=panel(Rect2(x+8,y+28,124*float(pet.needs[i])/100.0,7),STAT_COLORS[i],4)
		bars.append(bar)
	label(Rect2(25,242,170,27),ROOM_NAMES[room].to_upper(),14,GOLD,BOLD,HORIZONTAL_ALIGNMENT_LEFT)
	mood_label=label(Rect2(191,242,264,27),"",14,TEAL,BOLD,HORIZONTAL_ALIGNMENT_RIGHT)
	panel(Rect2(20,275,440,400),PANEL,10,Color("#557277"))
	art=make_art(Rect2(20,275,440,400),pet.species,"pet",room)
	art.sleeping=pet.sleeping
	art.sad=pet.needs[0]<25 or pet.needs[3]<25
	art.mood="sad" if art.sad else "tired" if pet.needs[2]<28 else "happy"
	art.stage=0 if pet.level()<3 else 1 if pet.level()<8 else 2
	art.cosmetic_style=pet.worn
	art.enable_world()
	art.world.interaction.connect(on_world_interaction)
	art.world.instruction.connect(func(message): feedback(message,false))
	art.world.exertion.connect(on_exertion)
	art.world.set_sleeping(pet.sleeping)
	var hints:=["Toque no chão para andar. Segure seu Draco!","Arraste a fruta até a boca do Draco.","Arraste e esfregue o sabonete no Draco.","Arremesse a bola e veja seu Draco perseguir.","Jogue com a bola ou entre no minigame."]
	status_label=label(Rect2(26,680,428,34),status if not status.is_empty() else hints[room],14,CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	match room:
		0:
			sleep_button=button(Rect2(26,720,211,66),"Acordar" if pet.sleeping else "Dormir",toggle_sleep,STAT_COLORS[2],BG,19)
			button(Rect2(244,720,210,66),"Pular",func(): art.world.jump(),PANEL,CREAM,19)
		1:
			button(Rect2(26,720,211,66),"Fruta • 5 M",func(): choose_object("fruit"),STAT_COLORS[0],BG,18)
			button(Rect2(244,720,210,66),"Banquete • 12 M",func(): choose_object("banquet"),PANEL,CREAM,17)
		2:
			button(Rect2(26,720,211,66),"Sabonete",func(): choose_object("soap"),STAT_COLORS[1],BG,19)
			button(Rect2(244,720,210,66),"Poção • 8 M",func(): choose_object("potion"),PANEL,CREAM,18)
		3:
			button(Rect2(26,720,211,66),"Bola",func(): choose_object("ball"),STAT_COLORS[3],BG,19)
			button(Rect2(244,720,210,66),"Pluma de cócegas",func(): choose_object("feather"),PANEL,CREAM,17)
		4:
			button(Rect2(26,720,183,66),"Cristal mágico",func(): choose_object("magic"),STAT_COLORS[3],BG,16)
			button(Rect2(216,720,238,66),"Minijogos (5)",open_arcade,GOLD,BG,18)
	# Feed the visual simulation with the saved creature's actual needs.
	refresh_stats()
	for i in range(5):
		var x:=23+87*i
		var fore:=BG if room==i else CREAM
		button(Rect2(x,805,84,67),"",func(): room=i; status=""; redraw(); ping(),TEAL if room==i else PANEL,fore,14,13)
		glyph(Rect2(x+28,812,28,28),ROOM_GLYPHS[i],fore)
		label(Rect2(x+2,842,80,22),ROOM_NAMES[i],13,fore,BOLD,HORIZONTAL_ALIGNMENT_CENTER)

func choose_object(kind: String) -> void:
	if not is_instance_valid(art) or not is_instance_valid(art.world): return
	if pet.sleeping:
		feedback("Acorde seu Draco antes de brincar.",false)
		return
	art.world.select_prop(kind)
	match kind:
		"soap": feedback("Esfregue o sabonete no corpo do Draco.",false)
		"ball": feedback("Arraste a bola e solte para arremessar.",false)
		"feather": feedback("Passe a pluma para fazer cócegas!",false)
		"magic": feedback("Arraste o cristal até seu Draco.",false)
		_: feedback("Arraste o item até a boca do Draco.",false)

func on_exertion(distance: float) -> void:
	if not pet.born or pet.sleeping: return
	var amount:=clampf(distance/150.0,0.25,2)
	pet.needs[2]=maxf(0,float(pet.needs[2])-amount*.65)
	pet.needs[0]=maxf(0,float(pet.needs[0])-amount*.3)
	if room==3: pet.needs[1]=maxf(0,float(pet.needs[1])-amount*.6)
	refresh_stats()

func on_world_interaction(kind: String) -> void:
	attention_elapsed=0
	match kind:
		"fruit": care(0,22,5,"Mmm! Fruta deliciosa!")
		"banquet": care(0,48,12,"Barriguinha cheia!")
		"bath": care(1,32,0,"O pelo e as escamas estão limpos!")
		"potion": care(4,25,8,"Saúde renovada!")
		"magic": care(5,24,0,"A magia do Draco ficou mais forte!")
		"cuddle": cuddle()
		"tickle": tickle()
		"wake": toggle_sleep()
		"settled": feedback("Seu Draco se aninhou. Energia recuperando.",false); vocalize("sleep")
		"jump":
			vocalize("jump")
			pet.needs[2]=maxf(0,float(pet.needs[2])-1.2)
			pet.needs[0]=maxf(0,float(pet.needs[0])-.4)
			refresh_stats()
		"ball_hit":
			if pet.sleeping or pet.needs[2]<1: return
			pet.care(3,5,0,3)
			pet.needs[2]=maxf(0,float(pet.needs[2])-1.4)
			pet.needs[0]=maxf(0,float(pet.needs[0])-.6)
			pet.needs[1]=maxf(0,float(pet.needs[1])-(2.2 if room==3 else .8))
			pet.save()
			refresh_stats()
			feedback("Seu Draco chutou a bola!",true,"play")

func refresh_stats() -> void:
	if screen!="house": return
	for i in range(bars.size()):
		if is_instance_valid(bars[i]):
			bars[i].size.x=124*float(pet.needs[i])/100.0
			values[i].text="%d%%" % roundi(pet.needs[i])
	if is_instance_valid(coin_label): coin_label.text=str(pet.coins)
	if is_instance_valid(level_label): level_label.text="Nível %d   •   %d / 100 XP" % [pet.level(),pet.xp%100]
	if is_instance_valid(xp_fill): xp_fill.size.x=428*float(pet.xp%100)/100.0
	if is_instance_valid(stage_label): stage_label.text="%s · %s" % [Pet.SPECIES[pet.species].element,pet.stage()]
	if is_instance_valid(art):
		art.sleeping=pet.sleeping
		art.sad=pet.current_mood(attention_elapsed)=="cry"
		art.mood=emotion_override if elapsed<emotion_until and not pet.sleeping else pet.current_mood(attention_elapsed)
		art.stage=0 if pet.level()<3 else 1 if pet.level()<8 else 2
		art.cosmetic_style=pet.worn
		art.hunger=pet.needs[0]
		art.hygiene=pet.needs[1]
		art.energy=pet.needs[2]
		art.health=pet.needs[4]
		art.magic_power=pet.needs[5]
		if is_instance_valid(art.world):
			art.world.energy=pet.needs[2]
			art.world.speed_scale=lerpf(.46,1.0,clampf(float(pet.needs[2])/75.0,0,1))
			art.world.set_sleeping(pet.sleeping)
	if is_instance_valid(mood_label) and is_instance_valid(art): mood_label.text=MOOD_LABELS.get(art.mood,"Contente")
	if is_instance_valid(sleep_button): sleep_button.text="Acordar" if pet.sleeping else "Dormir"
	if pet.save_error and is_instance_valid(status_label):
		status_label.text="Não foi possível salvar. Tente novamente."

func feedback(message: String, celebrate := true, effect: String="magic") -> void:
	status=message
	if is_instance_valid(status_label): status_label.text=message
	if is_instance_valid(art) and celebrate:
		art.react(effect,message)
	if celebrate:
		attention_elapsed=0
		var voice_kind: String = {"food":"eat","cuddle":"cuddle","play":"laugh","bath":"happy","health":"happy","magic":"happy","tickle":"laugh"}.get(effect,"happy")
		express("laugh" if effect in ["play","tickle"] else "cuddle" if effect=="cuddle" else "happy",2.0,voice_kind)

func care(stat: int, amount: float, cost: int, message: String) -> void:
	pet.advance(now())
	if pet.sleeping and stat!=2:
		feedback("Acorde seu Draco antes de cuidar dele.",false)
		return
	if pet.coins<cost:
		feedback("Jogue para conseguir mais moedas.",false)
		return
	var old_stage: String=pet.stage()
	if pet.care(stat,amount,cost):
		if stat==3 or stat==5: pet.needs[2]=maxf(0.0,pet.needs[2]-4)
		if pet.stage()!=old_stage: message="Uma nova fase: "+pet.stage()+"!"
		pet.save()
		refresh_stats()
		feedback(message,true,CARE_EFFECTS[stat])
	else: feedback("Essa necessidade está completa.",false)

func vocalize(kind: String) -> void:
	if not app_active or not pet.sound or DisplayServer.get_name()=="headless" or not is_instance_valid(voice_player): return
	voice_player.stream=Voice.voice(kind,pet.species)
	voice_player.play()

func express(mood: String,duration:float,sound_kind:String) -> void:
	emotion_override=mood
	emotion_until=elapsed+duration
	vocalize(sound_kind)
	voice_next=elapsed+3
	refresh_stats()

func update_mood() -> void:
	var next: String = emotion_override if elapsed<emotion_until and not pet.sleeping else pet.current_mood(attention_elapsed)
	if is_instance_valid(art): art.mood=next
	if is_instance_valid(mood_label): mood_label.text=MOOD_LABELS.get(next,"Contente")
	if next!=mood_current:
		mood_current=next
		if elapsed>=voice_next and next in ["tired","angry","cry","attention"]:
			vocalize(next)
			voice_next=elapsed+14
			if is_instance_valid(status_label): status_label.text=MOOD_MESSAGES.get(next,"")
	elif next in ["tired","angry","cry","attention"] and elapsed>=voice_next:
		vocalize(next)
		voice_next=elapsed+22
		if is_instance_valid(status_label): status_label.text=MOOD_MESSAGES.get(next,"")
	elif next=="sleep" and elapsed>=voice_next:
		if is_instance_valid(art.world) and art.world.resting:
			vocalize("sleep")
			voice_next=elapsed+28
	elif next=="happy" and elapsed>=voice_next:
		if attention_elapsed>26:
			vocalize("attention")
			emotion_override="attention"
			emotion_until=elapsed+2.3
			voice_next=elapsed+28
			if is_instance_valid(status_label): status_label.text="Ei! Brinca comigo!"
		else: voice_next=elapsed+10

func tickle() -> void:
	if pet.sleeping or elapsed<tickle_ready: return
	tickle_ready=elapsed+2.8
	pet.care(3,4,0,2)
	pet.needs[2]=maxf(0,float(pet.needs[2])-.4)
	pet.save()
	feedback("Hihihi! Faz cócegas!",true,"tickle")

func cuddle() -> void:
	if pet.sleeping:
		feedback("Shhh... seu Draco está dormindo.",false)
		return
	attention_elapsed=0
	if elapsed<cuddle_ready:
		feedback("Eu adoro seu carinho!",false)
		return
	cuddle_ready=elapsed+4
	if pet.care(3,3,0,1): pet.save()
	refresh_stats()
	feedback("Eu adoro seu carinho!",true,"cuddle")

func toggle_sleep() -> void:
	pet.advance(now())
	pet.sleeping=not pet.sleeping
	attention_elapsed=0
	emotion_until=0
	vocalize("tired" if pet.sleeping else "happy")
	status="Indo descansar..." if pet.sleeping else "Bom dia, %s!" % pet.pet_name
	pet.save()
	refresh_stats()
	feedback(status,false)
	ping()


func open_arcade() -> void:
	screen="arcade_menu"
	redraw()

func draw_arcade_menu() -> void:
	brand("SALÃO DE JOGOS")
	label(Rect2(27,154,426,48),"Brinque com seu Draco",27,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(25,204,430,29),"Energia %d%%  •  %d moedas" % [roundi(pet.needs[2]),pet.coins],16,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(GAME_ORDER.size()):
		var key:String=GAME_ORDER[i]
		var info:Array=GAME_INFO[key]
		var y:=248+i*108
		var col:Color=STAT_COLORS[i]
		button(Rect2(28,y,424,95),"",func(): start_game(key),PANEL,CREAM,16,17)
		panel(Rect2(41,y+13,66,68),col.darkened(.48),15,col)
		label(Rect2(41,y+13,66,68),info[3],36,col,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		label(Rect2(120,y+10,315,29),info[0],20,CREAM,BOLD)
		label(Rect2(120,y+41,315,25),info[1],14,MUTED,BOLD)
		label(Rect2(120,y+65,315,22),"Recorde: %d" % int(pet.records.get(key,0)),13,col,BOLD)
	button(Rect2(28,797,424,54),"Voltar",func(): screen="house"; room=4; redraw(),TEAL,BG,18)

func start_game(kind: String="stars") -> void:
	if pet.sleeping or pet.needs[2]<5:
		screen="house"
		room=4
		redraw()
		feedback("Acorde seu Draco para jogar." if pet.sleeping else "Seu Draco precisa descansar.",false)
		return
	game_kind=kind if GAME_INFO.has(kind) else "stars"
	game_left=float({"stars":20,"catch":30,"runner":35,"memory":60,"rhythm":45}[game_kind])
	game_hits=0
	game_reward=0
	game_target=-1
	last_game_target=-1
	game_next=0.0
	attention_elapsed=0
	screen="game"
	redraw()
	if game_kind=="stars": choose_target()

func draw_game() -> void:
	brand("MINIGAME")
	label(Rect2(26,158,428,47),GAME_INFO[game_kind][0],30,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(26,205,428,34),GAME_INFO[game_kind][2],15,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	panel(Rect2(26,253,428,60),PANEL,17)
	game_timer_label=label(Rect2(39,261,189,44),"%02d s" % ceili(game_left),24,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	game_score_label=label(Rect2(244,261,197,44),"Pontos %d" % game_hits,19,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	if game_kind!="stars":
		arcade=Arcade.new()
		arcade.position=Vector2(26,325)
		arcade.size=Vector2(428,452)
		arcade.mode=game_kind
		arcade.species=pet.species
		arcade.scored.connect(on_arcade_score)
		arcade.cue.connect(vocalize)
		arcade.completed.connect(func(): call_deferred("finish_game"))
		content.add_child(arcade)
	else:
		panel(Rect2(26,329,428,428),PANEL_DARK,20,Color("#47616b"))
		for i in range(9):
			var x:=39+(i%3)*137
			var y:=342+floori(float(i)/3.0)*137
			game_cells.append(button(Rect2(x,y,128,128),"·",func(): hit_target(i),PANEL,CREAM,34,19))
	button(Rect2(26,789,428,54),"Encerrar e receber moedas",finish_game,Color("#37535b"),CREAM,18)
	footer("Cada ponto vale 2 moedas.")

func choose_target() -> void:
	last_game_target=game_target
	game_target=rng.randi_range(0,8)
	while game_target==last_game_target: game_target=rng.randi_range(0,8)
	game_next=1.10
	for i in range(game_cells.size()):
		if is_instance_valid(game_cells[i]):
			game_cells[i].text="★" if game_target==i else "·"
			game_cells[i].add_theme_color_override("font_color",GOLD if game_target==i else Color("#597784"))

func hit_target(i: int) -> void:
	if screen!="game" or i!=game_target or game_hits>=20: return
	game_hits+=1
	ping()
	game_score_label.text="Pontos %d" % game_hits
	if game_hits>=20: finish_game(); return
	choose_target()

func on_arcade_score(points:int) -> void:
	if screen!="game": return
	game_hits=clampi(points,0,20)
	if is_instance_valid(game_score_label): game_score_label.text="Pontos %d" % game_hits

func finish_game() -> void:
	if screen!="game": return
	if is_instance_valid(arcade): arcade.active=false
	pet.reward_game(game_hits,game_kind)
	game_reward=game_hits*2
	vocalize("win" if game_hits>0 else "happy")
	pet.save()
	game_left=0
	screen="result"
	redraw()

func draw_result() -> void:
	brand("MAGIA COLETADA")
	label(Rect2(25,168,430,61),"Muito bem!",35,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	art=make_art(Rect2(20,238,440,400),pet.species,"pet",4)
	panel(Rect2(30,654,420,88),PANEL,17,Color("#557277"))
	label(Rect2(35,662,410,34),"%d pontos  •  +%d moedas" % [game_hits,game_reward],22,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(35,704,410,25),"+%d XP" % (game_hits*3),16,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(30,764,205,62),"Mais jogos",open_arcade,GOLD,BG,18)
	button(Rect2(245,764,205,62),"Voltar para casa",func(): screen="house"; room=4; status="Que aventura!"; redraw(),TEAL,BG,18)
	footer("Jogue novamente quando quiser.")

func draw_settings() -> void:
	brand("PREFERÊNCIAS")
	panel(Rect2(26,196,428,92),PANEL,18)
	label(Rect2(42,209,220,34),"Efeitos sonoros",21,CREAM,BOLD)
	label(Rect2(42,246,220,26),"Vozes, emoções e jogos",15,MUTED)
	button(Rect2(303,216,135,54),"Ligado" if pet.sound else "Desligado",func(): pet.sound=not pet.sound; pet.save(); redraw(); ping(),TEAL if pet.sound else PANEL_DARK,BG if pet.sound else CREAM,16)
	panel(Rect2(26,304,428,112),PANEL,18)
	label(Rect2(42,321,396,32),"Progresso",21,CREAM,BOLD)
	label(Rect2(42,361,396,28),"Protótipo: o progresso pode ser reiniciado.",15,MUTED)
	button(Rect2(26,454,428,61),"Salvar agora",func(): pet.advance(now()); status="Progresso salvo!" if pet.save() else "Falha ao salvar."; screen="house"; redraw(),TEAL,BG,20)
	button(Rect2(27,750,426,65),"Voltar para casa",func(): screen="house"; redraw(),GOLD,BG,20)
	footer("Encantics • Versão 0.5")

func home() -> void:
	screen="house"
	status=""
	redraw()

func open_collection() -> void:
	collection_notice=""
	screen="collection"
	redraw()

func select_collection(index:int) -> void:
	if pet.owns(index):
		if pet.switch_to(index,now()):
			pet.save()
			attention_elapsed=0
			emotion_until=0
			room=0
			home()
		return
	if incubation_species>=0 and incubation_species!=index:
		collection_notice="Conclua o ovo em incubação primeiro."
		redraw()
		return
	if pet.coins<Pet.EGG_PRICE:
		collection_notice="Ganhe mais moedas nos minijogos ou no Diário."
		redraw()
		return
	selected=index
	start_incubation()

func draw_collection() -> void:
	brand("SANTUÁRIO DOS DRACOS")
	label(Rect2(25,153,430,38),"Minha coleção",30,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(25,195,430,26),"%d de 6 Dracos   •   %d moedas" % [pet.owned_count(),pet.coins],16,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(6):
		var x:=29+(i%2)*213
		var y:=238+floori(float(i)/2)*156
		var col:=Color(Pet.SPECIES[i].color)
		var owned:bool=pet.owns(i)
		var is_active:bool=pet.species==i
		var c:Dictionary=pet.collection.get(str(i),{})
		button(Rect2(x,y,207,145),"",func(): select_collection(i),PANEL if owned else PANEL_DARK,CREAM,16,16)
		make_art(Rect2(x+7,y+5,83,102),i,"pet_icon" if owned else "egg_icon")
		label(Rect2(x+91,y+16,109,28),Pet.SPECIES[i].element,16,col,BOLD)
		label(Rect2(x+91,y+46,109,24),str(c.get("name",Pet.SPECIES[i].name)) if owned else "Ovo mágico",14,CREAM,BOLD)
		label(Rect2(x+8,y+106,191,28),"EM CASA" if is_active else "Visitar Draco" if owned else "Retomar ovo" if incubation_species==i else "Incubar • %d M" % Pet.EGG_PRICE,14,col,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(25,712,430,35),collection_notice if not collection_notice.is_empty() else "Cada Draco tem seus próprios cuidados e nível.",13,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,760,208,59),"Ateliê mágico",open_wardrobe,GOLD,BG,18)
	button(Rect2(244,760,208,59),"Voltar para casa",home,TEAL,BG,18)
	footer("Adote todos os seis elementos.")

func open_wardrobe() -> void:
	wardrobe_notice=""
	screen="wardrobe"
	redraw()

func choose_cosmetic(key:String) -> void:
	if pet.wear(key):
		pet.save()
		wardrobe_notice="Visual equipado em "+pet.pet_name+"!"
		vocalize("happy")
	else: wardrobe_notice="Moedas insuficientes. Jogue para ganhar mais."
	redraw()

func draw_wardrobe() -> void:
	brand("ATELIÊ MÁGICO")
	label(Rect2(25,151,430,34),"Personalize "+pet.pet_name,26,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(25,189,430,25),"Saldo: %d moedas" % pet.coins,16,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	panel(Rect2(30,224,420,232),PANEL_DARK,17,Color("#557277"))
	var preview=make_art(Rect2(112,224,256,232),pet.species,"pet",0)
	preview.cosmetic_style=pet.worn
	preview.stage=0 if pet.level()<3 else 1 if pet.level()<8 else 2
	for i in range(Pet.COSMETICS.size()):
		var item:Dictionary=Pet.COSMETICS[i]
		var key:String=item.key
		var col:=Color(item.color)
		var x:=29+(i%2)*213
		var y:=469+floori(float(i)/2)*89
		button(Rect2(x,y,207,80),"",func(): choose_cosmetic(key),PANEL,CREAM,16,14)
		glyph(Rect2(x+9,y+21,37,37),"magic",col)
		label(Rect2(x+52,y+10,149,27),item.name,15,CREAM,BOLD)
		label(Rect2(x+52,y+40,149,24),"Equipado" if pet.worn==key else "Equipar" if key in pet.wardrobe else "%d moedas" % item.price,14,col,BOLD)
	label(Rect2(25,745,430,30),wardrobe_notice,13,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,788,424,57),"Voltar à coleção",open_collection,TEAL,BG,19)
	footer("Acessórios permanentes durante este protótipo.")

func open_daily() -> void:
	daily_notice=""
	pet.ensure_daily()
	screen="daily"
	redraw()

func claim_task(key:String) -> void:
	if pet.claim_daily(key):
		pet.save()
		vocalize("win")
		daily_notice="Recompensa recebida!"
	else: daily_notice="Complete a missão primeiro."
	redraw()

func draw_daily() -> void:
	pet.ensure_daily()
	brand("DIÁRIO MÁGICO")
	label(Rect2(25,151,430,44),"Pequenas aventuras",28,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(25,199,430,28),"Missões de hoje  •  %d moedas" % pet.coins,16,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(Pet.DAILY_TASKS.size()):
		var task:Dictionary=Pet.DAILY_TASKS[i]
		var key:String=task.key
		var y:=241+i*160
		var progress:int=int(pet.daily_progress.get(key,0))
		var goal:int=task.goal
		var claimed:bool=key in pet.daily_claimed
		panel(Rect2(28,y,424,148),PANEL,19,Color("#557277"))
		label(Rect2(42,y+8,396,30),task.title,22,CREAM,BOLD)
		var desc:String=task.desc if key!="challenge" else "Faça 10 pontos: "+str(GAME_INFO[pet.daily_game()][0])
		label(Rect2(42,y+41,396,27),desc,14,MUTED,BOLD)
		panel(Rect2(42,y+78,230,12),Color("#35545b"),7)
		panel(Rect2(42,y+78,maxf(1,230*float(progress)/goal),12),TEAL,7)
		label(Rect2(42,y+99,230,30),"%d / %d concluído" % [progress,goal],14,TEAL,BOLD)
		var b:=button(Rect2(285,y+76,152,58),"Recebido" if claimed else "Resgatar +%d" % task.coins,func(): claim_task(key),GOLD,BG,15,13)
		b.disabled=claimed or progress<goal
	label(Rect2(25,727,430,34),daily_notice if daily_notice!="" else "Sem pressão: novas missões amanhã.",14,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,773,205,59),"Jogo do dia",func(): start_game(pet.daily_game()),GOLD,BG,18)
	button(Rect2(241,773,211,59),"Voltar",home,TEAL,BG,18)
	footer("Moedas resgatadas não expiram.")

func open_photo() -> void:
	photo_pose="happy"
	photo_notice=""
	screen="photo"
	redraw()

func photo_caption() -> String:
	return "Conheça "+pet.pet_name+", meu "+Pet.SPECIES[pet.species].kind+" no Encantics! Nível "+str(pet.level())+" • "+str(pet.owned_count())+"/6 Dracos descobertos. Qual elemento você escolheria?"

func photo_select_pose(pose:String) -> void:
	photo_pose=pose
	if is_instance_valid(photo_art):
		photo_art.mood=pose
		photo_art.sleeping=pose=="sleep"
		photo_art.queue_redraw()
	if is_instance_valid(photo_label): photo_label.text=MOOD_LABELS.get(pose,"Contente")
	vocalize(pose if pose!="happy" else "cuddle")

func copy_caption() -> void:
	DisplayServer.clipboard_set(photo_caption())
	photo_notice="Legenda copiada. Compartilhe junto com a captura!"
	if is_instance_valid(status_label): status_label.text=photo_notice

func share_whatsapp() -> void:
	var url:="https://wa.me/?text="+photo_caption().uri_encode()
	var err:=OS.shell_open(url)
	photo_notice="Escolha o contato no WhatsApp." if err==OK else "Não foi possível abrir. Use Copiar legenda."
	if is_instance_valid(status_label): status_label.text=photo_notice

func draw_photo() -> void:
	brand("MOMENTO ENCANTADO")
	var col:=Color(Pet.SPECIES[pet.species].color)
	panel(Rect2(30,158,420,516),Color("#2a4651"),23,col,true)
	label(Rect2(47,171,386,35),"✦ ENCANTICS ✦",20,GOLD,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	photo_art=make_art(Rect2(43,211,394,344),pet.species,"pet",3)
	photo_art.cosmetic_style=pet.worn
	photo_art.stage=0 if pet.level()<3 else 1 if pet.level()<8 else 2
	photo_art.mood=photo_pose
	photo_art.sleeping=photo_pose=="sleep"
	label(Rect2(43,552,394,40),pet.pet_name,32,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(43,591,394,28),"%s   •   Nível %d" % [Pet.SPECIES[pet.species].element,pet.level()],17,col,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(43,622,394,25),"%d/6 Dracos descobertos" % pet.owned_count(),14,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var poses:=["happy","laugh","angry","cry","sleep"]
	var titles:=["Feliz","Risada","Raiva","Choro","Sono"]
	for i in range(poses.size()):
		var pose:String=poses[i]
		button(Rect2(28+86*i,687,80,43),titles[i],func(): photo_select_pose(pose),PANEL,CREAM,13,10)
	photo_label=label(Rect2(25,736,430,22),MOOD_LABELS.get(photo_pose,"Contente"),13,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,762,207,51),"Copiar legenda",copy_caption,GOLD,BG,16,12)
	button(Rect2(244,762,208,51),"WhatsApp",share_whatsapp,TEAL,BG,16,12)
	status_label=label(Rect2(25,816,430,23),photo_notice if not photo_notice.is_empty() else "Capture a tela para compartilhar o cartão.",12,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,846,424,34),"Voltar",home,PANEL,CREAM,14,10)

func ping() -> void:
	if pet.sound and DisplayServer.get_name()!="headless" and is_instance_valid(sound_player):
		sound_player.play()
