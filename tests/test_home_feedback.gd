extends SceneTree

const Feedback=preload("res://scripts/home_feedback.gd")
const Scene=preload("res://main.tscn")
const Pet=preload("res://scripts/pet_state.gd")
var failures:=0

func _initialize()->void:
	call_deferred("run")

func check(ok:bool,message:String)->void:
	if ok: print("PASS: "+message)
	else:
		failures+=1
		printerr("FAIL: "+message)

func run()->void:
	check(Feedback.select(true,"care","result","urgent",true,"idle","room").source=="save","save error takes precedence")
	check(Feedback.select(false,"care","result","urgent",true,"idle","room").source=="instruction","active instruction takes precedence")
	check(Feedback.select(false,"","result","urgent",true,"idle","room").source=="result","recent result takes precedence")
	check(Feedback.select(false,"","","urgent",true,"idle","room").action=="care","critical notice routes to care")
	check(Feedback.select(false,"","","",true,"idle","room").action=="dismiss","welcome can be dismissed")
	check(Feedback.live_text("short",3,2.99)=="short" and Feedback.live_text("short",3,3)=="","transient feedback expires at its deadline")
	var portrait:=Vector2(480,900)
	var safe:=Rect2(0,38,480,810)
	var fit:=Feedback.fit_portrait(safe,portrait)
	check(fit.get_scale().is_equal_approx(Vector2(.9,.9)) and fit.origin.is_equal_approx(Vector2(24,38)),"portrait fits an inset without distorting the world")
	check(Feedback.fit_portrait(Rect2(),portrait)==Transform2D.IDENTITY,"missing safe area keeps the original portrait")
	var cfg:=ConfigFile.new()
	check(not Feedback.reduce_motion(cfg),"off by default")
	cfg.set_value("display","reduce_motion","invalid")
	check(not Feedback.reduce_motion(cfg),"invalid config falls back safely")
	var token:=str(Time.get_ticks_usec())
	var path:="user://encantics-home-test-"+token
	var ui=Scene.instantiate()
	ui.preferences_path=path+".cfg"
	ui.pet.save_path=path+".json"
	cfg.set_value("audio","music",false)
	cfg.save(ui.preferences_path)
	root.add_child(ui)
	await process_frame
	ui.selected=0
	ui.start_incubation()
	ui.advance_incubation(60)
	ui.advance_birth(10)
	check(ui.name_field.position.y<300 and ui.name_submit.position.y+ui.name_submit.size.y<450,"name form visible before keyboard")
	ui.name_field.text="Fagulha"
	for keyboard in [360.0,450.0,560.0,630.0]:
		ui.fit_name_keyboard(keyboard*float(ui.get_window().size.y)/900.0)
		check(ui.name_submit.position.y+ui.name_submit.size.y<=900.0-keyboard+1 and ui.name_field.position.y>=0,"name and confirmation above keyboard %d"%int(keyboard))
	ui.fit_name_keyboard(0)
	check(ui.name_field.text=="Fagulha","keyboard reflow preserves typed name")
	ui.adopt()
	check(ui.pet.pet_name=="Fagulha","adoption uses typed name")
	check(ui.first_visit_hint and ui.home_view.source=="welcome","first adoption shows one optional hint")
	var before:Dictionary=ui.pet.export_snapshot()
	ui.home_dismiss.pressed.emit()
	check(not ui.first_visit_hint and ui.home_view.source!="welcome" and before==ui.pet.export_snapshot(),"dismissal has no gameplay effect")
	ui.screen="settings"
	ui.redraw()
	ui.toggle_home_motion()
	check(ui.reduce_motion and before==ui.pet.export_snapshot(),"motion preference does not change pet data")
	cfg.load(ui.preferences_path)
	check(Feedback.reduce_motion(cfg) and cfg.get_value("audio","music")==false,"motion persists without overwriting music")
	ui.pet.sound=false
	ui.home()
	check(ui.art.reduce_motion and not ui.first_visit_hint,"re-entering home preserves motion setting without replaying hint")
	ui.first_visit_hint=true
	ui.change_room(1)
	check(not ui.first_visit_hint and ui.room==1,"room change clears first visit")
	ui.change_room(2)
	check(ui.room==2 and ui.wash_button.text=="Sabonete","bath starts with soap, not rinse")
	ui.pet.records["match"]=12
	ui.pet.save()
	ui.pet.save()
	var primary:=FileAccess.open(ui.pet.save_path,FileAccess.WRITE)
	primary.store_string("broken")
	primary.close()
	var recover:=Pet.new()
	recover.save_path=ui.pet.save_path
	check(recover.load_save(ui.now()) and recover.records.get("match")==12,"corrupt primary recovers preserved v10 record")
	root.remove_child(ui)
	ui.queue_free()
	for suffix in [".cfg",".json",".json.bak",".json.egg",".json.tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("HOME FEEDBACK: %d failures"%failures)
	quit(0 if failures==0 else 1)
