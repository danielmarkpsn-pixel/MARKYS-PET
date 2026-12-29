extends SceneTree

# Optional visual smoke test for a graphical environment (not headless).
# Output files are intended for review, not part of the APK.
const Scene = preload("res://main.tscn")
const Pet=preload("res://scripts/pet_state.gd")
const CoopPractice=preload("res://scripts/coop_preview.gd")
const Personality=preload("res://scripts/draco_personality.gd")

func _initialize() -> void:
	call_deferred("run")

func capture(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	if image==null or image.is_empty():
		push_error("Viewport image unavailable")
		quit(1)
		return
	var result:=image.save_png(ProjectSettings.globalize_path("res://build/screenshots/"+name+".png"))
	if result!=OK:
		push_error("Screenshot write failed")
		quit(1)

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/screenshots"))
	var ui=Scene.instantiate()
	ui.pet.save_path="user://markys_visual_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	root.add_child(ui)

	await capture("01-escolha")
	ui.selected=0
	ui.start_incubation()
	ui.advance_incubation(62)
	await capture("02-incubacao")
	ui.pet.start(0,"Flamy",ui.now())
	ui.incubation_species=-1
	ui.screen="house"
	ui.room=0
	ui.redraw()
	await capture("03-quarto")
	ui.room=2
	ui.redraw()
	await capture("04-banheiro")
	ui.room=3
	ui.redraw()
	await capture("05-jardim")
	ui.tickle()
	await capture("06-risada")
	ui.emotion_until=0
	ui.pet.needs[1]=15
	ui.refresh_stats()
	await capture("07-raiva")
	ui.pet.needs[0]=10
	ui.refresh_stats()
	await capture("08-choro")
	ui.pet.needs=[80.0,85.0,90.0,75.0,100.0,40.0]
	ui.open_arcade()
	await capture("09-minijogos")
	for key in ["stars","catch","runner","memory","rhythm"]:
		ui.start_game(key)
		if key=="catch":
			ui.arcade.objects.append({"x":95.0,"y":145.0,"speed":130.0,"bad":false})
			ui.arcade.objects.append({"x":230.0,"y":205.0,"speed":130.0,"bad":true})
			ui.arcade.objects.append({"x":340.0,"y":90.0,"speed":130.0,"bad":false})
		elif key=="memory":
			var card:int=0
			ui.arcade.flip(card)
			ui.arcade.flip(ui.arcade.cards.find(ui.arcade.cards[card],1))
		await capture("10-"+key)
		ui.open_arcade()
	ui.pet.coins=200
	ui.pet.xp=700
	ui.pet.growth_seconds=432000.0
	ui.pet.adopt_extra(1,"Maré",ui.now())
	ui.pet.switch_to(0,ui.now())
	ui.pet.wear("halo")
	ui.screen="house"
	ui.room=3
	ui.status=""
	ui.redraw()
	await capture("11-guardiao")
	ui.open_collection()
	await capture("12-colecao")
	ui.open_wardrobe()
	await capture("13-atelie")
	ui.open_daily()
	await capture("14-diario")
	ui.open_photo()
	await capture("15-foto")
	ui.open_growth()
	await capture("16-crescimento")
	ui.screen="house"
	ui.pet.growth_seconds=Pet.DEPARTURE_SECONDS-.5
	ui.redraw()
	ui.tick_growth(1.0)
	ui.open_growth()
	ui.ask_departure()
	await capture("17-escolha-jornada")
	ui.begin_departure()
	await capture("17-despedida")
	ui.begin_legacy_egg()
	await capture("18-ovo-legado")
	ui.advance_incubation(180)
	ui.name_field.text="Estrela"
	ui.adopt()
	await capture("19-geracao")
	ui.open_memorial()
	await capture("20-memorias")
	ui.pet.needs=[7.0,4.0,17.0,18.0,22.0,8.0]
	ui.screen="house"
	ui.room=2
	ui.redraw()
	await capture("21-doente")
	ui.pet.needs[4]=0
	ui.pet.advance(ui.now()+1)
	ui.refresh_stats()
	await capture("22-recuperacao")
	ui.open_memorial()
	await capture("23-album-perda")
	# Visual inspection for all elements and all minigames with actual game art.
	var keys=["stars","catch","memory","runner","rhythm","catch"]
	for spec in range(6):
		ui.pet.start(spec,ui.pet.SPECIES[spec].name,ui.now())
		ui.pet.growth_seconds=ui.pet.thresholds()[spec%5]
		ui.start_game(keys[spec])
		if keys[spec]=="catch":
			ui.arcade.objects.append({"x":100.0,"y":130.0,"speed":125.0,"bad":false})
			ui.arcade.objects.append({"x":244.0,"y":220.0,"speed":125.0,"bad":true})
		elif keys[spec]=="memory":
			ui.arcade.flip(0)
			ui.arcade.flip(ui.arcade.cards.find(ui.arcade.cards[0],1))
		await capture("24-elemento-%d" % spec)
		ui.finish_game()
	# Care market, actual stock interactions, health and personalization.
	ui.pet.start(2,"Broto",ui.now())
	ui.pet.coins=500
	ui.pet.needs=[40.0,42.0,80.0,75.0,100.0,40.0]
	ui.open_market("food")
	await capture("25-despensa")
	ui.market_move(1)
	ui.market_buy("forest_fruit")
	await capture("26-alimentos")
	ui.market_use("forest_fruit")
	await capture("27-cozinha-estoque")
	ui.pet.needs=[5.0,80.0,80.0,75.0,45.0,40.0]
	ui.open_clinic()
	await capture("28-clinica")
	ui.open_market("care","clinic")
	await capture("29-farmacia")
	ui.open_decor()
	ui.choose_decor("fireflies")
	await capture("30-decoracao")
	ui.home()
	ui.room=0
	ui.redraw()
	await capture("31-lar")
	ui.pet.lifetime_meals=15
	ui.open_achievements()
	ui.claim_achievement("food")
	await capture("32-conquistas")
	# New arcade, rank album, garden and session result.
	ui.pet.start(4,"Lumy",ui.now())
	ui.pet.coins=500
	ui.pet.needs=[95.0,95.0,95.0,80.0,100.0,50.0]
	ui.open_arcade()
	ui.choose_arcade_page(0)
	await capture("33-classicos")
	ui.choose_arcade_page(1)
	await capture("34-novos-jogos")
	for key in ["runes","alchemy","mosaic","fusion","portals"]:
		ui.pet.needs=[95.0,95.0,95.0,80.0,100.0,50.0]
		ui.start_game(key)
		if key=="portals": ui.arcade.portal_phase=.64
		elif key=="fusion": ui.arcade.cell_selected=0
		elif key=="mosaic":
			ui.arcade.mosaic[0]=4
			ui.arcade.mosaic[1]=3
		await capture("35-"+key)
		ui.arcade.award(20 if key=="runes" else 12 if key=="mosaic" else 5)
		ui.finish_game()
		await capture("36-resultado-"+key)
	ui.pet.reward_game(20,"fusion")
	ui.pet.reward_game(12,"mosaic")
	ui.pet.reward_game(5,"alchemy")
	ui.open_medals()
	await capture("37-medalhas")
	ui.open_garden()
	ui.garden_crop="valley"
	ui.garden_action(0)
	ui.garden_crop="elemental"
	ui.garden_action(1)
	ui.garden_crop="nectar"
	ui.garden_action(2)
	ui.pet.garden_plots[1].planted=ui.now()-1000
	ui.pet.garden_plots[2].planted=ui.now()-5000
	ui.pet.garden_plots[2].watered=ui.now()-3000
	ui.refresh_garden()
	await capture("38-jardim")
	# Visual-test fixture only. No microphone permission or real capture in CI.
	ui.pet.needs=[95.0,95.0,95.0,80.0,100.0,50.0]
	ui.parent_unlocked=true
	ui.open_echo()
	await capture("39-eco-inicio")
	ui.echo_session.state="recording"
	ui.echo_session.rate=24000
	var fake:=PackedVector2Array()
	fake.resize(24000)
	for i in range(fake.size()):
		var f:=float(i)/24000.0
		var y:=sin(TAU*190*f)*.32*(.75+.25*sin(TAU*3*f))
		fake[i]=Vector2(y,y)
	ui.echo_session.recording_started=Time.get_ticks_msec()
	ui.echo_session.accept_frames(fake)
	ui.refresh_echo()
	await capture("40-eco-gravando")
	ui.echo_session.finish_recording(false)
	await capture("41-eco-pronto")
	ui.echo_session.select_style("robot")
	await capture("42-eco-robo")
	ui.home()
	ui.screen="settings"
	ui.redraw()
	await capture("43-rede-preferencias")
	ui.parent_unlocked=true
	ui.open_network()
	await capture("44-rede-configuracao")
	# Visual fixtures, not live connections.
	for network_state in ["idle","checking","online","offline","maintenance","incompatible"]:
		ui.network.set_state(network_state)
		await capture("45-rede-"+network_state)
	ui.network.set_state("idle")
	ui.open_social()
	await capture("46-jardim-de-amizades")
	ui.social_page("portrait")
	ui.social_choose_species(5)
	ui.social_choose_room(3)
	await capture("47-vitrine-offline")
	ui.social_page("visit")
	await capture("48-visita-simulada")
	ui.social_react("heart")
	await capture("49-gesto-de-carinho")
	ui.open_coop()
	await capture("50-altar-das-runas")
	ui.start_coop("expedition")
	await capture("51-expedicao-offline")
	for i in range(9):
		if CoopPractice.correct(ui.coop_preview.data.puzzle,i):
			ui.coop_choose(i)
			break
	await capture("52-parceiro-simulado")
	ui.coop_finish_partner()
	ui.coop_to_menu()
	ui.start_coop("duel")
	await capture("53-duelo-amigavel")
	ui.pet.start(1,"Maré",ui.now())
	ui.pet.needs=[28.0,45.0,18.0,50.0,85.0,20.0]
	ui.home()
	ui.open_routine()
	await capture("54-rotina-prioritaria")
	ui.routine_action(0)
	await capture("55-rotina-alimentada")
	ui.routine_action(2)
	await capture("56-rotina-sono")
	ui.routine_action(2)
	ui.pet.start(5,"Lua",ui.now())
	ui.pet.growth_seconds=ui.pet.thresholds()[4]
	ui.pet.needs=[85.0,85.0,80.0,65.0,100.0,60.0]
	ui.home()
	ui.open_routine()
	ui.routine_action(3)
	ui.refresh_routine()
	await capture("57-rotina-adulto")
	# Capture real elemental rituals with their correct stage silhouettes.
	for spec in range(6):
		ui.pet.start(spec,ui.pet.SPECIES[spec].name,ui.now())
		ui.pet.growth_seconds=ui.pet.thresholds()[(spec+1)%5]
		ui.pet.bond=65
		ui.room=int(Personality.profile(spec).room)
		ui.screen="house"
		ui.status=""
		ui.emotion_until=0
		ui.attention_elapsed=10
		ui.voice_next=0
		ui.redraw()
		var w=ui.art.world
		w.idle_count=0
		w.choose_idle()
		w.gesture_left=w.gesture_duration*.45
		await capture("58-jeito-%d-%s" % [spec,Personality.profile(spec).motion])
	ui.pet.start(3,"Sky",ui.now())
	ui.status=""
	ui.pet.growth_seconds=ui.pet.thresholds()[3]
	ui.screen="house"
	ui.room=0
	ui.redraw()
	ui.pet.needs[3]=12
	ui.refresh_stats()
	await capture("59-jovem-triste")
	ui.pet.needs=[85.0,85.0,80.0,75.0,100.0,40.0]
	ui.pet.growth_seconds=ui.pet.thresholds()[4]
	ui.pet.sleeping=true
	ui.redraw()
	ui.art.world.actor.position=Vector2(98,ui.art.world.FLOOR_Y)
	ui.art.world.target_x=98
	ui.art.world.resting=true
	ui.art.world.rest_progress=1.0
	await capture("60-adulto-descanso")
	ui.pet.sleeping=false
	ui.open_growth()
	await capture("61-historia-de-vida")
	# Motion reaction: use the real state machine, not a static mock.
	ui.pet.start(0,"Flamy",ui.now())
	ui.pet.growth_seconds=ui.pet.thresholds()[4]
	ui.pet.needs=[85.0,85.0,85.0,75.0,100.0,60.0]
	ui.room=3
	ui.screen="settings"
	ui.redraw()
	await capture("62-movimento-config")
	ui.demo_balance()
	var balance=ui.art.world.balance
	balance.elapsed=.35
	await capture("63-equilibrio")
	balance.step(.66)
	balance.elapsed=.22
	await capture("64-tropeço")
	balance.step(.49)
	await capture("65-tonto")
	balance.step(1.37)
	balance.elapsed=.47
	await capture("66-levantando")
	balance.step(.73)
	await capture("67-irritado")
	# Every element at different ages demonstrates independent pose selection.
	for spec in range(6):
		ui.pet.start(spec,ui.pet.SPECIES[spec].name,ui.now())
		ui.pet.growth_seconds=ui.pet.thresholds()[spec%5]
		ui.pet.needs=[85.0,85.0,85.0,75.0,100.0,60.0]
		ui.room=0
		ui.screen="house"
		ui.redraw()
		balance=ui.art.world.balance
		balance.transition("dizzy")
		await capture("68-tonto-%d" % spec)
		balance.transition("angry")
		await capture("69-irritado-%d" % spec)
	# Unified care and scoped privacy (v0.34).
	ui.pet.start(0,"Flamy",ui.now())

	ui.parent_unlocked=false
	ui.room=0
	ui.screen="house"
	ui.redraw()
	await capture("70-casa-unificada")
	ui.open_echo()
	await capture("71-autorizacao")
	ui.answer_gate(ui.gate_a+ui.gate_b)
	ui.open_progress()
	await capture("72-progresso")
	# Actual frame selection per element and life stage; no stand-ins.

	for spec in range(6):
		ui.pet.start(spec,ui.pet.SPECIES[spec].name,ui.now())
		ui.pet.needs=[85.0,85.0,85.0,75.0,100.0,65.0]
		ui.room=3
		ui.screen="house"
		ui.redraw()
		var actor_world=ui.art.world
		actor_world.set_physics_process(false)
		for life in range(5):
			ui.pet.growth_seconds=ui.pet.thresholds()[life]
			ui.refresh_stats()
			actor_world.moving=true
			actor_world.gait=.5
			actor_world.actor.position=Vector2(220,actor_world.FLOOR_Y-1)
			ui.status="Passos • "+ui.pet.stage()
			if is_instance_valid(ui.status_label): ui.status_label.text=ui.status
			await capture("73-passos-%d-%d" % [spec,life])
		actor_world.moving=false
		actor_world.actor.position.y=maxf(225,actor_world.body_height+15)
		ui.status="Salto • "+ui.pet.stage()
		if is_instance_valid(ui.status_label): ui.status_label.text=ui.status
		await capture("74-salto-adulto-%d" % spec)
	ui.home()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	quit()
