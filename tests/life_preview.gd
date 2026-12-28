extends SceneTree
# Actual game renders for inspection; no mock UI or replacement artwork.
const Scene=preload("res://main.tscn")
func _initialize()->void: call_deferred("run")
func capture(art:Control,name:String)->void:
	art.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	if im==null or im.is_empty():
		push_error("No render")
		quit(1)
		return
	if im.save_png(ProjectSettings.globalize_path("res://build/screenshots/"+name+".png"))!=OK:
		push_error("Capture failed")
		quit(1)
func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/screenshots"))
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_face_preview.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.add_child(ui)
	ui.pet.child_mode=false
	for spec in range(6):
		for stage in [0,1,2,3,4]:
			ui.pet.start(spec,ui.pet.SPECIES[spec].name,ui.now())
			ui.pet.growth_seconds=ui.pet.thresholds()[stage]
			ui.pet.needs=[70.0,85.0,90.0,85.0,100.0,60.0]
			ui.screen="house"; ui.room=1; ui.redraw()
			ui.art.world.walk_timer=100
			await process_frame
			await process_frame
			var art=ui.art
			art.set_process(false)
			art.world.set_physics_process(false)
			art.life.eyes=0.0; art.life.gaze=Vector2.ZERO; art.life.head=Vector2.ZERO; art.life.breath=0.0
			art.life.jaw=0.0; art.life.tip_a=0.0; art.life.tip_b=0.0; art.life.tail=0.0
			await capture(art,"75-rosto-%d-%d-aberto"%[spec,stage])
			art.life.eyes=1.0
			await capture(art,"75-rosto-%d-%d-piscada"%[spec,stage])
			art.life.eyes=0.0; art.life.jaw=.9; art.life.gaze=Vector2(.75,.2); art.life.head=Vector2(.65,.2)
			art.life.tip_a=.8; art.life.tip_b=-.8; art.life.tail=1
			await capture(art,"75-rosto-%d-%d-atento"%[spec,stage])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	quit()
