extends SceneTree
# Render the actual meal, without a mock-up or modified asset.
const Scene=preload("res://main.tscn")
func _initialize()->void: call_deferred("run")
func frames(n:int)->void:
	for i in range(n): await process_frame
func run()->void:
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_mouth_movie.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.add_child(ui)
	ui.pet.child_mode=false
	for spec in range(6):
		ui.pet.start(spec,ui.pet.SPECIES[spec].name,ui.now())
		ui.pet.sound=true
		ui.pet.growth_seconds=ui.pet.thresholds()[[1,4,1,2,3,1][spec]]
		ui.pet.needs=[55.0,95.0,90.0,65.0,100.0,50.0]
		ui.screen="house"; ui.room=1; ui.redraw()
		ui.art.world.walk_timer=100
		await frames(12)
		ui.choose_object("banquet")
		await frames(115)
		if spec==0 or spec==5:
			ui.choose_object("fruit")
			await frames(42)
	root.remove_child(ui); ui.queue_free()
	await process_frame
	quit()
