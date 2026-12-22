extends SceneTree

# Optional visual smoke test for a graphical environment (not headless).
# Output files are intended for review, not part of the APK.
const Scene = preload("res://main.tscn")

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
	for key in ["catch","runner","memory","rhythm"]:
		ui.start_game(key)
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
	ui.pet.growth_seconds=719999.5
	ui.redraw()
	ui.tick_growth(1.0)
	await capture("17-despedida")
	ui.begin_legacy_egg()
	await capture("18-ovo-legado")
	ui.advance_incubation(180)
	ui.name_field.text="Estrela"
	ui.adopt()
	await capture("19-geracao")
	ui.open_memorial()
	await capture("20-memorias")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	quit()
