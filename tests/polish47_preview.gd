extends SceneTree
# Run with a real graphics driver. These images are live game frames, not mockups.
const Scene=preload("res://main.tscn")
const Pet=preload("res://scripts/pet_state.gd")
func _initialize()->void:call_deferred("run")
func capture(name:String)->void:
	await create_timer(.23).timeout
	await process_frame
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	if img==null or img.is_empty() or img.save_png(ProjectSettings.globalize_path("res://build/screenshots/v47-"+name+".png"))!=OK:
		printerr("Failed capture "+name);quit(1)
	else:print("CAPTURE: "+name)
func healthy(ui)->void:
	ui.pet.needs=[95.,95.,95.,75.,100.,60.];ui.pet.sleeping=false
func tap(control:Control,pos:Vector2)->void:
	for down in [true,false]:
		var e:=InputEventScreenTouch.new();e.position=pos;e.pressed=down
		control._gui_input(e)
func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/screenshots"))
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_v47_preview.json"
	for suffix in ["",".bak",".egg",".tmp"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+suffix))
	root.add_child(ui);await process_frame
	for spec in range(6):
		ui.pet.start(spec,Pet.SPECIES[spec].name,ui.now());healthy(ui)
		ui.pet.growth_seconds=Pet.GROWTH_THRESHOLDS[1]
		ui.room=0;ui.screen="house";ui.redraw()
		await create_timer(.38).timeout
		var world=ui.art.world
		world.walk_timer=100
		world.target_x=world.actor.position.x
		world.actor.velocity=Vector2.ZERO
		ui.art.life.micro.wait=.01
		await create_timer(.38).timeout
		await capture("01-draco-"+str(spec))
	# Real games all use the same touch and scoring state as the APK.
	for key in ["stars","catch","memory","rhythm","alchemy","mosaic","portals","match","islands","blasts","lanterns"]:
		healthy(ui);ui.start_game(key,1)
		if key in ["islands","blasts","lanterns"]:ui.arcade.started=true
		if key=="memory":ui.arcade.flip(0);ui.arcade.flip(1)
		await create_timer(.30).timeout
		await capture("02-"+key)
		if key=="catch":
			ui.on_arcade_score(5)
			await capture("03-catch-transicao")
			await create_timer(1.0).timeout
			await capture("04-catch-nivel2")
		ui.finish_game()
	healthy(ui);ui.start_game("dash",1)
	var g=ui.arcade
	g.run.countdown=0
	await create_timer(.8).timeout
	await capture("05-corrida")
	g.set_process(false)
	# Actual commands + deterministic physics advance, then capture the poses.
	g.run.command("jump");g.run.advance(.35);g.queue_redraw()
	await capture("06-salto")
	g.run.advance(1.0);g.run.command("slide");g.run.advance(.18);g.queue_redraw()
	await capture("07-deslize")
	ui.finish_game()
	healthy(ui);ui.start_game("hurdles",1);g=ui.arcade;g.started=true
	await create_timer(.65).timeout
	tap(g,g.size*.5);await capture("08-trilha")
	ui.release_presentation_audio();await create_timer(.4).timeout
	root.remove_child(ui);ui.queue_free();g=null;ui=null;await process_frame;await process_frame
	await create_timer(.3).timeout
	quit()
