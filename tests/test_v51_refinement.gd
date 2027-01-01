extends SceneTree
const Rules=preload("res://scripts/dragon_trials_state.gd")
const Design=preload("res://scripts/draco_design.gd")
const Voice=preload("res://scripts/draco_voice.gd")
const Birth=preload("res://scripts/draco_birth_motion.gd")
const Rig=preload("res://scripts/draco_motion_library.gd")
const Scene=preload("res://main.tscn")
var fails:=0
func _initialize()->void:call_deferred("run")
func check(ok:bool,what:String)->void:
	if ok:print("PASS: "+what)
	else:fails+=1;printerr("FAIL: "+what)
func run()->void:
	check(Rig.sample("flight",0)[3]<-.5 and Rig.sample("flight",.5)[3]>.7,"Blender baked wing cycle")
	check(Rig.sample("walk",0)[5]!=Rig.sample("walk",0)[6] and Rig.sample("walk",0)==Rig.sample("walk",1),"baked alternating and seamless gait")
	for spec in range(6):
		for f in [Design.form(spec,0),Design.form(spec,4),Design.form(spec,1,"rest"),Design.form(spec,1,"rear")]:
			check(f.tex!=null and f.region.size.x>100 and f.region.size.y>100,"original sprite %d"%spec)
		check(Voice.creature_sample("hungry",spec,1,0)!=null,"creature Foley %d"%spec)
	var sim:=Rules.new();sim.setup("vault",[0,1,2,3],[],1,123);sim.begin()
	sim.items.clear();sim.item_due=99;sim.power_due=99
	var a:=sim.players[0];a.p=Rules.CENTER+Vector2(0,-94);a.crystals=20
	sim.tick()
	check(sim.wake_phase=="sleep" and a.crystals==14 and a.stun>0,"sleeping guardian chain collides and knocks away")
	for i in range(15):sim.tick()
	check(a.crystals==14,"one collision cannot repeatedly deduct crystals")
	check(Rules.rival_name({"id":1,"bot":true,"species":4},0)=="Lumy","bot names use elements")
	check(Rules.sky_collision({"z":0.0,"duck":0.0},"low"),"standing hits low")
	check(not Rules.sky_collision({"z":20.0,"duck":0.0},"low"),"jump clears low height")
	check(Rules.sky_collision({"z":0.0,"duck":0.0},"high"),"standing hits high")
	check(not Rules.sky_collision({"z":0.0,"duck":1.0},"high"),"duck clears high")
	check(Rules.sky_collision({"z":20.0,"duck":0.0},"high"),"jump at wrong height hits high")
	check(Birth.sample(0,0).cracks==0 and Birth.sample(Birth.JUMP_AT-.2,0).peek>.95,"birth clean egg, peek before leap")
	var ui=Scene.instantiate();ui.pet.save_path="user://v51_test.json";root.add_child(ui);await process_frame
	ui.pet.start(0,"Fagulha",ui.now());ui.screen="house";ui.redraw();await process_frame
	ui.pet_says("Eu tô com fome, me alimenta?",true)
	check(ui.art.speech_text=="Eu tô com fome, me alimenta?" and ui.art.speech_until>ui.art.t,"direct speech bubble with expiry")
	ui.release_presentation_audio();ui.queue_free();await process_frame
	DirAccess.remove_absolute("user://v51_test.json")
	print("V51: %d failures"%fails);quit(1 if fails else 0)
