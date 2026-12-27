extends SceneTree
const Archive=preload("res://scripts/cloud_archive.gd")
const Cloud=preload("res://scripts/cloud_client.gd")
const Account=preload("res://scripts/account_client.gd")
const Pet=preload("res://scripts/pet_state.gd")
const Scene=preload("res://main.tscn")
const HEADERS=["Content-Type: application/json"]
const ID="aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
const TOKEN="bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"
const PATH="user://encantics-cloud-test-original.json"
const ROOT="user://encantics-cloud-test-stages"
const POINTER="user://encantics-cloud-test-pointer.json"
var failures:=0

func _initialize()->void: call_deferred("run")
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else: failures+=1; printerr("FAIL: "+msg)

func clear_stage(stage:Dictionary)->void:
	if stage.is_empty(): return
	var path:String=stage.path
	for f in [path,path+".egg",path.get_base_dir()+"/complete.json"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path.get_base_dir()))

func parse(op:String,data:Variant,code:=200,result:=HTTPRequest.RESULT_SUCCESS,headers:Array=HEADERS)->Dictionary:
	return Cloud.parse_response(op,result,code,PackedStringArray(headers),JSON.stringify(data).to_utf8_buffer())

func envelope(raw:String,rev:=1)->Dictionary:
	return {"service":"encantics","cloud_version":1,"revision":rev,"updated_at":1798156800,"digest":raw.sha256_text(),"archive_json":raw}

func run()->void:
	var raw:=FileAccess.get_file_as_string("res://tests/fixtures/cloud_v1.json")
	var example:=Archive.parse_archive(raw)
	check(not example.is_empty() and example.pet.name=="Flamy Teste","server fixture accepted by real Godot validator")
	var malformed:Dictionary=example.duplicate(true)
	malformed.pet["voice"]="audio"
	check(not Archive.valid_archive(malformed),"unrecognized data blocked")
	malformed=example.duplicate(true); malformed.pet.collection["0"].xp=9
	check(not Archive.valid_archive(malformed),"active slot mismatch blocked")
	malformed=example.duplicate(true); malformed.egg.species=0
	check(not Archive.valid_archive(malformed),"duplicate egg blocked")
	malformed=example.duplicate(true); malformed.pet.coins=true
	check(not Archive.valid_archive(malformed),"boolean is not a numeric coin balance")
	check(Archive.parse_archive(" ".repeat(Archive.MAX_BYTES+1)).is_empty(),"size cap")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(POINTER))
	var at:=Time.get_unix_time_from_system()
	var pet=Pet.new()
	pet.child_mode=false
	pet.save_path=PATH
	check(Archive.pack(pet)=="","no empty archive")
	var egg={"species":2,"elapsed":93.5,"legacy":false}
	var only_egg:=Archive.pack(pet,egg)
	check(not only_egg.is_empty() and Archive.parse_archive(only_egg).pet==null,"egg-only archive supported")
	pet.start(0,"Draco Aurora",at)
	pet.growth_seconds=3600
	pet.reward_game(10,"stars")
	pet.coins=250
	check(pet.adopt_extra(1,"Draco Água",at),"second Draco in fixture")
	pet.growth_seconds=72000
	pet.plant_crop(0,"valley",at)
	pet.world_claimed.append("aurora-2026")
	pet.save()
	var original:=FileAccess.get_file_as_string(PATH)
	var saved:=Archive.pack(pet,egg)
	var data:=Archive.parse_archive(saved)
	check(not data.is_empty(),"real pet state creates valid archive")
	if data.is_empty():
		printerr("Unexpected incompatible archive")
		quit(1)
		return
	check(data.pet.collection.size()==2 and data.pet.growth_seconds==72000 and data.egg.elapsed==93.5 and data.pet.world_claimed.size()==1,"collection, age, egg and claims captured")
	check(FileAccess.get_file_as_string(PATH)==original,"packing does not alter existing local file")
	var stage:=Archive.stage_restore(saved,ROOT,at)
	check(not stage.is_empty() and stage.path!=PATH,"restore prepared in independent profile")
	if not stage.is_empty():
		var loaded=Pet.new()
		loaded.child_mode=false
		loaded.save_path=stage.path
		check(loaded.load_save(at) and loaded.collection.size()==2 and loaded.growth_seconds==72000 and loaded.coins==pet.coins,"staged profile loads actual Draco state")
		var staged_egg=JSON.parse_string(FileAccess.get_file_as_string(stage.path+".egg"))
		check(staged_egg.species==egg.species and staged_egg.elapsed==egg.elapsed and staged_egg.legacy==egg.legacy and FileAccess.file_exists(stage.path.get_base_dir()+"/complete.json"),"egg and completion marker staged")
	check(FileAccess.get_file_as_string(PATH)==original,"original save untouched")
	var egg_stage:=Archive.stage_restore(only_egg,ROOT,at)
	check(not egg_stage.is_empty() and not FileAccess.file_exists(egg_stage.path) and FileAccess.file_exists(egg_stage.path+".egg"),"egg-only restore does not invent pet")
	check(Archive.stage_restore("{}",ROOT,at).is_empty(),"invalid restore refused")
	check(Archive.stage_restore(saved,"res://invalid",at).is_empty(),"arbitrary staging destination refused")
	# Lifecycle archive includes completed journeys and inherited egg.
	pet.growth_seconds=Pet.DEPARTURE_SECONDS
	check(pet.depart_active(egg),"departure fixture")
	var inherited={"species":int(pet.pending_legacy.species),"elapsed":30,"legacy":true}
	var heritage:=Archive.parse_archive(Archive.pack(pet,inherited))
	check(not heritage.is_empty() and heritage.pet.legacy.size()==1 and heritage.pet.pending_legacy.paused_egg.elapsed==93.5,"legacy, pending heir and paused egg retained")
	var loss=Pet.new(); loss.child_mode=false; loss.start(2,"Perda",at)
	loss.needs[0]=0; loss.needs[1]=0; loss.needs[2]=0; loss.needs[4]=1; loss.critical_hours=3
	loss.advance(at+3600)
	var lost:=Archive.parse_archive(Archive.pack(loss))
	check(not lost.is_empty() and not lost.pet.pending_loss.is_empty() and not lost.pet.born,"loss and memorial retained")
	var client=Cloud.new()
	var identity=Account.new()
	root.add_child(identity)
	root.add_child(client)
	client.account=identity
	identity.account_id=ID
	identity.session_token=TOKEN
	identity.session_until=Time.get_ticks_msec()+60000
	check(not Cloud.RELEASED and not client.check_status() and client.state=="development","client hard gate blocks production request")
	check(not client.gate(true),"test flag cannot bypass production gate")
	check(not client.upload(saved,true) and client.prepare_restore(true).is_empty(),"no production transfer or restore")
	check(client.http.max_redirects==0 and client.http.body_size_limit==Cloud.MAX_RESPONSE,"cloud transport bounded and redirect disabled")
	var resp:=envelope(saved)
	check(parse("get",resp).state=="downloaded","well-formed download parsed")
	var bad:=resp.duplicate(); bad.digest="0".repeat(64)
	check(parse("get",bad).state=="invalid_reply","digest mismatch rejected")
	bad=resp.duplicate(); bad.revision=true
	check(parse("get",bad).state=="invalid_reply","boolean revision rejected")
	check(parse("get",resp,302).state=="invalid_reply","redirect rejected")
	check(parse("get",resp,200,HTTPRequest.RESULT_TIMEOUT).state=="offline","timeout handled locally")
	check(parse("get",resp,200,HTTPRequest.RESULT_SUCCESS,["Content-Type: text/html"]).state=="invalid_reply","captive portal rejected")
	var conflict:=resp.duplicate(); conflict.error="revision_conflict"; conflict.erase("archive_json")
	check(parse("put",conflict,409).state=="conflict","revision conflict visible")
	var server:=TCPServer.new()
	check(server.listen(0,"127.0.0.1")==OK,"isolated HTTP fixture")
	client.base_url="http://127.0.0.1:"+str(server.get_local_port())
	client.available=true
	check(client.fetch_backup(true) and not client.fetch_backup(true),"only one backup request")
	var deadline:=Time.get_ticks_msec()+4500
	var peer:StreamPeerTCP
	var incoming:=""
	var body:=JSON.stringify(resp)
	while Time.get_ticks_msec()<deadline and client.operation!="":
		if peer==null and server.is_connection_available(): peer=server.take_connection()
		if peer!=null:
			peer.poll()
			if peer.get_available_bytes()>0: incoming+=peer.get_utf8_string(peer.get_available_bytes())
			if incoming.contains("\r\n\r\n"):
				check(incoming.begins_with("GET /v1/cloud/backup HTTP/1.1\r\n") and incoming.to_lower().contains("authorization: bearer "+TOKEN) and not incoming.split("\r\n")[0].contains(TOKEN),"backup auth not placed in URL")
				peer.put_data(("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: "+str(body.to_utf8_buffer().size())+"\r\nConnection: close\r\n\r\n"+body).to_utf8_buffer())
				await create_timer(.03).timeout
				peer.disconnect_from_host()
				break
		await create_timer(.01).timeout
	while Time.get_ticks_msec()<deadline and client.operation!="": await create_timer(.01).timeout
	check(client.state=="downloaded" and client.revision==1 and client.remote_json==saved,"real loopback updates snapshot")
	check(not client.upload(saved,false,true) and client.prepare_restore(false,ROOT,true).is_empty(),"explicit confirmation required")
	var restored:Dictionary=client.prepare_restore(true,ROOT,true)
	check(not restored.is_empty(),"explicit test restore staged")
	check(not client.confirm_activation(restored,false,POINTER,ROOT,true),"activation requires separate explicit confirmation")
	check(Archive.active_profile(POINTER,ROOT)==Pet.SAVE_PATH,"original active before confirmation")
	check(not client.confirm_activation(restored,true,POINTER,ROOT,false),"activation blocked without explicit test gate")
	check(client.confirm_activation(restored,true,POINTER,ROOT,true) and Archive.active_profile(POINTER,ROOT)==restored.path,"atomic pointer selects complete restored profile")
	check(FileAccess.get_file_as_string(PATH)==original,"profile activation does not overwrite previous local save")
	check(not Archive.revert_profile(false,POINTER,ROOT),"rollback also requires confirmation")
	check(Archive.revert_profile(true,POINTER,ROOT) and Archive.active_profile(POINTER,ROOT)==Pet.SAVE_PATH,"rollback returns to previous profile without deletion")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(POINTER))
	# A real upload sends the exact archive and expected revision, then verifies
	# the server acknowledgment independently from the normalized stored digest.
	check(client.upload(saved,true,true),"explicit upload starts with observed revision")
	deadline=Time.get_ticks_msec()+4500
	peer=null
	incoming=""
	var sent:=JSON.stringify({"expected_revision":1,"archive_json":saved})
	var ack:Dictionary={"service":"encantics","cloud_version":1,"revision":2,"updated_at":1798156801,"digest":"d".repeat(64),"request_digest":saved.sha256_text()}
	var ack_body:=JSON.stringify(ack)
	while Time.get_ticks_msec()<deadline and client.operation!="":
		if peer==null and server.is_connection_available(): peer=server.take_connection()
		if peer!=null:
			peer.poll()
			if peer.get_available_bytes()>0: incoming+=peer.get_utf8_string(peer.get_available_bytes())
			if incoming.contains("\r\n\r\n"+sent):
				check(incoming.begins_with("PUT /v1/cloud/backup HTTP/1.1\r\n") and incoming.to_lower().contains("authorization: bearer "+TOKEN),"real upload carries revision and archive in body")
				peer.put_data(("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: "+str(ack_body.to_utf8_buffer().size())+"\r\nConnection: close\r\n\r\n"+ack_body).to_utf8_buffer())
				await create_timer(.03).timeout
				peer.disconnect_from_host()
				break
		await create_timer(.01).timeout
	while Time.get_ticks_msec()<deadline and client.operation!="": await create_timer(.01).timeout
	check(client.state=="uploaded" and client.revision==2 and client.remote_json=="","upload ack validated, stale remote bytes discarded")
	# Malformed ack cannot be treated as successful even when its server digest is hex.
	client.operation="put"
	client.request_session=client.session_marker()
	client.sent_digest=saved.sha256_text()
	var wrong_ack:=ack.duplicate(); wrong_ack.request_digest="e".repeat(64)
	client._completed(HTTPRequest.RESULT_SUCCESS,200,PackedStringArray(HEADERS),JSON.stringify(wrong_ack).to_utf8_buffer())
	check(client.state=="invalid_reply" and client.revision==-1,"wrong request digest rejected")
	client.operation="put"
	client.request_session=client.session_marker()
	client._completed(HTTPRequest.RESULT_SUCCESS,409,PackedStringArray(HEADERS),JSON.stringify(conflict).to_utf8_buffer())
	check(client.state=="conflict" and client.revision==-1 and client.remote_json=="","conflict clears observation and requires fetch")
	check(not client.upload(saved,true,true),"cannot overwrite stale revision")
	client.operation="get"
	client.request_session=client.session_marker()
	identity.session_token="c".repeat(64)
	client._completed(HTTPRequest.RESULT_SUCCESS,200,PackedStringArray(HEADERS),body.to_utf8_buffer())
	check(client.state=="sign_in" and client.revision==-1,"session rotation invalidates in-flight response")
	client.suspend()
	check(client.remote_json.is_empty() and client.revision==-1 and not client.available,"suspend clears transient state")
	server.stop()
	client.queue_free(); identity.queue_free()
	var app=Scene.instantiate()
	app.pet.save_path=PATH
	root.add_child(app)
	app.pet.child_mode=false
	app.pet.start(0,"Teste Cofre",app.now())
	app.open_cloud()
	check(app.screen=="cloud" and app.cloud.operation=="","cloud screen makes no request")
	app.preview_cloud_archive()
	check(not app.cloud_summary.is_empty() and app.cloud_summary.dracos==1 and app.cloud.operation=="","real UI validates only local copy")
	app.open_network()
	check(app.cloud_summary.is_empty() and app.cloud.remote_json.is_empty(),"leaving screen clears transient archive")
	app.queue_free()
	clear_stage(stage); clear_stage(egg_stage); clear_stage(restored)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(POINTER))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ROOT))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	await process_frame
	print("CLOUD TESTS: ",failures," failures")
	quit(1 if failures else 0)
