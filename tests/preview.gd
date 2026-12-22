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
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	quit()
