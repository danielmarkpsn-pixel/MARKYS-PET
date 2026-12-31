extends SceneTree
const Micro=preload("res://scripts/draco_micro_motion.gd")
const Rig=preload("res://scripts/draco_life_motion.gd")
const Scene=preload("res://main.tscn")
const Props=preload("res://scripts/arcade_prop_art.gd")
const Rear=preload("res://scripts/runner_art.gd")
const Dash=preload("res://scripts/crystal_dash.gd")
const Adventure=preload("res://scripts/adventure_arcade.gd")
const Run=preload("res://scripts/dash_run.gd")
const Games=preload("res://scripts/game_catalog.gd")
const Blend=preload("res://scripts/arena_realm_blend.gd")
var failures:=0
func _initialize()->void:call_deferred("run")
func check(ok:bool,msg:String)->void:
	if ok:print("PASS: "+msg)
	else:failures+=1;printerr("FAIL: "+msg)
func event_signature(species:int,stage:int)->Array:
	var m:=Micro.new();m.reset(species,stage,47)
	var trace:=[]
	for i in range(2400):
		var frame:=m.advance(.02,"happy",false,false,3.0)
		if i%29==0:trace.append([m.phase,roundf(float(frame.a)*100),roundf(float(frame.tail)*100),roundf(float(frame.head_roll)*100)])
	return [trace,m.serial]
func mesh_safe(rig:Rig)->bool:
	rig.update_mesh()
	for i in range(0,rig.indices.size(),3):
		var a:=rig.indices[i];var b:=rig.indices[i+1];var c:=rig.indices[i+2]
		var old:float=(rig.points[b]-rig.points[a]).cross(rig.points[c]-rig.points[a])
		var next:float=(rig.frame[b]-rig.frame[a]).cross(rig.frame[c]-rig.frame[a])
		if next<=old*.008:return false
	return true
func run()->void:
	var signatures:=[]
	for spec in range(6):
		var young:=event_signature(spec,1);var adult:=event_signature(spec,4)
		signatures.append(hash(young[0]))
		check(young[1]>adult[1] and adult[1]>=2,"element %d adult gestures are less frequent"%spec)
		var m:=Micro.new();m.reset(spec,1,47)
		m.start_event("happy")
		for i in range(20):m.advance(.02,"happy",false,false,3)
		var focus:=m.advance(.02,"happy",false,true,3)
		check(m.phase=="wait" and focus.look==Vector2.ZERO and focus.head_roll==0.0,"element %d micro gesture yields to touch/care"%spec)
		var last:float=focus.breath
		var breathing:=false
		for i in range(70):
			var rest:=m.advance(.02,"tired",true,false,3)
			breathing=breathing or absf(float(rest.breath)-last)>.1
			if rest.look!=Vector2.ZERO or rest.a!=0.0:failures+=1
		check(breathing,"element %d rest breathes without idle scanning"%spec)
	var unique:Dictionary={}
	for signature in signatures:unique[signature]=true
	check(unique.size()==6,"all six species have distinct timed gesture traces")
	for group in [Props.GEM_REGIONS,Props.PROP_REGIONS]:
		for r in group:
			var fit:=Props.fitted(Rect2(0,0,49,49),r)
			check(Rect2(0,0,1536,1024).encloses(r) and fit.size.x<=49.01 and fit.size.y<=49.01 and absf(fit.size.aspect()-r.size.aspect())<.001,"original prop fits its logical hitbox with preserved aspect ratio")
	for path in [Rear.A_PATH,Rear.B_PATH,Rear.JUMP_PATH,Rear.CROUCH_PATH]:
		check(Rear.atlas(path)!=null and Rear.cells[path].size()==6,"six authored poses in "+path)
		for c in Rear.cells[path]:
			check(Rect2(0,0,1536,1024).encloses(c.region) and c.paw_y>40 and c.paw_y<=c.region.size.y,"correct sprite region and foot anchor")
	var dash:=Dash.new();var trail:=Adventure.new()
	var slabs:=0;var skipped:=0;var valid:=true
	for i in range(1500):
		var dist:=i*.037
		var near_z:=clampf(floorf((dist+Run.LOOK)/7.0)*7.0-dist,-15,Run.LOOK)
		var far_z:=clampf(near_z+7.0,-15,Run.LOOK)
		if dash.track_strip_visible(far_z,near_z):
			slabs+=1
			var polygon:=PackedVector2Array([dash.project(-.5,far_z),dash.project(.5,far_z),dash.project(.5,near_z),dash.project(-.5,near_z)])
			valid=valid and Geometry2D.triangulate_polygon(polygon).size()==6
		else:skipped+=1
		var z:=clampf(floorf((dist+475.0)/30.0)*30.0-dist,-30,475)
		if trail.hurdle_strip_visible(minf(z+30,475),z):
			var p:=PackedVector2Array([trail.hurdle_project(-.95,minf(z+30,475)),trail.hurdle_project(.95,minf(z+30,475)),trail.hurdle_project(.95,z),trail.hurdle_project(-.95,z)])
			valid=valid and Geometry2D.triangulate_polygon(p).size()==6
	check(slabs>0 and skipped>0 and valid,"1,500 near-horizon phases: only valid visible road polygons")
	dash.free();trail.free()
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_v47_refinement.json"
	for suffix in ["",".bak",".egg",".tmp"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+suffix))
	root.add_child(ui);await process_frame
	var rig:=Rig.new()
	for spec in range(6):
		ui.pet.start(spec,"Teste",ui.now());ui.screen="house";ui.room=0;ui.redraw()
		for stage in range(5):
			ui.pet.growth_seconds=ui.pet.GROWTH_THRESHOLDS[stage]
			ui.refresh_stats()
			var form:Dictionary=ui.art.form_sprite()
			var tex:Texture2D=form.tex
			rig.prepare(spec,stage,form.region,Vector2(tex.get_size()));rig.reset(spec,stage)
			rig.eyes=.42;rig.eye_bias=.12;rig.head_roll=.075;rig.breath=.6;rig.gaze=Vector2(.5,-.14);rig.tip_a=.75;rig.tip_b=-.6;rig.tail=.5
			check(mesh_safe(rig),"element %d age %d articulated face mesh stays unfolded"%[spec,stage])
			var p:=rig.points[rig.points.size()/3]
			check(rig.frame[rig.points.size()/3].distance_to(rig.deformed(p,rig.influences(p)))<.0001,"mesh and real care interaction use same deformation")
			check(rig.deformed(Vector2(.5,1),rig.influences(Vector2(.5,1))).distance_to(Vector2(.5,1))<.002,"planted paws stay fixed")
	ui.pet.needs=[95.,95.,95.,75.,100.,50.];ui.pet.sleeping=false
	ui.start_game("catch",1)
	var board=ui.arcade;var initial:int=board.arena_skin
	var remaining:float=ui.game_left
	ui.on_arcade_score(5)
	check(board==ui.arcade and board.realm_blend.from==initial and board.arena_skin==Games.realm("catch",2) and board.realm_blend.elapsed==0,"level-up keeps same live board and starts a new scenery blend")
	check(ui.game_left==remaining and ui.game_hits==5,"level-up keeps timer and score")
	ui.pause_game(true);await process_frame
	check(board.realm_blend.elapsed==0,"pause stops transition as well as play")
	ui.resume_game();board.realm_blend.advance(.5)
	check(board.realm_blend.mix_value()>0 and board.realm_blend.mix_value()<1,"seamless partial crossfade")
	board.realm_blend.advance(1)
	check(board.realm_blend.mix_value()==1.0,"crossfade reaches new realm")
	ui.finish_game()
	var save_path:String=ui.pet.save_path
	ui.release_presentation_audio();root.remove_child(ui);ui.queue_free();await process_frame
	for suffix in ["",".bak",".egg",".tmp"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path+suffix))
	print("V47 REFINEMENT: %d failures"%failures)
	quit(1 if failures else 0)
