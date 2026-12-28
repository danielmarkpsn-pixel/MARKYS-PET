extends SceneTree
# A short recording of the actual gameplay, using the same physics and input
# methods a player uses. The APK does not include this script.
const Scene=preload("res://main.tscn")

func _initialize() -> void:
	call_deferred("run")

func frames(count: int) -> void:
	for i in range(count): await process_frame

func drag_to(w, goal:Vector2, count:int) -> void:
	var start:Vector2=w.prop.position
	w.pointer_down(start)
	for i in range(1,count+1):
		w.pointer_move(start.lerp(goal,float(i)/count))
		await process_frame
	w.pointer_up(goal)

func run() -> void:
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_demo.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.add_child(ui)
	ui.pet.start(0,"Flamy",ui.now())
	ui.pet.needs=[58.0,48.0,62.0,62.0,100.0,42.0]
	ui.screen="house"
	ui.room=3
	ui.status="Toque no chão: o Draco anda!"
	ui.redraw()
	await frames(10)
	var w=ui.art.world
	w.pointer_down(Vector2(345,315))
	w.pointer_up(Vector2(345,315))
	await frames(45)
	w.pointer_down(Vector2(97,316))
	w.pointer_up(Vector2(97,316))
	await frames(52)
	w.jump()
	await frames(32)
	ui.feedback("Lance a bola para brincar.",false)
	await drag_to(w,Vector2(258,176),12)
	await frames(76)
	ui.change_room(1)
	await frames(40)
	ui.choose_object("fruit")
	await frames(95)
	ui.change_room(2)
	await frames(40)
	ui.choose_object("soap")
	await frames(110)
	ui.change_room(0)
	await frames(40)
	ui.status="Hora de dormir e recuperar energia."
	ui.toggle_sleep()
	await frames(120)
	var path:String=ui.pet.save_path
	root.remove_child(ui)
	ui.queue_free()
	await frames(2)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path+".bak"))
	quit()
