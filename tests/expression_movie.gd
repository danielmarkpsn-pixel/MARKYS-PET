extends SceneTree
# Actual room gameplay recording, using production gestures and facial rig.
const Scene=preload("res://main.tscn")
func _initialize()->void: call_deferred("run")
func frames(n:int)->void:
	for i in range(n): await process_frame
func stroke(ui)->void:
	var w=ui.art.world
	var center:Vector2=w.head_pos()
	w.pointer_down(center)
	for i in range(54):
		w.pointer_move(center+Vector2(sin(i*.22)*15.0,sin(i*.13)*2.0))
		await frames(1)
	w.pointer_up(center)
	await frames(45)
func run()->void:
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_expression_movie.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.add_child(ui)
	ui.pet.child_mode=false
	for spec in range(6):
		ui.pet.start(spec,ui.pet.SPECIES[spec].name,ui.now())
		ui.pet.sound=true
		ui.pet.growth_seconds=ui.pet.thresholds()[[1,4,1,2,3,1][spec]]
		ui.pet.needs=[55.0,95.0,90.0,65.0,100.0,50.0]
		ui.pet.bond=85
		if spec in [1,3]: ui.pet.needs[2]=16
		ui.screen="house"; ui.room=1 if spec==0 else 3 if spec==4 else 0; ui.redraw()
		ui.art.world.walk_timer=100
		await frames(10)
		match spec:
			0:
				ui.choose_object("banquet")
				await frames(167)
			1,3:
				# Production idle scheduler initiates the yawn itself.
				ui.feedback("Que sono...",false)
				await frames(160)
			2,5:
				ui.cuddle_ready=0
				await stroke(ui)
			4:
				ui.choose_object("feather")
				await frames(108)
	root.remove_child(ui);ui.queue_free()
	await process_frame
	quit()
