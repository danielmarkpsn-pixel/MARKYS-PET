extends SceneTree
# Lote E (pacote v0.55): compartilhar conquistas/resultados/foto/Eco.
# Cartao sem nome pessoal, confirmacao explicita, arquivo PNG/WAV de
# verdade e fallback honesto sem o plugin Android compilado.
const Scene=preload("res://main.tscn")
const Bridge=preload("res://scripts/share_bridge.gd")
const DSP=preload("res://scripts/echo_dsp.gd")
var failures:=0
func check(ok:bool,name:String)->void:
	if ok: print("PASS: "+name)
	else:
		failures+=1
		printerr("FAIL: "+name)
func _initialize()->void:
	call_deferred("run")

func share_buttons(ui)->Array:
	var found:Array=[]
	for node in ui.content.get_children():
		if node is Button and node.text=="Compartilhar":
			found.append(node)
	return found

func run()->void:
	# Ponte: nome seguro, sem caminho nem travessia.
	check(Bridge.safe_filename("../../etc/passwd","png")=="passwd.png","filename strips path traversal")
	check(Bridge.safe_filename("Cartão de Ouro!","png")=="cartao-de-ouro.png","filename keeps only safe chars")
	check(Bridge.safe_filename("","wav")=="encantics.wav","empty filename falls back")
	var bridge=Bridge.new()
	check(not bridge.native_available(),"no native plugin in test environment (fallback path)")
	check(bridge.share_file("user://compartilhar/nao-existe.png","image/png","x","y").method=="error","missing file is an honest error")

	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_share_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	root.add_child(ui)
	await process_frame
	ui.pet.start(2,"NomeSecreto",ui.now())
	ui.pet.growth_seconds=ui.pet.thresholds()[2]
	ui.pet.needs=[90.0,90.0,90.0,80.0,100.0,60.0]

	# Payloads nunca levam o nome do Draco.
	ui.game_kind="stars"
	ui.game_hits=20
	ui.game_difficulty=3
	var payload:Dictionary=ui.card_payload("Caça às Estrelas","Medalha de Ouro","20/20 pontos",
		"Encantics ✦ Meu Draco da Natureza fez 20/20!","encantics-stars",3)
	check(not str(payload.caption).contains("NomeSecreto") and not str(payload.title).contains("NomeSecreto"),
		"card payload carries no pet/personal name")

	# Cartao renderizado pelo jogo: 1080x1350 e PNG de verdade.
	var image:Image=await ui.make_share_image(payload)
	check(image!=null and image.get_size()==Vector2i(1080,1350),"share card renders at 1080x1350")
	if DisplayServer.get_name()!="headless" and image!=null and not image.is_empty():
		var colors:={}
		for y in range(0,1350,45):
			for x in range(0,1080,45):
				colors[image.get_pixel(x,y).to_html()]=true
		check(colors.size()>12,"share card is illustrated, not blank (%d sampled colors)" % colors.size())
	var png_path:String=bridge.save_image(image,"encantics-teste-cartao")
	check(not png_path.is_empty() and FileAccess.file_exists(png_path),"card PNG saved to share folder")
	if not png_path.is_empty():
		var f:=FileAccess.open(png_path,FileAccess.READ)
		var magic:=f.get_buffer(8)
		check(magic==PackedByteArray([137,80,78,71,13,10,26,10]),"saved card has PNG signature")
		f.close()

	# Botoes nas telas pedidas.
	ui.screen="result"
	ui.redraw()
	await process_frame
	check(share_buttons(ui).size()==1,"minigame result has Compartilhar")
	ui.pet.reward_game(20,"stars")
	ui.open_medals()
	await process_frame
	var medal_btns:=share_buttons(ui)
	check(medal_btns.size()==1 and not medal_btns[0].disabled,"medal atlas has enabled Compartilhar with a medal")
	ui.pet.achievement_claimed.append("care")
	ui.open_achievements()
	await process_frame
	check(share_buttons(ui).size()==1,"claimed achievement becomes Compartilhar")
	ui.open_photo()
	await process_frame
	check(share_buttons(ui).size()==1,"photo screen has Compartilhar")
	ui.dash_result={"crystals":61,"meters":420,"points":20,"xp":30}
	ui.game_kind="dash"
	ui.game_hits=61
	ui.screen="result"
	ui.redraw()
	await process_frame
	check(share_buttons(ui).size()==1,"dash result has Compartilhar")
	ui.game_kind="rune_claim"
	ui.competition_result={"complete":true,"scores":[18,12,9,4],"started":true}
	ui.game_hits=18
	ui.cup_round_recorded=false
	ui.screen="result"
	ui.redraw()
	await process_frame
	check(share_buttons(ui).size()==1,"competition result has Compartilhar")

	# Confirmacao explicita: abrir nao compartilha; cancelar nao gera arquivo.
	ui.game_kind="stars"
	ui.game_hits=20
	ui.screen="result"
	ui.redraw()
	await process_frame
	ui.open_share_result()
	for i in range(30):
		if is_instance_valid(ui.share_overlay): break
		await process_frame
	check(is_instance_valid(ui.share_overlay),"share opens confirmation overlay with preview")
	ui.close_share()
	check(not is_instance_valid(ui.share_overlay),"cancel closes confirmation without sharing")

	# Confirmar sem plugin: salva arquivo + aviso honesto de fallback.
	ui.open_share_result()
	for i in range(30):
		if is_instance_valid(ui.share_overlay): break
		await process_frame
	ui.confirm_share(false)
	await process_frame
	check(is_instance_valid(ui.share_message_label) and ui.share_message_label.text.contains("salvo"),
		"fallback message says file was saved, not shared")
	check(FileAccess.file_exists("user://compartilhar/encantics-stars.png"),"confirmed card file exists")
	ui.close_share()

	# Eco: sem clipe nao compartilha; com clipe exporta WAV de verdade.
	ui.parent_unlocked=true
	ui.consent_scope="echo"
	ui.screen="echo"
	ui.echo_session.enter(2,2)
	ui.redraw()
	await process_frame
	check(is_instance_valid(ui.echo_share_button) and ui.echo_share_button.disabled,
		"echo share disabled without a recording")
	var samples:=PackedFloat32Array()
	samples.resize(24000)
	for i in range(samples.size()):
		var t:=float(i)/24000.0
		samples[i]=sin(TAU*190*t)*.32*(.75+.25*sin(TAU*3*t))
	ui.echo_session.clip=DSP.render(samples,24000,2,2,"draco")
	ui.echo_session.state="ready"
	ui.refresh_echo()
	check(not ui.echo_share_button.disabled,"echo share enabled with a funny-voice clip")
	ui.open_share_echo()
	for i in range(30):
		if is_instance_valid(ui.share_overlay): break
		await process_frame
	check(is_instance_valid(ui.share_overlay) and str(ui.share_payload.get("kind",""))=="audio",
		"echo share opens audio confirmation")
	check(not str(ui.share_payload.get("caption","")).contains("NomeSecreto"),"echo caption carries no pet name")
	ui.confirm_share(false)
	await process_frame
	var wav_path:="user://compartilhar/encantics-eco-draco.wav"
	check(FileAccess.file_exists(wav_path),"echo WAV exported for sharing")
	if FileAccess.file_exists(wav_path):
		var wf:=FileAccess.open(wav_path,FileAccess.READ)
		check(wf.get_buffer(4).get_string_from_ascii()=="RIFF" and wf.get_length()>10000,
			"exported echo file is a real WAV")
		wf.close()
	check(ui.share_handoff_active(),"share handoff protects echo recording on system sheet return")
	ui.close_share()
	ui.echo_session.clear()

	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	print("FAILURES: %d" % failures)
	quit(1 if failures>0 else 0)
