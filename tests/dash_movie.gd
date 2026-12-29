extends SceneTree
const Scene=preload("res://main.tscn")
const Pet=preload("res://scripts/pet_state.gd")
const Run=preload("res://scripts/dash_run.gd")
func _initialize()->void: call_deferred("run_demo")
func frames(n:int)->void:
	for i in range(n): await process_frame
func run_demo()->void:
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_dash_movie.json"
	for path in [ui.pet.save_path,ui.pet.save_path+".bak",ui.pet.save_path+".egg"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	root.add_child(ui)
	ui.pet.child_mode=false
	ui.pet.start(0,"Flamy",ui.now())
	ui.pet.growth_seconds=Pet.GROWTH_THRESHOLDS[1]
	ui.pet.needs=[92.0,95.0,100.0,65.0,100.0,60.0]
	ui.screen="house";ui.room=4;ui.redraw()
	await frames(42)
	ui.open_arcade();ui.choose_arcade_page(2)
	await frames(70)
	ui.start_game("dash")
	var a=ui.arcade
	# Reproducible test seed; use actual commands, gameplay and rewards.
	a.run=Run.new()
	a.run.start(32,ui.pet.needs[2],ui.pet.needs[0])
	await frames(82)
	var last_row:=-1.0
	var selected_lane:=1
	var challenge:=""
	var performed:=false
	var row_index:=0
	for frame in range(26*30):
		if ui.screen!="game": break
		var r=a.run
		for w in r.waves:
			var gap:float=float(w.at)-r.distance
			if gap< -0.01 or gap>14.0: continue
			if float(w.at)!=last_row:
				last_row=float(w.at)
				selected_lane=int(w.safe)
				challenge=""
				performed=false
				row_index+=1
				# Demonstrate one rock impact, then genuine fire jump / arch slide.
				for ob in r.objects:
					if absf(float(ob.at)-last_row)>.001 or not ob.kind in Run.HAZARDS: continue
					if (row_index==1 and ob.kind=="rock") or (row_index==2 and ob.kind=="fire") or (row_index==3 and ob.kind=="arch") or (row_index>4 and row_index%5==0 and ob.kind in ["fire","arch","thorns"]):
						selected_lane=int(ob.lane)
						challenge=str(ob.kind)
						break
			if selected_lane<r.lane: ui.dash_command("left")
			elif selected_lane>r.lane: ui.dash_command("right")
			if not performed and gap/r.speed<.36:
				if challenge in ["fire","thorns"]: ui.dash_command("jump")
				elif challenge=="arch": ui.dash_command("slide")
				performed=true
			break
		await process_frame
	if ui.screen=="game": ui.finish_game()
	await frames(110)
	root.remove_child(ui);ui.queue_free()
	await process_frame
	quit()
