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
	ui.room=1
	ui.status="Arraste a fruta até a boca."
	ui.redraw()
	await frames(12)
	w=ui.art.world
	await drag_to(w,w.visual_feet()-Vector2(0,110),18)
	await frames(36)
	ui.room=2
	ui.status="Esfregue o sabonete para limpar."
	ui.redraw()
	await frames(10)
	w=ui.art.world
	w.pointer_down(w.prop.position)
	for i in range(6):
		var p:Vector2=w.visual_feet()-Vector2(-42 if i%2==0 else 42,88)
		w.pointer_move(p)
		await frames(4)
	w.pointer_up(w.visual_feet()-Vector2(0,88))
	await frames(35)
	ui.room=0
	ui.status="Hora de dormir e recuperar energia."
	ui.redraw()
	await frames(10)
	ui.toggle_sleep()
	await frames(120)
	var path:String=ui.pet.save_path
	root.remove_child(ui)
	ui.queue_free()
	await frames(2)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path+".bak"))
	quit()
