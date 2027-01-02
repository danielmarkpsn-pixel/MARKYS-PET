extends SceneTree
const World=preload("res://scripts/pet_world.gd")
const Art=preload("res://scripts/art.gd")
const Physics=preload("res://scripts/room_physics.gd")
const Data=preload("res://scripts/kick_pose_data.gd")
const Kick=preload("res://scripts/kick_pose_motion.gd")
var failures:=0
func _initialize()->void:call_deferred("run")
func check(ok:bool,msg:String)->void:
	if ok:print("PASS: "+msg)
	else:failures+=1;printerr("FAIL: "+msg)
func frames(n:int)->void:
	for i in range(n):await physics_frame
	await process_frame
func run()->void:
	var unique:Dictionary={}
	var names:Dictionary={}
	for room in range(5):
		var base:=Physics.material(room,220,0.5)
		names[base.name]=true
		check(base.name!=Physics.material(room,28,0).name,"room %d has distinct center and edge materials"%room)
		var p:=Vector2(220,244)
		check(Physics.ball_unproject(room,Physics.ball_projection(room,p,.7),.7).distance_to(p)<.001 and Physics.scale_at(room,1)<1,"room %d inverse perspective and depth scale"%room)
		check(Physics.wall_limits(room).x>=0 and Physics.wall_limits(room).y<=440,"room %d wall geometry is bounded"%room)
	check(names.size()==5,"all five central surfaces are different")
	check(Physics.ground_speed(200,.5,0)<Physics.ground_speed(200,.5,3),"soft rug loses more rolling energy than garden stone")
	var rig=Kick.new()
	for sp in range(6):
		check(rig.load_species(sp),"element %d measured kick fields load"%sp)
		for stage in range(5):
			var entry:Dictionary=Data.ATLAS[sp][stage]
			var tex:Texture2D=load(entry.path)
			check(tex!=null and entry.regions.size()==4 and entry.heights.size()==5,"element %d stage %d dedicated pose atlas"%[sp,stage])
			for region in entry.regions:
				check(Rect2(Vector2.ZERO,Vector2(tex.get_size())).encloses(region),"pose stays inside atlas")
				unique[entry.path+str(region)]=true
	check(unique.size()==72,"72 independent painted key poses across six species and three age bands")
	# Exercise the real visual rig and actor with a ball, not just catalog math.
	for spec in [0,2,3,5]:
		var art=Art.new()
		art.species=spec;art.stage=2 if spec%2==0 else 4;art.room=3;art.mode="pet";art.size=Vector2(440,400)
		root.add_child(art);art.enable_world();await frames(8)
		var w=art.world
		w.walk_timer=100;w.bond=80;w.actor.position=Vector2(190,w.FLOOR_Y-1);w.target_x=190
		var hit:Array[int]=[]
		var surfaces:Array[String]=[]
		w.interaction.connect(func(kind):if kind=="ball_hit":hit.append(1))
		w.ball_surface_contact.connect(func(_power,where):surfaces.append(where))
		w.prop.freeze=true;w.ball_depth=0.0;w.place_held_prop(Vector2(270,285))
		w.pointer_down(w.ball_visual_position())
		w.pointer_move(Vector2(270,295))
		w.throw_velocity=Vector2.ZERO;w.pointer_up(Vector2(270,295))
		var saw_prepare:=false
		var saw_contact:=false
		var saw_follow:=false
		for i in range(520):
			await physics_frame
			var plan:Dictionary=art.kick_plan()
			if w.ball_phase=="prepare" and not plan.is_empty():saw_prepare=true
			if w.ball_strike_t>=0 and not plan.is_empty():
				if int(plan.pose)==3:saw_contact=true
				if int(plan.pose)==4:saw_follow=true
				if w.ball_strike_t<.04:
					check(absf(w.depth-w.ball_depth)<.20 and not w.is_airborne() and w.ball_contact_age>=0,"physical contact aligns the pet and ball on the ground")
			if w.ball_phase=="" and hit.size()>0:break
		check(saw_prepare and saw_contact and saw_follow and hit.size()==1,"element %d real illustrated preparation, contact, follow-through once"%spec)
		check(surfaces.size()>0,"surface collision generates independent low-volume Foley events")
		check(w.ball_depth>=0 and w.ball_depth<=1,"ball remains on a legal depth lane")
		if spec==0:
			w.cancel_ball_round()
			w.pointer_down(w.ball_visual_position())
			w.pointer_move(Vector2(315,110))
			await frames(2)
			var drop_y:float=w.prop.position.y
			w.throw_velocity=Vector2.ZERO
			w.pointer_up(Vector2(315,110))
			await frames(2)
			check(drop_y<150 and w.prop.position.y<170,"held ball keeps finger height across physics frames and release")
			var bounced:=false
			for i in range(100):
				await physics_frame
				if w.prop.linear_velocity.y < -25 and w.prop.position.y>190:bounced=true
			check(bounced,"real held-ball drop rebounds from the room surface")
		art.queue_free();await process_frame
	print("BALL ROOM DETAIL: %d failures"%failures)
	quit(1 if failures else 0)
