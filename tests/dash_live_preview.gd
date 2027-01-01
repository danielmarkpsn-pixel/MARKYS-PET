extends SceneTree
# A diagnostic playthrough, with normal input events and the actual run
# simulation. No cutaway or animation mockup.
const Scene=preload("res://main.tscn")
const Dash=preload("res://scripts/dash_run.gd")
func _initialize()->void: call_deferred("demo")
func swipe(view,delta:Vector2)->void:
	var center:Vector2=view.size*.5
	var down:=InputEventScreenTouch.new();down.index=0;down.pressed=true;down.position=center
	view._gui_input(down)
	var drag:=InputEventScreenDrag.new();drag.index=0;drag.position=center+delta;drag.relative=delta
	view._gui_input(drag)
	var up:=InputEventScreenTouch.new();up.index=0;up.position=center+delta;up.pressed=false
	view._gui_input(up)
func demo()->void:
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_v50_dash_live.json"
	root.add_child(ui);await process_frame
	ui.pet.start(0,"Flamy",ui.now())
	ui.pet.needs=[95.,95.,100.,85.,100.,60.]
	ui.pet.sound=false
	ui.start_game("dash",1)
	var view=ui.arcade
	view.run=Dash.new();view.run.independent_stamina=true;view.run.start(32)
	# Natural level/biome progression. Aim at the guaranteed route, but
	# choose a jumping or sliding challenge when there is one to demonstrate.
	var row:=-1.0
	var target:=1
	var action:=""
	var action_used:=false
	var row_index:=0
	for tick in range(23*30):
		if ui.screen!="game": break
		var r=view.run
		if r.countdown<=0:
			for w in r.waves:
				var gap:float=w.at-r.distance
				if gap<0 or gap/r.speed>1.22: continue
				if float(w.at)!=row:
					row=float(w.at);row_index+=1
					target=int(w.safe);action="";action_used=false
					for ob in r.objects:
						if absf(float(ob.at)-row)>.001 or not ob.kind in Dash.HAZARDS: continue
						if (row_index==2 and ob.kind=="fire") or (row_index==3 and ob.kind=="arch") or (row_index>4 and row_index%4==0 and ob.kind in ["fire","thorns","arch"]):
							target=int(ob.lane)
							action="slide" if ob.kind=="arch" else "jump"
							break
				if target<r.lane: swipe(view,Vector2(-84,0))
				elif target>r.lane: swipe(view,Vector2(84,0))
				if not action_used and action!="" and gap/r.speed<(.39 if action=="jump" else .28):
					swipe(view,Vector2(0,-90 if action=="jump" else 90));action_used=true
				break
		await process_frame
	if ui.screen=="game": ui.finish_game()
	await create_timer(1.1).timeout
	ui.release_presentation_audio()
	await create_timer(.3).timeout
	root.remove_child(ui);ui.queue_free();view=null;ui=null
	await process_frame;await process_frame
	await create_timer(.2).timeout
	quit()
