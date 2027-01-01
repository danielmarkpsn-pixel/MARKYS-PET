extends SceneTree
const Run=preload("res://scripts/dash_run.gd")
const View=preload("res://scripts/crystal_dash.gd")
const Landscape=preload("res://scripts/dash_landscape.gd")
var failures:=0
func _initialize()->void: call_deferred("run_tests")
func check(ok:bool,what:String)->void:
	if ok: print("PASS: "+what)
	else: failures+=1;printerr("FAIL: "+what)
func model(seed_value:int,level:=1)->Run:
	var r:=Run.new()
	r.difficulty=level
	r.independent_stamina=true
	r.start(seed_value)
	r.countdown=0
	return r
func touch(view:View,index:int,pos:Vector2,down:bool)->void:
	var e:=InputEventScreenTouch.new()
	e.index=index;e.position=pos;e.pressed=down
	view._gui_input(e)
func drag(view:View,index:int,pos:Vector2)->void:
	var e:=InputEventScreenDrag.new()
	e.index=index;e.position=pos
	view._gui_input(e)
func run_tests()->void:
	Landscape.prepare()
	check(Landscape.world!=null and Landscape.props!=null and Landscape.regions.size()==8,"three authored landscape/road materials and all eight illustrated obstacle/relic sprites imported")
	var view:=View.new()
	view.size=Vector2(436,725)
	view.fixed_seed=12
	root.add_child(view)
	view.set_process(false)
	var r:=view.run
	var perspective:=true
	for d in range(0,950,7):
		r.distance=d
		var prior_y:=view.project(1.0,-6).y
		var prior_width:=view.project(2.0,-6).x-view.project(0.0,-6).x
		for z in range(-4,151,4):
			var p:=view.project(1.0,z)
			var width:=view.project(2.0,z).x-view.project(0.0,z).x
			perspective=perspective and p.is_finite() and p.y<prior_y and width<prior_width and width>0
			prior_y=p.y;prior_width=width
		var p0:=view.project(1.0,28)
		r.distance+=.4
		var p1:=view.project(1.0,27.6)
		perspective=perspective and p0.distance_to(p1)<9.5
	check(perspective,"pinhole lens: depth, width and continuous road motion across 950 world units")
	r.distance=140
	check(absf(view.project(1.0,0).x-View.CX)<.01 and absf(view.project(1.0,0).y-View.NEAR)<.01,"collision plane equals grounded player projection")
	var curve:=false
	for d in range(0,900,10):
		r.distance=d
		curve=curve or absf(view.project(1.0,55).x-view.project(1.0,0).x)>20.0
	check(curve,"road really bends, not a vertical scrolling trapezoid")
	r=model(44);view.run=r;view.set_process(true)
	touch(view,0,Vector2(200,420),true)
	drag(view,0,Vector2(178,420))
	drag(view,0,Vector2(70,410))
	touch(view,0,Vector2(70,410),false)
	check(r.lane==0 and r.jump_age<0,"one long native swipe = exactly one lane command, not a second jump")
	r.advance(.2)
	touch(view,1,Vector2(100,400),true)
	drag(view,1,Vector2(125,400))
	touch(view,1,Vector2(125,400),false)
	check(r.lane==1,"short deliberate right swipe responds at native touch threshold")
	touch(view,2,Vector2(230,520),true)
	touch(view,2,Vector2(230,520),false)
	check(r.jump_age>=0 and not r.sliding(),"tap launches a jump immediately on release")
	r.advance(.25);r.advance(.16)
	var h:=r.lift()
	touch(view,3,Vector2(220,390),true)
	drag(view,3,Vector2(220,443))
	touch(view,3,Vector2(220,443),false)
	check(r.airborne() and r.dive_age>=0 and absf(r.lift()-h)<.01,"down swipe while jumping starts a dive without teleport")
	r.advance(.11)
	check(r.lift()>0 and r.lift()<h and not r.sliding(),"dive descends continuously")
	r.advance(.10)
	check(r.sliding() and not r.airborne() and r.lift()==0,"dive transitions into ground-level slide")
	r=model(9);r.objects.clear();r.next_wave=1000;r.add_object("rock",0,1)
	r.advance(.16)
	check(r.passed.size()==1 and r.dodged==1 and r.lives==3,"passed rock remains visible behind player and collision resolves once")
	r.advance(.25);r.advance(.25);r.advance(.25)
	check(r.passed.is_empty() and r.dodged==1,"passed objects leave the camera and never resolve twice")
	r=model(13);r.objects.clear();r.next_wave=1000;r.add_object("rock",1,1)
	r.advance(.1)
	var speed_before:=r.speed
	r.advance(.15)
	check(r.lives==2 and r.speed<speed_before and r.recovery>0,"collision visibly slows the race without restarting")
	r=model(5);r.objects.clear();r.next_wave=1000;r.add_object("crystal",1,1)
	r.advance(.25)
	check(r.crystals==1 and r.passed.is_empty(),"collected crystal disappears while terrain remains")
	for level in range(1,4):
		for fps in [30,60,120]:
			r=model(980+level,level)
			for tick in range(95*fps):
				var next:Dictionary={}
				for w in r.waves:
					if w.at-r.distance>=0:
						next=w;break
				if not next.is_empty() and next.at-r.distance<maxf(12.0,r.speed*.65):
					if int(next.safe)>r.lane: r.command("right")
					elif int(next.safe)<r.lane: r.command("left")
				r.advance(1.0/float(fps))
			check(r.active and r.lives==3 and r.elapsed>=94 and r.crystals>=90 and r.objects.size()<140 and r.passed.size()<40,"level %d at %d FPS: 95-second reachable path, %d crystals and all hearts"%[level,fps,r.crystals])
	root.remove_child(view);view.queue_free()
	await process_frame
	print("DASH REFINEMENT: %d failures"%failures)
	quit(1 if failures else 0)
