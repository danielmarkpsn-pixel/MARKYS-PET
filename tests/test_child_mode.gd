extends SceneTree
# Regression for the unified care experience (the historical test filename is
# kept so the existing CI invokes the replacement suite).
const Pet=preload("res://scripts/pet_state.gd")
const Scene=preload("res://main.tscn")
const H:=3600.0
var failures:=0
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else:
		failures+=1
		printerr("FAIL: "+msg)
func _initialize()->void: call_deferred("run")
func write(path:String,data:Variant)->void:
	var f:=FileAccess.open(path,FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
func clean(path:String)->void:
	for suffix in ["",".bak",".tmp",".bak.tmp",".egg"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
func run()->void:
	var p=Pet.new()
	p.save_path="user://encantics_unified_test.json"
	clean(p.save_path)
	p.start(0,"Brasa",100)
	p.growth_seconds=99000
	p.bond=42
	p.coins=55
	p.advance(100+30*24*H,true)
	check(p.born and p.pending_loss.is_empty() and p.legacy.is_empty(),"guardian keeps the same living Draco during month away")
	check(p.needs[0]>=45 and p.needs[1]>=45 and p.needs[2]>=45 and p.needs[3]>=45 and p.needs[4]>=80 and p.diagnosis()=="healthy" and p.current_mood()=="happy","guardian returns a recoverable healthy companion")
	check(p.growth_seconds==99000 and p.stage()=="Adolescente" and p.bond==42 and p.coins==55,"absence grants no age, no penalty to bond or wallet")
	p.grow_active(10)
	p.advance(p.last_seen+10)
	check(p.growth_seconds==99010,"autosave never duplicates active growth")
	# A v9 fast-growth adult must never be demoted on upgrade. Include an
	# inactive resident and fractional progression, and verify v10 idempotence.
	p.start(0,"Brasa",100)
	p.coins=450
	p.growth_seconds=108000
	p.xp=350
	p.bond=30
	p.adopt_extra(1,"Mare",100)
	p.growth_seconds=28800
	var old:Dictionary=p.export_snapshot()
	old.version=9
	write(p.save_path,old)
	var upgraded=Pet.new()
	upgraded.save_path=p.save_path
	upgraded.legacy_fast_growth=true
	check(upgraded.load_save(100) and upgraded.stage()=="Jovem" and upgraded.growth_seconds==67500 and upgraded.owned_count()==2,"v9 former fast timeline preserves phase and fractional growth")
	check(upgraded.switch_slot(0,100) and upgraded.stage()=="Adulto" and upgraded.growth_seconds==216000 and upgraded.xp==350 and upgraded.bond==30,"inactive adult and data survive upgrade")
	check(upgraded.save() and upgraded.export_snapshot().version==10,"v10 written with single rules")
	var loaded=Pet.new()
	loaded.save_path=p.save_path
	loaded.legacy_fast_growth=true
	check(loaded.load_save(100) and loaded.growth_seconds==216000,"migration does not repeat on v10")
	loaded.growth_seconds=432000
	check(loaded.save(),"old adult with 120 real hours saves")
	var mature=Pet.new()
	mature.save_path=p.save_path
	check(mature.load_save(100) and mature.growth_seconds==432000 and mature.ready_to_depart(),"v0.34 adult retains actual time and qualifies for voluntary journey")
	mature.grow_active(10)
	check(mature.growth_seconds==432010,"clock never regresses after old adult passes new 100-hour milestone")
	# Previous classic save with identical time retains its original timeline.
	old.version=9
	write(p.save_path,old)
	var slow=Pet.new()
	slow.save_path=p.save_path
	check(slow.load_save(100) and slow.growth_seconds==28800,"old slow save retains original age")
	# Formerly lost companion stored in v9 is recoverable, preserving identity.
	var historical=Pet.new()
	historical.start(2,"Broto",100)
	historical.xp=620; historical.bond=37
	var fixture:Dictionary=historical.export_snapshot()
	var memory:Dictionary=historical.snapshot()
	memory.outcome="neglect"
	fixture.version=9
	fixture.born=false
	fixture.collection={}
	fixture.legacy=[memory]
	fixture.pending_loss=memory
	write(p.save_path,fixture)
	var rescued=Pet.new()
	rescued.save_path=p.save_path
	check(rescued.load_save(100+10*H) and rescued.born and rescued.pet_name=="Broto" and rescued.pending_loss.is_empty() and rescued.xp==620 and rescued.bond==37,"historical pending loss safely returns same companion with XP and bond")
	# Backup regression: recover then save; backup remains parseable.
	rescued.coins=777
	check(rescued.save(),"first good save")
	rescued.coins=888
	check(rescued.save(),"backup rotated from valid primary")
	var f:=FileAccess.open(p.save_path,FileAccess.WRITE)
	f.store_string("{corrompido")
	f.close()
	var recovered=Pet.new()
	recovered.save_path=p.save_path
	check(recovered.load_save(100+10*H) and recovered.coins==777,"corrupt primary recovers good backup")
	check(recovered.save() and Pet.save_payload_valid(FileAccess.get_file_as_string(p.save_path+".bak")),"recovery autosave never copies corrupted primary over backup")
	var copy_path:="user://encantics_unified_copy_test.json"
	clean(copy_path)
	check(recovered.export_backup(copy_path),"backup export")
	recovered.coins=1
	check(recovered.import_backup(copy_path,100+10*H) and recovered.coins==777,"backup import retains progress")
	# Permissions: no adult/child menu; only optional microphone/network/share.
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_unified_ui_test.json"
	clean(ui.pet.save_path)
	root.add_child(ui)
	ui.pet.start(0,"Brasa",ui.now())
	ui.screen="house"; ui.room=4; ui.redraw()
	ui.open_routine()
	check(ui.screen=="routine","ordinary care requires no adult or mode")
	ui.open_arcade()
	check(ui.screen=="arcade_menu","all games require no mode")
	ui.open_progress()
	check(ui.screen=="progress" and not ui.has_method("toggle_child_mode"),"settings and backup available with no mode switch")
	ui.open_echo()
	check(ui.screen=="parent_gate","optional microphone asks for specific permission")
	ui.answer_gate(ui.gate_a+ui.gate_b+2)
	check(ui.screen=="parent_gate" and not ui.parent_unlocked,"incorrect response does not authorize microphone")
	ui.answer_gate(ui.gate_a+ui.gate_b)
	check(ui.screen=="echo" and ui.parent_unlocked and ui.consent_scope=="echo","authorization scoped to echo")
	ui.home()
	check(not ui.parent_unlocked and ui.consent_scope=="","leaving optional feature revokes authorization")
	ui.open_photo()
	ui.share_whatsapp()
	check(ui.screen=="parent_gate" and ui.parent_gate_target=="share","external share has separate authorization without launching other apps")
	ui.home()
	ui.open_network()
	check(ui.screen=="parent_gate","network requires its own permission")
	ui.answer_gate(ui.gate_a+ui.gate_b)
	check(ui.screen=="network" and ui.consent_scope=="network","network access scoped to this visit")
	ui._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	ui._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	check(ui.screen=="house" and not ui.parent_unlocked,"background revokes sensitive access")
	ui.open_echo()
	check(ui.screen=="parent_gate","no stale authorization after resume")
	check(ui.incubation_seconds()==180.0,"single three-minute egg incubation")
	ui.pet.legacy_fast_growth=true
	write(ui.incubation_path(),{"species":2,"elapsed":30,"legacy":false})
	ui.load_incubation()
	check(ui.screen=="hatch" and ui.incubation_elapsed==90,"old partially incubated egg keeps progress fraction")
	ui.load_incubation()
	check(ui.incubation_elapsed==90,"egg migration only happens once")
	ui.queue_free()
	await process_frame
	clean(p.save_path); clean(copy_path); clean(ui.pet.save_path if is_instance_valid(ui) else "user://encantics_unified_ui_test.json")
	print("UNIFIED CARE TESTS: %d failures" % failures)
	quit(1 if failures else 0)
