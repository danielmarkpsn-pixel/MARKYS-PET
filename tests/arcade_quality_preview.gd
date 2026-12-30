extends SceneTree
const Scene=preload("res://main.tscn")
func _initialize()->void: call_deferred("run")
func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/screenshots"))
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_arcade_quality_preview.json"
	root.add_child(ui)
	await process_frame
	var keys:=["stars","catch","runner","memory","rhythm","runes","alchemy","mosaic","fusion","portals","dash","match"]
	for i in range(keys.size()):
		ui.pet.start(i%6,"Draco",ui.now())
		ui.pet.needs=[95.,95.,95.,75.,100.,50.]
		ui.open_arcade()
		ui.start_game(keys[i])
		await create_timer(.5).timeout
		await RenderingServer.frame_post_draw
		var frame:=root.get_texture().get_image()
		if frame==null or frame.is_empty(): quit(1);return
		if frame.save_png(ProjectSettings.globalize_path("res://build/screenshots/quality-"+keys[i]+".png"))!=OK: quit(1);return
	quit()
