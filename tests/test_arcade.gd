extends SceneTree
const Scene=preload("res://main.tscn")
const Voice=preload("res://scripts/draco_voice.gd")
const Arcade=preload("res://scripts/arcade.gd")
var failures:=0
func check(ok:bool,name:String)->void:
	if ok: print("PASS: "+name)
	else:
		failures+=1
		printerr("FAIL: "+name)
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_arcade_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	root.add_child(ui)
	await process_frame
	ui.pet.start(0,"Brasa",ui.now())
	ui.screen="house"
	ui.room=3
	ui.redraw()
	await process_frame
	check(ui.art.emotion_regions.size()==18,"18 distinct emotion sprite regions")
	var before:float=ui.pet.needs[3]
	ui.tickle()
	check(ui.art.mood=="laugh" and ui.art.effect=="tickle" and ui.pet.needs[3]>before,"tickle triggers laughter and affection")
	ui.emotion_until=0
	ui.pet.needs[1]=15
	ui.refresh_stats()
	check(ui.art.mood=="angry","dirty Draco gets angry")
	ui.pet.needs[0]=10
	ui.refresh_stats()
	check(ui.art.mood=="cry","hungry Draco cries")
	ui.pet.needs=[80.0,85.0,20.0,75.0,100.0,40.0]
	ui.refresh_stats()
	check(ui.art.mood=="tired","tired Draco gets sleepy")
	ui.pet.needs[2]=90
	ui.pet.needs[3]=55
	ui.attention_elapsed=50
	ui.update_mood()
	check(ui.art.mood=="attention","neglected Draco asks for attention")
	ui.attention_elapsed=0
	var voice_keys:=["happy","laugh","angry","cry","tired","sleep","attention"]
	var distinct:Dictionary={}
	for k in voice_keys:
		var wav:AudioStreamWAV=Voice.voice(k,0)
		distinct[hash(wav.data)]=true
		check(wav.get_length()>.1,"voice "+k+" has audio")
	check(distinct.size()==voice_keys.size(),"emotional voices differ")
	check(Voice.voice("laugh",0).data!=Voice.voice("laugh",5).data,"species have different voices")
	ui.open_arcade()
	check(ui.screen=="arcade_menu","arcade library opens")
	ui.start_game("catch")
	await process_frame
	var g=ui.arcade
	g.set_process(false)
	g.press_at(Vector2(100,405))
	g.objects.clear(); g.objects.append({"x":100.0,"y":405.0,"speed":0.0,"bad":false})
	g.player_x=100
	g._process(.01)
	check(ui.game_hits==1,"catch collects moving star")
	g.objects.clear(); g.objects.append({"x":100.0,"y":405.0,"speed":0.0,"bad":true})
	g._process(.01)
	check(g.lives==2,"catch dark star costs a life")
	var coins:int=ui.pet.coins
	var food:float=ui.pet.needs[0]
	ui.finish_game()
	check(ui.pet.coins==coins+2 and ui.pet.records.get("catch",0)==1 and ui.pet.needs[0]<food,"reward, record and hunger persist")
	ui.finish_game()
	check(ui.pet.coins==coins+2,"reward cannot be duplicated")
	await process_frame
	ui.start_game("runner")
	await process_frame
	g=ui.arcade
	g.set_process(false)
	g.press_at(Vector2(100,200))
	g._process(.10)
	check(g.player_y<405,"runner jump moves Draco")
	g.objects.clear(); g.objects.append({"x":30.0,"height":40.0,"scored":false})
	g._process(.01)
	check(ui.game_hits==2,"runner earns points from passed obstacle")
	ui.finish_game()
	await process_frame
	ui.start_game("memory")
	await process_frame
	g=ui.arcade
	g.set_process(false)
	var i:int=0
	var j:int=g.cards.find(g.cards[0],1)
	g.flip(i)
	g.flip(j)
	check(g.found.size()==2 and ui.game_hits==3,"matching memory pair earns three points")
	g.flip(i)
	check(g.open_cards.is_empty(),"matched memory card cannot score again")
	ui.finish_game()
	await process_frame
	ui.start_game("rhythm")
	await process_frame
	g=ui.arcade
	g.set_process(false)
	g.playing_sequence=false
	var sequence:Array=g.melody.duplicate()
	for note in sequence: g.tap_note(note)
	check(ui.game_hits==2 and g.melody.size()==3 and g.playing_sequence,"rhythm sequence increases challenge")
	ui.finish_game()
	await process_frame
	ui.pet.save()
	var saved=preload("res://scripts/pet_state.gd").new()
	saved.save_path=ui.pet.save_path
	check(saved.load_save(ui.now()) and saved.games_played==4 and saved.records.get("runner",0)==2,"records and games count survive restart")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+".bak"))
	root.remove_child(ui)
	ui.queue_free()
	await process_frame
	print("ARCADE TESTS: %d failures" % failures)
	quit(1 if failures else 0)
