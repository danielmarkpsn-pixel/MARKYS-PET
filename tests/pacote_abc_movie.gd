extends SceneTree
# Real game footage for dan: nascimento | comida | banho (user arg).
const Scene=preload("res://main.tscn")
var ui
func _initialize()->void: call_deferred("run")
func wait_s(seconds:float)->void:
	var elapsed:=0.0
	while elapsed<seconds:
		await process_frame
		elapsed+=ui.get_process_delta_time()
func run()->void:
	var which:="nascimento"
	var args:=OS.get_cmdline_user_args()
	if args.size()>0: which=args[0]
	ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_abc_movie.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.incubation_path()))
	root.add_child(ui)
	await process_frame
	match which:
		"nascimento":
			ui.selected=0; ui.start_incubation(); ui.advance_incubation(60)
			await wait_s(6.7)
		"comida":
			ui.pet.start(1,ui.pet.SPECIES[1].name,ui.now())
			ui.pet.needs=[45.0,80.0,90.0,70.0,100.0,50.0]
			ui.pet.coins=200
			ui.screen="house"; ui.room=1; ui.redraw()
			await wait_s(.7)
			ui.art.world.walk_timer=100
			ui.art.world.pointer_down(Vector2(381,241))
			ui.art.world.pointer_up(Vector2(381,241))
			await wait_s(6.2)
		"banho":
			ui.pet.start(1,ui.pet.SPECIES[1].name,ui.now())
			ui.pet.needs=[80.0,35.0,90.0,70.0,100.0,50.0]
			ui.screen="house"; ui.room=2; ui.redraw()
			await wait_s(.7)
			ui.art.world.walk_timer=100
			ui.wash_action()
			var guard:=0.0
			while ui.art.world.perch_progress<1.0 and guard<8.0:
				await process_frame
				guard+=ui.get_process_delta_time()
			await wait_s(.8)
			# Manual scrub, as the player does: drag the soap over the coat.
			var w=ui.art.world
			w.pointer_down(w.prop.position)
			for stroke in range(7):
				var y:=.58 if stroke%2==0 else .84
				for step in range(9):
					var x:=lerpf(-.26,.26,float(step)/8.0)
					if stroke%2==1: x=-x
					w.pointer_move(w.coat_world(Vector2(x,y)))
					await wait_s(.045)
			w.pointer_up(w.prop.position)
			await wait_s(.5)
			ui.wash_action()
			guard=0.0
			while (ui.art.world.care_kind!="" or ui.art.world.bath_jump_t>=0.0 or ui.art.world.shake_t>=0.0) and guard<12.0:
				await process_frame
				guard+=ui.get_process_delta_time()
			await wait_s(.8)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	quit()
