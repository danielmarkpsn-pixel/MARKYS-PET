extends SceneTree
const Scene=preload("res://main.tscn")
func _initialize()->void: call_deferred("run")
func frames(n:int)->void:
	for i in range(n): await process_frame
func run()->void:
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_life_movie.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.add_child(ui)
	ui.pet.child_mode=false
	for spec in range(6):
		ui.pet.start(spec,ui.pet.SPECIES[spec].name,ui.now())
		ui.pet.growth_seconds=ui.pet.thresholds()[[1,4,2,3,1,4][spec]]
		ui.pet.needs=[65.0,68.0,92.0,80.0,100.0,50.0]
		ui.screen="house"; ui.room=1; ui.redraw()
		var w=ui.art.world
		w.walk_timer=100
		ui.feedback("Respirando, observando e piscando",false)
		await frames(4)
		# Trigger a regular blink early for reproducible review; the same
		# animation runs at variable intervals during real gameplay.
		ui.art.life.blink_wait=.38
		await frames(36)
		ui.feedback("Acompanha a fruta com o olhar",false)
		w.pointer_down(w.prop.position)
		var start:Vector2=w.prop.position
		for i in range(24):
			w.pointer_move(start.lerp(Vector2(85,135),smoothstep(0.0,1.0,float(i+1)/24)))
			await frames(1)
		w.pointer_up(Vector2(85,135))
		await frames(8)
		ui.choose_object("fruit")
		await frames(85)
		ui.feedback("Carinho",false)
		w.pointer_down(w.visual_feet()-Vector2(0,55))
		w.pointer_up(w.visual_feet()-Vector2(0,55))
		await frames(27)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	quit()
