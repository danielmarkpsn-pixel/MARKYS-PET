extends SceneTree
# A movie recorded by Godot from actual actor motion. No stage acceleration,
# static mockup or simulation reward is added to the playable app.
const Scene=preload("res://main.tscn")
func _initialize()->void: call_deferred("run")
func frames(n:int)->void:
	for i in range(n): await process_frame
func run()->void:
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_motion_preview.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.add_child(ui)
	ui.pet.child_mode=false
	for spec in range(6):
		ui.pet.start(spec,ui.pet.SPECIES[spec].name,ui.now())
		ui.pet.growth_seconds=ui.pet.thresholds()[[0,1,2,3,4,4][spec]]
		ui.pet.needs=[85.0,85.0,85.0,75.0,100.0,65.0]
		ui.screen="house"; ui.room=0 if spec%2 else 3
		ui.status="Passos e mudanças de direção"
		ui.redraw()
		var w=ui.art.world
		w.walk_timer=100.0
		await frames(16)
		w.walk_to(400)
		await frames(32)
		w.walk_to(40)
		await frames(45)
		ui.feedback("Salto, pouso e recuperação",false)
		w.jump()
		await frames(43)
		ui.feedback("Arraste e solte: acompanha o dedo",false)
		var start:Vector2=w.actor.position-Vector2(0,75)
		w.pointer_down(start)
		for i in range(10):
			w.pointer_move(start+Vector2(40,-52)*float(i+1)/10)
			await frames(1)
		w.pointer_up(start+Vector2(40,-52))
		await frames(28)
		# Short rest before switching character and age (test fixture only).
		await frames(6)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	quit()
