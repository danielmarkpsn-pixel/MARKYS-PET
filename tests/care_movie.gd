extends SceneTree
const Scene=preload("res://main.tscn")
func _initialize()->void: call_deferred("run")
func frames(n:int)->void:
	for i in range(n): await process_frame
func run()->void:
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_care_movie.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.add_child(ui)
	ui.pet.child_mode=false
	ui.pet.sound=true
	for spec in range(6):
		ui.pet.start(spec,ui.pet.SPECIES[spec].name,ui.now())
		ui.pet.sound=true
		ui.pet.growth_seconds=ui.pet.thresholds()[[1,4,2,3,1,4][spec]]
		ui.pet.needs=[55.0,95.0,90.0,60.0,100.0,50.0]
		ui.screen="house"; ui.room=1; ui.redraw()
		var w=ui.art.world
		w.walk_timer=100
		await frames(12)
		ui.choose_object("banquet")
		await frames(126)
		if spec in [0,3]:
			ui.choose_object("fruit")
			await frames(50)
	ui.pet.needs=[65.0,95.0,12.0,60.0,100.0,50.0]
	ui.pet.condition="healthy"
	ui.room=3; ui.redraw()
	await frames(10)
	ui.choose_object("ball")
	await frames(52)
	ui.art.world.walk_to(110)
	ui.feedback("Passos lentos quando está com sono.",false)
	await frames(105)
	ui.pet.needs=[65.0,95.0,80.0,60.0,45.0,50.0]
	ui.pet.condition="weakness"
	ui.refresh_stats()
	ui.choose_object("ball")
	await frames(55)
	ui.pet.needs=[65.0,95.0,90.0,60.0,100.0,50.0]
	ui.pet.condition="healthy"
	ui.refresh_stats()
	ui.choose_object("ball")
	await frames(8)
	var w=ui.art.world
	var start:Vector2=w.prop.position
	w.pointer_down(start)
	w.pointer_move(Vector2(285,200))
	w.pointer_up(Vector2(285,200))
	ui.feedback("Recuperado, volta a brincar.",false)
	await frames(75)
	quit()
