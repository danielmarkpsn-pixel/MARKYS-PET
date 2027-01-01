extends SceneTree
# Real renders of the staged birth / pantry serving / bath sequences.
const Scene=preload("res://main.tscn")
func _initialize()->void: call_deferred("run")
func capture(name:String)->void:
	await process_frame
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	if im==null or im.is_empty():
		push_error("No render"); quit(1); return
	if im.save_png(ProjectSettings.globalize_path("res://build/screenshots/"+name+".png"))!=OK:
		push_error("Capture failed"); quit(1)
func frames(n:int)->void:
	for i in range(n): await physics_frame
func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/screenshots"))
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_abc_preview.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.add_child(ui)
	await process_frame
	# A) Birth, species Flamy
	ui.selected=0; ui.start_incubation(); ui.advance_incubation(60)
	var shots:=[[0.2,"abc-nasc-0-ovo"],[0.7,"abc-nasc-1-rachadura1"],[1.3,"abc-nasc-2-rachadura2"],
		[1.68,"abc-nasc-3-rachadura3"],[2.15,"abc-nasc-4-empurrando"],[2.85,"abc-nasc-5-espiando"],
		[3.75,"abc-nasc-6-bocejo"],[4.85,"abc-nasc-7-saltinho"],[5.7,"abc-nasc-8-chegou"]]
	for shot in shots:
		while ui.birth_elapsed<float(shot[0]):
			ui.birth_elapsed=minf(float(shot[0]),ui.birth_elapsed+1.0/60.0)
			ui.art.birth_elapsed=ui.birth_elapsed
			ui.birth_caption.text=ui.Birth.caption(ui.birth_elapsed)
			await process_frame
		await capture(str(shot[1]))
	# B) Kitchen pantry serving, species Aqualy
	ui.pet.start(1,ui.pet.SPECIES[1].name,ui.now())
	ui.pet.needs=[45.0,80.0,90.0,70.0,100.0,50.0]
	ui.pet.coins=200
	ui.screen="house"; ui.room=1; ui.redraw()
	await frames(6)
	ui.art.world.walk_timer=100
	await capture("abc-comida-0-dispensa-fechada")
	ui.art.world.pointer_down(Vector2(381,241))
	ui.art.world.pointer_up(Vector2(381,241))
	await frames(24); await capture("abc-comida-1-abrindo")
	await frames(30); await capture("abc-comida-2-saindo")
	await frames(26); await capture("abc-comida-3-voando")
	await frames(50); await capture("abc-comida-4-mordendo")
	await frames(90); await capture("abc-comida-5-mastigando")
	await frames(160); await capture("abc-comida-6-fim")
	# C) Bath: hop in, shower, out, shake
	ui.pet.needs=[80.0,35.0,90.0,70.0,100.0,50.0]
	ui.room=2; ui.redraw()
	await frames(30)
	ui.art.world.walk_timer=100
	await capture("abc-banho-0-antes")
	ui.wash_action()
	var guard:=0
	while ui.art.world.perch_progress<1.0 and guard<600:
		await physics_frame; guard+=1
		if ui.art.world.bath_jump_t>0.45 and ui.art.world.bath_jump_t<0.55:
			await capture("abc-banho-1-pulando")
	await frames(4); await capture("abc-banho-2-splash")
	await frames(40)
	ui.art.world.start_care("soap")
	await frames(80); await capture("abc-banho-3-chuveiro-espuma")
	await frames(120); await capture("abc-banho-4-enxaguando")
	guard=0
	while ui.art.world.shake_t<0.0 and guard<600:
		await physics_frame; guard+=1
		if ui.art.world.bath_jump_t>0.4 and ui.art.world.bath_jump_t<0.5 and not ui.art.world.bath_jump_entering:
			await capture("abc-banho-5-saindo")
	await frames(16); await capture("abc-banho-6-balancando")
	await frames(90); await capture("abc-banho-7-fim")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	quit()
