extends SceneTree
# Previa visual do lote E (compartilhar): telas com o botao, confirmacao
# com previa e o cartao de exemplo em 1080x1350. Rodar com tela (Xvfb):
#   xvfb-run godot --path . --script res://tests/share_preview.gd
# Saida em build/screenshots/share-*.png (fora do APK).
const Scene=preload("res://main.tscn")
const DSP=preload("res://scripts/echo_dsp.gd")
func _initialize()->void:
	call_deferred("run")
func capture(name:String)->void:
	await process_frame
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	if image==null or image.is_empty() or image.save_png(ProjectSettings.globalize_path("res://build/screenshots/share-"+name+".png"))!=OK:
		push_error("share preview capture failed: "+name)
		quit(1)
func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/screenshots"))
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_share_preview.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	root.add_child(ui)
	await process_frame
	ui.pet.start(2,"Leafy",ui.now())
	ui.pet.growth_seconds=ui.pet.thresholds()[2]
	ui.pet.needs=[90.0,90.0,90.0,80.0,100.0,60.0]
	ui.pet.reward_game(20,"stars")
	ui.pet.reward_game(12,"memory")
	ui.pet.achievement_claimed.append("care")
	# Resultado de minijogo + confirmacao com previa do cartao.
	ui.game_kind="stars"
	ui.game_hits=20
	ui.game_difficulty=3
	ui.game_reward=40
	ui.game_record_new=true
	ui.screen="result"
	ui.redraw()
	await capture("01-resultado")
	ui.open_share_result()
	for i in range(60):
		if is_instance_valid(ui.share_overlay): break
		await process_frame
	await capture("02-confirmacao")
	# Cartao de exemplo direto do render do jogo.
	if ui.share_image!=null and not ui.share_image.is_empty():
		ui.share_image.save_png(ProjectSettings.globalize_path("res://build/screenshots/share-cartao-exemplo.png"))
	ui.close_share()
	await process_frame
	ui.open_achievements()
	await capture("03-conquistas")
	ui.open_medals()
	await capture("04-medalhas")
	ui.open_photo()
	await capture("05-foto")
	# Copa finalizada.
	ui.cup.begin(2,1,0,1,["rune_claim","orb_match","storm_circle"])
	ui.cup.totals.assign([13,9,7,4])
	ui.cup.cursor=3
	ui.screen="competition_cup"
	ui.redraw()
	await capture("06-copa")
	# Eco pronto para compartilhar (fixture, sem microfone).
	ui.parent_unlocked=true
	ui.consent_scope="echo"
	ui.screen="echo"
	ui.echo_session.enter(2,2)
	ui.redraw()
	var samples:=PackedFloat32Array()
	samples.resize(24000)
	for i in range(samples.size()):
		var t:=float(i)/24000.0
		samples[i]=sin(TAU*190*t)*.32*(.75+.25*sin(TAU*3*t))
	ui.echo_session.clip=DSP.render(samples,24000,2,2,"draco")
	ui.echo_session.state="ready"
	ui.echo_session.message="Eco pronto! Experimente as outras vozes."
	ui.refresh_echo()
	await capture("07-eco")
	ui.open_share_echo()
	for i in range(60):
		if is_instance_valid(ui.share_overlay): break
		await process_frame
	await capture("08-eco-confirmacao")
	ui.close_share()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path))
	quit()
