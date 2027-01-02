extends Control

const StarRating=preload("res://scripts/star_rating.gd")
const Soundscape=preload("res://scripts/soundscape.gd")
const SoundBank=preload("res://scripts/sound_bank.gd")
var soundscape:Node
var sound_bank=SoundBank.new()
var music_enabled:=true
var rendered_screen:=""
var rendered_room:=-1
var outgoing_content:Control
var portal_tween:Tween
const LOCAL_SCREENS:=["house","garden","plaza","arcade_menu","trails","trail"]
const MotionTracker=preload("res://scripts/motion_tracker.gd")
var motion=MotionTracker.new()
var motion_enabled:=false
var motion_status_label:Label
var motion_meter_label:Label
var motion_house_label:Label
var motion_sample_peak:=0.0
var motion_seen_gyro:=false
var motion_seen_accel:=false
var motion_scan_time:=0.0
var motion_path:="user://encantics_motion.cfg"
var preferences_path:="user://encantics_preferences.cfg"
# Authorization is scoped to a single optional activity, never a game mode.
var parent_unlocked:=false
var consent_scope:=""
var consent_back:="house"
const NETWORK_SCREENS:=["network","world","account","cloud","ranking","social","coop"]
var parent_gate_target:="echo"
var gate_a:=7
var gate_b:=8
var gate_options:Array[int]=[]
var gate_notice:=""
var progress_notice:=""
var confirm_import:=false
var motion_available:=false
var motion_focused:=true
const Pet = preload("res://scripts/pet_state.gd")
const Catalog=preload("res://scripts/care_catalog.gd")
const Guide=preload("res://scripts/care_guide.gd")
const Personality=preload("res://scripts/draco_personality.gd")
const Emotion=preload("res://scripts/draco_emotion.gd")
const RoomPhysics=preload("res://scripts/room_physics.gd")
const BallPlay=preload("res://scripts/draco_ball_play.gd")
const Habits=preload("res://scripts/draco_habits.gd")
const SupplyIcon=preload("res://scripts/supply_icon.gd")
const Art = preload("res://scripts/art.gd")
const EnchantedTheme = preload("res://scripts/enchanted_theme.gd")
const Glyph = preload("res://scripts/glyph.gd")
const MenuIcon = preload("res://scripts/menu_icon.gd")
const Arcade = preload("res://scripts/arcade.gd")
const CrystalDash=preload("res://scripts/crystal_dash.gd")
const CrystalMatch=preload("res://scripts/crystal_match.gd")
const StarBoard=preload("res://scripts/star_hunt_board.gd")
const Voice = preload("res://scripts/draco_voice.gd")
const Network=preload("res://scripts/network_status.gd")
const WorldFeed=preload("res://scripts/world_feed.gd")
const AccountClient=preload("res://scripts/account_client.gd")
const CoopClient=preload("res://scripts/coop_client.gd")
const CoopPreview=preload("res://scripts/coop_preview.gd")
const SocialClient=preload("res://scripts/social_client.gd")
const SocialPreview=preload("res://scripts/social_preview.gd")
const RankingClient=preload("res://scripts/ranking_client.gd")
const RankPractice=preload("res://scripts/rank_practice.gd")
const CloudClient=preload("res://scripts/cloud_client.gd")
const CloudArchive=preload("res://scripts/cloud_archive.gd")
const EchoSession=preload("res://scripts/echo_session.gd")
const EchoDSP=preload("res://scripts/echo_dsp.gd")
const EchoMeter=preload("res://scripts/echo_meter.gd")
const ShareBridge=preload("res://scripts/share_bridge.gd")
const ShareCard=preload("res://scripts/share_card.gd")
const ElementSymbol = preload("res://scripts/element_symbol.gd")
const AdventureArcade=preload("res://scripts/adventure_arcade.gd")
const ExpeditionArt=preload("res://scripts/expedition_art.gd")
const TrialCampaign=preload("res://scripts/trial_campaign.gd")
const TrialRules=preload("res://scripts/dragon_trials_state.gd")
const TrialBoard=preload("res://scripts/dragon_trials_board.gd")
const TrialArt=preload("res://scripts/dragon_trials_art.gd")
const TrialClient=preload("res://scripts/dragon_trials_client.gd")
const TRIAL_HINTS:=["Suba o pico e desvie das pedras gigantes.","Colete cristais e pule a corrente, mesmo com o guardião dormindo.","Pule correntes baixas e abaixe nas altas. Sobreviva!"]
const TRIAL_RULES:=["Arraste para mover em qualquer direção. Sem salto ou esquiva baixa. Pedras atingem o Felidraco e o empurram montanha abaixo. Chegue ao cume antes dos rivais.","Arraste para andar e toque em PULAR. A corrente machuca mesmo com o guardião dormindo. Salte sobre ela; ele acorda e gira. Impactos derrubam e retiram 30% dos cristais. ×2 dura 8 s; armadura dura 7 s. Quem tiver mais cristais no fim vence.","Na sela da mamãe Felidraco, toque em PULAR para as correntes vermelhas baixas e ABAIXAR para as amarelas altas. Cada Felidraco tem três vidas. A velocidade aumenta com o tempo. O último sobrevivente vence."]
var trial_client
var trial_board
var trial_mode:="mountain"
var trial_level:=1
var trial_mission:=0
var trial_book:Dictionary={}
var trial_mission_result:Dictionary={}
var trial_mission_saved:=true
var trial_online:=false
var trial_projection:=false
var trial_result:Dictionary={}
var trial_reward:=0
var trial_session:=0
var trial_local_id:=0
var trial_notice:=""
var trial_code_input:LineEdit
var trial_timer:Label
var trial_pause_button:Button
const CompetitionArena=preload("res://scripts/competition_arena.gd")
const CompetitionArt=preload("res://scripts/competition_art.gd")
const CompetitionCup=preload("res://scripts/competition_cup.gd")
const CupJournal=preload("res://scripts/cup_journal.gd")
const SocialPlaza=preload("res://scripts/social_plaza.gd")
const ExpandedArcade=preload("res://scripts/arcade_expanded.gd")
const GameIcon=preload("res://scripts/game_station_icon.gd")
const Garden=preload("res://scripts/garden_catalog.gd")
const GardenVisual=preload("res://scripts/garden_visual.gd")
const GardenPlot=preload("res://scripts/garden_plot_icon.gd")
const Games=preload("res://scripts/game_catalog.gd")
const Trails=preload("res://scripts/trail_catalog.gd")
const TrailBoard=preload("res://scripts/trail_board.gd")
const TRAIL_ART=preload("res://assets/realm.webp")
const GAME_INFO=Games.INFO
const GAME_ORDER=Games.ORDER
const ArcadeArt=preload("res://scripts/arcade_art.gd")
const GameCovers=preload("res://scripts/game_covers.gd")
const Birth=preload("res://scripts/draco_birth_motion.gd")
const MOOD_LABELS := {"sick":"Doente","happy":"Contente","sleep":"Dormindo","tired":"Com sono","angry":"Emburrado","cry":"Tristinho","attention":"Quer atenção","laugh":"Dando risada","cuddle":"Carinhoso","sway":"Desequilibrado","fall":"Tropeçando","dizzy":"Tontinho","rise":"Levantando","balance_angry":"Emburrado"}
const REG = preload("res://fonts/Nunito_400Regular.ttf")
const BOLD = preload("res://fonts/Nunito_700Bold.ttf")
const DISPLAY_FONT = preload("res://fonts/Fraunces_700Bold.ttf")
const BG := Color("#17102b")
const PANEL := Color("#2e2350")
const PANEL_DARK := Color("#211a3e")
const CREAM := Color("#fff3d6")
const MUTED := Color("#d3c6ec")
const GOLD := Color("#f6cf7d")
const TEAL := Color("#8fe3c0")
const ROOM_NAMES := ["Quarto","Cozinha","Banho","Jardim","Jogos"]
const ROOM_GLYPHS := ["bed","food","bath","garden","game"]
const STAT_GLYPHS := ["food","bath","moon","hearts","health","magic"]
const STAT_ICONS := ["food","bath","bed","heart","clinic","echo"]
const CARE_EFFECTS := ["food","bath","sleep","play","health","magic"]
const STAT_COLORS := [Color("#e7aa6d"),Color("#87c8dc"),Color("#b8a7de"),Color("#e6a3b7"),Color("#8ed1ae"),Color("#c6a8df")]
# Only the separately packaged QA build exports the age_test feature.
var age_test_mode:=OS.has_feature("age_test")
var age_test_notice:=""
var pet = Pet.new()
var screen := "select"
var room := 0
var next_room_request:=-1
var room_request_age:=0.0
var room_request_phase:=""
var room_scene_cache:Dictionary={}
var selected := 0
var cracks := 0
var content: Control
var art: Control
var speech_next:=0.0
var speech_last:=""
var status_label: Label
var coin_label: Label
var level_label: Label
var stage_label: Label
var xp_fill: Panel
var growth_label: Label
var growth_announcement := ""
var memorial_page := 0
var bars: Array[Panel] = []
var values: Array[Label] = []
var need_alerts: Array[Label] = []
const METER_W := 56.0
const XP_W := 342.0
var action_buttons: Array[Button] = []
var name_field: LineEdit
var elapsed := 0.0
var save_tick := 0.0
var game_left := 0.0
var game_kind := "stars"
var arcade
var game_reward := 0
var game_record_before:=0
var game_record_new:=false
var game_play_seconds:=0.0
var game_projection:=false
var game_initial_difficulty:=1
var game_duration:=0.0
var game_level_label:Label
var arcade_rest_tick:=0.0
var dash_result:Dictionary={}
var dash_charged:=Vector3.ZERO
var dash_sound_at:=-100.0
var game_paused:=false
var game_pause_overlay:Control
var journey_notice:=""
var journey_button:Button
var trails_notice:=""
var trail_board:Control
var trail_steps_label:Label
var trail_runes_label:Label
var trail_need_label:Label
var trail_status_label:Label
var trail_boost_button:Button
var trail_result:Dictionary={}
var trail_confirm:=false
var score_copy_button:Button
var arcade_page:=0
var cup=CompetitionCup.new()
var cup_level:=1
var plaza:SocialPlaza
var plaza_status:Label
var plaza_energy:Label
var plaza_joy_ready:=0.0
var plaza_save_distance:=0.0
var competition_in_cup:=false
var competition_result:Dictionary={}
var cup_round_recorded:=false
var arcade_selected:="stars"
var arcade_level:=1
var game_difficulty:=1
var birth_elapsed:=0.0
var birth_crack_played:=0
var birth_split_played:=false
var birth_voice_played:=false
var medal_species:=0
var medal_notice:=""
var garden_crop:="valley"
var garden_notice:=""
var garden_labels:Array[Label]=[]
var garden_bars:Array[Panel]=[]
var garden_buttons:Array[Button]=[]
var garden_icons:Array[Control]=[]
var garden_refresh:=0.0
var garden_transitions:Array[Dictionary]=[{}, {}, {}]
var garden_focus:=-1
var game_timer_fill:Panel
var game_goal_fill:Panel
var game_goal_label:Label

var mood_label: Label
var mood_current := ""
var mood_elapsed := 0.0
var attention_elapsed := 0.0
var habit_room_key:=""
var habit_room_time:=0.0
var habit_room_recorded:=false
var habit_contact_ready:Dictionary={} # bounded by the six resident slots
var voice_next := 0.0
var expression_voice_at:=-10.0
var expression_voice_kind:=""
var timed_voice:=false
var voice_variant:=0
var emotion_override := ""
var emotion_until := 0.0
var tickle_ready := 0.0
var voice_player: AudioStreamPlayer
var meal_player:AudioStreamPlayer
var meal_variant:=0
var ball_variant:=0
var food_menu_index:=0
const MealSound=preload("res://scripts/draco_meal_sound.gd")
var echo_session
var echo_permission_pause:=false
var network
var network_return := "settings"
var world_feed
var account
var account_mode:="menu"
var account_input:LineEdit
var account_copied:=false
var cloud
var ranking
var social
var coop
var coop_preview=CoopPreview.new()
var coop_partner_species:=2
var coop_due:=-1
var coop_notice:=""
var social_preview=SocialPreview.new()
var social_view:="menu"
var social_art:Control
var social_feedback:Label
var rank_practice=RankPractice.new()
var rank_return:="network"
var rank_clock:Label
var rank_notice:=""
var rank_last_status:=""
var cloud_summary:Dictionary={}
var cloud_notice:=""
var world_tab:="events"
var world_return:="network"
var world_notice:=""
var world_refresh:=0.0
var world_clock_key:=""
var echo_meter:Control
var echo_record_button:Button
var echo_replay_button:Button
var echo_erase_button:Button
var echo_styles:Array[Button]=[]
var echo_status:Label
var echo_clock:Label
var echo_voice_label:Label
var echo_reward_at:=-100.0
var echo_reward_pet:=""
var share_bridge=ShareBridge.new()
var share_overlay:Control
var share_payload:Dictionary={}
var share_image:Image
var share_busy:=false
var share_message_label:Label
var share_action_buttons:Array[Button]=[]
var share_close_button:Button
var echo_share_button:Button
# Folha nativa de compartilhamento pausa o app; durante esse handoff a
# gravacao do Eco e a autorizacao pontual sobrevivem (expira em 10 min).
var share_handoff_until:=0
var game_hits := 0
var game_target := -1
var star_board:Control
var warning_button: Button
var wash_button: Button
var fruit_button: Button
var potion_button: Button
var game_session := 0
var inactive_loss_notice := false
var market_group:="food"
var market_page:=0
var market_bag:=false
var market_notice:=""
var market_return:="house"
var stock_selected:=""
var achievement_notice:=""
var decor_notice:=""
var clinic_back_room:=0
var clinic_return:="house"
var routine_buttons:Array[Button]=[]
var routine_values:Array[Label]=[]
var routine_bars:Array[Panel]=[]
var routine_cards:Array[Panel]=[]
var routine_hint:Label
var routine_mood:Label
var routine_wallet:Label
var routine_stage:Label
var routine_notice:=""
var routine_notice_until:=0.0
var routine_back_room:=0
var game_timer_label: Label
var game_score_label: Label
var last_game_target := -1
var game_next := 0.0
var sound_player: AudioStreamPlayer
var foley_players:Array[AudioStreamPlayer]=[]
var foley_cursor:=0
var foley_clock:Dictionary={}
const GAME_FOLEY={
	"trial_rock_roll":preload("res://assets/foley/trial_rock_roll.ogg"),"trial_wake":preload("res://assets/foley/trial_wake.ogg"),"trial_sky_chain":preload("res://assets/foley/trial_sky_chain.ogg"),"trial_armor":preload("res://assets/foley/trial_armor.ogg"),
	"cap_crack":preload("res://assets/foley/cap_crack.ogg"),"nest_land":preload("res://assets/foley/nest_land.ogg"),"level_up":preload("res://assets/foley/level_up.ogg"),
	"plaza_greet":preload("res://assets/foley/plaza_greet.ogg"),"crystal":preload("res://assets/foley/crystal.ogg"),"bump":preload("res://assets/foley/bump.ogg"),
	"crack":preload("res://assets/foley/crack.ogg"),"hatch":preload("res://assets/foley/hatch.ogg"),
	"flutter":preload("res://assets/foley/flutter.ogg"),"pour":preload("res://assets/foley/pour.ogg"),"tile":preload("res://assets/foley/tile_1.ogg"),
	"annoyed":preload("res://assets/foley/annoyed.ogg"),"waking":preload("res://assets/foley/waking.ogg"),"landing":preload("res://assets/foley/landing.ogg"),"footstep":preload("res://assets/foley/footstep_1.ogg"),"wing":preload("res://assets/foley/wing.ogg"),"bolt":preload("res://assets/foley/bolt.ogg"),"burst":preload("res://assets/foley/burst.ogg"),"object":preload("res://assets/foley/object.ogg"),
	"coin":preload("res://assets/foley/coin_1.ogg"),"achievement":preload("res://assets/foley/achievement.ogg"),"shake":preload("res://assets/foley/shake.ogg"),"splash":preload("res://assets/foley/splash_1.ogg")
}
var tune := AudioStreamWAV.new()
var rng := RandomNumberGenerator.new()
var status := ""
var cuddle_ready := 0.0
var active_tick := 0.0
var sleep_button: Button
const INCUBATION_SECONDS := 60.0
const WARM_INTERVAL:=5.0
const WARM_BONUS:=3.0
var warm_ready_at:=-100.0
var birth_caption:Label
var birth_leap_played:=false
var birth_land_played:=false

func incubation_seconds() -> float:
	return INCUBATION_SECONDS
var incubation_elapsed := 0.0
var incubation_species := -1
var incubation_save_tick := 0.0
var incubation_label: Label
var incubation_fill: Panel
var incubation_hint: Label
var warm_button: Button
const HomeFeedback=preload("res://scripts/home_feedback.gd")
const HOME_HINTS:=["Toque na cama ou na luminária.","Toque na dispensa para oferecer fruta.","Toque na banheira para entrar.","Arraste e solte a bola para brincar.","Toque no cristal ou abra os minijogos."]
var reduce_motion:=false
var first_visit_hint:=false
var home_instruction:=""
var home_result:=""
var home_reaction:=""
var home_result_until:=0.0
var home_reaction_until:=0.0
var home_dismiss:Button
var home_view:Dictionary={}
var name_prompt:Label
var name_submit:Button
var name_backing:Panel
var app_active := true
var collection_notice := ""
var wardrobe_notice := ""
var daily_notice := ""
var photo_pose := "happy"
var photo_notice := ""
var photo_art: Control
var photo_label: Label

func now() -> float:
	return Time.get_unix_time_from_system()

func _ready() -> void:
	load_motion_preference()
	load_legacy_growth_preference()
	load_music_preference()
	load_home_preferences()
	if OS.get_name()=="Android": get_window().size_changed.connect(update_home_safe_area)
	Soundscape.ensure_buses()
	soundscape=Soundscape.new()
	add_child(soundscape)
	# A previously activated restore is always local, even if cloud access is later disabled.
	if age_test_mode and pet.save_path==Pet.SAVE_PATH: pet.save_path="user://encantics_teste_idade.json"
	elif pet.save_path==Pet.SAVE_PATH: pet.save_path=CloudArchive.active_profile()
	rng.randomize()
	sound_player = AudioStreamPlayer.new()
	sound_player.bus="Effects"
	add_child(sound_player)
	for i in range(4):
		var fx:=AudioStreamPlayer.new()
		fx.bus="Effects"
		add_child(fx);foley_players.append(fx)
	voice_player=AudioStreamPlayer.new()
	voice_player.bus="Creature"
	voice_player.volume_db=-2.5
	add_child(voice_player)
	meal_player=AudioStreamPlayer.new()
	meal_player.bus="Creature"
	meal_player.volume_db=-1.5
	add_child(meal_player)
	echo_session=EchoSession.new()
	add_child(echo_session)
	echo_session.changed.connect(refresh_echo)
	echo_session.clip_ready.connect(on_echo_ready)
	network=Network.new()
	add_child(network)
	network.changed.connect(refresh_network)
	world_feed=WorldFeed.new()
	add_child(world_feed)
	world_feed.changed.connect(refresh_world)
	account=AccountClient.new()
	add_child(account)
	account.changed.connect(refresh_account)
	cloud=CloudClient.new()
	cloud.account=account
	add_child(cloud)
	ranking=RankingClient.new()
	ranking.account=account
	add_child(ranking)
	social=SocialClient.new()
	social.account=account
	add_child(social)
	coop=CoopClient.new()
	coop.account=account
	add_child(coop)
	trial_client=TrialClient.new();add_child(trial_client)
	trial_client.changed.connect(on_trial_connection)
	trial_client.game_started.connect(on_trial_online_started)
	tune.format = AudioStreamWAV.FORMAT_16_BITS
	tune.mix_rate = 22050
	var bytes := PackedByteArray()
	bytes.resize(22050 / 5 * 2)
	for i in range(bytes.size()/2):
		var f := float(i)/22050.0
		var v := int(sin(TAU*(550.0*f+420.0*f*f))*exp(-f*16)*6500)
		bytes.encode_s16(i*2,v)
	tune.data = bytes
	sound_player.stream = tune
	sound_player.volume_db = -7
	if pet.load_save(now()):
		screen = "farewell" if not pet.pending_legacy.is_empty() else "house" if pet.born else "select"
		status = "Que bom que você voltou, %s!" % pet.pet_name
		load_incubation()
		# Persist the v10 migration once, before leaving the launch screen.
		pet.save()
		redraw()
	else:
		load_incubation()
		redraw()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_CLOSE_REQUEST]:
		motion_focused=false
		sync_soundscape()
		motion.reset()
		if is_instance_valid(art) and is_instance_valid(art.world): art.world.cancel_balance()
	if what in [NOTIFICATION_APPLICATION_FOCUS_IN,NOTIFICATION_APPLICATION_RESUMED]:
		motion_focused=true
		update_home_safe_area()
		sync_soundscape()
		motion.reset()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(echo_session) and echo_session.enabled and not share_handoff_active():
		echo_session.suspend()
	if what==NOTIFICATION_APPLICATION_FOCUS_IN and app_active and screen=="echo" and is_instance_valid(echo_session):
		echo_session.resume_permission()
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		echo_permission_pause=what==NOTIFICATION_APPLICATION_PAUSED and screen=="echo" and consent_scope=="echo" and parent_unlocked and is_instance_valid(echo_session) and echo_session.permission_handoff()
		app_active=false
		first_visit_hint=false
		clear_home_feedback()
		refresh_home_feedback()
		sync_soundscape()
		finish_location_transition()
		habit_room_key=""
		habit_room_time=0
		habit_room_recorded=false
		if not echo_permission_pause and not share_handoff_active():
			parent_unlocked=false
			consent_scope=""
		if is_instance_valid(network): network.cancel()
		if is_instance_valid(world_feed): world_feed.invalidate()
		if is_instance_valid(cloud): cloud.suspend()
		if is_instance_valid(ranking): ranking.suspend()
		if is_instance_valid(social): social.suspend()
		if is_instance_valid(coop): coop.suspend()
		if screen=="coop":
			coop_preview.clear()
			coop_due=-1
			coop_notice=""
			redraw()
		if screen=="social":
			social_preview.reset()
			social_view="menu"
			redraw()
		if screen=="ranking":
			rank_practice.clear()
			rank_notice="Treino encerrado ao sair do aplicativo."
			redraw()
		if is_instance_valid(account):
			account_mode="menu"
			account.suspend()
		if is_instance_valid(echo_session) and echo_session.enabled and not share_handoff_active(): echo_session.suspend(echo_permission_pause)
		if screen=="trials_game":
			if trial_online:
				trial_client.close_room();trial_notice="Partida online encerrada ao sair do app.";screen="trials_room";redraw()
			elif is_instance_valid(trial_board):
				trial_board.set_paused(true)
				if is_instance_valid(trial_pause_button):trial_pause_button.text="Continuar"
		if screen=="trials_room" and is_instance_valid(trial_client):trial_client.close_room()
		if screen=="game":
			settle_dash_exertion()
			pause_game()
		if is_instance_valid(arcade): arcade.set_process(false)
		if is_instance_valid(plaza): plaza.clear_gesture();plaza.set_process(false)
		if is_instance_valid(voice_player): voice_player.stop()
		if is_instance_valid(meal_player): meal_player.stop()
		if is_instance_valid(sound_player): sound_player.stop()
		for fx in foley_players: fx.stop()
		if is_instance_valid(art):
			art.set_process(false)
			art.reset_touch()
			if is_instance_valid(art.world): art.world.suspend_interaction()
		if incubation_species>=0: save_incubation()
		if pet.born or not pet.pending_legacy.is_empty() or not pet.pending_loss.is_empty() or not pet.collection.is_empty():
			pet.advance(now())
			pet.save()
	if what == NOTIFICATION_APPLICATION_RESUMED:
		app_active=true
		sync_soundscape()
		var resume_echo:bool=echo_permission_pause and screen=="echo" and is_instance_valid(echo_session) and echo_session.permission_handoff()
		echo_permission_pause=false
		if resume_echo:
			echo_session.resume_permission()
			refresh_echo()
		elif share_handoff_active() and screen=="echo":
			share_handoff_until=0
			refresh_echo()
		elif screen in NETWORK_SCREENS or screen in ["echo","parent_gate"]:
			parent_unlocked=false
			consent_scope=""
			screen="house" if pet.born else "select"
			redraw()
		if is_instance_valid(art):
			art.set_process(true)
			if is_instance_valid(art.world): art.world.resume_interaction()
		if is_instance_valid(arcade): arcade.set_process(not game_paused)
		if is_instance_valid(plaza): plaza.set_process(true);refresh_plaza()
		if pet.born or not pet.collection.is_empty() or not pet.pending_loss.is_empty():
			pet.advance(now(),true)
			pet.save()
			if not show_loss(): refresh_stats()

func _process(delta: float) -> void:
	elapsed += delta
	sync_soundscape()
	if app_active: settle_dash_exertion()
	if app_active and show_loss(): return
	tick_growth(delta)
	if app_active and screen=="plaza" and is_instance_valid(plaza): refresh_plaza()
	if app_active and screen=="trials_game" and is_instance_valid(trial_board) and is_instance_valid(trial_timer):
		var v:Dictionary=trial_board.snapshot
		if not v.is_empty():trial_timer.text="%02d s"%floori(float(v.elapsed)) if trial_mode=="sky" and trial_mission==0 else "%02d s"%ceili(maxf(0,float(v.duration)-float(v.elapsed)))
	tick_habit_room(delta)
	update_room_request(delta)
	if app_active and screen=="coop" and coop_due>=0 and Time.get_ticks_msec()>=coop_due:
		coop_finish_partner()
	if app_active and screen=="ranking" and is_instance_valid(rank_clock):
		var snapshot:Dictionary=rank_practice.view(Time.get_ticks_msec())
		if not snapshot.is_empty():
			if snapshot.status!=rank_last_status: redraw()
			else: rank_clock.text=rank_time_text(snapshot)
	if app_active and screen=="echo":
		update_echo_animation()
	if app_active and screen=="world":
		world_refresh+=delta
		if world_refresh>=1.0:
			world_refresh=0.0
			var key:=world_view_key()
			if key!=world_clock_key: refresh_world()
	if app_active and screen=="garden":
		garden_refresh+=delta
		if garden_refresh>=.7:
			garden_refresh=0
			refresh_garden()
	if app_active and screen=="hatch": advance_incubation(delta)
	if app_active and screen=="birth": advance_birth(delta)
	if app_active and screen=="name" and OS.get_name()=="Android": fit_name_keyboard()
	if app_active and screen=="house": refresh_home_feedback()
	if app_active and pet.born and screen in ["house","routine"] and is_instance_valid(art):
		if not pet.sleeping: attention_elapsed+=delta
		mood_elapsed+=delta
		if mood_elapsed>=.5:
			mood_elapsed=0
			if screen=="house" and is_instance_valid(art.world): update_mood()
		active_tick+=delta
		if active_tick>=1.0:
			active_tick-=1.0
			if pet.sleeping and (screen=="routine" or (is_instance_valid(art.world) and art.world.resting)):
				pet.needs[2]=minf(100.0,float(pet.needs[2])+.75)
			elif not pet.sleeping:
				pet.needs[0]=maxf(0,float(pet.needs[0])-.018)
				pet.needs[1]=maxf(0,float(pet.needs[1])-.008)
				pet.needs[2]=maxf(0,float(pet.needs[2])-.016)
			refresh_stats()
	if app_active and pet.born and pet.sleeping and screen in ["arcade_menu","arcade_detail","arcade_tutorial","competition_cup","game","result","medals","trials_menu","trials_detail","trials_campaign","trials_mission","trials_room","trials_game","trials_result"]:
		arcade_rest_tick+=minf(delta,1.0)
		if arcade_rest_tick>=1.0:
			arcade_rest_tick-=1.0
			pet.needs[2]=minf(100.0,float(pet.needs[2])+.75)
	else: arcade_rest_tick=0.0
	if app_active and (pet.born or not pet.collection.is_empty()):
		save_tick += delta
		if save_tick >= 10.0:
			save_tick = 0.0
			var old_memories:int=pet.legacy.size()
			pet.advance(now())
			if pet.legacy.size()>old_memories: inactive_loss_notice=true
			pet.save()
			if show_loss(): return
			if screen=="collection": redraw()
			else: refresh_stats()
	if screen == "game" and app_active and not game_paused:
		if game_kind in Games.ADVENTURES+Games.COMPETITIONS and is_instance_valid(arcade) and not arcade.started: return
		game_play_seconds+=minf(maxf(delta,0),1.0)
		var duration:float=game_duration
		if duration>0:
			game_left=maxf(0.0,duration-arcade.elapsed) if game_kind in Games.COMPETITIONS and is_instance_valid(arcade) else maxf(0.0,game_left-delta)
			if game_left<=0.0 and not game_kind in Games.COMPETITIONS:
				finish_game()
				return
			if is_instance_valid(game_timer_fill): game_timer_fill.size.x=maxf(1,416*game_left/duration)
		if game_kind=="stars":
			game_next -= delta
			if game_next<=0.0:
				if is_instance_valid(star_board): star_board.chain=0
				choose_target()
			if is_instance_valid(star_board): star_board.advance(delta,game_next)
		if is_instance_valid(game_timer_label):
			game_timer_label.text = "%02d s" % ceili(game_left) if duration>0 else "%d jog."%arcade.state.moves if game_kind=="match" and is_instance_valid(arcade) else "Livre"
			game_timer_label.add_theme_color_override("font_color",Color("#f3aaa0") if duration>0 and game_left<6 else GOLD)

func tick_habit_room(delta:float)->void:
	# A room must be visited awake, unhurried and well for 35s. Counting just
	# once per visit prevents continuous idle, redraws or offline time learning.
	var eligible:bool=app_active and pet.born and screen=="house" and not portal_busy and Personality.can_idle(pet.needs,pet.sleeping,pet.diagnosis())
	if not eligible:
		habit_room_key=""
		habit_room_time=0
		habit_room_recorded=false
		return
	var key:="%d:%d:%d:%d"%[pet.slot_id,pet.species,pet.generation,room]
	if key!=habit_room_key:
		habit_room_key=key
		habit_room_time=0
		habit_room_recorded=false
	if habit_room_recorded or not is_finite(delta) or delta<=0: return
	habit_room_time+=minf(delta,1.0)
	if habit_room_time>=35.0:
		habit_room_recorded=pet.learn_experience("room",str(room))
		if habit_room_recorded: refresh_stats()

func learn_contact(kind:String)->bool:
	if not app_active or elapsed<float(habit_contact_ready.get(pet.slot_id,-1)): return false
	if not pet.learn_experience("contact",kind): return false
	habit_contact_ready[pet.slot_id]=elapsed+12.0
	return true

func tick_growth(delta:float) -> void:
	if age_test_mode: return # Keep the selected developmental age fixed during QA.
	# Only foreground time spent with the active Felidraco or in a minigame.
	# OS suspension/large resume deltas cannot jump developmental stages.
	if not app_active or not pet.born or not screen in ["house","game","garden","echo","routine","trail","plaza"]: return
	if screen=="game" and game_paused: return
	if delta<=0 or not is_finite(delta): return
	var journey_was_ready:bool=pet.ready_to_depart()
	if pet.grow_active(minf(delta,1.0)):
		growth_announcement=pet.pet_name+" cresceu! Nova fase: "+pet.stage()+"."
		pet.save()
		if screen=="house":
			refresh_stats()
			if is_instance_valid(art): art.reveal_until=art.t+1.4
			feedback(growth_announcement,not pet.sleeping,"magic")
			growth_announcement=""
		elif screen=="routine":
			feedback(growth_announcement,not pet.sleeping,"magic")
			growth_announcement=""
	if not journey_was_ready and pet.ready_to_depart():
		pet.save()
		if screen=="house":
			refresh_stats()
			feedback("Jornada completa! Vocês podem continuar juntos.",false)
	# At 100h the growth screen unlocks a voluntary celebration; no forced
	# departure interrupts care, a minigame or the player's attachment.

func ask_departure()->void:
	if not pet.ready_to_depart(): return
	screen="journey_choice"
	redraw()

func draw_journey_choice()->void:
	brand("UMA NOVA AVENTURA")
	var hero=make_art(Rect2(30,172,420,340),pet.species,"farewell",3)
	hero.stage=4
	label(Rect2(28,526,424,42),pet.pet_name+" completou a jornada!",24,GOLD,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	world_wrap(Rect2(30,576,420,100),"Seu Felidraco pode continuar morando com você pelo tempo que quiser. Se preferir, ele pode viajar ao Mundo Encantado e deixar um novo ovo. A lembrança ficará no álbum.",15,CREAM,BOLD)
	button(Rect2(28,695,424,62),"Continuar juntos",home,TEAL,BG,20)
	button(Rect2(28,773,424,56),"Celebrar e receber o ovo",begin_departure,PANEL,GOLD,17)
	footer("É uma escolha sua. Não tem prazo nem punição.")

func begin_departure() -> void:
	if screen!="journey_choice": return
	pet.advance(now())
	if show_loss(): return
	var paused:Dictionary={}
	if incubation_species>=0: paused={"species":incubation_species,"elapsed":incubation_elapsed,"legacy":not pet.pending_legacy.is_empty(),"duration":INCUBATION_SECONDS}
	if not pet.depart_active(paused): return
	# Reserve the exact inherited element before the user sees the farewell.
	incubation_species=-1
	incubation_elapsed=0
	cracks=0
	DirAccess.remove_absolute(ProjectSettings.globalize_path(incubation_path()))
	pet.save()
	screen="farewell"
	redraw()
	vocalize("happy")

func begin_legacy_egg() -> void:
	if pet.pending_legacy.is_empty(): return
	selected=int(pet.pending_legacy.species)
	start_incubation()

func draw_farewell() -> void:
	brand("O MUNDO ENCANTADO")
	var d:Dictionary=pet.pending_legacy
	label(Rect2(25,151,430,45),"A jornada de "+str(d.get("parent_name","Seu Felidraco")),27,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	var farewell_art=make_art(Rect2(20,210,440,400),int(d.get("parent_species",pet.species)),"farewell",3)
	farewell_art.stage=4
	farewell_art.growth_fraction=1.0
	farewell_art.cosmetic_style=pet.worn
	label(Rect2(30,618,420,31),"É hora de viver no mundo dos Felidracos.",16,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(30,650,420,27),"O carinho de vocês virou uma nova magia.",15,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var next:int=int(d.get("species",0))
	menu_icon(Rect2(54,690,88,88),"egg")
	label(Rect2(160,700,292,32),"Ovo de legado",23,CREAM,DISPLAY_FONT)
	label(Rect2(160,738,292,29),"Novo elemento: "+Pet.SPECIES[next].element,17,Color(Pet.SPECIES[next].color),BOLD)
	button(Rect2(28,800,424,54),"Receber o ovo",begin_legacy_egg,GOLD,BG,20)
	footer("Sua história ficará guardada no álbum de memórias.")

func show_loss() -> bool:
	# Compatibility for an old pending-loss payload; gameplay never creates one.
	if pet.pending_loss.is_empty(): return false
	pet.recover_legacy_loss(now())
	pet.save()
	status="Seu Felidraco está seguro com o guardião."
	screen="house" if pet.born else "select"
	redraw()
	return true

func palette() -> Color:
	return Color(Pet.SPECIES[selected].color)

func panel(rect: Rect2, color: Color, radius := 18, border := Color.TRANSPARENT, shadow := false) -> Panel:
	var p := Panel.new()
	p.position = rect.position
	p.size = rect.size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.border_color = border
	style.set_border_width_all(1 if border.a > 0 else 0)
	if shadow:
		style.shadow_color=Color("#0b1d2860")
		style.shadow_size=5
		style.shadow_offset=Vector2(0,4)
	p.add_theme_stylebox_override("panel",style)
	content.add_child(p)
	if rect.size.x>=24.0 and rect.size.y>=14.0 and radius>0:
		var art=EnchantedTheme.new()
		art.mode="panel"
		art.fill=color
		art.radius=float(radius)
		art.set_anchors_preset(Control.PRESET_FULL_RECT)
		p.add_child(art)
	return p

func label(rect: Rect2, line: String, fs := 18, color := CREAM, font: Font = REG, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.position=rect.position
	l.size=rect.size
	l.text=line
	l.add_theme_font_override("font",font)
	l.add_theme_font_size_override("font_size",fs)
	l.add_theme_color_override("font_color",color)
	l.add_theme_color_override("font_shadow_color",Color(0.05,0.02,0.12,0.75))
	l.add_theme_constant_override("shadow_offset_x",1)
	l.add_theme_constant_override("shadow_offset_y",2)
	l.horizontal_alignment=align
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	l.clip_text=true
	l.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	content.add_child(l)
	return l

func button(rect: Rect2, title: String, callback: Callable, fill := TEAL, font_color := BG, fs := 19, radius := 16) -> Button:
	var b := Button.new()
	b.position=rect.position
	b.size=rect.size
	b.text=title
	b.focus_mode=Control.FOCUS_NONE
	b.add_theme_font_override("font",BOLD)
	b.add_theme_font_size_override("font_size",fs)
	for state in ["normal","hover","pressed","disabled"]:
		var s := StyleBoxFlat.new()
		s.bg_color=fill if state=="normal" else fill.lightened(.12) if state=="hover" else fill.darkened(.12) if state=="pressed" else Color("#3a3358")
		s.set_corner_radius_all(radius)
		s.border_color=Color("#9a7434")
		s.set_border_width_all(2 if state!="disabled" else 0)
		s.shadow_color=Color("#0a0518aa")
		s.shadow_size=5 if state!="pressed" else 1
		s.shadow_offset=Vector2(0,4)
		b.add_theme_stylebox_override(state,s)
	b.add_theme_color_override("font_color",font_color)
	b.add_theme_color_override("font_hover_color",font_color)
	b.add_theme_color_override("font_pressed_color",font_color)
	b.add_theme_color_override("font_disabled_color",MUTED)
	b.add_theme_color_override("font_shadow_color",Color(0.05,0.02,0.12,0.55))
	b.add_theme_constant_override("shadow_offset_x",1)
	b.add_theme_constant_override("shadow_offset_y",2)
	b.pressed.connect(func():
		if portal_busy: return
		play_game_foley("ui",-22)
		callback.call())
	b.pivot_offset=rect.size/2.0
	b.button_down.connect(func():
		if is_instance_valid(b) and not (reduce_motion and screen in ["house","hatch","birth","name","settings"]):
			var tw:=create_tween()
			tw.tween_property(b,"scale",Vector2(0.965,0.94),0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT))
	b.button_up.connect(func():
		if is_instance_valid(b) and (b.scale!=Vector2.ONE or not (reduce_motion and screen in ["house","hatch","birth","name","settings"])):
			var tw:=create_tween()
			tw.tween_property(b,"scale",Vector2.ONE,0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
	content.add_child(b)
	if rect.size.x>=44.0 and rect.size.y>=30.0 and radius>0:
		var frame=EnchantedTheme.new()
		frame.mode="frame"
		frame.radius=float(radius)
		frame.set_anchors_preset(Control.PRESET_FULL_RECT)
		b.add_child(frame)
	return b

func glyph(rect: Rect2, kind: String, tint: Color=GOLD, fill: Color=Color.TRANSPARENT) -> Control:
	var g:=Glyph.new()
	g.position=rect.position
	g.size=rect.size
	g.kind=kind
	g.tint=tint
	g.fill=fill
	content.add_child(g)
	return g

func menu_icon(rect: Rect2, kind: String, dim := false) -> Control:
	var m:=MenuIcon.new()
	m.position=rect.position
	m.size=rect.size
	m.kind=kind
	if dim: m.modulate=Color(1,1,1,0.72)
	content.add_child(m)
	return m

func medal_icon(rect: Rect2, tier: int, dim := false) -> Control:
	# Mesma linguagem em todo o jogo: 1 a 3 estrelas.
	return star_row(rect,0 if dim else clampi(tier,1,3))

func star_row(rect:Rect2,count:int,animate:=false)->Control:
	var stars:=StarRating.new()
	stars.position=rect.position
	stars.size=rect.size
	stars.count=clampi(count,0,3)
	stars.animate=animate
	content.add_child(stars)
	return stars

func icon_button(rect: Rect2, title: String, kind: String, callback: Callable, fill := TEAL, font_color := BG, fs := 19, radius := 16) -> Button:
	var b:=button(rect,title,callback,fill,font_color,fs,radius)
	var compact:=rect.size.x<=150.0 and rect.size.y>=58.0
	var side:=30.0 if compact else minf(rect.size.y-8.0,46.0)
	var m:=MenuIcon.new()
	m.position=Vector2((rect.size.x-side)/2.0,4.0) if compact else Vector2(6,(rect.size.y-side)/2.0)
	m.size=Vector2(side,side)
	m.kind=kind
	b.add_child(m)
	b.alignment=HORIZONTAL_ALIGNMENT_CENTER if compact else HORIZONTAL_ALIGNMENT_LEFT
	for state in ["normal","hover","pressed","disabled"]:
		var sb:StyleBoxFlat=b.get_theme_stylebox(state)
		# Narrow action buttons have their own text row, below the emblem
		# and away from the side gems. Keep all labels inside the frame.
		sb.content_margin_left=10.0 if compact else side+13.0
		sb.content_margin_right=10.0 if compact else 20.0 if rect.size.x>=120 and rect.size.y>=44 else 5.0
		if compact:
			sb.content_margin_top=35.0
			sb.content_margin_bottom=5.0
	b.set_meta("icon_font_size",fs)
	fit_icon_title(b,title)
	b.size=rect.size
	return b

func fit_icon_title(b:Button,title:String)->void:
	var fs:int=int(b.get_meta("icon_font_size",15))
	var sb:=b.get_theme_stylebox("normal")
	var available:=b.size.x-sb.get_margin(SIDE_LEFT)-sb.get_margin(SIDE_RIGHT)-3.0
	while fs>10 and BOLD.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x>available:
		fs-=1
	b.add_theme_font_size_override("font_size",fs)
	b.text=title

func room_hotspot(rect: Rect2, kind: String, callback: Callable) -> void:
	button(rect,"",callback,Color("#163540c9"),CREAM,14,24)
	glyph(Rect2(rect.position+Vector2(9,9),rect.size-Vector2(18,18)),kind,GOLD)

func make_art(rect: Rect2, spec: int, mode: String, which_room: int = 0) -> Control:
	var a := Art.new()
	a.position=rect.position
	a.size=rect.size
	a.species=spec
	a.mode=mode
	a.reduce_motion=reduce_motion and screen in ["house","hatch","birth","name"]
	a.room=which_room
	if pet.born and spec==pet.species and mode=="pet" and screen!="name":
		a.stage=pet.growth_stage()
		a.growth_fraction=pet.growth_progress()
	a.clip_contents=true
	content.add_child(a)
	return a

func redraw() -> void:
	if is_instance_valid(art) and is_instance_valid(art.world):
		room_scene_cache[art.room]=art.world.scene_state.duplicate(true)
	if screen=="house" and pet.sleeping and room!=0: room=0
	var location_changed:=is_location_change(rendered_screen,rendered_room,screen,room)
	var screen_changed:=rendered_screen!=screen
	var direct_home:=reduce_motion and (screen in ["house","hatch","birth","name"] or rendered_screen in ["house","hatch","birth","name"])
	if location_changed or screen_changed:
		clear_home_feedback()
		if rendered_screen=="house" or screen!="house": first_visit_hint=false
	if screen not in ["trials_room","trials_game","trials_result"] and is_instance_valid(trial_client):trial_client.close_room()
	var leaving_menu:=rendered_screen in ["settings","collection","wardrobe","market","clinic","arcade_detail"]
	finish_location_transition()
	sync_soundscape()
	if screen=="echo":
		for fx in foley_players: fx.stop()
		if is_instance_valid(voice_player): voice_player.stop()
		if is_instance_valid(sound_player): sound_player.stop()
	if screen!="house": next_room_request=-1;room_request_phase=""
	stop_timed_voice()
	if (consent_scope=="echo" and screen!="echo") or (consent_scope=="network" and not screen in NETWORK_SCREENS):
		parent_unlocked=false
		consent_scope=""
	if screen!="progress": confirm_import=false
	if is_instance_valid(meal_player): meal_player.stop()
	if screen!="coop":
		coop_preview.clear()
		coop_due=-1
		coop_notice=""
		if is_instance_valid(coop): coop.suspend()
	if screen!="social":
		social_preview.reset()
		if is_instance_valid(social): social.suspend()
	social_art=null
	social_feedback=null
	if screen!="ranking":
		rank_practice.clear()
		if is_instance_valid(ranking): ranking.suspend()
	rank_clock=null
	if screen!="network" and is_instance_valid(network): network.cancel()
	if screen!="world" and is_instance_valid(world_feed): world_feed.invalidate()
	if screen!="account" and is_instance_valid(account): account.cancel_pending()
	if screen!="cloud" and is_instance_valid(cloud):
		cloud.suspend()
		cloud_summary.clear()
		cloud_notice=""
	if screen!="echo" and is_instance_valid(echo_session) and echo_session.enabled: echo_session.clear()
	if is_instance_valid(account_input): account_input.clear()
	account_input=null
	drop_fading_screen()
	if is_instance_valid(content):
		if screen_changed and not location_changed and not direct_home and not rendered_screen.is_empty() and DisplayServer.get_name()!="headless" and app_active:
			# A tela anterior se dissolve por cima da nova, sem passar pelo escuro.
			fading_screen=content
			fading_screen.process_mode=Node.PROCESS_MODE_DISABLED
			fading_screen.z_index=60
			ignore_mouse(fading_screen)
		elif location_changed and not direct_home and DisplayServer.get_name()!="headless" and app_active:
			# Retain the whole outgoing scene, not only the Felidraco illustration.
			outgoing_content=content
			outgoing_content.process_mode=Node.PROCESS_MODE_DISABLED
			outgoing_content.modulate.a=1.0
			outgoing_content.z_index=70
		else:
			remove_child(content)
			content.queue_free()
	content = Control.new()
	content.size=Vector2(480,900)
	add_child(content)
	bars.clear()
	values.clear()
	action_buttons.clear()
	routine_buttons.clear()
	routine_values.clear()
	routine_bars.clear()
	routine_cards.clear()
	routine_hint=null
	routine_mood=null
	routine_wallet=null
	routine_stage=null
	star_board=null
	stock_selected=""
	warning_button=null
	wash_button=null
	home_dismiss=null
	fruit_button=null
	potion_button=null
	arcade=null
	trial_board=null
	trial_timer=null
	trial_pause_button=null
	trial_code_input=null
	plaza=null
	plaza_status=null
	plaza_energy=null
	game_pause_overlay=null
	journey_button=null
	trail_board=null
	trail_steps_label=null
	trail_runes_label=null
	trail_need_label=null
	trail_status_label=null
	trail_boost_button=null
	game_timer_fill=null
	game_level_label=null
	game_goal_fill=null
	game_goal_label=null
	echo_meter=null
	echo_record_button=null
	echo_replay_button=null
	echo_erase_button=null
	echo_status=null
	echo_clock=null
	echo_voice_label=null
	echo_share_button=null
	echo_styles.clear()
	mood_label=null
	photo_art=null
	photo_label=null
	art=null
	status_label=null
	coin_label=null
	level_label=null
	stage_label=null
	xp_fill=null
	growth_label=null
	sleep_button=null
	incubation_label=null
	incubation_fill=null
	incubation_hint=null
	warm_button=null
	name_prompt=null
	name_submit=null
	name_backing=null
	if DisplayServer.get_name()!="headless":
		DisplayServer.screen_set_keep_on(screen in ["hatch","birth"])
	var backdrop=EnchantedTheme.new()
	backdrop.mode="backdrop"
	backdrop.position=Vector2.ZERO
	backdrop.size=Vector2(480,900)
	content.add_child(backdrop)
	match screen:
		"select": draw_select()
		"hatch": draw_hatch()
		"birth": draw_birth()
		"name": draw_name()
		"house": draw_house()
		"game": draw_game()
		"arcade_menu": draw_arcade_menu()
		"arcade_detail": draw_arcade_detail()
		"arcade_tutorial": draw_arcade_tutorial()
		"competition_cup": draw_competition_cup()
		"trials_menu": draw_trials_menu()
		"trials_detail": draw_trials_detail()
		"trials_campaign": draw_trials_campaign()
		"trials_mission": draw_trials_mission()
		"trials_room": draw_trials_room()
		"trials_game": draw_trials_game()
		"trials_result": draw_trials_result()
		"echo": draw_echo()
		"medals": draw_medals()
		"garden": draw_garden()
		"plaza": draw_plaza()
		"settings": draw_settings()
		"parent_gate": draw_parent_gate()
		"progress": draw_progress()
		"network": draw_network()
		"world": draw_world()
		"account": draw_account()
		"cloud": draw_cloud()
		"ranking": draw_ranking()
		"social": draw_social()
		"coop": draw_coop()
		"result": draw_result()
		"collection": draw_collection()
		"wardrobe": draw_wardrobe()
		"daily": draw_daily()
		"habits": draw_habits()
		"journey": draw_journey()
		"trails": draw_trails()
		"trail": draw_trail()
		"trail_result": draw_trail_result()
		"photo": draw_photo()
		"growth": draw_growth()
		"farewell": draw_farewell()
		"journey_choice": draw_journey_choice()
		"memorial": draw_memorial()
		"egg_shop": draw_select()
		"market": draw_market()
		"clinic": draw_clinic()
		"routine": draw_routine()
		"achievements": draw_achievements()
		"decor": draw_decor()
	rendered_screen=screen
	rendered_room=room
	update_home_safe_area()
	if is_instance_valid(outgoing_content):
		animate_location_in()
	elif screen_changed:
		animate_screen_in()
		if rendered_screen in ["settings","collection","wardrobe","market","clinic","arcade_detail"]: play_game_foley("open",-24)
		elif leaving_menu: play_game_foley("close",-24)

static func is_location_change(from_screen:String,from_room:int,to_screen:String,to_room:int)->bool:
	if from_screen==to_screen:
		return to_screen=="house" and from_room!=to_room
	return from_screen in LOCAL_SCREENS and to_screen in LOCAL_SCREENS

var fading_screen:Control
var fading_tween:Tween

func ignore_mouse(node:Node)->void:
	if node is Control: (node as Control).mouse_filter=Control.MOUSE_FILTER_IGNORE
	for child in node.get_children(): ignore_mouse(child)

func drop_fading_screen()->void:
	if is_instance_valid(fading_tween): fading_tween.kill()
	fading_tween=null
	if is_instance_valid(fading_screen):
		if fading_screen.get_parent()==self: remove_child(fading_screen)
		fading_screen.queue_free()
	fading_screen=null

func animate_screen_in()->void:
	# Actual menu navigation only; an inventory or settings refresh stays still.
	if not is_instance_valid(fading_screen) or not is_instance_valid(content): return
	var old:=fading_screen
	content.pivot_offset=Vector2(240,450)
	content.scale=Vector2(.97,.97)
	old.pivot_offset=Vector2(240,450)
	# O tween fica na cena principal; preso à tela antiga, já desativada, ele pausaria.
	var tw:=create_tween().set_parallel()
	fading_tween=tw
	tw.tween_property(old,"modulate:a",0.0,.24).set_trans(Tween.TRANS_SINE)
	tw.tween_property(old,"scale",Vector2(1.04,1.04),.24).set_trans(Tween.TRANS_SINE)
	var enter:=create_tween().bind_node(content)
	enter.tween_property(content,"scale",Vector2.ONE,.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.chain().tween_callback(drop_fading_screen)

func animate_location_in()->void:
	portal_busy=true
	var shield:=Control.new()
	shield.size=Vector2(480,900)
	shield.z_index=95
	shield.mouse_filter=Control.MOUSE_FILTER_STOP
	add_child(shield)
	portal_overlay=shield
	play_game_foley("door",-20)
	portal_tween=create_tween()
	portal_tween.tween_property(outgoing_content,"modulate:a",0.0,.34).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	portal_tween.tween_callback(func():
		portal_tween=null
		finish_location_transition())

func finish_location_transition()->void:
	if is_instance_valid(portal_tween): portal_tween.kill()
	portal_tween=null
	if is_instance_valid(outgoing_content):
		if outgoing_content.get_parent()==self: remove_child(outgoing_content)
		outgoing_content.queue_free()
	outgoing_content=null
	if is_instance_valid(portal_overlay):
		if portal_overlay.get_parent()==self: remove_child(portal_overlay)
		portal_overlay.queue_free()
	portal_overlay=null
	portal_busy=false

func release_presentation_audio()->void:
	app_active=false
	set_process(false)
	# AudioServer releases playback on the next mix; clear dynamic clips
	# before a preview or application teardown, not while normal navigation.
	if is_instance_valid(soundscape):soundscape.set_scene("",false,false,false)
	for player in [sound_player,voice_player,meal_player]+foley_players:
		if is_instance_valid(player):
			player.stop()
			player.stream=null

func sync_soundscape()->void:
	if not is_instance_valid(soundscape): return
	soundscape.set_scene(screen,pet.sleeping,pet.sound and music_enabled,app_active and motion_focused)
	soundscape.ducking=(is_instance_valid(voice_player) and voice_player.playing) or (is_instance_valid(meal_player) and meal_player.playing)


func brand(subtitle: String) -> void:
	label(Rect2(26,34,428,72),"Encantics",52,GOLD,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	menu_icon(Rect2(30,64,36,36),"logo")
	menu_icon(Rect2(414,64,36,36),"logo")
	var divider=EnchantedTheme.new()
	divider.mode="frame"
	divider.radius=6.0
	divider.position=Vector2(150,108)
	divider.size=Vector2(180,12)
	content.add_child(divider)
	label(Rect2(35,126,410,24),subtitle,16,CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)

func footer(line: String) -> void:
	label(Rect2(25,852,430,25),line,13,MUTED,REG,HORIZONTAL_ALIGNMENT_CENTER)

func draw_select() -> void:
	brand("O DESPERTAR DOS FELIDRACOS")
	label(Rect2(25,158,430,44),"Escolha um novo ovo" if pet.born else "Escolha seu ovo",27,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(25,195,430,26),"Cada elemento tem seu próprio jeito de viver.",16,MUTED,REG,HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(6):
		var x:=30+(i%2)*215
		var y:=242+floori(float(i)/2.0)*169
		var is_selected:=i==selected
		var col:=Color(Pet.SPECIES[i].color)
		panel(Rect2(x,y,205,155),PANEL if is_selected else PANEL_DARK,20,col if is_selected else Color("#345059"),true)
		var icon := make_art(Rect2(x+8,y+5,90,108),i,"pet_icon")
		icon.small=true
		label(Rect2(x+99,y+20,100,30),Pet.SPECIES[i].element,18,col,BOLD)
		label(Rect2(x+99,y+52,100,26),Pet.SPECIES[i].name,17,CREAM,BOLD)
		label(Rect2(x+8,y+114,189,26),("✓ " if is_selected else "")+str(Pet.PROFILES[i].trait),14,GOLD if is_selected else MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		var hit:=Button.new()
		hit.position=Vector2(x,y)
		hit.size=Vector2(205,155)
		hit.flat=true
		hit.focus_mode=Control.FOCUS_NONE
		var transparent_style:=StyleBoxEmpty.new()
		for s in ["normal","hover","pressed","focus"]: hit.add_theme_stylebox_override(s,transparent_style)
		hit.pressed.connect(func(): selected=i; ping(); redraw())
		content.add_child(hit)
	button(Rect2(32,759,416,64),"Retomar incubação" if incubation_species==selected and incubation_elapsed>0 else "Incubar • %d moedas" % Pet.EGG_PRICE if pet.born else "Incubar ovo",start_incubation,palette(),BG,22)
	if not pet.born:
		button(Rect2(356,12,104,38),"Rede",func(): open_network("select"),PANEL,TEAL,15,11)
	if pet.born:
		button(Rect2(20,12,88,38),"Voltar",open_collection,PANEL,CREAM,15,11)
	elif not pet.legacy.is_empty():
		button(Rect2(20,12,118,38),"Memórias",open_memorial,PANEL,CREAM,15,11)
	footer("Sua jornada começa aqui." if not pet.born else "Novos ovos usam moedas ganhas jogando.")

func incubation_path() -> String:
	return pet.save_path+".egg"

func save_incubation() -> void:
	if incubation_species<0: return
	var path:=incubation_path()
	var f:=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if f==null: return
	f.store_string(JSON.stringify({"species":incubation_species,"elapsed":incubation_elapsed,"legacy":not pet.pending_legacy.is_empty(),"duration":INCUBATION_SECONDS}))
	f.close()
	DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".tmp"),ProjectSettings.globalize_path(path))

func load_incubation() -> void:
	if not FileAccess.file_exists(incubation_path()): return
	var f:=FileAccess.open(incubation_path(),FileAccess.READ)
	if f==null: return
	var d=JSON.parse_string(f.get_as_text())
	f.close()
	if not d is Dictionary: return
	incubation_species=clampi(int(d.get("species",0)),0,5)
	if not pet.pending_legacy.is_empty():
		if not bool(d.get("legacy",false)) or incubation_species!=int(pet.pending_legacy.species):
			incubation_species=-1
			return
	elif bool(d.get("legacy",false)):
		incubation_species=-1
		DirAccess.remove_absolute(ProjectSettings.globalize_path(incubation_path()))
		return
	if pet.born and pet.owns(incubation_species):
		incubation_species=-1
		DirAccess.remove_absolute(ProjectSettings.globalize_path(incubation_path()))
		return
	selected=incubation_species
	var old_duration:float=float(d.get("duration",60.0 if pet.legacy_fast_growth else 180.0))
	if old_duration<=0.0 or not is_finite(old_duration): old_duration=INCUBATION_SECONDS
	incubation_elapsed=clampf(float(d.get("elapsed",0))/old_duration*incubation_seconds(),0,incubation_seconds())
	save_incubation()
	cracks=clampi(floori(incubation_elapsed/incubation_seconds()*3),0,3)
	screen="birth" if incubation_elapsed>=incubation_seconds() else "hatch"
	birth_elapsed=0.0;birth_crack_played=0;birth_split_played=false;birth_voice_played=false;birth_leap_played=false;birth_land_played=false

func start_incubation() -> void:
	if show_loss(): return
	if pet.born and (pet.owns(selected) or pet.coins<Pet.EGG_PRICE or pet.free_slot()<0):
		collection_notice="Você já tem esse Felidraco." if pet.owns(selected) else "Jogue para conseguir mais moedas."
		screen="collection"
		redraw()
		return
	if not pet.pending_legacy.is_empty(): selected=int(pet.pending_legacy.species)
	if incubation_species!=selected:
		incubation_species=selected
		incubation_elapsed=0
		incubation_save_tick=0
		warm_ready_at=-100.0
	cracks=clampi(floori(incubation_elapsed/incubation_seconds()*3),0,3)
	screen="birth" if incubation_elapsed>=incubation_seconds() else "hatch"
	birth_elapsed=0.0;birth_crack_played=0;birth_split_played=false;birth_voice_played=false;birth_leap_played=false;birth_land_played=false
	save_incubation()
	ping()
	redraw()

func advance_incubation(seconds: float) -> void:
	if not app_active or screen!="hatch" or seconds<=0: return
	refresh_warm_button()
	incubation_elapsed=minf(incubation_seconds(),incubation_elapsed+seconds)
	incubation_save_tick+=seconds
	cracks=clampi(floori(incubation_elapsed/incubation_seconds()*3),0,3)
	if is_instance_valid(art): art.cracks=cracks
	if is_instance_valid(incubation_label):
		var remaining:=maxi(0,ceili(incubation_seconds()-incubation_elapsed))
		incubation_label.text="%02d:%02d" % [remaining/60,remaining%60]
		incubation_fill.size.x=400*incubation_elapsed/incubation_seconds()
	if incubation_save_tick>=5.0:
		incubation_save_tick=0
		save_incubation()
	if incubation_elapsed>=incubation_seconds():
		save_incubation()
		screen="birth"
		birth_elapsed=0.0;birth_crack_played=0;birth_split_played=false;birth_voice_played=false;birth_leap_played=false;birth_land_played=false
		redraw()

func draw_hatch() -> void:
	brand("O OVO DE LEGADO" if not pet.pending_legacy.is_empty() else "O DESPERTAR DOS FELIDRACOS")
	label(Rect2(20,146,440,32),"Ovo de "+Pet.SPECIES[selected].element,25,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	var story:=world_wrap(Rect2(30,181,420,45),"Você está prestes a conhecer seu melhor amigo Felidraco.",15,TEAL,BOLD)
	story.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	panel(Rect2(20,228,440,388),PANEL,14,Color("#597476"))
	art=make_art(Rect2(20,228,440,388),selected,"egg")
	art.cracks=cracks
	incubation_hint=label(Rect2(30,623,420,31),"Mantenha Encantics aberto para incubar",16,CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var remaining:=maxi(0,ceili(incubation_seconds()-incubation_elapsed))
	incubation_label=label(Rect2(30,661,420,49),"%02d:%02d" % [remaining/60,remaining%60],34,GOLD,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	panel(Rect2(40,719,400,12),Color("#38545c"),6)
	incubation_fill=panel(Rect2(40,719,maxf(1,400*incubation_elapsed/incubation_seconds()),12),palette(),6)
	warm_button=button(Rect2(32,759,416,64),"Aquecer o ovo · −3 s",hatch,palette(),BG,20)
	enable_home_focus(warm_button)
	refresh_warm_button()
	footer("Carinho acelera a cada 5 s · só com o jogo aberto.")
	button(Rect2(20,12,88,38),"Voltar",func(): save_incubation(); screen="farewell" if not pet.pending_legacy.is_empty() else "collection" if pet.born else "select"; redraw(),PANEL,CREAM,15,11)
	var tap:=Button.new()
	tap.position=Vector2(145,264)
	tap.size=Vector2(190,192)
	tap.flat=true
	tap.focus_mode=Control.FOCUS_NONE
	for s in ["normal","hover","pressed","focus"]: tap.add_theme_stylebox_override(s,StyleBoxEmpty.new())
	tap.pressed.connect(hatch)
	content.add_child(tap)

func refresh_warm_button()->void:
	if not is_instance_valid(warm_button): return
	var left:=maxi(0,ceili(warm_ready_at-elapsed))
	warm_button.disabled=left>0
	warm_button.text="Aquecer novamente em %d s"%left if left>0 else "Aquecer o ovo · −3 s"
	if left==0 and is_instance_valid(incubation_hint): incubation_hint.text="Toque no ovo ou no botão para aquecer."

func hatch() -> void:
	if screen!="hatch" or not app_active: return
	if elapsed<warm_ready_at:
		if is_instance_valid(incubation_hint): incubation_hint.text="Espere %d s para aquecer de novo."%ceili(warm_ready_at-elapsed)
		return
	warm_ready_at=elapsed+WARM_INTERVAL
	play_game_foley("flutter",-15)
	if is_instance_valid(art): art.warm_until=art.t+1.2
	if is_instance_valid(incubation_hint): incubation_hint.text="Seu carinho adiantou 3 segundos!"
	advance_incubation(WARM_BONUS)
	save_incubation()

func advance_birth(delta:float)->void:
	if not app_active or screen!="birth" or delta<=0: return
	birth_elapsed=minf(Birth.DURATION,birth_elapsed+delta)
	if is_instance_valid(art):
		art.birth_elapsed=birth_elapsed
		art.queue_redraw()
	var crack_beats:=[Birth.CRACK_AT,Birth.CRACK2_AT,Birth.CRACK3_AT]
	while birth_crack_played<3 and birth_elapsed>=crack_beats[birth_crack_played]:
		birth_crack_played+=1
		play_game_foley("crack",-4+birth_crack_played*2)
	if not birth_split_played and birth_elapsed>=Birth.SPLIT_AT:
		birth_split_played=true
		play_game_foley("cap_crack",-6)
		play_game_foley("hatch",-13)
	if not birth_voice_played and birth_elapsed>=Birth.FIRST_SOUND_AT:
		birth_voice_played=true
		vocalize("yawn",selected,0)
	if is_instance_valid(birth_caption): birth_caption.text=Birth.caption(birth_elapsed)
	if not birth_leap_played and birth_elapsed>=Birth.JUMP_AT:
		birth_leap_played=true
		play_game_foley("flutter",-8)
	if not birth_land_played and birth_elapsed>=Birth.LAND_AT:
		birth_land_played=true
		play_game_foley("nest_land",-5)
	if birth_elapsed>=Birth.DURATION:
		screen="name"
		redraw()
		vocalize("happy")

func draw_birth()->void:
	brand("O DESPERTAR DOS FELIDRACOS")
	label(Rect2(20,151,440,41),"O ovo está se abrindo!",28,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	art=make_art(Rect2(20,214,440,400),selected,"birth")
	art.birth_elapsed=birth_elapsed
	birth_caption=world_wrap(Rect2(30,635,420,95),Birth.caption(birth_elapsed),24,GOLD,DISPLAY_FONT)
	birth_caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	birth_caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	footer("É o começo de uma amizade encantada.")

func draw_name() -> void:
	brand("UMA NOVA GERAÇÃO" if not pet.pending_legacy.is_empty() else "UMA NOVA AMIZADE")
	label(Rect2(25,150,430,44),"Seu Felidraco nasceu!",31,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	art=make_art(Rect2(20,406,440,400),selected,"newborn")
	art.birth_elapsed=Birth.DURATION
	label(Rect2(28,806,424,34),Pet.SPECIES[selected].kind,21,palette(),BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	name_backing=panel(Rect2(20,205,440,187),PANEL,14)
	name_prompt=label(Rect2(32,215,416,31),"Como seu Felidraco vai se chamar?",17,MUTED,BOLD)
	name_field=LineEdit.new()
	name_field.position=Vector2(32,252)
	name_field.size=Vector2(416,55)
	name_field.add_theme_font_override("font",BOLD)
	name_field.add_theme_font_size_override("font_size",22)
	name_field.max_length=18
	name_field.text=Pet.SPECIES[selected].name
	name_field.placeholder_text="Nome do seu Felidraco"
	name_field.accessibility_name="Nome do seu Felidraco"
	var s:=StyleBoxFlat.new()
	s.bg_color=PANEL
	s.border_color=TEAL
	s.set_border_width_all(2)
	s.set_corner_radius_all(14)
	s.content_margin_left=17
	name_field.add_theme_stylebox_override("normal",s)
	content.add_child(name_field)
	name_field.text_submitted.connect(func(_s): adopt())
	name_submit=button(Rect2(32,320,416,62),"Ir para casa",adopt,palette(),BG,21)
	enable_home_focus(name_submit)
	footer("Cuide do seu Felidraco e desperte sua magia.")

func fit_name_keyboard(keyboard_override:float=-1.0)->void:
	if not is_instance_valid(name_submit) or not is_instance_valid(name_field): return
	var keyboard:=float(DisplayServer.virtual_keyboard_get_height()) if keyboard_override<0 else keyboard_override
	var viewport_height:=maxf(1.0,float(get_window().size.y))
	var shift:=HomeFeedback.name_keyboard_shift(keyboard,viewport_height)
	name_backing.position.y=205-shift
	name_prompt.position.y=215-shift
	name_field.position.y=252-shift
	name_submit.position.y=320-shift

func update_home_safe_area()->void:
	if OS.get_name()!="Android" or not is_inside_tree(): return
	var fit:=Transform2D.IDENTITY
	if screen in ["select","egg_shop","hatch","birth","name","house","settings"] or (age_test_mode and screen=="growth"):
		var device:=Rect2(DisplayServer.get_display_safe_area())
		var window_transform:=get_window().get_screen_transform().affine_inverse()
		var safe:=Rect2(window_transform*device.position,window_transform*device.end-window_transform*device.position)
		fit=HomeFeedback.fit_portrait(safe,Vector2(480,900))
	position=fit.origin
	scale=fit.get_scale()

func adopt() -> void:
	if screen!="name" or incubation_elapsed<incubation_seconds(): return
	if is_instance_valid(name_field): name_field.release_focus()
	if OS.has_feature("mobile"): DisplayServer.virtual_keyboard_hide()
	var inherited:bool=not pet.pending_legacy.is_empty()
	var first_adoption:bool=not inherited and not pet.born and pet.collection.is_empty() and pet.legacy.is_empty() and pet.pending_loss.is_empty()
	var paused:Dictionary=pet.pending_legacy.get("paused_egg",{}) if inherited else {}
	if inherited:
		if not pet.adopt_legacy(name_field.text,now()): return
	elif pet.born:
		if not pet.adopt_extra(selected,name_field.text,now()):
			if show_loss(): return
			collection_notice="Você precisa de %d moedas e uma vaga." % Pet.EGG_PRICE
			screen="collection"
			redraw()
			return
	else:
		if not pet.restart_after_loss(selected,name_field.text,now()): pet.start(selected,name_field.text,now())
	if pet.save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(incubation_path()))
		incubation_species=-1
		incubation_elapsed=0
		if not paused.is_empty() and pet.free_slot()>=0 and not pet.owns(int(paused.get("species",-1))):
			incubation_species=clampi(int(paused.species),0,5)
			incubation_elapsed=clampf(float(paused.get("elapsed",0))/maxf(1.0,float(paused.get("duration",180)))*incubation_seconds(),0,incubation_seconds())
			save_incubation()
	attention_elapsed=0
	emotion_until=0
	mood_current=""
	screen="house"
	first_visit_hint=first_adoption
	status="Bem-vindo à nova geração!" if inherited else "Abra Jornada para suas primeiras missões!"
	room=0
	ping()
	redraw()

func enable_home_focus(control:Button)->void:
	control.focus_mode=Control.FOCUS_ALL
	var ring:=StyleBoxFlat.new()
	control.accessibility_name=control.tooltip_text if not control.tooltip_text.is_empty() else control.text
	ring.draw_center=false
	ring.border_color=CREAM
	ring.set_border_width_all(3)
	ring.set_corner_radius_all(10)
	control.add_theme_stylebox_override("focus",ring)

func draw_house() -> void:
	if not pet.born: return
	label(Rect2(22,16,292,42),pet.pet_name,32,CREAM,DISPLAY_FONT)
	stage_label=label(Rect2(22,58,164,40),"%s · %s" % [Pet.SPECIES[pet.species].element,pet.stage()],15,MUTED,BOLD)
	panel(Rect2(320,23,94,42),PANEL,14,Color("#9a7434"))
	menu_icon(Rect2(323,26,36,36),"coin")
	coin_label=label(Rect2(360,25,52,38),str(pet.coins),18,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var gear:=button(Rect2(420,23,42,42),"",func(): screen="settings"; redraw(),PANEL,CREAM,18,12)
	gear.tooltip_text="Preferências"
	menu_icon(Rect2(423,26,36,36),"gear")
	icon_button(Rect2(188,59,94,39),"Coleção","egg",open_collection,PANEL,CREAM,14,11)
	icon_button(Rect2(286,59,86,39),"Diário","book",open_daily,PANEL,CREAM,14,11)
	journey_button=icon_button(Rect2(376,59,88,39),"Jornada","journey",open_journey,GOLD,BG,14,11)
	# A idade e a contagem para a próxima fase ficam na tela de crescimento.
	level_label=label(Rect2(22,100,90,20),"Nível %d" % pet.level(),15,TEAL,BOLD)
	growth_label=null
	if age_test_mode:
		button(Rect2(116,99,342,24),"TESTES · Mudar idade  ›",open_growth,GOLD,BG,14,7)
	else:
		panel(Rect2(116,106,342,9),Color("#35525b"),4)
		xp_fill=panel(Rect2(116,106,maxf(1,XP_W*pet.growth_progress()),9),GOLD,4)
		var growth_hit:=Button.new()
		growth_hit.position=Vector2(22,98)
		growth_hit.size=Vector2(436,24)
		growth_hit.focus_mode=Control.FOCUS_NONE
		growth_hit.flat=true
		for style in ["normal","hover","pressed","focus"]: growth_hit.add_theme_stylebox_override(style,StyleBoxEmpty.new())
		growth_hit.pressed.connect(open_growth)
		content.add_child(growth_hit)
	need_alerts.clear()
	for i in range(6):
		var x:=16+i*75
		var y:=124
		panel(Rect2(x,y,72,74),PANEL,14)
		menu_icon(Rect2(x+17,y+2,38,38),STAT_ICONS[i])
		var value:=label(Rect2(x,y+35,72,21),"%d%%" % roundi(pet.needs[i]),14,CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		values.append(value)
		panel(Rect2(x+8,y+59,METER_W,8),Color("#36535b"),4)
		var bar:=panel(Rect2(x+8,y+59,METER_W*float(pet.needs[i])/100.0,8),STAT_COLORS[i],4)
		bars.append(bar)
		var alert:=label(Rect2(x+50,y-7,26,28),"!",22,Color("#ff958e"),DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
		alert.visible=Guide.severity(i,pet.needs[i])==2
		need_alerts.append(alert)
		# All six indicators are touch targets. Health retains the detailed clinic.
		var hit:=Button.new()
		hit.position=Vector2(x,y)
		hit.size=Vector2(72,74)
		hit.tooltip_text=Pet.STAT_NAMES[i]
		value.set_meta("need_hit",hit)
		hit.flat=true
		hit.focus_mode=Control.FOCUS_NONE
		for style in ["normal","hover","pressed","focus"]: hit.add_theme_stylebox_override(style,StyleBoxEmpty.new())
		hit.pressed.connect(open_clinic if i==4 else open_routine)
		content.add_child(hit)
	if room==3:
		button(Rect2(16,206,130,40),"Cuidar ›",open_routine,TEAL,BG,18,12)
		button(Rect2(154,206,130,40),"Praça ›",open_plaza,GOLD,BG,18,12)
	else:
		button(Rect2(16,206,160,40),"Cuidar ›",open_routine,TEAL,BG,18,12)
	mood_label=label(Rect2(294,212,170,28),"",17,TEAL,BOLD,HORIZONTAL_ALIGNMENT_RIGHT)
	# Cenário de borda a borda, em escala uniforme (1,2x); sobram 20 unidades do mundo em cada lado.
	art=make_art(Rect2(0,0,440,400),pet.species,"pet",room)
	frame_room(art,Rect2(-24,252,528,480))
	art.sleeping=pet.sleeping
	art.sad=pet.needs[0]<25 or pet.needs[3]<25
	art.mood="sad" if art.sad else "tired" if pet.needs[2]<28 else "happy"
	art.stage=pet.growth_stage()
	art.growth_fraction=pet.growth_progress()
	art.cosmetic_style=pet.worn
	art.room_decor=pet.room_decor
	art.day_phase=local_day_phase()
	art.trust=pet.bond
	art.enable_world()
	art.world.scene_state=room_scene_cache.get(room,{}).duplicate(true)
	art.world.scene_action.connect(on_room_action)
	art.world.movement_sound.connect(on_body_sound)
	art.world.spontaneous.connect(on_world_spontaneous)
	art.world.balance_changed.connect(on_world_balance)
	art.world.interaction.connect(on_world_interaction)
	art.world.refused.connect(on_care_refusal)
	art.world.meal_sound.connect(on_meal_sound)
	art.world.care_sound.connect(on_meal_sound)
	art.world.ball_impact.connect(on_ball_impact)
	art.world.ball_surface_contact.connect(on_ball_surface_contact)
	art.world.expression_sound.connect(on_expression_sound)
	art.world.performance_stopped.connect(stop_timed_voice)
	art.world.care_authorizer=authorize_care
	art.world.menu_index=food_menu_index
	if room==1: art.world.select_prop("fruit",false)
	art.world.instruction.connect(func(message):
		if message=="Leve o item até a boca do Felidraco." and not stock_selected.is_empty():
			var item:=Catalog.item(stock_selected)
			if not item.is_empty(): message="Ofereça "+str(item.name).to_lower()+" ao Felidraco."
		if room==2 and is_instance_valid(wash_button): fit_icon_title(wash_button,"Enxaguar" if art.world.wash_ready() else "Sabonete")
		first_visit_hint=false
		home_instruction=message
		feedback(message,false))
	art.world.exertion.connect(on_exertion)
	art.world.set_sleeping(pet.sleeping)
	if pet.sleeping and rendered_screen!="house": art.world.restore_sleeping()
	panel(Rect2(12,690,456,48),Color("#17324b"),14)
	status_label=world_wrap(Rect2(22,690,436,48),"",15,CREAM,BOLD)
	status_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	status_label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	warning_button=button(Rect2(12,690,456,48),"",go_to_care,Color("#6c3945"),CREAM,15,12)
	warning_button.hide()
	home_dismiss=button(Rect2(310,690,158,48),"Agora não",func(): first_visit_hint=false; refresh_home_feedback(),PANEL,CREAM,13,10)
	home_dismiss.hide()
	home_view={}

	match room:
		0:
			sleep_button=icon_button(Rect2(26,740,428,66),"Acordar" if pet.sleeping else "Dormir","bed",toggle_sleep,STAT_COLORS[2],BG,19)
			sleep_button.alignment=HORIZONTAL_ALIGNMENT_CENTER
		1:
			fruit_button=icon_button(Rect2(26,740,139,66),"Fruta • 5 M","food",func(): choose_object("fruit"),STAT_COLORS[0],BG,15)
			button(Rect2(171,740,139,66),"",func(): choose_object("banquet"),Color(Pet.SPECIES[pet.species].color).darkened(.50),CREAM,14)
			menu_icon(Rect2(226,743,30,30),"coin")
			label(Rect2(174,772,133,30),str(pet.profile().food)+" · 12 M",13,CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
			icon_button(Rect2(316,740,138,66),"Despensa","market",func(): open_market("food"),GOLD,BG,15)
		2:
			wash_button=icon_button(Rect2(26,740,139,66),"Sabonete","bath",wash_action,STAT_COLORS[1],BG,16)
			potion_button=icon_button(Rect2(171,740,139,66),"Poção • 8 M","market",func(): choose_object("potion"),PANEL,CREAM,15)
			icon_button(Rect2(316,740,138,66),"Farmácia","clinic",func(): open_market("care"),GOLD,BG,15)
		3:
			icon_button(Rect2(26,740,139,66),"Bola","game",func(): choose_object("ball"),STAT_COLORS[3],BG,17)
			icon_button(Rect2(171,740,139,66),"Cócegas","heart",func(): choose_object("feather"),PANEL,CREAM,16)
			icon_button(Rect2(316,740,138,66),"Cultivar","garden",open_garden,GOLD,BG,16)
		4:
			icon_button(Rect2(26,740,139,66),"Cristal mágico","echo",func(): choose_object("magic"),STAT_COLORS[3],BG,14)
			icon_button(Rect2(171,740,139,66),"Eco da voz","echo",open_echo,TEAL,BG,16)
			icon_button(Rect2(316,740,138,66),"Minijogos","game",open_arcade,GOLD,BG,15)
	# Feed the visual simulation with the saved creature's actual needs.
	refresh_stats()
	for i in range(5):
		var x:=23+87*i
		var fore:=BG if room==i else CREAM
		var lift:=5 if room==i else 0
		var destination:=button(Rect2(x,819-lift,84,70+lift),"",func(): change_room(i),TEAL if room==i else PANEL,fore,14,13)
		destination.tooltip_text=ROOM_NAMES[i]+(" · cômodo atual" if room==i else "")
		menu_icon(Rect2(x+19,822-lift,46,46),ROOM_GLYPHS[i],room!=i)
		label(Rect2(x+2,864-lift,80,22),ROOM_NAMES[i],17,fore,BOLD,HORIZONTAL_ALIGNMENT_CENTER)

	for control in content.get_children():
		if control is Button: enable_home_focus(control)
	refresh_home_feedback()

func clear_home_feedback()->void:
	home_instruction=""
	home_result=""
	home_reaction=""
	home_view={}

func refresh_home_feedback()->void:
	if screen!="house" or not is_instance_valid(status_label) or not is_instance_valid(art) or not is_instance_valid(art.world): return
	var w=art.world
	var wash:bool=w.wash_ready()
	var instructed:bool=w.care_kind!="" or w.serve_kind!="" or w.drag=="prop" or w.ball_phase!="" or w.bath_jump_t>=0 or w.shake_t>=0 or w.perch_progress>.5 or w.pending_scene=="tub" or wash
	if not instructed: home_instruction=""
	var instruction:=home_instruction
	if instructed and instruction.is_empty():
		if wash: instruction="Espuma completa! Toque em Enxaguar."
		elif w.bath_jump_t>=0: instruction="Entrando na banheira…" if w.bath_jump_entering else "Saindo da banheira…"
		elif w.shake_t>=0: instruction="Sacudindo as gotinhas do pelo…"
		elif w.pending_scene=="tub": instruction="Indo até a banheira…"
		elif w.perch_progress>.5 and w.care_kind=="": instruction="Esfregue o sabonete nos quatro lados; toque no chão para sair."
		elif w.care_kind in ["soap","stock_wash"]: instruction="Enxaguando a espuma…"
		elif w.serve_kind!="": instruction="O lanche está chegando."
		elif w.care_kind in ["fruit","banquet","stock_food"]: instruction="Seu Felidraco está comendo."
	if is_instance_valid(wash_button):
		var title:="Enxaguar" if wash else "Sabonete"
		if wash_button.text!=title: fit_icon_title(wash_button,title)
		wash_button.disabled=w.bath_jump_t>=0 or w.shake_t>=0 or w.care_kind!=""
	var view:=HomeFeedback.select(pet.save_error,instruction,HomeFeedback.live_text(home_result,home_result_until,elapsed),pet.care_warning(),first_visit_hint,"" if art.show_speech_bubble and art.t<art.speech_until else HomeFeedback.live_text(home_reaction,home_reaction_until,elapsed),Personality.text("sleep",pet.species) if pet.sleeping else HOME_HINTS[room])
	if view==home_view: return
	home_view=view
	warning_button.visible=view.action=="care"
	home_dismiss.visible=view.action=="dismiss"
	art.show_first_touch=home_dismiss.visible
	status_label.visible=view.action!="care"
	status_label.size.x=280 if home_dismiss.visible else 436
	status_label.text=view.text
	if warning_button.visible:
		warning_button.text=view.text+"  ›"
		warning_button.accessibility_name=view.text

var portal_overlay: Control = null
var portal_busy := false

func frame_room(room_art:Control,rect:Rect2)->void:
	# Amplia só a imagem: dentro da viewport o quarto continua com 440x400,
	# então física, toque e coordenadas não mudam.
	var frame:=SubViewportContainer.new()
	frame.position=rect.position
	frame.size=rect.size
	frame.stretch=true
	content.add_child(frame)
	var view:=SubViewport.new()
	view.size_2d_override=Vector2i(440,400)
	view.size_2d_override_stretch=true
	view.transparent_bg=true
	frame.add_child(view)
	content.remove_child(room_art)
	view.add_child(room_art)

func change_room(next_room:int)->void:
	if screen=="house" and next_room!=room: first_visit_hint=false
	if next_room==4 and pet.sleeping:
		open_arcade();return
	if next_room==room or portal_busy or next_room<0 or next_room>4 or screen!="house": return
	if not is_instance_valid(art) or not is_instance_valid(art.world): return
	# A sleeping creature first gets up in its own room. Never copy a
	# resting pose into another environment.
	if pet.sleeping or art.world.rest_progress>.02:
		next_room_request=next_room;room_request_age=0;room_request_phase="wake"
		if pet.sleeping: toggle_sleep()
		feedback("Espere "+pet.pet_name+" se levantar...",false)
		return
	var w=art.world
	if room==2 and (w.perch_progress>.02 or w.bath_busy()):
		next_room_request=next_room;room_request_phase="bath";room_request_age=0
		if w.care_kind=="":w.walk_to(w.bath_approach(),false)
		feedback("Espere "+pet.pet_name+" sair da banheira e se secar.",false)
		return
	if DisplayServer.get_name()=="headless":
		do_room_transition(next_room)
		return
	begin_room_exit(next_room)

func begin_room_exit(next_room:int)->void:
	if not is_instance_valid(art) or not is_instance_valid(art.world): return
	next_room_request=next_room;room_request_phase="walk";room_request_age=0
	art.reset_touch()
	var w=art.world
	w.target_depth=0
	w.departing=true
	w.walk_to(440.0 if next_room>room else 0.0,false)
	feedback(pet.pet_name+" está indo para "+ROOM_NAMES[next_room].to_lower()+".",false)

func update_room_request(delta:float)->void:
	if next_room_request<0: return
	if not app_active: return
	if screen!="house" or not is_instance_valid(art) or not is_instance_valid(art.world):
		next_room_request=-1;room_request_phase="";return
	room_request_age+=delta
	var w=art.world
	var dest:=next_room_request
	if room_request_phase=="wake":
		if not pet.sleeping and w.rest_progress<=.02 and (not w.expression_active() or room_request_age>2.0):
			if DisplayServer.get_name()=="headless": do_room_transition(dest)
			else: begin_room_exit(dest)
	elif room_request_phase=="bath":
		if w.care_kind!="":return
		if w.bath_jump_t>=0 or w.shake_t>=0:return
		if w.perch_progress>.02:
			w.walk_to(w.bath_approach(),false);return
		if DisplayServer.get_name()=="headless":do_room_transition(dest)
		else:begin_room_exit(dest)
	elif room_request_phase=="walk":
		if w.bath_busy():return
		if not pet.sleeping and not w.is_airborne() and w.perch_progress<=.02 and (absf(w.actor.position.x-w.target_x)<9 or room_request_age>2.0):
			do_room_transition(dest)

func do_room_transition(next_room:int)->void:
	var previous_room:=room
	next_room_request=-1;room_request_phase="";room_request_age=0
	status=""
	if is_instance_valid(art) and is_instance_valid(art.world):
		room_scene_cache[room]=art.world.scene_state.duplicate(true)
		art.world.suspend_interaction()
	if is_instance_valid(meal_player): meal_player.stop()
	stop_timed_voice()
	if DisplayServer.get_name()=="headless" or not is_instance_valid(art):
		room=next_room;redraw();return
	room=next_room
	redraw()
	if is_instance_valid(art) and is_instance_valid(art.world):
		var w=art.world
		var entry_x:float=w.room_margin if next_room>previous_room else 440.0-w.room_margin
		w.actor.position.x=entry_x
		w.facing=1.0 if next_room>previous_room else -1.0
		w.visual_facing=w.facing;w.turn_to=w.facing;w.turn_from=w.facing
		w.walk_to(220.0,false)

func on_room_action(kind:String)->void:
	if screen!="house" or not app_active or not is_instance_valid(art.world): return
	first_visit_hint=false
	if kind=="annoyed":
		express("angry",art.world.irritation_duration,"angry")
		play_game_foley("annoyed",-2)
		feedback("Chega de cutucar! "+pet.pet_name+" ficou irritado.",false)
		return
	if kind=="bed":
		if not pet.sleeping: toggle_sleep()
		return
	if kind.begins_with("plot_"):
		garden_focus=int(kind.trim_prefix("plot_"))
		call_deferred("open_garden")
		return
	if kind=="arcade":
		call_deferred("open_arcade")
		return
	var messages:Dictionary={"lamp":"Luminária ajustada.","window":"Uma brisa passa pela janela.","cauldron":"A poção borbulha e solta vapor.","hearth":"O fogo encantado mudou.","pantry":"A dispensa se abre…","tub":"Splash! Hora do banho.","mirror":"O Felidraco observa o próprio reflexo.","faucet":"A torneira encantada mudou.","flowers":"O Felidraco mexeu nas flores!","fountain":"A fonte responde com ondas de água.","arch":"O Felidraco observa a trilha.","toys":"Escolha um brinquedo na estante."}
	if kind=="pantry": food_menu_index=art.world.menu_index
	if kind=="tub":
		feedback("Hora de cuidar do pelo.",false);refresh_stats();return
	play_game_foley("pour" if kind in ["faucet","tub","fountain","cauldron"] else "object",-6)
	feedback(messages.get(kind,"O Felidraco descobriu algo novo!"),false)
	if kind in ["mirror","flowers","arch","fountain","cauldron"]:
		art.world.begin_expression("sniff" if kind=="flowers" else "scan")
	refresh_stats()

func on_body_sound(kind:String)->void:
	if screen!="house" or not app_active or not is_instance_valid(art) or not is_instance_valid(art.world): return
	var material:=RoomPhysics.material(room,art.world.actor.position.x,art.world.depth)
	var volume:=lerpf(-23.0,-12.0,float(material.sound)) if kind=="step" else lerpf(-15.0,-5.0,float(material.sound))
	play_game_foley("footstep" if kind=="step" else "landing",volume)

func local_day_phase() -> String:
	var h:int=Time.get_time_dict_from_system().hour
	if h>=19 or h<5: return "night"
	if h>=17: return "sunset"
	return "day"

func open_clinic(return_to:String="house") -> void:
	pet.advance(now())
	if show_loss(): return
	if not pet.born: return
	clinic_back_room=room
	clinic_return=return_to
	screen="clinic"
	redraw()

func clinic_room(which:int) -> void:
	room=which
	home()

func draw_clinic() -> void:
	brand("FICHA DE CUIDADOS")
	var current:String=pet.diagnosis()
	var d:Dictionary=Catalog.DIAGNOSES[current]
	var accent:=TEAL if current=="healthy" else Color("#f3a8a0")
	var icon=make_art(Rect2(35,155,112,115),pet.species,"pet_icon")
	icon.stage=pet.growth_stage()
	label(Rect2(168,154,268,39),pet.pet_name,27,CREAM,DISPLAY_FONT)
	label(Rect2(168,198,268,28),Pet.SPECIES[pet.species].element+"  •  "+str(pet.profile().trait),16,Color(Pet.SPECIES[pet.species].color),BOLD)
	label(Rect2(168,232,268,25),pet.stage(),15,MUTED)
	panel(Rect2(28,285,424,128),PANEL,19,accent)
	label(Rect2(42,294,396,34),d.name,24,accent,BOLD)
	label(Rect2(42,330,396,27),d.advice,15,CREAM,BOLD)
	panel(Rect2(42,371,300,12),PANEL_DARK,7)
	panel(Rect2(42,371,maxf(1,300*float(pet.needs[4])/100),12),accent,7)
	label(Rect2(351,360,86,32),"%d%%" % roundi(pet.needs[4]),18,accent,BOLD,HORIZONTAL_ALIGNMENT_RIGHT)
	panel(Rect2(28,428,424,118),PANEL,19)
	label(Rect2(42,439,396,32),pet.bond_name(),22,CREAM,BOLD)
	label(Rect2(42,475,298,25),"Vínculo de confiança",15,MUTED)
	panel(Rect2(42,513,300,9),PANEL_DARK,6)
	panel(Rect2(42,513,maxf(1,300*pet.bond/100),9),Color("#e6a9c3"),6)
	label(Rect2(351,501,86,32),"%d%%" % floori(pet.bond),17,Color("#e6a9c3"),BOLD,HORIZONTAL_ALIGNMENT_RIGHT)
	label(Rect2(29,561,422,28),"CUIDADOS RECOMENDADOS",14,GOLD,BOLD)
	var recommend:String=d.item
	if not recommend.is_empty():
		var supply:=Catalog.item(recommend)
		var i=SupplyIcon.new()
		i.item=supply
		i.position=Vector2(38,593)
		i.size=Vector2(54,54)
		content.add_child(i)
		label(Rect2(102,596,338,30),supply.name,18,CREAM,BOLD)
		label(Rect2(102,625,338,23),"Estoque: %d • %s" % [pet.quantity(recommend),Catalog.effect_text(supply)],13,MUTED)
	else:
		label(Rect2(35,597,410,42),"Tudo bem! Continue a rotina de cuidados.",16,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	icon_button(Rect2(28,669,205,57),"Alimentar","food",func(): clinic_room(1),STAT_COLORS[0],BG,18)
	icon_button(Rect2(246,669,206,57),"Banho","bath",func(): clinic_room(2),STAT_COLORS[1],BG,18)
	icon_button(Rect2(28,737,205,57),"Descansar","bed",func(): clinic_room(0),STAT_COLORS[2],BG,18)
	icon_button(Rect2(246,737,206,57),"Farmácia","clinic",func(): open_market("care","clinic"),GOLD,BG,18)
	button(Rect2(28,813,424,45),"Voltar",clinic_back,PANEL,CREAM,16)

func clinic_back() -> void:
	if clinic_return=="routine" and pet.born:
		screen="routine"
		redraw()
	else: clinic_room(clinic_back_room)

func open_routine() -> void:
	pet.advance(now())
	if show_loss() or not pet.born: return
	routine_back_room=room
	routine_notice=""
	routine_notice_until=0
	screen="routine"
	redraw()

func routine_back() -> void:
	room=routine_back_room
	home()

func routine_action(stat:int) -> void:
	if screen!="routine" or not app_active or stat<0 or stat>=6: return
	if show_loss() or not pet.born: return
	pet.advance(now())
	if show_loss(): return
	if stat==2:
		toggle_sleep()
	elif pet.sleeping:
		feedback("Acorde seu Felidraco antes de cuidar dele.",false)
	elif stat==1:
		room=2;screen="house";redraw();wash_action();return
	elif stat==3:
		if elapsed<cuddle_ready: return
		# Same 4s cooldown and care gain as petting in the rooms.
		cuddle()
		routine_notice=Personality.text("bond",pet.species) if pet.bond>=80 else Guide.FAVORITE_GREETING[pet.species]
		routine_notice_until=elapsed+4.0
	else:
		basic_care(stat)
	refresh_routine()

func draw_routine() -> void:
	label(Rect2(28,29,424,42),"Rotina do Felidraco",31,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(28,73,424,24),"CUIDADOS POR TOQUE",13,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var accent:=Color(Pet.SPECIES[pet.species].color)
	panel(Rect2(28,108,424,147),PANEL,19,accent,true)
	panel(Rect2(36,118,135,127),PANEL_DARK,15)
	art=make_art(Rect2(39,119,130,124),pet.species,"care_portrait")
	label(Rect2(182,118,256,32),pet.pet_name,25,CREAM,DISPLAY_FONT)
	routine_stage=label(Rect2(182,152,256,22),"",13,accent,BOLD)
	routine_mood=label(Rect2(182,176,256,27),"",19,TEAL,BOLD)
	routine_hint=world_wrap(Rect2(182,207,255,38),"",13,CREAM,BOLD)
	label(Rect2(30,260,278,24),"Necessidades",16,GOLD,BOLD)
	routine_wallet=label(Rect2(305,260,146,24),"",14,GOLD,BOLD,HORIZONTAL_ALIGNMENT_RIGHT)
	for i in range(6):
		var y:=291+i*73
		var col:Color=STAT_COLORS[i]
		routine_cards.append(panel(Rect2(28,y,424,66),PANEL_DARK,13,Color("#426069")))
		menu_icon(Rect2(36,y+11,38,38),STAT_ICONS[i])
		label(Rect2(79,y+4,119,26),Pet.STAT_NAMES[i],17,CREAM,BOLD)
		routine_values.append(label(Rect2(197,y+4,70,26),"",16,col,BOLD,HORIZONTAL_ALIGNMENT_RIGHT))
		panel(Rect2(79,y+36,188,9),PANEL,5)
		routine_bars.append(panel(Rect2(79,y+36,188,9),col,5))
		routine_buttons.append(button(Rect2(287,y+8,151,49),"",func(): routine_action(i),col,BG,15,12))
	status_label=world_wrap(Rect2(30,737,420,43),"",14,TEAL,BOLD)
	status_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	icon_button(Rect2(28,792,206,55),"Ficha de saúde","clinic",func(): open_clinic("routine"),PANEL,CREAM,17)
	button(Rect2(244,792,208,55),"Voltar ao lar",routine_back,TEAL,BG,17)
	footer("Mesmos custos e ganhos dos cuidados no lar.")
	refresh_routine()

func refresh_routine() -> void:
	if screen!="routine" or not pet.born or routine_buttons.size()!=6: return
	var priority:int=pet.care_priority()
	var sleeping:bool=pet.sleeping
	var titles:=["Fruta • 5 M" if pet.food_cost()>0 else "Ração grátis","Dar banho","Acordar" if sleeping else "Dormir","Dar carinho","Poção • 8 M" if pet.potion_cost()>0 else "Poção grátis","Cristal mágico"]
	for i in range(6):
		var amount:float=pet.needs[i]
		var severity:=Guide.severity(i,amount)
		var col:Color=Color("#ff958e") if severity==2 else STAT_COLORS[i]
		routine_values[i].text="%d%%" % roundi(amount)
		routine_values[i].add_theme_color_override("font_color",col)
		routine_bars[i].size.x=maxf(1,188*amount/100.0)
		routine_bars[i].get_theme_stylebox("panel").bg_color=col
		var card_style:StyleBoxFlat=routine_cards[i].get_theme_stylebox("panel")
		card_style.border_color=GOLD if i==priority else Color("#426069")
		card_style.set_border_width_all(2 if i==priority else 1)
		routine_buttons[i].text=titles[i]
		# No paid or inventory action wastes resources at a full need.
		var unavailable:=i!=2 and (sleeping or amount>=99.5)
		if i==3 and elapsed<cuddle_ready: unavailable=true
		if i==5 and not pet.can_play(): unavailable=true
		routine_buttons[i].disabled=unavailable
	art.stage=pet.growth_stage()
	art.growth_fraction=pet.growth_progress()
	art.sleeping=sleeping
	art.mood=display_mood()
	art.trust=pet.bond
	art.hunger=pet.needs[0]
	art.hygiene=pet.needs[1]
	art.energy=pet.needs[2]
	art.health=pet.needs[4]
	art.magic_power=pet.needs[5]
	art.cosmetic_style=pet.worn
	routine_stage.text="%s · %s" % [Pet.SPECIES[pet.species].element,pet.stage()]
	routine_mood.text=MOOD_LABELS.get(art.mood,"Contente")
	routine_mood.add_theme_color_override("font_color",Color("#ff958e") if priority>=0 else TEAL)
	routine_hint.text=Personality.stage_hint(pet.species,pet.growth_stage())
	routine_wallet.text="%d moedas" % pet.coins
	var guidance:String=pet.care_warning()
	if guidance.is_empty():
		if sleeping: guidance="Descansando e recuperando energia."
		elif pet.needs[3]<40: guidance="Que tal um carinho ou o jogo favorito?"
		elif pet.needs[5]<25 and pet.can_play(): guidance="O cristal pode renovar a magia."
		else: guidance="Ótimo! Seu Felidraco está bem cuidado."
	var message:String=routine_notice if elapsed<routine_notice_until else guidance
	if pet.save_error: message="Não foi possível salvar. Tente novamente."
	status_label.text=message

func open_market(group:String="food",return_to:String="house") -> void:
	pet.advance(now())
	if show_loss() or not pet.born: return
	market_group=group
	market_page=0
	market_bag=false
	market_return=return_to
	market_notice=""
	screen="market"
	redraw()

func market_entries() -> Array[Dictionary]:
	var entries:Array[Dictionary]=[]
	for d in Catalog.ITEMS:
		if d.group==market_group and (not market_bag or pet.quantity(d.key)>0): entries.append(d)
	return entries

func market_move(step:int) -> void:
	var pages:=maxi(1,ceili(float(market_entries().size())/5.0))
	market_page=clampi(market_page+step,0,pages-1)
	redraw()

func market_filter(group:String) -> void:
	market_group=group
	market_page=0
	market_notice=""
	redraw()

func market_buy(key:String) -> void:
	pet.advance(now())
	if show_loss(): return
	if pet.buy_item(key):
		play_game_foley("coin",-10)
		pet.save()
		market_notice="Comprado! "+str(Catalog.item(key).name)+" foi para a despensa."
		ping()
	else: market_notice="Não foi possível comprar. Confira moedas e estoque."
	redraw()

func market_use(key:String) -> void:
	pet.advance(now())
	if show_loss(): return
	var d:=Catalog.item(key)
	if pet.quantity(key)<=0 or d.is_empty(): return
	if pet.sleeping:
		market_notice="Acorde seu Felidraco antes de usar o item."
		redraw()
		return
	room=1 if d.group=="food" else 2
	screen="house"
	status=""
	redraw()
	stock_selected=key
	art.stock_key=key
	art.world.stock_food=key
	art.world.stock_liquid=d.form in ["bottle","bowl"]
	art.world.stock_form=d.form
	art.world.select_prop("stock_food" if d.group=="food" else "stock_wash" if d.form=="soap" else "stock_treatment")
	feedback("Esfregue o sabonete no Felidraco." if d.form=="soap" else "Arraste "+str(d.name)+" até a boca.",false)

func use_selected_stock() -> void:
	pet.advance(now())
	if show_loss(): return
	var key:=stock_selected
	var d:=Catalog.item(key)
	if d.is_empty(): return
	if d.form=="soap" and is_instance_valid(wash_button): fit_icon_title(wash_button,"Sabonete")
	var used:Dictionary=pet.use_item(key)
	if used.is_empty():
		feedback("Não foi necessário usar o item." if pet.quantity(key)>0 else "O estoque acabou.",false)
		return
	pet.save()
	var msg:="Usou "+str(used.name)+"!"
	if d.group=="food" and pet.learned_preference("food")==key: msg=pet.pet_name+" adorou o sabor que já conhece!"
	elif used.taste==1: msg=Personality.text("favorite",pet.species)
	elif used.taste==-1: msg=Personality.text("disliked",pet.species)
	elif used.targeted: msg=Personality.text("health",pet.species)
	if used.remaining==0 and is_instance_valid(art.world):
		stock_selected=""
		art.stock_key=""
		art.world.select_prop("fruit" if room==1 else "soap")
	refresh_stats()
	if used.taste==-1:
		feedback(msg,false)
		var played:bool=screen=="house" and is_instance_valid(art) and is_instance_valid(art.world) and art.world.begin_expression("taste_bad")
		express("angry",art.world.expression_duration if played else 1.8,"" if played else "taste_bad")
	else:
		feedback(msg,true,"food" if d.group=="food" else "bath" if d.form=="soap" else "health")

func market_back() -> void:
	if market_return=="clinic": screen="clinic"; redraw()
	else: home()

func draw_market() -> void:
	brand("EMPÓRIO ENCANTADO")
	label(Rect2(26,151,428,40),"Mercado e despensa",28,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(26,195,428,26),"%d moedas • Estoque compartilhado" % pet.coins,16,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,231,154,43),"Alimentos",func(): market_filter("food"),TEAL if market_group=="food" else PANEL,BG if market_group=="food" else CREAM,15,11)
	button(Rect2(188,231,137,43),"Cuidados",func(): market_filter("care"),TEAL if market_group=="care" else PANEL,BG if market_group=="care" else CREAM,15,11)
	button(Rect2(331,231,121,43),"Estoque" if not market_bag else "Ver tudo",func(): market_bag=not market_bag; market_page=0; redraw(),GOLD if market_bag else PANEL,BG if market_bag else CREAM,14,11)
	var items:=market_entries()
	var pages:=maxi(1,ceili(float(items.size())/5))
	market_page=clampi(market_page,0,pages-1)
	if items.is_empty():
		label(Rect2(28,383,424,40),"Nenhum item em estoque.",21,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(5):
		var idx:=market_page*5+i
		if idx>=items.size(): break
		var d:Dictionary=items[idx]
		var key:String=d.key
		var y:=288+i*94
		var col:=Color(d.color)
		panel(Rect2(28,y,424,87),PANEL,13,col.darkened(.38))
		var ii=SupplyIcon.new()
		ii.item=d
		ii.position=Vector2(36,y+8)
		ii.size=Vector2(58,68)
		content.add_child(ii)
		label(Rect2(100,y+5,228,25),d.name,16,CREAM,BOLD)
		label(Rect2(100,y+29,228,23),Catalog.effect_text(d),12,MUTED,BOLD)
		var taste:=Catalog.taste(d,pet.species)
		var note:String="Em estoque: %d" % pet.quantity(key)
		if taste==1: note+=" • Favorito"
		elif taste==-1: note+=" • Não gosta"
		label(Rect2(100,y+53,228,22),note,12,col,BOLD)
		var buy:=button(Rect2(331,y+3,112,39),"+1 • %d M" % d.price,func(): market_buy(key),GOLD,BG,13,9)
		buy.disabled=pet.coins<int(d.price) or pet.quantity(key)>=99
		var use:=button(Rect2(331,y+45,112,39),"Usar",func(): market_use(key),TEAL,BG,15,9)
		use.disabled=pet.quantity(key)<=0
	button(Rect2(28,758,112,42),"Anterior",func(): market_move(-1),PANEL,CREAM,14,10).disabled=market_page==0
	label(Rect2(146,762,188,36),"%d / %d" % [market_page+1,pages],14,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(340,758,112,42),"Próxima",func(): market_move(1),PANEL,CREAM,14,10).disabled=market_page+1>=pages
	label(Rect2(28,804,424,24),market_notice if not market_notice.is_empty() else "Compre agora e use quando precisar.",12,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,830,424,42),"Voltar",market_back,PANEL,CREAM,16)

func go_to_care() -> void:
	pet.advance(now())
	if show_loss() or not pet.born: return
	if pet.sleeping:
		open_routine()
		return
	if pet.care_priority()==4 and pet.needs[4]>25:
		open_clinic()
		return
	room=pet.care_room()
	status=""
	redraw()

func authorize_care(kind:String)->String:
	if kind in ["fruit","banquet","stock_food"]:
		var reason:String=pet.food_refusal()
		if not reason.is_empty(): return reason
	if kind in ["ball","feather","magic"]:
		var reason:String=pet.play_refusal()
		if not reason.is_empty(): return reason
	if kind=="banquet" and pet.coins<12: return "coins"
	if kind=="fruit" and pet.coins<pet.food_cost(): return "coins"
	if kind=="potion" and pet.coins<pet.potion_cost(): return "coins"
	if kind in ["soap","stock_wash"] and pet.needs[1]>=99.5: return "clean"
	if kind=="magic" and pet.needs[5]>=99.5: return "charged"
	if kind=="potion" and pet.needs[4]>=99.5: return "healthy"
	if kind in ["stock_food","stock_treatment","stock_wash"] and pet.quantity(stock_selected)<=0: return "stock"
	return ""

func refusal_phrase(reason:String)->String:
	match reason:
		"full": return ["Buf! Barriguinha cheia.","Já estou satisfeito!","Chega, minha barriga está cheia.","Não cabe mais nada!","Nhão... guarde para depois.","Agora não. Estou satisfeito."][pet.species]
		"sick": return "Não estou bem... preciso de cuidados."
		"tired": return "Estou cansado... vamos descansar?"
		"hungry": return "Estou com fome. Primeiro, comida?"
		"sleep": return "Shhh... deixe seu Felidraco dormir."
		"coins": return "Moedas insuficientes."
		"stock": return "Esse item acabou."
		"clean": return "Estou limpinho! Vamos brincar?"
		"charged": return "A magia já está cheia!"
		"healthy": return "Estou bem! Guarde a poção para quando precisar."
		_: return "Agora não."

func on_care_refusal(reason:String)->void:
	first_visit_hint=false
	home_instruction=""
	feedback(refusal_phrase(reason),false)
	# The refusal clock owns the vocal cue. Never play a generic voice before
	# the Felidraco looks away or sinks its head.
	if reason in ["full","sick","tired","hungry"]: voice_next=elapsed+4

func on_meal_sound(kind:String,food:String)->void:
	if not app_active or not pet.sound or DisplayServer.get_name()=="headless" or not is_instance_valid(meal_player): return
	meal_variant=(meal_variant+1)%4
	meal_player.stream=MealSound.sound(kind,food,meal_variant)
	meal_player.volume_db=-1.5
	meal_player.pitch_scale=1.0
	if kind=="scrub": meal_player.volume_db=-7.0
	if kind=="rinse": meal_player.volume_db=-7.0
	if kind=="splash":
		play_game_foley("splash",-8.0)
		return
	if kind=="shake":
		play_game_foley("shake",-8.0)
		return
	meal_player.play()

func on_ball_surface_contact(power:float,where:String)->void:
	if not app_active or not pet.sound or screen!="house":return
	play_game_foley("bump" if where=="wall" else "landing",lerpf(-28.0,-13.0,power))

func on_ball_impact(power:float)->void:
	# Reuse the care Foley bus; a ball pass and a meal cannot overlap.
	if not app_active or not pet.sound or DisplayServer.get_name()=="headless" or not is_instance_valid(meal_player): return
	ball_variant=(ball_variant+1)%4
	meal_player.volume_db=-1.5
	meal_player.pitch_scale=1.0
	meal_player.stream=BallPlay.impact_sound(power,ball_variant)
	meal_player.play()

func wash_action()->void:
	first_visit_hint=false
	if not is_instance_valid(art) or not is_instance_valid(art.world): return
	var w=art.world
	if w.bath_jump_t>=0 or w.shake_t>=0 or w.care_kind!="":return
	if w.wash_ready(): w.begin_manual_rinse();return
	if w.prop_kind not in ["soap","stock_wash"]: w.select_prop("soap")
	if not authorize_care(w.prop_kind).is_empty(): w.reject(authorize_care(w.prop_kind));return
	if w.room==2 and w.scrub<=0.0 and w.perch_progress<=.02 and w.pending_scene!="tub":
		w.request_room_object("tub")
		feedback("Vamos até a borda da banheira.",false)
	else: feedback("Esfregue o sabonete nos quatro lados do corpo.",false)

func choose_object(kind: String) -> void:
	first_visit_hint=false
	if not is_instance_valid(art) or not is_instance_valid(art.world): return
	if pet.sleeping:
		feedback("Acorde seu Felidraco antes de cuidar dele.",false)
		return
	if kind=="soap": wash_action();return
	if art.world.care_kind==kind and kind!="": return
	stock_selected=""
	art.stock_key=""
	# Tapping performs the action animated; dragging by hand also works.
	refresh_stats()
	if not art.world.start_care(kind): return
	match kind:
		"soap": feedback("Hora do banho! Espuma pra todo lado.",false)
		"ball": feedback("Arraste e solte. Seu Felidraco devolve a bola!",false)
		"feather": feedback("Cócegas!",false)
		"magic": feedback("O cristal desperta a magia.",false)
		_: feedback("Hora de comer..." if kind!="potion" else "Um golinho de poção...",false)

func on_exertion(distance: float) -> void:
	if not pet.born or pet.sleeping: return
	var amount:=clampf(distance/150.0,0.25,2)
	pet.needs[2]=maxf(0,float(pet.needs[2])-amount*.65)
	pet.needs[0]=maxf(0,float(pet.needs[0])-amount*.3)
	if room==3: pet.needs[1]=maxf(0,float(pet.needs[1])-amount*.6)
	refresh_stats()

func on_world_spontaneous(kind:String)->void:
	if screen!="house" or not app_active or not pet.born or not Personality.can_idle(pet.needs,pet.sleeping,pet.diagnosis()): return
	if next_room_request>=0 or portal_busy or first_visit_hint: return
	var profile:Dictionary=Personality.profile(pet.species)
	var signature:bool=kind==str(profile.motion)
	var text:String=str(profile.idle) if signature else Personality.text(kind,pet.species)
	if kind=="sniff" and is_instance_valid(art) and is_instance_valid(art.world) and art.world.prop_kind in ["fruit","banquet","stock_food"] and pet.learned_preference("food")==art.world.meal_food:
		text=pet.pet_name+" reconheceu seu sabor preferido!"
	if text.is_empty(): return
	# Small spontaneous behaviors never change care or rewards. Expressions
	# own their sound timing, avoiding a second voice over the same action.
	if attention_elapsed>4 and elapsed>=voice_next:
		home_reaction=text
		home_reaction_until=elapsed+4.8
		refresh_home_feedback()
		if signature or kind in ["sniff","scan","wonder"]: vocalize("curious")
		if kind=="greet": play_game_foley("plaza_greet",-9)
		voice_next=elapsed+maxf(18,Personality.attention_seconds(pet.species,pet.growth_stage(),pet.bond)*.7)

func on_world_interaction(kind: String) -> void:
	if not app_active or not pet.born: return
	if kind!="settled": first_visit_hint=false
	attention_elapsed=0
	match kind:
		"stock_food","stock_treatment","stock_wash": use_selected_stock()
		"fruit":
			food_menu_index=art.world.menu_index
			basic_care(0,art.world.meal_food)
		"banquet": care(0,55,12,Personality.text("favorite",pet.species),art.world.meal_food)
		"bath":
			if is_instance_valid(wash_button): fit_icon_title(wash_button,"Sabonete")
			basic_care(1)
		"potion": basic_care(4)
		"magic": basic_care(5)
		"cuddle": cuddle()
		"tickle": tickle()
		"stubborn":
			feedback(Personality.text("stubborn",pet.species),false)
			# The world keeps the requested destination and plays a quiet huff
			# during its existing hesitation. It resumes walking on its own.
			express("angry",maxf(1.0,art.world.stubborn_duration),"")
		"wake": toggle_sleep()
		"settled": feedback(Personality.text("sleep",pet.species),false); vocalize("sleep"); voice_next=elapsed+22
		"bath_hop":play_game_foley("wing",-13)
		"jump":
			play_game_foley("wing",-8)
			vocalize("jump")
			pet.needs[2]=maxf(0,float(pet.needs[2])-1.2)
			pet.needs[0]=maxf(0,float(pet.needs[0])-.4)
			refresh_stats()
		"ball_hit":
			if not pet.can_play(): return
			pet.care(3,5,0,3)
			learn_contact("ball")
			pet.needs[2]=maxf(0,float(pet.needs[2])-1.4)
			pet.needs[0]=maxf(0,float(pet.needs[0])-.6)
			pet.needs[1]=maxf(0,float(pet.needs[1])-(2.2 if room==3 else .8))
			pet.save()
			refresh_stats()
			feedback(Personality.text("ball",pet.species),false)

func refresh_stats() -> void:
	if screen=="routine":
		refresh_routine()
		return
	if screen=="trail":
		refresh_trail()
		return
	if screen!="house" or not pet.born: return
	if room==3 and is_instance_valid(art):
		art.garden_plots=pet.garden_plots.duplicate(true)
		art.garden_stamp=now()
	for i in range(bars.size()):
		if is_instance_valid(bars[i]):
			var target_w:=METER_W*float(pet.needs[i])/100.0
			if not reduce_motion and absf(bars[i].size.x-target_w)>0.5 and DisplayServer.get_name()!="headless":
				var previous_tween=bars[i].get_meta("meter_tween") if bars[i].has_meta("meter_tween") else null
				if previous_tween is Tween and previous_tween.is_valid(): previous_tween.kill()
				var tw:=create_tween()
				bars[i].set_meta("meter_tween",tw)
				tw.bind_node(bars[i]).tween_property(bars[i],"size:x",target_w,0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			else:
				bars[i].size.x=target_w
			values[i].text="%d%%" % roundi(pet.needs[i])
			var hit:=values[i].get_meta("need_hit",null) as Button
			if is_instance_valid(hit):
				hit.accessibility_name=Pet.STAT_NAMES[i]+": "+values[i].text
			var col:Color=Color("#ff958e") if Guide.severity(i,pet.needs[i])==2 else STAT_COLORS[i]
			values[i].add_theme_color_override("font_color",col)
			bars[i].get_theme_stylebox("panel").bg_color=col
			if i<need_alerts.size() and is_instance_valid(need_alerts[i]): need_alerts[i].visible=Guide.severity(i,pet.needs[i])==2
	if is_instance_valid(journey_button): journey_button.text="Prêmio!" if pet.chapter_ready() else "Jornada"
	if is_instance_valid(coin_label): coin_label.text=str(pet.coins)
	if is_instance_valid(level_label): level_label.text="Nível %d" % pet.level()
	if is_instance_valid(growth_label): growth_label.text=growth_hint()
	if is_instance_valid(xp_fill):
		var xp_w:=maxf(1,XP_W*pet.growth_progress())
		if not reduce_motion and absf(xp_fill.size.x-xp_w)>0.5 and DisplayServer.get_name()!="headless":
			var tw:=create_tween()
			tw.tween_property(xp_fill,"size:x",xp_w,0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		else:
			xp_fill.size.x=xp_w
	if is_instance_valid(stage_label): stage_label.text="%s · %s" % [Pet.SPECIES[pet.species].element,pet.stage()]
	if is_instance_valid(art):
		art.sleeping=pet.sleeping
		art.sad=pet.current_mood(attention_elapsed)=="cry"
		art.mood=display_mood()
		art.trust=pet.bond
		art.stage=pet.growth_stage()
		art.growth_fraction=pet.growth_progress()
		art.cosmetic_style=pet.worn
		art.room_decor=pet.room_decor
		art.day_phase=local_day_phase()
		art.hunger=pet.needs[0]
		art.hygiene=pet.needs[1]
		art.energy=pet.needs[2]
		art.health=pet.needs[4]
		art.magic_power=pet.needs[5]
		if is_instance_valid(art.world):
			art.world.age_scale=art.growth_scale()
			art.world.learned_habits=Habits.tendencies(pet.habits)
			art.world.configure_life(pet.growth_stage(),pet.bond,Personality.can_idle(pet.needs,pet.sleeping,pet.diagnosis()))
			art.sync_movement_metrics()
			art.world.energy=pet.needs[2]
			art.world.unwell=pet.needs[4]<60 or pet.diagnosis()!="healthy" or pet.needs[0]<18
			art.world.configure_appetite(pet.food_refusal(),pet.play_refusal())
			sync_emotion_context(art.mood)
			art.world.speed_scale=pet.movement_factor()
			art.world.set_sleeping(pet.sleeping)
	if is_instance_valid(mood_label) and is_instance_valid(art):
		mood_label.text=MOOD_LABELS.get(art.mood,"Contente")
		mood_label.add_theme_color_override("font_color",Color("#ff9595") if pet.needs[4]<60 else TEAL)
	if is_instance_valid(fruit_button):
		var names:=["Maçã","Baga azul","Pera","Pêssego","Amora","Pimenta","Favo"]
		fit_icon_title(fruit_button,"%s • 5 M"%names[food_menu_index%names.size()] if pet.food_cost()>0 else "Fruta grátis")
	if is_instance_valid(potion_button): fit_icon_title(potion_button,"Poção • 8 M" if pet.potion_cost()>0 else "Poção grátis")
	if is_instance_valid(sleep_button): fit_icon_title(sleep_button,"Acordar" if pet.sleeping else "Dormir")
	refresh_home_feedback()

func sync_emotion_context(mood:String)->void:
	if screen!="house" or not is_instance_valid(art) or not is_instance_valid(art.world): return
	var actual:String=pet.current_mood(attention_elapsed)
	var context:String=mood if mood=="attention" and actual=="happy" else actual
	var kind:=Emotion.request(context,pet.needs)
	art.world.configure_request(kind,Emotion.intensity(kind,pet.needs,pet.bond))

func stop_timed_voice()->void:
	if not timed_voice: return
	timed_voice=false
	if is_instance_valid(voice_player): voice_player.stop()

func on_expression_sound(kind:String)->void:
	if not app_active or screen!="house" or kind.is_empty(): return
	# Continuous caresses and their release share a short voice cooldown.
	# A genuine yawn or after-meal sigh is not swallowed by an unrelated call.
	var comfort:=kind in ["cuddle","purr"] and expression_voice_kind in ["cuddle","purr"]
	if comfort and elapsed-expression_voice_at<2.1: return
	expression_voice_at=elapsed
	expression_voice_kind=kind
	vocalize(kind)
	timed_voice=true
	voice_next=maxf(voice_next,elapsed+3.0)

func feedback(message: String, celebrate := true, effect: String="magic") -> void:
	status=message
	if screen=="routine":
		routine_notice=message
		routine_notice_until=elapsed+4.0
		refresh_routine()
	if screen=="house":
		home_result=message
		home_result_until=elapsed+3.0
		refresh_home_feedback()
	elif is_instance_valid(status_label): status_label.text=message
	var performed:=false
	if is_instance_valid(art) and celebrate:
		if screen=="house" and is_instance_valid(art.world):
			var clip:String={"food":"satisfied","cuddle":"pet","tickle":"giggle","bath":"clean","health":"relief","magic":"wonder","play":"cheer"}.get(effect,"")
			if not clip.is_empty(): performed=art.world.begin_expression(clip)
		if performed:
			# Use the physical facial expression instead of a second generic
			# body bounce/floating particle celebration over the same face.
			art.react(effect,message,art.world.expression_duration)
		else: art.react(effect,message)
	if celebrate:
		attention_elapsed=0
		var voice_kind: String = {"food":"happy","cuddle":"purr" if pet.bond>=50 else "cuddle","play":"laugh","bath":"bath","health":"relief","magic":"magic","tickle":"laugh"}.get(effect,"happy")
		express("laugh" if effect in ["play","tickle"] else "cuddle" if effect=="cuddle" else "happy",art.world.expression_duration if performed else 2.0,"" if performed else voice_kind)

func basic_care(stat:int,food_key:String="valley_fruit") -> void:
	match stat:
		0: care(0,22 if pet.food_cost()>0 else 16,pet.food_cost(),Personality.text("eat",pet.species) if pet.food_cost()>0 else "Ração básica gratuita.",food_key)
		1: care(1,100,0,Personality.text("bath",pet.species))
		4: care(4,25 if pet.potion_cost()>0 else 18,pet.potion_cost(),Personality.text("health",pet.species) if pet.potion_cost()>0 else "Poção de emergência gratuita.")
		5: care(5,24,0,Personality.text("magic",pet.species))

func care(stat: int, amount: float, cost: int, message: String,food_key:String="valley_fruit") -> void:
	pet.advance(now())
	if show_loss(): return
	if pet.sleeping and stat!=2:
		feedback("Acorde seu Felidraco antes de cuidar dele.",false)
		return
	if stat==5 and not pet.can_play():
		feedback("Cuide da comida, saúde e energia antes da magia.",false)
		return
	if pet.coins<cost:
		feedback("Jogue para conseguir mais moedas.",false)
		return
	if pet.care(stat,amount,cost,12,food_key):
		if stat==0 and pet.learned_preference("food")==food_key:
			message=pet.pet_name+" adorou o sabor que já conhece!"
		if stat==5: learn_contact("magic")
		if stat==3 or stat==5: pet.needs[2]=maxf(0.0,pet.needs[2]-4)
		pet.save()
		refresh_stats()
		feedback(message,true,CARE_EFFECTS[stat])
	else: feedback("Essa necessidade está completa.",false)

func pet_says(message:String,force:=false)->void:
	if screen!="house" or not is_instance_valid(art) or message.is_empty():return
	if not force and (elapsed<speech_next or (speech_last==message and elapsed<speech_next+25)):return
	art.say(message,4.8)
	home_reaction=message
	home_reaction_until=elapsed+4.8
	refresh_home_feedback()
	speech_next=elapsed+18.0
	speech_last=message

func vocalize(kind: String, spec:=-1, stage:=-1) -> void:
	timed_voice=false
	if screen=="echo" and is_instance_valid(echo_session) and echo_session.state in ["opening","recording","playing"]: return
	if not app_active or not pet.sound or DisplayServer.get_name()=="headless" or not is_instance_valid(voice_player): return
	voice_player.pitch_scale=1.0
	voice_player.volume_db=-8.0 if kind in ["sleep","purr","cuddle"] else -2.5
	voice_variant=(voice_variant+1)%3
	var voice_spec:int=pet.species if spec<0 else spec
	var voice_stage:int=pet.growth_stage() if stage<0 else stage
	var sample:=Voice.creature_sample(kind,voice_spec,voice_stage,voice_variant)
	voice_player.stream=sample if sample!=null else Voice.voice(kind,voice_spec,voice_stage,voice_variant)
	voice_player.play()

func express(mood: String,duration:float,sound_kind:String) -> void:
	emotion_override=mood
	emotion_until=elapsed+duration
	if not sound_kind.is_empty(): vocalize(sound_kind)
	voice_next=elapsed+3
	refresh_stats()

func display_mood()->String:
	var actual:String=pet.current_mood(attention_elapsed)
	# A celebration cannot hide an urgent need, sickness or sleep.
	if pet.sleeping or pet.needs[4]<60 or pet.needs[0]<18 or pet.needs[1]<15 or pet.needs[2]<30 or pet.diagnosis()!="healthy": return actual
	if screen=="house" and is_instance_valid(art) and is_instance_valid(art.world):
		var phase:String=art.world.balance.state
		if phase!="idle": return "balance_angry" if phase=="angry" else phase
		if art.world.irritation_left>0: return "angry"
	return emotion_override if elapsed<emotion_until and emotion_override!="" else actual

func mood_phrase(mood:String)->String:
	var request:=mood
	if mood=="angry" or mood=="cry":
		if pet.needs[0]<36: request="food"
		elif pet.needs[1]<27: request="dirty"
	if mood=="attention" and pet.growth_stage()==4: request="adult_attention"
	return Personality.text(request,pet.species)

func update_mood() -> void:
	var next:=display_mood()
	var attention:float=Personality.attention_seconds(pet.species,pet.growth_stage(),pet.bond)
	if next=="happy" and attention_elapsed>attention*1.7 and pet.needs[3]<95 and elapsed>=voice_next and Personality.can_idle(pet.needs,pet.sleeping,pet.diagnosis()):
		next="attention"
		emotion_override=next
		emotion_until=elapsed+1.8
	if is_instance_valid(art): art.mood=next
	if is_instance_valid(mood_label): mood_label.text=MOOD_LABELS.get(next,"Contente")
	var changed:=next!=mood_current
	mood_current=next
	if changed and next in ["sick","tired","cry","angry"]: voice_next=minf(voice_next,elapsed+1.0)
	sync_emotion_context(next)
	if not is_instance_valid(art) or not is_instance_valid(art.world): return
	var world=art.world
	if world.expression_active() or world.care_kind!="" or world.refusal_left>0 or world.balance.holds_body() or world.stubborn_hold>0: return
	if elapsed<voice_next: return
	if next in ["tired","angry","cry","attention","sick"]:
		if not world.begin_request(): return
		if next=="attention" and emotion_override=="attention": emotion_until=maxf(emotion_until,elapsed+world.expression_duration+.1)
		var message:=mood_phrase(next)
		var phrase:String={"tired":"Tô tão cansado… hora de ir pra caminha!","angry":"Ei, pega leve comigo!","cry":"Eu tô com fome, me alimenta?" if pet.needs[0]<36 else "Quero um pouquinho de carinho!","attention":"Vamos brincar juntos?","sick":"Não tô me sentindo muito bem."}.get(next,message)
		if pet.needs[0]<36:phrase="Eu tô com fome, me alimenta?"
		elif pet.needs[1]<27:phrase="Tô sujinho. Vamos tomar banho?"
		pet_says(phrase)
		voice_next=elapsed+maxf(14.0,attention*(.58 if changed else .95))
	elif next=="sleep" and is_instance_valid(art.world) and art.world.resting:
		vocalize("sleep")
		voice_next=elapsed+maxf(18,attention*.8)

func tickle() -> void:
	if not pet.can_play():
		if is_instance_valid(art) and is_instance_valid(art.world): art.world.reject(pet.play_refusal())
		return
	if elapsed<tickle_ready: return
	tickle_ready=elapsed+2.8
	pet.care(3,4,0,2)
	learn_contact("tickle")
	pet.needs[2]=maxf(0,float(pet.needs[2])-.4)
	pet.save()
	feedback(Personality.text("tickle",pet.species),true,"tickle")

func cuddle() -> void:
	if pet.sleeping:
		feedback("Shhh... deixe "+pet.pet_name+" descansar.",false)
		return
	attention_elapsed=0
	if elapsed<cuddle_ready: return
	cuddle_ready=elapsed+4
	var cared:bool=pet.care(3,3,0,1)
	var remembered:=learn_contact("cuddle")
	if cared or remembered: pet.save()
	refresh_stats()
	var phrase:String=Personality.text("bond",pet.species) if pet.bond>=80 else Personality.text("shy",pet.species) if pet.bond<20 and pet.species in [2,5] else Guide.FAVORITE_GREETING[pet.species]
	feedback(phrase,true,"cuddle")

func toggle_sleep() -> void:
	first_visit_hint=false
	pet.advance(now())
	if show_loss(): return
	pet.sleeping=not pet.sleeping
	if pet.sleeping and screen=="house" and room!=0:
		room=0;redraw()
	attention_elapsed=0
	emotion_until=0
	voice_next=elapsed+5
	status=Personality.text("sleep" if pet.sleeping else "wake",pet.species)
	pet.save()
	refresh_stats()
	var played:bool=false
	if not pet.sleeping and is_instance_valid(art):
		if screen=="house" and is_instance_valid(art.world): played=art.world.begin_expression("wake_up")
		art.react("wake",status,art.world.expression_duration if played else 0.0)
	if not pet.sleeping: play_game_foley("waking",-4)
	if not played: vocalize("tired" if pet.sleeping else "wake")
	feedback(status,false)
	ping()


func open_plaza()->void:
	pet.advance(now())
	if show_loss() or not pet.born: return
	var reason:String=pet.play_refusal()
	if not reason.is_empty():
		screen="house"
		room=0 if reason in ["sleep","tired"] else 1 if reason=="hungry" else pet.care_room()
		redraw()
		if is_instance_valid(art) and is_instance_valid(art.world): art.world.reject(reason)
		else: on_care_refusal(reason)
		return
	screen="plaza"
	redraw()

func leave_plaza()->void:
	pet.save()
	room=3;home()

func draw_plaza()->void:
	label(Rect2(24,20,325,44),"Praça dos Felidracos",25,GOLD,DISPLAY_FONT)
	button(Rect2(360,24,96,40),"Voltar",leave_plaza,PANEL,CREAM,15,10)
	var residents:=SocialPlaza.roster(pet)
	var local_count:=0
	for member in residents:
		if member.resident: local_count+=1
	label(Rect2(25,67,430,26),"%d da coleção  ·  %d visitantes locais" % [local_count,residents.size()-local_count],14,TEAL,BOLD)
	label(Rect2(25,94,430,25),"Toque no caminho, em um Felidraco ou nos objetos.",13,CREAM,BOLD)
	panel(Rect2(17,122,446,556),PANEL,10,Color("#b09a64"))
	plaza=SocialPlaza.new()
	plaza.members=residents
	plaza.position=Vector2(20,125);plaza.size=Vector2(440,550)
	plaza.interaction.connect(on_plaza_interaction)
	plaza.walked.connect(on_plaza_walk)
	content.add_child(plaza)
	panel(Rect2(20,688,440,80),PANEL_DARK,13,Color("#496960"))
	plaza_status=world_wrap(Rect2(34,694,412,46),"Toque na bola para trocar passes.",15,CREAM,BOLD)
	plaza_status.text_overrun_behavior=TextServer.OVERRUN_NO_TRIMMING
	plaza_status.max_lines_visible=2
	plaza_energy=label(Rect2(34,740,412,22),"",13,TEAL,BOLD)
	button(Rect2(20,780,215,54),"Voltar ao jardim",leave_plaza,TEAL,BG,16)
	button(Rect2(245,780,215,54),"Copa dos Felidracos",func(): pet.save();open_competition_cup(),GOLD,BG,16)
	label(Rect2(24,845,432,25),"Visitantes controlados pelo jogo · Sem conexão",12,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	refresh_plaza()

func refresh_plaza()->void:
	if not is_instance_valid(plaza) or not pet.born: return
	var reason:String=pet.play_refusal()
	if is_instance_valid(plaza_energy): plaza_energy.text="Energia %d%% · Comida %d%%" % [roundi(pet.needs[2]),roundi(pet.needs[0])]
	if not reason.is_empty():
		if plaza.enabled:
			plaza.clear_gesture()
			plaza.enabled=false
			plaza_status.text=refusal_phrase(reason)+" Volte para cuidar dele."
	else:
		if not plaza.enabled:
			plaza.enabled=true
			if is_instance_valid(plaza_status): plaza_status.text=pet.pet_name+" está pronto para passear novamente."
		if not plaza.actors.is_empty():
			plaza.actors[0].pace=pet.movement_factor()
			if plaza.actors[0].stage!=pet.growth_stage(): plaza.set_appearance(plaza.actors[0],pet.growth_stage())

func on_plaza_walk(distance:float)->void:
	if not app_active or screen!="plaza" or not pet.can_play(): return
	pet.needs[2]=maxf(0,float(pet.needs[2])-distance*.002)
	pet.needs[0]=maxf(0,float(pet.needs[0])-distance*.0009)
	plaza_save_distance+=distance
	if plaza_save_distance>=220:
		plaza_save_distance=0;pet.save()

func on_plaza_interaction(kind:String,who:String,_species:int)->void:
	if not app_active or screen!="plaza" or not pet.can_play(): return
	var messages:Dictionary={"greet":pet.pet_name+" cumprimentou "+who+"!","pass":pet.pet_name+" trocou passes com "+who+".","fountain":pet.pet_name+" observou a água da fonte.","flowers":pet.pet_name+" foi sentir o perfume das flores.","chime":pet.pet_name+" fez os sinos mágicos ressoarem.","bench":pet.pet_name+" ficou contemplando a praça."}
	plaza_status.text=messages.get(kind,"")
	var cue:String={"greet":"plaza_greet","pass":"drop","fountain":"pour","flowers":"flutter","chime":"crystal","bench":""}.get(kind,"")
	if not cue.is_empty(): play_game_foley(cue,-11)
	# Social contact is care, not a repeatable currency or XP reward.
	if kind in ["greet","pass"] and elapsed>=plaza_joy_ready:
		pet.needs[3]=minf(100,float(pet.needs[3])+1.6)
		pet.add_bond(.12)
		plaza_joy_ready=elapsed+30
		pet.save()

func open_garden()->void:
	pet.advance(now())
	if show_loss() or not pet.born: return
	garden_notice=""
	screen="garden"
	redraw()

func select_crop(key:String)->void:
	garden_crop=key
	garden_notice=""
	redraw()

func garden_action(slot:int)->void:
	var stamp:=now()
	pet.advance(stamp)
	if show_loss(): return
	var old:Dictionary=pet.garden_plots[slot].duplicate(true)
	var phase:=Garden.phase(old,stamp)
	var success:=false
	match phase:
		"empty":
			success=pet.plant_crop(slot,garden_crop,stamp)
			garden_notice="Semente plantada!" if success else "Moedas insuficientes."
		"thirsty":
			success=pet.water_crop(slot,stamp)
			garden_notice="Regado! Agora espere amadurecer." if success else "Ainda não precisa de água."
		"ripe":
			var item:String=pet.harvest_crop(slot,stamp)
			success=not item.is_empty()
			garden_notice="Colheita na despensa: "+str(Catalog.item(item).get("name",""))+"!" if success else "Despensa cheia; use alguns itens."
		_: return
	if success:
		garden_transitions[slot]={"kind":{"empty":"plant","thirsty":"water","ripe":"harvest"}[phase],"start":Time.get_ticks_msec(),"old":old}
		pet.save()
		play_game_foley("pour" if phase=="thirsty" else "confirm" if phase=="ripe" else "select",-12)
	redraw()

func draw_garden()->void:
	brand("JARDIM DE COLHEITAS")
	garden_labels.clear()
	garden_bars.clear()
	garden_buttons.clear()
	garden_icons.clear()
	label(Rect2(25,151,430,39),"Cultive a sua magia",27,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(25,193,430,26),"%d moedas  ·  3 canteiros compartilhados" % pet.coins,15,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(3):
		var key:String=Garden.CROP_ORDER[i]
		var d:Dictionary=Garden.CROPS[key]
		var item:=Catalog.item(Garden.crop_item(key,pet.species))
		var x:=28+i*143
		var col:=Color(item.color)
		button(Rect2(x,232,137,112),"",func(): select_crop(key),PANEL if key!=garden_crop else col.darkened(.5),CREAM,13,13)
		var seed=SupplyIcon.new()
		seed.item=item
		seed.position=Vector2(x+45,234)
		seed.size=Vector2(47,47)
		content.add_child(seed)
		label(Rect2(x+2,283,133,23),d.name,12,CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		label(Rect2(x+3,306,131,22),"%d M · %d min" % [d.price,int(d.seconds/60)],13,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		label(Rect2(x+2,327,133,16),"Selecionada" if garden_crop==key else "Escolher",12,col,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(Garden.PLOTS):
		var y:=360+i*142
		var plot:Dictionary=pet.garden_plots[i]
		var item:Dictionary=Catalog.item(str(plot.get("item","")))
		var c:=Color(item.get("color","#83bd65"))
		panel(Rect2(28,y,424,130),PANEL,16,GOLD if garden_focus==i else c.darkened(.45))
		var plant=GardenPlot.new()
		plant.position=Vector2(34,y+7)
		plant.size=Vector2(110,115)
		plant.plot=plot
		plant.stamp=now()
		plant.transition=garden_transitions[i]
		plant.reduced=reduce_motion
		content.add_child(plant)
		garden_icons.append(plant)
		label(Rect2(140,y+8,304,29),"Canteiro %d · %s" % [i+1,item.get("name","Vazio")],15,CREAM,BOLD)
		var st:=label(Rect2(140,y+37,299,25),"",13,MUTED,BOLD)
		garden_labels.append(st)
		panel(Rect2(140,y+69,178,8),PANEL_DARK,5)
		garden_bars.append(panel(Rect2(140,y+69,1,8),c,5))
		garden_buttons.append(button(Rect2(326,y+60,112,51),"",func(): garden_action(i),GOLD,BG,14,10))
		label(Rect2(140,y+88,182,23),"Rende 2 itens" if not plot.is_empty() else "Escolha uma semente",12,c)
	label(Rect2(25,790,430,30),garden_notice if not garden_notice.is_empty() else "Cresce no tempo real. Volte para regar.",13,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,830,207,42),"Voltar ao jardim",func(): garden_focus=-1; room=3; home(),TEAL,BG,15)
	button(Rect2(245,830,207,42),"Praça dos Felidracos",open_plaza,GOLD,BG,15)
	refresh_garden()

func refresh_garden()->void:
	if screen!="garden" or garden_labels.size()!=Garden.PLOTS: return
	var stamp:=now()
	for i in range(Garden.PLOTS):
		var plot:Dictionary=pet.garden_plots[i]
		var phase:=Garden.phase(plot,stamp)
		var amount:=Garden.progress(plot,stamp)
		var left:=pet.format_age(Garden.remaining(plot,stamp),true)
		garden_icons[i].plot=plot
		garden_icons[i].stamp=stamp
		garden_bars[i].size.x=maxf(1,178*amount)
		var phase_name:=GardenVisual.stage_name(plot,stamp)
		garden_labels[i].text={"empty":"Pronto para plantar","sprout":phase_name+" · água em "+left,"thirsty":"Com sede · regue agora","growing":phase_name+" · "+left,"ripe":"Maduro · pronto para colher"}[phase]
		garden_buttons[i].text={"empty":"Plantar","sprout":"Crescendo","thirsty":"Regar","growing":"Crescendo","ripe":"Colher"}[phase]
		garden_buttons[i].disabled=phase in ["sprout","growing"] or (phase=="empty" and pet.coins<int(Garden.CROPS[garden_crop].price))

func open_echo()->void:
	if not parent_unlocked or consent_scope not in ["","echo"]:
		open_parents_gate("echo")
		return
	pet.advance(now())
	if show_loss() or not pet.born: return
	if is_instance_valid(voice_player): voice_player.stop()
	if is_instance_valid(sound_player): sound_player.stop()
	consent_scope="echo"
	screen="echo"
	echo_session.enter(pet.species,pet.growth_stage())
	redraw()

func echo_record()->void:
	if screen!="echo" or not app_active: return
	if not pet.sound:
		pet.sound=true
		pet.save()
		echo_session.message="Sons ativados. Toque em gravar."
		refresh_echo()
		return
	if echo_session.state=="recording":
		echo_session.finish_recording()
		return
	if echo_session.state in ["playing","permission","opening"]: return
	pet.advance(now())
	if show_loss() or not pet.born:
		echo_session.clear()
		home()
		return
	voice_player.stop()
	sound_player.stop()
	meal_player.stop()
	for fx in foley_players: fx.stop()
	sync_soundscape()
	echo_session.begin()

func echo_replay()->void:
	if screen!="echo" or not app_active or not pet.sound: return
	if echo_session.state=="playing": echo_session.stop_play()
	elif echo_session.state=="ready": echo_session.play()

func echo_erase()->void:
	if screen=="echo": echo_session.clear(true)

func echo_style(key:String)->void:
	if screen!="echo": return
	if echo_session.select_style(key) and echo_session.clip!=null and pet.sound:
		echo_session.play()

func on_echo_ready()->void:
	if screen!="echo" or not pet.can_play(): return
	var who:="%d:%d" % [pet.slot_id,pet.generation]
	if who!=echo_reward_pet or elapsed-echo_reward_at>=25:
		echo_reward_pet=who
		echo_reward_at=elapsed
		pet.needs[3]=minf(100,float(pet.needs[3])+2.0*pet.play_drive())
		pet.needs[2]=maxf(0,float(pet.needs[2])-.45)
		pet.add_bond(.12)
		pet.note_daily("joy")
		pet.save()
	if is_instance_valid(art): art.react("play","")

func draw_echo()->void:
	brand("ECO ENCANTADO")
	var col:=Color(Pet.SPECIES[pet.species].color)
	label(Rect2(28,151,424,42),"Fale com "+pet.pet_name,27,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(28,194,424,26),"30 segundos de voz · sem acordar o Felidraco" if pet.sleeping else "Ele repete com uma voz cheia de magia!",14,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	art=make_art(Rect2(26,231,428,296),pet.species,"pet",4)
	art.stage=pet.growth_stage()
	art.cosmetic_style=pet.worn
	art.hunger=pet.needs[0]
	art.hygiene=pet.needs[1]
	art.health=pet.needs[4]
	panel(Rect2(26,235,428,284),Color.TRANSPARENT,13,col.darkened(.12))
	panel(Rect2(95,239,290,34),Color("#172b35e8"),12,col.darkened(.45))
	echo_clock=label(Rect2(98,239,284,34),"",15,CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	panel(Rect2(26,535,428,94),PANEL,16,Color("#557277"))
	echo_status=label(Rect2(36,539,408,28),"",13,CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	echo_meter=EchoMeter.new()
	echo_meter.position=Vector2(34,568)
	echo_meter.size=Vector2(412,53)
	echo_meter.accent=col
	content.add_child(echo_meter)
	echo_voice_label=label(Rect2(28,642,424,25),"",13,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(EchoDSP.STYLES.size()):
		var key:String=EchoDSP.STYLES[i]
		var selected_style:bool=echo_session.style==key
		var fill:Color=col if selected_style else PANEL
		var b:=button(Rect2(28+i*143,671,137,42),EchoDSP.STYLE_NAMES[i],func():echo_style(key),fill,BG if selected_style else CREAM,15,11)
		echo_styles.append(b)
	echo_record_button=button(Rect2(28,727,424,55),"Gravar minha voz",echo_record,Color("#f0b4a1"),BG,19)
	glyph(Rect2(46,741,28,28),"mic",BG)
	echo_replay_button=button(Rect2(28,793,137,43),"Ouvir de novo",echo_replay,TEAL,BG,14,11)
	echo_share_button=button(Rect2(173,793,137,43),"Compartilhar",open_share_echo,GOLD,BG,14,11)
	echo_erase_button=button(Rect2(318,793,134,43),"Apagar voz",echo_erase,PANEL,CREAM,14,11)
	button(Rect2(28,843,424,36),"Voltar · apagar gravação",func():room=4;home(),PANEL,CREAM,14,10)
	refresh_echo()

func refresh_echo()->void:
	if screen!="echo" or not is_instance_valid(echo_record_button) or not is_instance_valid(echo_session): return
	var st:String=echo_session.state
	echo_status.text=echo_session.message if pet.sound else "Ative os sons para ouvir seu Felidraco."
	echo_status.add_theme_color_override("font_color",Color("#ffc0ae") if st=="recording" else CREAM)
	echo_record_button.text="Ativar sons" if not pet.sound else "Parar e ouvir" if st=="recording" else "Aguardando permissão..." if st=="permission" else "Preparando..." if st=="opening" else "Gravar outra fala" if st in ["ready","playing"] else "Gravar minha voz"
	echo_record_button.disabled=st in ["permission","playing","opening"]
	echo_replay_button.text="Parar áudio" if st=="playing" else "Ouvir novamente"
	echo_replay_button.disabled=not pet.sound or not st in ["ready","playing"]
	if is_instance_valid(echo_share_button): echo_share_button.disabled=echo_session.clip==null or st in ["recording","permission","opening"]
	echo_erase_button.text="Cancelar gravação" if st in ["recording","permission","opening"] else "Apagar voz"
	echo_erase_button.disabled=st=="idle" and echo_session.clip==null
	var col:=Color(Pet.SPECIES[pet.species].color)
	for i in range(echo_styles.size()):
		var b:Button=echo_styles[i]
		var selected_style:bool=echo_session.style==EchoDSP.STYLES[i]
		for name in ["normal","hover","pressed"]:
			var sb:StyleBoxFlat=b.get_theme_stylebox(name)
			sb.bg_color=col if selected_style else PANEL
		for name in ["font_color","font_hover_color","font_pressed_color"]:
			b.add_theme_color_override(name,BG if selected_style else CREAM)
		b.disabled=st in ["recording","permission","opening"] or not pet.sound
	echo_voice_label.text=EchoDSP.ELEMENT_LABELS[pet.species] if echo_session.style=="draco" else "Voz aguda e cintilante" if echo_session.style=="fairy" else "Voz eletrônica e divertida"
	update_echo_animation()

func update_echo_animation()->void:
	if screen!="echo" or not is_instance_valid(echo_meter) or not is_instance_valid(echo_session): return
	var st:String=echo_session.state
	var strength:float=echo_session.playback_level()
	echo_meter.state=st
	echo_meter.level=lerpf(echo_meter.level,strength,.38)
	echo_meter.progress=echo_session.recorded_seconds/EchoDSP.MAX_SECONDS
	echo_clock.text="GRAVANDO · %.1f / 30 s" % echo_session.recorded_seconds if st=="recording" else "REPRODUZINDO" if st=="playing" else "CONECTANDO MICROFONE" if st=="opening" else "Até 30 s · só sai se compartilhar"
	echo_clock.add_theme_color_override("font_color",Color("#ffc0ae") if st=="recording" else CREAM)
	if is_instance_valid(art):
		art.mood="cuddle" if st=="recording" else ("laugh" if strength>.15 else "happy") if st=="playing" else pet.current_mood()

func open_arcade() -> void:
	if show_loss(): return
	restore_resident_cup()
	screen="arcade_menu"
	redraw()

func choose_arcade_page(which:int)->void:
	arcade_page=clampi(which,0,Games.PAGES.size()-1)
	redraw()

func scene_thumbnail(rect:Rect2,skin:int,competition:=false)->TextureRect:
	var image:=TextureRect.new()
	image.position=rect.position;image.size=rect.size
	image.texture=CompetitionArt.preview(skin) if competition else ArcadeArt.preview(skin)
	image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	image.mouse_filter=Control.MOUSE_FILTER_IGNORE
	content.add_child(image)
	return image

# Capa ilustrada própria do jogo, quando existe; senão null (cai no cenário+ícone).
func cover_thumbnail(rect:Rect2,key:String)->TextureRect:
	if not GameCovers.has_cover(key): return null
	var image:=TextureRect.new()
	image.position=rect.position;image.size=rect.size
	image.texture=GameCovers.cover(key)
	image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	image.mouse_filter=Control.MOUSE_FILTER_IGNORE
	content.add_child(image)
	return image

func open_station(key:String)->void:
	if not key in GAME_ORDER: return
	arcade_selected=key
	arcade_level=Games.max_level(pet.element_record(pet.species,key))
	screen="arcade_detail"
	redraw()

func choose_level(level:int)->void:
	if not arcade_selected in GAME_ORDER: return
	if level>Games.max_level(pet.element_record(pet.species,arcade_selected)): return
	arcade_level=clampi(level,1,3)
	redraw()

func draw_arcade_menu()->void:
	brand("SALÃO DE JOGOS")
	icon_button(Rect2(20,12,118,38),"Troféus","trophy",open_medals,PANEL,CREAM,14,11)
	button(Rect2(352,12,112,38),"Eco da voz",open_echo,PANEL,CREAM,14,11)
	var mini=make_art(Rect2(28,147,76,75),pet.species,"pet_icon")
	mini.stage=pet.growth_stage()
	label(Rect2(112,145,338,40),"Aventuras de "+pet.pet_name,25,CREAM,DISPLAY_FONT)
	label(Rect2(112,187,338,27),"%d jogos · jogue mesmo durante os cuidados"%(Games.FEATURED.size()+3),15,TEAL,BOLD)
	for page in range(Games.PAGES.size()):
		button(Rect2(28+page*86,228,81,46),["Destaques","Lógica","Aventura","Magia","Arena"][page],func():choose_arcade_page(page),TEAL if arcade_page==page else PANEL,BG if arcade_page==page else CREAM,13,11)
	var keys:Array=Games.PAGES[arcade_page]
	for i in range(keys.size()):
		var key:String=keys[i]
		var info:Array=GAME_INFO[key]
		var best:int=pet.element_record(pet.species,key)
		var tall:=keys.size()==2
		var h:=205.0 if tall else 132.0
		var y:=285+i*(h+8)
		button(Rect2(28,y,424,h),"",func():open_station(key),PANEL_DARK,CREAM,15,15)
		var image_width:=185.0 if tall else 151.0
		if cover_thumbnail(Rect2(33,y+5,image_width,h-10),key)==null:
			scene_thumbnail(Rect2(33,y+5,image_width,h-10),Games.realm(key,1),key in Games.COMPETITIONS)
			var icon=GameIcon.new();icon.station=key;icon.species=pet.species
			var emblem:=90.0 if tall else 62.0
			icon.position=Vector2(33+(image_width-emblem)*.5,y+(h-emblem)*.5)
			icon.size=Vector2(emblem,emblem)
			content.add_child(icon)
		var tx:=image_width+44.0;var tw:=445.0-tx
		var name:=world_wrap(Rect2(tx,y+8,tw,66 if tall else 54),info[0],24 if tall else 20,CREAM,DISPLAY_FONT)
		name.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		label(Rect2(tx,y+(78 if tall else 56),tw,25),info[1],14 if tall else 12,MUTED,BOLD)
		if Games.medal(best)>0: medal_icon(Rect2(tx-2,y+(104 if tall else 74),32,32),Games.medal(best))
		label(Rect2(tx+(32 if Games.medal(best)>0 else 0),y+(110 if tall else 80),tw-(32 if Games.medal(best)>0 else 0),24),"Nível %d · %s"%[Games.max_level(best),Games.medal_name(best)],14 if tall else 12,Games.medal_color(best),BOLD)
		if tall:
			var action:=world_wrap(Rect2(tx,y+137,tw,37),info[2],12,CREAM)
			action.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		label(Rect2(tx,y+(174 if tall else 104),tw,23),"Jogar  ›",17 if tall else 14,TEAL,BOLD)
	if arcade_page==4:
		for j in range(3):
			var y:=285+j*140
			button(Rect2(28,y,424,132),"",func():open_trial_detail(j),PANEL_DARK,CREAM,15,13)
			trial_thumbnail(Rect2(33,y+5,151,122),j)
			var title:=world_wrap(Rect2(194,y+9,249,60),TrialRules.TITLES[j],20,GOLD,DISPLAY_FONT)
			title.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
			label(Rect2(194,y+69,249,22),"4 Felidracos · solo / online",13,CREAM,BOLD)
			label(Rect2(194,y+95,249,25),"Jogar  ›",16,TEAL,BOLD)
	var daily_key:String=pet.daily_game()
	if arcade_page==4:
		button(Rect2(28,731,245,60),"",open_competition_cup,Color("#355e6b"),CREAM,15,13)
		menu_icon(Rect2(38,739,44,44),"cup_trophy")
		label(Rect2(85,735,181,25),"COPA DOS FELIDRACOS",12,GOLD,BOLD)
		label(Rect2(85,760,181,22),"Copa clássica · 3 provas",12,CREAM,BOLD)
	else:
		button(Rect2(28,731,245,60),"",func():open_station(daily_key),Color("#4c534b"),CREAM,15,13)
		menu_icon(Rect2(38,739,44,44),"daily")
		label(Rect2(87,735,181,22),"DESAFIO DO DIA",12,GOLD,BOLD)
		label(Rect2(87,758,181,27),GAME_INFO[daily_key][0],13,CREAM,BOLD)
	button(Rect2(285,731,167,60),"Ranking  ›",func():open_ranking("arcade_menu"),GOLD,BG,17,13)
	button(Rect2(28,807,424,51),"Voltar à casa",func(): screen="house";room=4;redraw(),TEAL,BG,17)

func cup_limit()->int:
	var allowed:=3
	for key in Games.COMPETITIONS: allowed=mini(allowed,Games.max_level(pet.element_record(pet.species,key)))
	return allowed

func restore_resident_cup()->void:
	if not pet.born: return
	# The persistent journal is authoritative after switching residents.
	cup=CupJournal.restore(pet.cup_book,pet.species,pet.generation,pet.slot_id)
	cup_level=cup.level if cup.running else clampi(cup_level,1,cup_limit())

func store_resident_cup(finalize:=false)->void:
	CupJournal.persist(pet.cup_book,cup,finalize)

func end_resident_cup()->void:
	cup.cancel();store_resident_cup();pet.save()
	open_competition_cup()

func open_competition_cup()->void:
	restore_resident_cup()
	arcade_page=4
	screen="competition_cup"
	redraw()

func choose_cup_level(level:int)->void:
	if not cup.running and level<=cup_limit():
		cup_level=clampi(level,1,3);redraw()

func begin_cup()->void:
	var order:Array=Games.COMPETITIONS.duplicate()
	order.shuffle()
	cup.begin(pet.species,pet.generation,pet.slot_id,cup_level,order)
	store_resident_cup();pet.save()
	start_cup_round()

func start_cup_round()->void:
	if not cup.owns(pet.species,pet.generation,pet.slot_id) or cup.next_key().is_empty(): return
	start_game(cup.next_key(),cup.level,true)

func return_from_cup()->void:
	arcade_page=4;open_arcade()

func competition_name(id:int)->String:
	return pet.pet_name+" (você)" if id==0 else CompetitionArena.rival_name(pet.species,id)

func competition_trophy(rect:Rect2)->void:
	var icon=GameIcon.new()
	icon.station="cup";icon.species=pet.species
	icon.position=rect.position;icon.size=rect.size
	content.add_child(icon)

func draw_cup_table(top_y:float,values:Array)->void:
	var ranks:=CompetitionCup.placements(values)
	var ids:=[0,1,2,3]
	ids.sort_custom(func(a,b): return int(ranks[a])<int(ranks[b]) if ranks[a]!=ranks[b] else a<b)
	var species_ids:=CompetitionArena.lineup(pet.species)
	for j in range(4):
		var i:int=ids[j]
		var y:=top_y+j*64
		var c:=TEAL if i==0 else Color(Pet.SPECIES[species_ids[i]].color)
		panel(Rect2(28,y,424,59),PANEL if i==0 else PANEL_DARK,13,c.darkened(.42))
		label(Rect2(39,y+8,48,43),"%dº"%ranks[i],23,GOLD,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
		var icon=make_art(Rect2(88,y+3,58,53),species_ids[i],"pet_icon")
		icon.stage=pet.growth_stage()
		label(Rect2(155,y+9,198,41),competition_name(i),18,c,BOLD)
		label(Rect2(365,y+9,76,41),str(values[i]),23,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)

func draw_competition_cup()->void:
	label(Rect2(27,20,335,44),"Copa dos Felidracos",26,GOLD,DISPLAY_FONT)
	button(Rect2(365,25,87,37),"Voltar",return_from_cup,PANEL,CREAM,14,10)
	scene_thumbnail(Rect2(28,78,424,180),3,true)
	panel(Rect2(28,78,424,180),Color(0,0,0,0),14,GOLD)
	competition_trophy(Rect2(160,82,160,160))
	var history:=CupJournal.current(pet.cup_book,pet.species,pet.generation,pet.slot_id)
	if int(history.played)>0:
		panel(Rect2(33,83,125,65),PANEL_DARK,10)
		label(Rect2(38,87,115,26),"%d copas"%history.played,13,CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		label(Rect2(38,115,115,26),"%d títulos"%history.wins,14,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	panel(Rect2(28,222,424,38),PANEL_DARK,8)
	label(Rect2(32,225,416,31),"3 provas · 4 competidores · Offline",17,CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	if cup.done():
		var rank:int=CompetitionCup.placements(cup.totals)[0]
		label(Rect2(28,278,424,44),("Campeões empatados!" if cup.totals.count(cup.totals[0])>1 else "Campeão!") if rank==1 else "%dº lugar na copa"%rank,31,TEAL,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
		draw_cup_table(344,cup.totals)
		label(Rect2(35,620,410,50),"Empates dividem a colocação.
Recompensas já recebidas nas provas.",15,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		button(Rect2(28,716,424,64),"Nova copa",end_resident_cup,GOLD,BG,22)
		button(Rect2(28,800,205,55),"Compartilhar",open_share_cup,GOLD,BG,16)
		button(Rect2(246,800,206,55),"Voltar à arena",return_from_cup,TEAL,BG,17)
		return
	if cup.running:
		label(Rect2(28,276,424,36),"Provas concluídas: %d / 3"%cup.cursor,23,TEAL,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
		draw_cup_table(324,cup.totals)
		label(Rect2(34,606,412,34),"Próxima: "+str(GAME_INFO[cup.next_key()][0]),18,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		button(Rect2(28,664,424,63),"Continuar copa",start_cup_round,TEAL,BG,21)
		button(Rect2(28,747,424,54),"Encerrar copa",end_resident_cup,PANEL,CREAM,17)
		return
	var ids:=CompetitionArena.lineup(pet.species)
	for i in range(4):
		var x:=28+i*107
		var icon=make_art(Rect2(x+16,276,72,65),ids[i],"pet_icon")
		icon.stage=pet.growth_stage()
		label(Rect2(x,343,103,25),"Você" if i==0 else CompetitionArena.rival_name(pet.species,i),15,TEAL if i==0 else CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(3):
		var key:String=Games.COMPETITIONS[i]
		var y:=385+i*66
		panel(Rect2(28,y,424,60),PANEL_DARK,11)
		if cover_thumbnail(Rect2(33,y+5,78,50),key)==null:
			scene_thumbnail(Rect2(33,y+5,78,50),Games.realm(key,cup_level),true)
			var icon=GameIcon.new();icon.station=key;icon.species=pet.species;icon.position=Vector2(52,y+11);icon.size=Vector2(39,39);content.add_child(icon)
		label(Rect2(124,y+4,319,29),GAME_INFO[key][0],18,CREAM,BOLD)
		label(Rect2(124,y+31,319,23),GAME_INFO[key][1],13,MUTED)
	label(Rect2(28,594,424,29),"Dificuldade da copa",17,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(3):
		var level:=i+1
		var b:=button(Rect2(28+i*143,630,137,51),Games.LEVEL_NAMES[i],func():choose_cup_level(level),GOLD if cup_level==level else PANEL,BG if cup_level==level else CREAM,14,10)
		b.disabled=level>cup_limit()
	label(Rect2(30,689,420,38),"Pontos por colocação: 5 · 3 · 2 · 1
A copa é salva entre as provas.",14,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,747,424,66),"Começar competição",begin_cup,TEAL,BG,22)

func draw_competition_game()->void:
	label(Rect2(23,18,294,39),GAME_INFO[game_kind][0],24,GOLD,DISPLAY_FONT)
	button(Rect2(316,19,44,43),"?",func():pause_game(true),GOLD,BG,20,11)
	button(Rect2(366,19,91,43),"Pausa",pause_game,PANEL,CREAM,15,11)
	var detail:=world_wrap(Rect2(25,65,430,49),GAME_INFO[game_kind][2],14,CREAM,BOLD)
	detail.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label(Rect2(27,122,218,30),"Copa · Prova %d/3" % (cup.cursor+1) if competition_in_cup else "Você + 3 Felidracos IA",15,TEAL,BOLD)
	game_timer_label=label(Rect2(248,118,90,39),"%02d s"%ceili(game_left),21,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	game_score_label=label(Rect2(340,118,116,39),"0 pts",21,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	panel(Rect2(32,161,416,5),PANEL_DARK,2)
	game_timer_fill=panel(Rect2(32,161,416,5),TEAL,2)
	arcade=CompetitionArena.new()
	arcade.position=Vector2(18,174);arcade.size=Vector2(444,612)
	arcade.mode=game_kind;arcade.species=pet.species;arcade.growth_stage=pet.growth_stage()
	arcade.player_name=pet.pet_name;arcade.difficulty=game_difficulty
	arcade.arena_skin=Games.realm(game_kind,game_difficulty)
	arcade.scored.connect(on_arcade_score);arcade.cue.connect(on_game_cue)
	var session:=game_session
	arcade.completed.connect(func():call_deferred("finish_session",session))
	content.add_child(arcade)
	button(Rect2(28,807,424,49),"Abandonar prova",finish_game,PANEL,CREAM,16,13)

func draw_competition_result()->void:
	var done:bool=competition_result.get("complete",false)
	label(Rect2(27,19,426,39),GAME_INFO[game_kind][0],26,GOLD,DISPLAY_FONT)
	label(Rect2(28,70,424,35),"Resultado da prova" if done else "Prova encerrada",21,CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var values:Array=competition_result.get("scores",[0,0,0,0])
	var rank:int=CompetitionCup.placements(values)[0]
	scene_thumbnail(Rect2(28,122,424,168),Games.realm(game_kind,game_difficulty),true)
	var hero=make_art(Rect2(164,135,152,150),pet.species,"pet_icon")
	hero.stage=pet.growth_stage()
	competition_trophy(Rect2(337,143,94,94))
	label(Rect2(28,299,424,46),("1º lugar!" if rank==1 else "%dº lugar"%rank) if done else "Até a próxima!",31,TEAL,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	draw_cup_table(355,values)
	var extra:="%s · +%d moedas"%[Games.medal_name(game_hits),game_reward] if done else "Sem estrelas em uma prova abandonada."
	if done: star_row(Rect2(130,240,220,54),Games.medal(game_hits),true)
	label(Rect2(28,620,424,31),extra,17,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	if cup_round_recorded:
		label(Rect2(28,659,424,28),"Placar da copa: %d pts · %d/3 provas"%[cup.totals[0],cup.cursor],17,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		button(Rect2(28,713,424,65),"Ver classificação final" if cup.done() else "Ver classificação da copa",open_competition_cup,TEAL,BG,20)
		button(Rect2(28,794,205,53),"Compartilhar",open_share_competition,GOLD,BG,16)
		button(Rect2(246,794,206,53),"Voltar aos jogos",return_from_cup,PANEL,CREAM,16)
	else:
		button(Rect2(28,713,424,65),next_level_button(),func():start_game(game_kind,next_game_level()),TEAL,BG,20)
		button(Rect2(28,794,205,53),"Compartilhar",open_share_competition,GOLD,BG,16)
		button(Rect2(246,794,206,53),"Voltar à arena",return_from_cup,PANEL,CREAM,16)

func draw_arcade_detail()->void:
	var key:=arcade_selected
	var info:Array=GAME_INFO[key]
	var best:int=pet.element_record(pet.species,key)
	var max_level:=Games.max_level(best)
	arcade_level=mini(arcade_level,max_level)
	label(Rect2(27,21,326,46),info[0],26,CREAM,DISPLAY_FONT)
	button(Rect2(363,25,90,39),"Voltar",open_arcade,PANEL,CREAM,14,10)
	if cover_thumbnail(Rect2(28,84,424,365),key)==null:
		scene_thumbnail(Rect2(28,84,424,365),Games.realm(key,arcade_level),key in Games.COMPETITIONS)
		var icon=GameIcon.new()
		icon.station=key;icon.species=pet.species
		icon.position=Vector2(168,170);icon.size=Vector2(144,144)
		content.add_child(icon)
	panel(Rect2(28,405,424,69),PANEL_DARK,13,TEAL.darkened(.4))
	label(Rect2(42,411,396,31),"Fase %d · %s"%[arcade_level,Games.phase_name(key,arcade_level)],19,GOLD,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	if Games.medal(best)>0: medal_icon(Rect2(128,433,40,40),Games.medal(best))
	label(Rect2(72 if Games.medal(best)>0 else 42,441,396,25),"Recorde %d/20  •  %s"%[best,Games.medal_name(best)],14,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(35,489,410,56),"Como jogar  ›",open_arcade_tutorial,PANEL,TEAL,18,12)
	label(Rect2(35,547,410,20),"Tutorial com comandos de toque",12,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(3):
		var level:=i+1
		var x:=28+i*143
		var b:=button(Rect2(x,571,137,94),"",func():choose_level(level),GOLD if arcade_level==level else PANEL,CREAM,15,13)
		b.disabled=level>max_level
		label(Rect2(x+6,578,125,25),"NÍVEL %d"%level,15,BG if arcade_level==level else MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		label(Rect2(x+5,605,127,23),Games.level_name(level),14,BG if arcade_level==level else CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		label(Rect2(x+7,630,123,22),"Disponível" if level<=max_level else "5+ pts" if level==2 else "12+ pts",12,BG if arcade_level==level else GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var subtitle:="Meta: %d cristais · %d jogadas"%[60+(arcade_level-1)*12,18-(arcade_level-1)] if key=="match" else "Velocidade inicial +%d%% · deslize para desviar"%roundi((arcade_level-1)*3.0/19.0*100) if key=="dash" else "%d segundos · ritmo mais rápido"%ceili(Games.duration(key,arcade_level)) if Games.duration(key,arcade_level)>0 else "Sem relógio · desafios de lógica mais complexos"
	label(Rect2(28,689,424,26),subtitle,14,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,734,424,75),"Jogar com a projeção" if not pet.can_play() else "Jogar com "+pet.pet_name,func():start_game(key,arcade_level),TEAL,BG,22)
	footer("Jogue sem gastar energia do Felidraco." if not pet.can_play() else "Fases avançam na partida." if key in Games.LIVE_LEVELS else "As próximas fases abrem com o recorde.")

func open_arcade_tutorial()->void:
	if arcade_selected not in GAME_ORDER: return
	screen="arcade_tutorial"
	redraw()

func draw_tutorial_steps(key:String,top:float)->void:
	panel(Rect2(162,top-4,156,118),PANEL_DARK,16,GOLD)
	if cover_thumbnail(Rect2(166,top,148,110),key)==null:
		var gi=GameIcon.new()
		gi.station=key;gi.species=pet.species;gi.position=Vector2(185,top);gi.size=Vector2(110,110)
		content.add_child(gi)
	var title:=world_wrap(Rect2(38,top+112,404,59),GAME_INFO[key][0],25,GOLD,DISPLAY_FONT)
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var instructions:Array=Games.TUTORIALS[key]
	for i in range(3):
		var y:=top+182+i*100
		panel(Rect2(28,y,424,90),PANEL_DARK,13,TEAL.darkened(.55))
		panel(Rect2(40,y+13,39,39),TEAL.darkened(.4),18)
		label(Rect2(40,y+13,39,39),str(i+1),20,CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		var copy:=world_wrap(Rect2(90,y+9,350,74),instructions[i],16,CREAM,BOLD)
		copy.vertical_alignment=VERTICAL_ALIGNMENT_CENTER

func draw_arcade_tutorial()->void:
	brand("COMO JOGAR")
	draw_tutorial_steps(arcade_selected,168)
	button(Rect2(28,680,424,65),"Começar nível %d"%arcade_level,func():start_game(arcade_selected,arcade_level),TEAL,BG,20)
	button(Rect2(28,760,424,53),"Voltar",func():screen="arcade_detail";redraw(),PANEL,CREAM,17)
	footer("Toque, pratique e divirta-se.")

func open_medals()->void:
	medal_species=pet.species
	medal_notice=""
	screen="medals"
	redraw()

func change_medal_species(which:int)->void:
	medal_species=clampi(which,0,5)
	medal_notice=""
	redraw()

func claim_medal(tier:int)->void:
	if pet.claim_mastery(medal_species,tier):
		pet.save()
		medal_notice="Prêmio elemental recebido!"
		vocalize("win")
	else: medal_notice="Complete os jogos para liberar."
	redraw()

func draw_medals()->void:
	brand("ATLAS DE MEDALHAS")
	label(Rect2(25,150,430,35),"Maestria elemental",26,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(6):
		var c:=Color(Pet.SPECIES[i].color)
		var x:=28+i*71
		button(Rect2(x,193,66,50),"",func(): change_medal_species(i),c.darkened(.3) if medal_species==i else PANEL,CREAM,13,11)
		var emblem=ElementSymbol.new()
		emblem.position=Vector2(x+16,200)
		emblem.size=Vector2(34,35)
		emblem.species=i
		emblem.tint=CREAM if medal_species==i else c
		content.add_child(emblem)
	var col:=Color(Pet.SPECIES[medal_species].color)
	label(Rect2(25,250,430,26),Pet.SPECIES[medal_species].element+"  ·  "+str(pet.medal_count(medal_species,3))+" com 3 estrelas · meta "+str(Games.mastery_goal(3)),17,col,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(GAME_ORDER.size()):
		var x:=28+(i%2)*214
		var y:=281+floori(float(i)/2)*42
		var key:String=GAME_ORDER[i]
		var pts:int=pet.element_record(medal_species,key)
		var color:=Games.medal_color(pts)
		panel(Rect2(x,y,207,40),PANEL,8,color.darkened(.5))
		var gi=GameIcon.new()
		gi.station=key
		gi.species=medal_species
		gi.position=Vector2(x+4,y+3)
		gi.size=Vector2(34,34)
		content.add_child(gi)
		label(Rect2(x+40,y+1,128,20),GAME_INFO[key][0],12,CREAM,BOLD)
		label(Rect2(x+40,y+20,128,19),"%d pts · %s" % [pts,Games.medal_name(pts)] if pts>0 else "Sem estrelas ainda",13,color,BOLD)
		if Games.medal(pts)>0: medal_icon(Rect2(x+165,y,40,40),Games.medal(pts))
	for i in range(3):
		var tier:=i+1
		var goal:int=Games.mastery_goal(tier)
		var points:int=[5,12,20][i]
		var color:=Games.medal_color(points)
		var count:int=pet.medal_count(medal_species,tier)
		var claimed:bool="%d:%d" % [medal_species,tier] in pet.medal_claimed
		var x:=28+i*143
		panel(Rect2(x,675,137,125),PANEL_DARK,13,color.darkened(.4))
		medal_icon(Rect2(x+42,677,53,53),tier,count<goal)
		label(Rect2(x,729,137,22),Games.medal_name(points)+" · %d/%d" % [mini(count,goal),goal],14,color,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		var claim:=button(Rect2(x+6,748,125,43),"Recebido" if claimed else "+%d M" % [30,60,120][i],func(): claim_medal(tier),color,BG,14,10)
		claim.disabled=claimed or count<goal
	label(Rect2(28,803,424,24),medal_notice if not medal_notice.is_empty() else "Medalhas ficam na coleção elemental.",13,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var share_medals:=button(Rect2(28,832,205,40),"Compartilhar",open_share_medals,GOLD,BG,15)
	share_medals.disabled=pet.medal_count(medal_species,1)==0
	button(Rect2(246,832,206,40),"Voltar aos jogos",open_arcade,TEAL,BG,15)

func start_game(kind:String="stars",requested_level:int=1,cup_round:=false)->void:
	kind=str(Games.RETIRED.get(kind,kind))
	growth_announcement=""
	pet.advance(now())
	if show_loss(): return
	if not pet.born: return
	# Arcade avatars are independent of care. A tired, hungry or sleeping real
	# companion remains safe at home, while the player keeps playing.
	game_projection=not pet.can_play()
	game_session+=1
	competition_in_cup=cup_round and cup.owns(pet.species,pet.generation,pet.slot_id) and kind==cup.next_key()
	cup_round_recorded=false
	competition_result={}
	game_paused=false
	game_kind=kind if kind in GAME_ORDER else "stars"
	game_difficulty=clampi(requested_level,1,Games.max_level(pet.element_record(pet.species,game_kind)))
	game_initial_difficulty=game_difficulty
	game_duration=Games.duration(game_kind,game_difficulty)
	game_left=game_duration
	game_record_before=pet.element_record(pet.species,game_kind)
	game_record_new=false
	game_play_seconds=0
	dash_result={}
	dash_charged=Vector3.ZERO
	dash_sound_at=-100.0
	game_hits=0
	game_reward=0
	game_target=-1
	last_game_target=-1
	game_next=0.0
	attention_elapsed=0
	screen="game"
	redraw()
	if game_kind=="stars": choose_target()

func draw_game() -> void:
	if game_kind in Games.COMPETITIONS:
		draw_competition_game()
		return
	if game_kind=="dash":
		draw_dash_game()
		return
	# Dedicated game screen: no huge generic brand masthead over the playfield.
	var accent:=Color(Pet.SPECIES[pet.species].color)
	label(Rect2(22,19,295,45),GAME_INFO[game_kind][0],24,CREAM,DISPLAY_FONT)
	button(Rect2(316,20,44,44),"?",func():pause_game(true),GOLD,BG,20,11)
	button(Rect2(366,20,91,44),"Pausa",pause_game,PANEL,CREAM,15,11)
	var detail:=world_wrap(Rect2(25,68,430,45),GAME_INFO[game_kind][2],15,MUTED,BOLD)
	detail.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	panel(Rect2(22,119,436,78),PANEL,17,accent.darkened(.42))
	var avatar=make_art(Rect2(28,126,66,62),pet.species,"pet_icon")
	avatar.stage=pet.growth_stage()
	label(Rect2(100,126,160,29),"Projeção mágica" if game_projection else pet.pet_name,15 if game_projection else 17,CREAM,BOLD)
	game_level_label=label(Rect2(100,157,160,25),"Fase %d · %s"%[game_difficulty,Games.phase_name(game_kind,game_difficulty)],11,accent,BOLD)
	game_level_label.tooltip_text=Games.phase_name(game_kind,game_difficulty)
	game_timer_label=label(Rect2(258,126,85,52),"%02d s" % ceili(game_left) if game_left>0 else "Livre",21,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	game_score_label=label(Rect2(345,126,106,52),"%d pts" % game_hits,21,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	if game_left>0:
		panel(Rect2(32,185,416,5),PANEL_DARK,3)
		game_timer_fill=panel(Rect2(32,185,416,5),accent,3)
	var board_rect:=Rect2(18,210,444,488)
	if game_kind!="stars":
		arcade=AdventureArcade.new() if game_kind in Games.ADVENTURES else CrystalMatch.new() if game_kind=="match" else ExpandedArcade.new() if game_kind in Games.NEW_GAMES else Arcade.new()
		arcade.position=board_rect.position
		arcade.size=board_rect.size
		arcade.mode=game_kind
		arcade.species=pet.species
		arcade.growth_stage=pet.growth_stage()
		arcade.difficulty=game_difficulty
		arcade.arena_skin=Games.realm(game_kind,game_difficulty)
		arcade.scored.connect(on_arcade_score)
		arcade.cue.connect(on_game_cue)
		var session:=game_session
		arcade.completed.connect(func(): call_deferred("finish_session",session))
		content.add_child(arcade)
	else:
		star_board=StarBoard.new()
		star_board.species=pet.species
		star_board.arena_skin=Games.realm("stars",game_difficulty)
		star_board.position=board_rect.position
		star_board.size=board_rect.size
		content.add_child(star_board)
		star_board.tapped.connect(hit_target)
	game_goal_label=label(Rect2(22,715,180,32),"",16,GOLD,BOLD)
	panel(Rect2(203,728,245,9),PANEL_DARK,5)
	game_goal_fill=panel(Rect2(203,728,1,9),GOLD,5)
	for mark in [5,12]: panel(Rect2(203+245*float(mark)/20-1,726,2,13),CREAM,1)
	update_game_goal()
	label(Rect2(25,756,430,28),"2 moedas/ponto · Sem gastar energia do Felidraco" if game_projection else "Cada ponto vale 2 moedas",16,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(25,800,430,55),"Encerrar e receber recompensa",finish_game,PANEL,CREAM,17,14)

func update_game_goal()->void:
	if not is_instance_valid(game_goal_label) or not is_instance_valid(game_goal_fill): return
	var tier:=Games.medal(game_hits)
	var target:int=[5,12,20,20][tier]
	var name:String=["1ª estrela","2ª estrela","3ª estrela","3 estrelas!"][tier]
	game_goal_label.text=name+": faltam %d" % (target-game_hits) if tier<3 else name
	var col:=Games.medal_color(target)
	game_goal_label.add_theme_color_override("font_color",col)
	game_goal_fill.size.x=clampf(245*float(game_hits)/20.0,1,245)

func choose_target() -> void:
	last_game_target=game_target
	game_target=rng.randi_range(0,8)
	while game_target==last_game_target: game_target=rng.randi_range(0,8)
	game_next=maxf(.40,1.32-float(game_hits)*.033-(game_difficulty-1)*.18)
	if is_instance_valid(star_board): star_board.set_target(game_target,game_next)

func hit_target(i: int) -> void:
	if screen!="game" or game_paused or not app_active or game_kind!="stars" or game_hits>=20: return
	if i!=game_target:
		if is_instance_valid(star_board): star_board.hit(i,false)
		play_game_foley("bump")
		return
	if is_instance_valid(star_board): star_board.hit(i,true)
	game_hits+=1
	update_live_level(game_hits)
	play_game_foley("crystal")
	game_score_label.text="%d pts" % game_hits
	update_game_goal()
	if game_hits>=20: finish_game(); return
	choose_target()

func on_arcade_score(points:int) -> void:
	if screen!="game" or game_paused: return
	if game_kind=="dash":
		game_hits=maxi(0,points)
		update_live_level(Games.dash_points(game_hits))
		return
	game_hits=clampi(points,0,20)
	update_live_level(game_hits)
	if is_instance_valid(game_score_label): game_score_label.text="%d pts" % game_hits
	update_game_goal()

func update_live_level(points:int)->void:
	if game_kind not in Games.LIVE_LEVELS or competition_in_cup: return
	var unlocked:=Games.max_level(points)
	if unlocked<=game_difficulty: return
	game_difficulty=unlocked
	if is_instance_valid(star_board):star_board.set_arena_level(unlocked)
	if is_instance_valid(arcade):
		if arcade.has_method("set_arena_level"):arcade.set_arena_level(unlocked)
		arcade.difficulty=unlocked
		if game_kind=="dash": arcade.run.difficulty=unlocked
	if is_instance_valid(game_level_label):
		game_level_label.text="Fase %d · %s"%[unlocked,Games.phase_name(game_kind,unlocked)]
		game_level_label.tooltip_text=Games.phase_name(game_kind,unlocked)
		game_level_label.add_theme_color_override("font_color",GOLD)
		if DisplayServer.get_name()!="headless":
			game_level_label.pivot_offset=game_level_label.size*.5
			game_level_label.scale=Vector2(1.075,1.075)
			create_tween().bind_node(game_level_label).tween_property(game_level_label,"scale",Vector2.ONE,.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	play_game_foley("level_up",-6)

func next_game_level()->int:
	return maxi(game_difficulty,Games.max_level(pet.element_record(pet.species,game_kind)))

func next_level_button()->String:
	return "Próximo nível · %d"%next_game_level() if next_game_level()>game_initial_difficulty else "Jogar novamente"

func finish_session(session:int) -> void:
	if session==game_session: finish_game()

func finish_game() -> void:
	if screen!="game": return
	settle_dash_exertion()
	game_paused=false
	pet.advance(now())
	if show_loss(): return
	if game_kind in Games.COMPETITIONS and is_instance_valid(arcade):
		competition_result=arcade.result()
		var finished:bool=competition_result.complete
		game_hits=int(competition_result.medals) if finished else 0
		game_record_new=game_hits>game_record_before
		if competition_result.started: pet.reward_game(game_hits,game_kind,arcade.elapsed,not game_projection)
		game_reward=game_hits*2
		if competition_in_cup:
			cup_round_recorded=cup.record_round(game_kind,competition_result)
			if not cup_round_recorded: cup.cancel()
			store_resident_cup(cup_round_recorded and cup.done())
		arcade.active=false
	elif game_kind=="dash" and is_instance_valid(arcade):
		dash_result=arcade.run.snapshot()
		game_hits=int(dash_result.crystals)
		var paid:Dictionary=pet.reward_dash(game_hits,int(dash_result.meters),not game_projection)
		dash_result.merge(paid,true)
		game_reward=int(paid.get("coins",0))
		game_record_new=bool(paid.get("record",false))
		if str(dash_result.reason).is_empty(): dash_result.reason="manual"
		arcade.active=false
	else:
		if is_instance_valid(arcade): arcade.active=false
		game_record_new=game_hits>game_record_before
		pet.reward_game(game_hits,game_kind,game_play_seconds,not game_projection)
		game_reward=game_hits*2
	vocalize("win" if game_hits>0 else "happy")
	if game_reward>0: play_game_foley("coin",-9)
	pet.save()
	game_left=0
	screen="result"
	redraw()

func draw_result() -> void:
	if game_kind in Games.COMPETITIONS:
		draw_competition_result()
		return
	if game_kind=="dash":
		draw_dash_result()
		return
	brand("MAGIA COLETADA")
	var earned:int=Games.medal(game_hits)
	var color:=Games.medal_color(game_hits)
	label(Rect2(25,153,430,48),"Nova marca!" if game_record_new else "Bela aventura!" if game_hits>0 else "Vamos tentar outra vez?",33,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(25,205,430,28),GAME_INFO[game_kind][0]+" · Nível %d · "%game_difficulty+Games.medal_name(game_hits),17,color,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	art=make_art(Rect2(20,238,440,324),pet.species,"pet",4)
	art.stage=pet.growth_stage()
	art.cosmetic_style=pet.worn
	art.mood="laugh" if pet.current_mood()=="happy" and (earned>=2 or (game_hits>0 and pet.learned_preference("game")==game_kind)) else pet.current_mood()
	art.hygiene=pet.needs[1]
	art.health=pet.needs[4]
	art.hunger=pet.needs[0]
	star_row(Rect2(90,564,300,56),earned,true)
	label(Rect2(30,625,420,22),"1 estrela: 5 pts  ·  2: 12 pts  ·  3: 20 pts",13,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	panel(Rect2(30,655,420,93),PANEL,17,color.darkened(.42))
	label(Rect2(35,663,410,34),"%d/20 pontos · +%d moedas" % [game_hits,game_reward],22,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(35,702,410,29),"+%d XP · Projeção · Recorde %d"%[game_hits*3,pet.element_record(pet.species,game_kind)] if game_projection else "+%d XP  ·  Energia %d%%  ·  Recorde %d" % [game_hits*3,roundi(pet.needs[2]),pet.element_record(pet.species,game_kind)],15,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,763,205,49),next_level_button(),func(): start_game(game_kind,next_game_level()),GOLD,BG,17)
	button(Rect2(246,763,206,49),"Mais jogos",open_arcade,TEAL,BG,17)
	score_copy_button=button(Rect2(28,823,205,43),"Compartilhar",open_share_result,GOLD,BG,15)
	button(Rect2(246,823,206,43),"Voltar para casa",func(): screen="house"; room=4; status=growth_announcement if not growth_announcement.is_empty() else "Que aventura!"; growth_announcement=""; redraw(),PANEL,CREAM,15)

func score_caption()->String:
	if game_kind=="dash": return "Encantics ✦ "+pet.pet_name+" · Disparada dos Cristais\n%d cristais e %dm!\n#Encantics #MeuFelidraco"%[game_hits,int(dash_result.get("meters",0))]
	return "Encantics ✦ "+pet.pet_name+" · Felidraco de "+Pet.SPECIES[pet.species].element+"\n"+str(GAME_INFO[game_kind][0])+": %d/20 — %s!\n#Encantics #MeuFelidraco" % [game_hits,Games.medal_name(game_hits)]

func copy_score()->void:
	DisplayServer.clipboard_set(score_caption())
	if is_instance_valid(score_copy_button): score_copy_button.text="Placar copiado!"
	ping()

func draw_settings() -> void:
	brand("PREFERÊNCIAS")
	panel(Rect2(26,172,428,130),PANEL,18)
	menu_icon(Rect2(38,181,38,38),"echo")
	label(Rect2(88,177,205,29),"Todos os sons",19,CREAM,BOLD)
	label(Rect2(88,205,206,20),"Vozes, efeitos e música",13,MUTED)
	button(Rect2(303,182,135,40),"Ligado" if pet.sound else "Desligado",toggle_all_sound,TEAL if pet.sound else PANEL_DARK,BG if pet.sound else CREAM,15)
	label(Rect2(88,239,211,28),"Música ambiente",19,CREAM,BOLD)
	label(Rect2(88,267,210,21),"Trilha do lar e dos jogos",13,MUTED)
	button(Rect2(303,242,135,40),"Ligada" if music_enabled else "Desligada",toggle_music,TEAL if music_enabled else PANEL_DARK,BG if music_enabled else CREAM,15)
	panel(Rect2(26,314,428,170),PANEL,18)
	menu_icon(Rect2(38,321,44,44),"game")
	label(Rect2(90,323,340,32),"Interação por toque",20,CREAM,BOLD)
	label(Rect2(42,373,385,23),"Carícias acalmam; cutucadas irritam.",15,CREAM)
	label(Rect2(42,424,240,48),"Reduzir movimento",17,CREAM,BOLD)
	var motion_toggle:=button(Rect2(290,424,148,48),"Ligado" if reduce_motion else "Desligado",toggle_home_motion,TEAL if reduce_motion else PANEL_DARK,BG if reduce_motion else CREAM,15)
	enable_home_focus(motion_toggle)
	panel(Rect2(26,496,428,110),PANEL,18)
	menu_icon(Rect2(38,501,42,42),"egg")
	label(Rect2(88,502,348,28),"Progresso",19,CREAM,BOLD)
	label(Rect2(88,530,350,20),"Cópia automática guardada no aparelho.",14,MUTED)
	button(Rect2(42,554,396,42),"Salvar agora",func(): pet.advance(now()); pet.save(); home(),TEAL,BG,15)
	panel(Rect2(26,618,428,119),PANEL,18)
	menu_icon(Rect2(38,622,44,44),"heart")
	label(Rect2(90,622,348,31),"Progresso e privacidade",20,CREAM,BOLD)
	label(Rect2(90,653,348,22),"Cópia de segurança e conexão opcional",14,MUTED)
	button(Rect2(42,684,396,44),"Abrir configurações  ›",open_progress,PANEL_DARK,TEAL,15)
	button(Rect2(27,750,426,65),"Voltar para casa",func(): screen="house"; redraw(),GOLD,BG,20)
	footer("Encantics • Versão "+str(ProjectSettings.get_setting("application/config/version","")).trim_suffix(".0"))

func load_music_preference()->void:
	var cfg:=ConfigFile.new()
	cfg.load(preferences_path)
	music_enabled=bool(cfg.get_value("audio","music",true))

func load_home_preferences()->void:
	var cfg:=ConfigFile.new()
	reduce_motion=cfg.load(preferences_path)==OK and HomeFeedback.reduce_motion(cfg)

func toggle_home_motion()->void:
	var cfg:=ConfigFile.new()
	var loaded:=cfg.load(preferences_path)
	if loaded not in [OK,ERR_FILE_NOT_FOUND]: return
	cfg.set_value("display","reduce_motion",not reduce_motion)
	if cfg.save(preferences_path)!=OK: return
	reduce_motion=not reduce_motion
	play_game_foley("toggle",-20)
	redraw()

func toggle_music()->void:
	music_enabled=not music_enabled
	play_game_foley("toggle",-20)
	var cfg:=ConfigFile.new()
	cfg.load(preferences_path)
	cfg.set_value("audio","music",music_enabled)
	cfg.save(preferences_path)
	sync_soundscape()
	redraw()

func toggle_all_sound()->void:
	pet.sound=not pet.sound
	if pet.sound: play_game_foley("toggle",-20)
	if not pet.sound:
		for fx in foley_players: fx.stop()
		voice_player.stop()
		meal_player.stop()
		sound_player.stop()
	pet.save()
	sync_soundscape()
	redraw()

func load_legacy_growth_preference()->void:
	# Read the former choice only to preserve the phase of old v7-v9 saves.
	# No setting toggles or influences new gameplay.
	var cfg:=ConfigFile.new()
	cfg.load(preferences_path)
	pet.legacy_fast_growth=bool(cfg.get_value("parents","child_mode",true))

func open_progress()->void:
	progress_notice=""
	confirm_import=false
	screen="progress"
	redraw()

func open_parents_gate(target:String)->void:
	if target not in ["echo","network","share"]: return
	consent_back=screen if screen!="parent_gate" else consent_back
	parent_gate_target=target
	parent_unlocked=false
	consent_scope=""
	gate_a=rng.randi_range(6,9)
	gate_b=rng.randi_range(5,9)
	gate_options=[gate_a+gate_b,gate_a+gate_b+2,gate_a+gate_b-3]
	gate_options.shuffle()
	gate_notice=""
	screen="parent_gate"
	redraw()

func enter_parents_target()->void:
	match parent_gate_target:
		"echo": open_echo()
		"network": open_network(network_return)
		"share":
			parent_unlocked=false
			consent_scope=""
			screen="photo"
			redraw()
			perform_share()

func answer_gate(value:int)->void:
	if screen!="parent_gate" or not app_active: return
	if value==gate_a+gate_b:
		parent_unlocked=true
		consent_scope=parent_gate_target
		enter_parents_target()
	else:
		open_parents_gate(parent_gate_target)
		gate_notice="Não foi dessa vez. Tente outra continha."
		redraw()

func draw_parent_gate()->void:
	brand("AUTORIZAÇÃO PONTUAL")
	panel(Rect2(26,200,428,300),PANEL,18)
	label(Rect2(42,232,396,34),"Para um responsável responder:",19,CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(42,282,396,60),"Quanto é %d + %d?" % [gate_a,gate_b],40,GOLD,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(gate_options.size()):
		var value:int=gate_options[i]
		button(Rect2(52+i*132,382,116,72),str(value),func(): answer_gate(value),TEAL,BG,28)
	if not gate_notice.is_empty():
		label(Rect2(42,522,396,28),gate_notice,16,Color("#f3aaa0"),BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var explanation:String={"echo":"O Eco usa o microfone apenas nesta brincadeira.\nA voz não sai do aparelho.","network":"A Rede Encantada é opcional.\nVocê pode continuar jogando offline.","share":"O compartilhamento abre outro aplicativo.\nEnvie a legenda apenas se quiser."}.get(parent_gate_target,"")
	label(Rect2(42,580,396,62),explanation,16,MUTED,REG,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(27,750,426,65),"Voltar",func(): screen=consent_back; redraw(),GOLD,BG,20)

func restore_progress()->void:
	if not confirm_import:
		confirm_import=true
		progress_notice="Restaurar substitui o progresso atual. Confirme abaixo."
		redraw()
		return
	confirm_import=false
	progress_notice="Cópia importada. Bem-vindo de volta!" if pet.import_backup("user://encantics_copia.json",now()) else "Nenhuma cópia válida encontrada."
	redraw()

func draw_progress()->void:
	brand("PROGRESSO E PRIVACIDADE")
	panel(Rect2(26,178,428,150),PANEL,18)
	label(Rect2(42,190,396,34),"Seu Felidraco está seguro",21,CREAM,BOLD)
	world_wrap(Rect2(42,232,396,90),"Todos jogam com as mesmas regras. O guardião cuida do Felidraco nas pausas, ele sempre pode se recuperar e você não perde seu amigo por ficar longe.",16,MUTED)
	panel(Rect2(26,334,428,206),PANEL,18)
	label(Rect2(42,346,396,30),"Cópia de segurança",20,CREAM,BOLD)
	label(Rect2(42,380,396,24),"Guarde ou restaure o progresso deste aparelho.",14,MUTED)
	button(Rect2(42,413,192,52),"Exportar cópia",func(): progress_notice="Cópia guardada neste aparelho." if pet.export_backup("user://encantics_copia.json") else "Não foi possível exportar."; confirm_import=false; redraw(),TEAL,BG,15)
	button(Rect2(246,413,192,52),"Confirmar restauração" if confirm_import else "Importar cópia",restore_progress,PANEL_DARK,TEAL,13)
	if not progress_notice.is_empty():
		world_wrap(Rect2(42,476,396,54),progress_notice,14,GOLD,BOLD)
	panel(Rect2(26,556,428,123),PANEL,18)
	label(Rect2(42,563,396,31),"Rede Encantada",20,CREAM,BOLD)
	label(Rect2(42,594,396,22),"Desativada na edição de testes." if age_test_mode else "Conexão opcional com autorização pontual.",14,MUTED)
	var network_button:=button(Rect2(42,625,396,44),"Somente offline" if age_test_mode else "Abrir rede  ›",func(): open_network("progress"),PANEL_DARK,TEAL,15)
	network_button.disabled=age_test_mode
	button(Rect2(27,700,426,60),"Voltar às preferências",func(): screen="settings"; redraw(),GOLD,BG,20)
	footer("Encantics • Versão "+str(ProjectSettings.get_setting("application/config/version","")).trim_suffix(".0"))

func mobile_motion()->bool:
	return OS.get_name() in ["Android","iOS"]

# Old saved sensor preferences are intentionally ignored. Keep the no-op API
# for diagnostic scripts; gameplay never consumes accelerometer or gyro data.
func load_motion_preference()->void:
	motion_enabled=false

func toggle_motion()->void:
	motion_enabled=false

func update_motion(_delta:float)->void:
	pass

func feed_motion(_accel:Vector3,_gyro:Vector3,_gravity:Vector3,_delta:float)->Dictionary:
	return {"available":false,"lean":0.0,"pitch":0.0,"wobble":0.0,"fall":false}

func demo_balance()->void:
	if not pet.born: return
	screen="house"
	redraw()
	if not is_instance_valid(art) or not is_instance_valid(art.world) or not art.world.request_balance_demo():
		feedback("O Felidraco precisa estar acordado, saudável e descansado para brincar.",false)

func on_world_balance(phase:String)->void:
	if screen!="house" or not is_instance_valid(art): return
	if phase=="idle":
		art.mood=display_mood()
		if is_instance_valid(mood_label): mood_label.text=MOOD_LABELS.get(art.mood,"Contente")
		feedback("Pronto! De volta ao equilíbrio.",false)
		return
	var mood_key:="balance_angry" if phase=="angry" else phase
	art.mood=mood_key
	if is_instance_valid(mood_label): mood_label.text=MOOD_LABELS.get(mood_key,"Contente")
	feedback(Personality.text(mood_key,pet.species),false)
	if phase=="angry":pet_says("Você me deixou tonto, tô irritado!",true)
	elif phase=="dizzy":pet_says("Ufa… tá tudo girando!",true)
	if phase=="fall": play_game_foley("landing",-5)
	vocalize({"sway":"wobble","fall":"fall","dizzy":"dizzy","rise":"rise","angry":"angry"}.get(phase,"happy"))
	voice_next=elapsed+5

func open_network(back: String="settings") -> void:
	if age_test_mode: return
	if not parent_unlocked or consent_scope not in ["","network"]:
		network_return=back
		open_parents_gate("network")
		return
	network_return=back
	consent_scope="network"
	screen="network"
	# A prior successful check is not a guarantee of current connectivity.
	network.state="idle" if Network.valid_base(network.base_url) else "unconfigured"
	redraw()

func refresh_network() -> void:
	if screen=="network" and is_inside_tree(): redraw()

func draw_network() -> void:
	brand("REDE ENCANTADA")
	label(Rect2(30,158,420,42),"Conexão com o mundo",27,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	var state:String=network.state
	var info:Dictionary={
		"unconfigured":["Servidor não configurado","Aguardando publicação da API.","O jogo continua disponível offline.",MUTED],
		"idle":["Pronto para conectar","Toque abaixo para verificar o servidor.","Nenhuma conexão automática.",GOLD],
		"checking":["Verificando conexão…","Aguarde a resposta do servidor.","Limite de espera: 5 segundos.",GOLD],
		"online":["Conexão confirmada","A Rede Encantada respondeu corretamente.","Você pode continuar cuidando do Felidraco.",TEAL],
		"offline":["Não foi possível conectar","Confira a internet e tente novamente.","Você pode jogar offline normalmente.",Color("#f3aaa0")],
		"unavailable":["Servidor indisponível","A resposta não pôde ser validada.","Você pode jogar offline normalmente.",Color("#f3aaa0")],
		"maintenance":["Rede em manutenção","O servidor está temporariamente em pausa.","Seu Felidraco continua disponível.",GOLD],
		"incompatible":["Protocolo incompatível","Uma atualização da rede será necessária.","O cuidado offline não será afetado.",Color("#f3aaa0")]
	}
	var data:Array=info.get(state,info.idle)
	var tint:Color=data[3]
	panel(Rect2(27,217,426,239),PANEL,24,tint.darkened(.55),true)
	panel(Rect2(197,236,86,86),PANEL_DARK,43,tint)
	menu_icon(Rect2(205,244,70,70),"network")
	label(Rect2(38,332,404,39),data[0],23,tint,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(38,378,404,28),data[1],15,CREAM,REG,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(38,414,404,26),data[2],14,MUTED,REG,HORIZONTAL_ALIGNMENT_CENTER)
	var check_button:=button(Rect2(28,476,424,60),"Verificando…" if state=="checking" else "Testar conexão",func(): network.check_connection(),TEAL,BG,20)
	check_button.disabled=state in ["checking","unconfigured"]
	icon_button(Rect2(28,553,424,55),"Mural de eventos e notícias  ›","mural",open_world,GOLD,BG,18)
	icon_button(Rect2(28,620,206,55),"Conta Encantada","account",open_account,TEAL,BG,16)
	icon_button(Rect2(246,620,206,55),"Cofre Encantado","vault",open_cloud,PANEL,TEAL,16)
	icon_button(Rect2(28,687,206,55),"Arena Encantada","duel",func(): open_ranking("network"),GOLD,BG,16)
	icon_button(Rect2(246,687,206,55),"Amizades  ›","wave",open_social,TEAL,BG,17)
	button(Rect2(28,772,424,58),"Voltar",func(): screen=network_return; redraw(),GOLD,BG,20)
	footer("Progresso e voz continuam no celular")

func open_world(back:String="network") -> void:
	world_return=back
	world_tab="events"
	world_notice=""
	screen="world"
	world_refresh=0.0
	redraw()
	world_feed.fetch_feed()

func refresh_world() -> void:
	if screen=="world" and is_inside_tree(): redraw()

func world_view_key() -> String:
	var key:String="fresh" if world_feed.fresh() else str(world_feed.state)+":stale"
	for event in world_feed.events:
		key+=":"+str(world_feed.event_open(event))
	return key

func world_back() -> void:
	if world_return=="daily": open_daily()
	else: open_network(network_return)

func world_fetch() -> void:
	world_notice=""
	world_feed.fetch_feed()

func world_claim(id:String) -> void:
	if not app_active: return
	var event:Dictionary=world_feed.reward_event(id)
	if event.is_empty():
		world_notice="Atualize o mural para confirmar o evento."
	elif pet.claim_world_reward(event):
		world_notice="+%d moedas recebidas!" % int(WorldFeed.REWARDS[event.reward])
	elif id in pet.world_claimed:
		world_notice="Você já recebeu este presente."
	elif pet.save_error:
		world_notice="Não foi possível salvar. Tente novamente."
	else:
		world_notice="Complete o requisito do evento."
	redraw()

func world_date(epoch:int) -> String:
	var d:=Time.get_datetime_dict_from_unix_time(epoch)
	return "%02d/%02d/%04d" % [d.day,d.month,d.year]

func world_wrap(rect:Rect2, value:String, fs:int=16, color:Color=MUTED, font:Font=REG) -> Label:
	var l:=label(rect,value,fs,color,font)
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.max_lines_visible=3
	l.vertical_alignment=VERTICAL_ALIGNMENT_TOP
	return l

# Older published news can keep its wording in storage; only adapt its display.
func world_felidraco_text(value:String)->String:
	var pattern:=RegEx.create_from_string("\\b(Dracos|Draco|DRACOS|DRACO)\\b")
	var replacements:={"Dracos":"Felidracos","Draco":"Felidraco","DRACOS":"FELIDRACOS","DRACO":"FELIDRACO"}
	var matches:=pattern.search_all(value)
	matches.reverse()
	for hit in matches:
		value=value.substr(0,hit.get_start())+str(replacements[hit.get_string()])+value.substr(hit.get_end())
	return value

func draw_world() -> void:
	world_clock_key=world_view_key()
	brand("REDE ENCANTADA")
	label(Rect2(30,158,420,39),"Mural do Reino",29,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,209,206,47),"Eventos",func(): world_tab="events"; world_notice=""; redraw(),TEAL if world_tab=="events" else PANEL, BG if world_tab=="events" else CREAM,18)
	button(Rect2(246,209,206,47),"Notícias",func(): world_tab="news"; world_notice=""; redraw(),TEAL if world_tab=="news" else PANEL,BG if world_tab=="news" else CREAM,18)
	var feed_state:String=world_feed.state
	var fresh:bool=world_feed.fresh()
	var state_message:Dictionary={"idle":"Toque em atualizar para abrir o mural.","checking":"Buscando novidades…","offline":"Sem conexão. Cuide do Felidraco normalmente.","unavailable":"Mural indisponível. Tente novamente.","maintenance":"O mural está em manutenção.","incompatible":"Atualize o jogo para acessar o mural.","unconfigured":"Servidor ainda não configurado.","stale":"Mural desatualizado. Atualize para resgatar."}
	var msg:String="Mural atualizado • horário do servidor (UTC)" if fresh else state_message.get(feed_state,"Mural desatualizado. Atualize para resgatar.")
	if not fresh and world_feed.has_snapshot and feed_state!="checking": msg="Última leitura • resgates indisponíveis"
	panel(Rect2(28,268,424,39),PANEL_DARK,10,Color("#50676a"))
	label(Rect2(36,272,408,31),msg,14,TEAL if fresh else GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var items:Array=world_feed.events if world_tab=="events" else world_feed.news
	if items.is_empty():
		panel(Rect2(28,325,424,315),PANEL,20,Color("#52686b"))
		menu_icon(Rect2(193,349,94,94),"mural")
		label(Rect2(43,458,394,45),"Nenhum evento" if world_tab=="events" and fresh else "Nenhuma novidade" if fresh else "Portal do reino",24,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
		label(Rect2(42,512,396,30),"Volte mais tarde!" if fresh else "Atualize quando estiver conectado.",17,MUTED,REG,HORIZONTAL_ALIGNMENT_CENTER)
	else:
		for index in range(mini(2,items.size())):
			var item:Dictionary=items[index]
			var y:=322+index*208
			var is_event:=world_tab=="events"
			panel(Rect2(28,y,424,198),PANEL,18,Color("#8d815f") if is_event else Color("#526c70"),true)
			menu_icon(Rect2(40,y+9,42,42),"daily" if is_event else "book")
			label(Rect2(83,y+10,349,28),world_felidraco_text(item.title),18,CREAM,BOLD)
			if is_event:
				var opened:bool=world_feed.event_open(item)
				var state_label:="ATIVO" if opened else "EM BREVE" if fresh and world_feed.current_time()<item.starts_at else "ENCERRADO" if fresh else "SEM CONFIRMAÇÃO"
				label(Rect2(83,y+37,350,23),state_label+" • "+world_date(item.starts_at)+" a "+world_date(item.ends_at),12,TEAL if opened else GOLD,BOLD)
				world_wrap(Rect2(43,y+65,394,59),world_felidraco_text(item.body),15,MUTED)
				var known:bool=WorldFeed.REWARDS.has(item.reward)
				var claimed:bool=item.id in pet.world_claimed
				var eligible:bool=known and pet.world_reward_eligible(item.reward)
				var reward_label:="Recebido" if claimed else "Atualize o mural" if not fresh else "Em breve" if not opened else "Atualize o jogo" if not known else "Adote um Felidraco" if not pet.born else "Complete o desafio" if not eligible else "Resgatar +%d moedas" % int(WorldFeed.REWARDS[item.reward])
				var b:=button(Rect2(43,y+134,394,49),reward_label,world_claim.bind(item.id),GOLD,BG,16)
				b.disabled=claimed or not opened or not eligible
			else:
				label(Rect2(83,y+37,350,23),world_date(item.published_at),13,TEAL,BOLD)
				world_wrap(Rect2(43,y+69,394,104),world_felidraco_text(item.body),18,CREAM)
	label(Rect2(30,742,420,28),world_notice,14,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var update:=button(Rect2(28,777,205,58),"Atualizando…" if feed_state=="checking" else "Atualizar mural",world_fetch,TEAL,BG,17)
	update.disabled=feed_state in ["checking","unconfigured"]
	button(Rect2(246,777,206,58),"Voltar",world_back,GOLD,BG,18)
	footer("Presentes do protótipo • sem conta ou envio de dados")

func open_account() -> void:
	account_mode="menu"
	account_copied=false
	screen="account"
	if not account.active(): account.forget_session()
	redraw()
	account.check_status()

func refresh_account() -> void:
	if screen!="account" or not is_inside_tree(): return
	if account.state in ["signed_in","logged_out","logout_local","deleted","bad_session"]: account_mode="menu"
	redraw()

func begin_account() -> void:
	if account.generate_code():
		account_mode="create"
		account_copied=false
		redraw()

func account_copy() -> void:
	if account.pending_code!="":
		DisplayServer.clipboard_set(account.pending_code)
		account_copied=true
		redraw()

func account_cancel_form() -> void:
	if is_instance_valid(account_input): account_input.clear()
	account.clear_pending()
	account_mode="menu"
	redraw()

func account_submit() -> void:
	if not is_instance_valid(account_input): return
	var code:=account_input.text
	account_input.clear()
	if account_mode=="delete": account.delete_account(code)
	else: account.login(code)
	code=""

func account_input_field(rect:Rect2) -> void:
	account_input=LineEdit.new()
	account_input.position=rect.position
	account_input.size=rect.size
	account_input.secret=true
	account_input.max_length=74
	account_input.placeholder_text="Cole seu código ECA1-..."
	account_input.add_theme_font_override("font",REG)
	account_input.add_theme_font_size_override("font_size",18)
	account_input.add_theme_stylebox_override("normal",StyleBoxFlat.new())
	account_input.add_theme_color_override("font_color",CREAM)
	var style:=StyleBoxFlat.new()
	style.bg_color=PANEL_DARK
	style.set_corner_radius_all(12)
	style.set_border_width_all(1)
	style.border_color=TEAL.darkened(.3)
	style.content_margin_left=10
	style.content_margin_right=10
	account_input.add_theme_stylebox_override("normal",style)
	content.add_child(account_input)

func draw_account() -> void:
	brand("CONTA ENCANTADA")
	label(Rect2(26,158,428,44),"Seu portal pessoal",28,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	var busy:bool=account.operation!=""
	var msg:Dictionary={"idle":"Conexão opcional","checking":"Aguarde a resposta…","ready":"Piloto disponível","disabled":"Contas ainda indisponíveis","signed_in":"Conta conectada","verified":"Sessão confirmada","logged_out":"Sessão encerrada","logout_local":"Saiu neste aparelho; sessão expira em até 30 min.","deleted":"Conta excluída","bad_session":"Sessão expirada. Entre novamente.","bad_code":"Código inválido ou não corresponde à conta.","rate_limited":"Muitas tentativas. Aguarde 1 minuto.","full":"Limite do piloto atingido.","offline":"Sem conexão. Tente novamente.","invalid_reply":"Resposta não validada.","unconfigured":"Servidor não configurado"}
	panel(Rect2(28,212,424,47),PANEL_DARK,12,Color("#58746c"))
	label(Rect2(35,218,410,33),str(msg.get(account.state,"Conexão opcional")),14,TEAL if account.available else GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	if account_mode=="create" and account.pending_code!="":
		panel(Rect2(28,280,424,375),PANEL,20,Color("#a38b61"))
		label(Rect2(42,293,396,33),"Guarde este código secreto",22,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		world_wrap(Rect2(49,337,382,62),"É sua única forma de recuperar a conta. Não compartilhe. Guarde em lugar privado antes de criar.",16,CREAM)
		var key:String=account.pending_code
		label(Rect2(42,403,396,23),"ECA1-",16,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		for i in range(4):
			label(Rect2(42,431+i*28,396,26),key.substr(5+i*16,16),19,CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		var copy_button:=button(Rect2(43,552,394,48),"Código copiado" if account_copied else "Copiar código",account_copy,TEAL,BG,17)
		copy_button.disabled=busy
		label(Rect2(40,610,400,27),"Sem e-mail, sem recuperação alternativa.",14,MUTED,REG,HORIZONTAL_ALIGNMENT_CENTER)
		var create:=button(Rect2(28,675,424,57),"Já guardei o código • Criar conta",func(): account.register(),GOLD,BG,17)
		create.disabled=busy or not account.available
		var cancel:=button(Rect2(28,755,424,58),"Cancelar",account_cancel_form,PANEL,CREAM,18)
		cancel.disabled=busy
	elif account_mode in ["login","delete"]:
		panel(Rect2(28,280,424,345),PANEL,20,Color("#927b61") if account_mode=="delete" else Color("#58746c"))
		label(Rect2(43,295,394,40),"Excluir conta?" if account_mode=="delete" else "Entre com seu código",23,GOLD,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
		world_wrap(Rect2(43,350,394,92),"A exclusão é permanente; não apaga o Felidraco local. Confirme com seu código secreto." if account_mode=="delete" else "Cole o código que você guardou ao criar a Conta Encantada.",17,CREAM)
		account_input_field(Rect2(43,448,394,56))
		var submit:=button(Rect2(43,529,394,57),"Excluir definitivamente" if account_mode=="delete" else "Entrar",account_submit,Color("#e6a3a0") if account_mode=="delete" else GOLD,BG,18)
		submit.disabled=busy or not account.available
		account_input.editable=not busy
		var back:=button(Rect2(28,755,424,58),"Cancelar",account_cancel_form,PANEL,CREAM,18)
		back.disabled=busy
	elif account.active():
		panel(Rect2(28,280,424,278),PANEL,20,Color("#699d88"))
		menu_icon(Rect2(196,294,88,88),"account")
		label(Rect2(43,382,394,42),"Conta conectada",25,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
		label(Rect2(43,434,394,28),"ID: "+account.account_id.substr(0,16),15,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		label(Rect2(43,470,394,27),account.account_id.substr(16),15,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		label(Rect2(43,512,394,26),"Sessão temporária • sem sincronização",14,MUTED,REG,HORIZONTAL_ALIGNMENT_CENTER)
		var verify:=button(Rect2(28,575,424,49),"Verificar sessão",func(): account.verify(),TEAL,BG,17)
		verify.disabled=busy
		var logout:=button(Rect2(28,637,424,49),"Sair da conta",func(): account.logout(),GOLD,BG,17)
		logout.disabled=busy
		var deletion:=button(Rect2(28,700,424,44),"Excluir conta",func(): account_mode="delete"; redraw(),PANEL,Color("#f2aeaa"),16)
		deletion.disabled=busy
		var back:=button(Rect2(28,755,424,58),"Voltar",func(): open_network(network_return),PANEL,CREAM,18)
		back.disabled=busy
	else:
		panel(Rect2(28,280,424,250),PANEL,20,Color("#58746c"))
		menu_icon(Rect2(196,293,88,88),"account")
		label(Rect2(43,385,394,38),"Crie sua identidade mágica",23,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
		world_wrap(Rect2(48,433,384,84),"Sem nome real, e-mail ou telefone. O acesso usa um código secreto; o progresso do Felidraco continua local.",16,MUTED)
		var create:=button(Rect2(28,550,424,55),"Criar Conta Encantada",begin_account,GOLD,BG,19)
		create.disabled=busy or not account.available
		var login:=button(Rect2(28,618,424,55),"Já tenho um código",func(): account_mode="login"; redraw(),TEAL,BG,18)
		login.disabled=busy or not account.available
		var retry:=button(Rect2(28,686,424,46),"Verificar disponibilidade",func(): account.check_status(),PANEL,TEAL,16)
		retry.disabled=busy
		button(Rect2(28,755,424,58),"Voltar",func(): open_network(network_return),PANEL,CREAM,18)
	footer("Conta opcional • nada do Felidraco vai para o servidor")

func open_cloud() -> void:
	# Prototype preview only. Opening this screen never makes a request.
	cloud_summary.clear()
	cloud_notice=""
	screen="cloud"
	redraw()

func preview_cloud_archive() -> void:
	# Build a transient copy in memory. No file creation, network or credentials.
	var egg:Variant=null
	if incubation_species>=0:
		egg={"species":incubation_species,"elapsed":incubation_elapsed,"legacy":not pet.pending_legacy.is_empty(),"duration":INCUBATION_SECONDS}
	var raw:=CloudArchive.pack(pet,egg)
	cloud_summary=CloudArchive.summary(CloudArchive.parse_archive(raw))
	cloud_notice="Cópia local validada em memória." if not cloud_summary.is_empty() else "Nenhum progresso compatível para simular."
	redraw()

func draw_cloud() -> void:
	brand("COFRE ENCANTADO")
	label(Rect2(28,154,424,46),"Sua história, protegida",27,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	panel(Rect2(28,215,424,198),PANEL,22,Color("#708b81"))
	menu_icon(Rect2(191,222,98,98),"vault")
	label(Rect2(40,318,400,38),"Salvamento em desenvolvimento",19,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	world_wrap(Rect2(45,357,390,50),"O envio e a restauração online estão desativados nesta versão.",15,MUTED).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	panel(Rect2(28,427,424,190),PANEL_DARK,18,Color("#57756c"))
	label(Rect2(44,438,392,30),"O cofre vai proteger",20,CREAM,BOLD)
	for i in range(4):
		var texts=["Felidracos, idade e estados de cuidado","Ovos, gerações e memórias","Moedas, itens, recordes e jardim","Cópias com revisão, sem sobrescrever"]
		label(Rect2(44,475+i*31,390,29),"• "+texts[i],15,TEAL if i==3 else CREAM,REG)
	var detail:="Simule sem enviar nada ao servidor." if cloud_summary.is_empty() else "%d Felidracos • %d memórias • %d moedas%s" % [int(cloud_summary.dracos),int(cloud_summary.memories),int(cloud_summary.coins)," • ovo" if cloud_summary.egg else ""]
	label(Rect2(34,628,412,32),detail,15,CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var preview:=button(Rect2(28,666,424,55),"Validar cópia local (simulação)",preview_cloud_archive,TEAL,BG,17)
	preview.disabled=CloudClient.RELEASED
	label(Rect2(31,727,418,27),cloud_notice,13,MUTED,REG,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,772,424,58),"Voltar à Rede Encantada",func(): open_network(network_return),GOLD,BG,18)
	footer("Nada é enviado • sem sincronização automática")

func home() -> void:
	if show_loss(): return
	screen="house" if pet.born else "select"
	status=""
	redraw()

func growth_hint() -> String:
	if pet.ready_to_depart(): return "Jornada completa  ›"
	if pet.growth_stage()>=Pet.GROWTH_STAGES.size()-1: return "Jornada: "+pet.format_age(pet.growth_remaining(),true)+"  ›"
	return "Próxima fase: "+pet.format_age(pet.growth_remaining(),true)+"  ›"

func open_growth() -> void:
	age_test_notice=""
	screen="growth"
	redraw()

func select_test_age(stage_index:int)->bool:
	# This capability does not exist in the normal Android export. Only
	# chronological age changes; inventory, genetics, needs and bonds stay intact.
	if not age_test_mode or screen!="growth" or not pet.born or stage_index<0 or stage_index>=Pet.GROWTH_THRESHOLDS.size() or not pet.pending_legacy.is_empty() or not pet.pending_loss.is_empty():
		return false
	var previous:float=pet.growth_seconds
	pet.growth_seconds=float(Pet.GROWTH_THRESHOLDS[stage_index])
	if not pet.save():
		pet.growth_seconds=previous
		pet.sync_current()
		age_test_notice="Não foi possível salvar. Tente novamente."
		redraw()
		return false
	growth_announcement=""
	home()
	return true

func draw_growth() -> void:
	brand("TESTE DE IDADE · OFFLINE" if age_test_mode else "CRESCIMENTO DO FELIDRACO")
	label(Rect2(25,151,430,40),pet.pet_name+" está crescendo",26,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(25,194,430,28),str(pet.profile().trait)+" • Vínculo "+str(floori(pet.bond))+"% • "+pet.format_age(pet.growth_seconds),16,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var current:int=pet.growth_stage()
	for i in range(Pet.GROWTH_STAGES.size()):
		var y:=239+i*102
		var highlight:=i==current
		var unlocked:=age_test_mode or i<=current
		var col:=TEAL if highlight else GOLD if unlocked else MUTED
		panel(Rect2(28,y,424,94),PANEL if highlight else PANEL_DARK,15,col if highlight else Color("#426069"))
		var mini=make_art(Rect2(38,y+4,81,82),pet.species,"pet_icon")
		mini.stage=i
		label(Rect2(130,y+7,208 if age_test_mode else 307,29),Pet.GROWTH_STAGES[i],20,CREAM if unlocked else MUTED,BOLD)
		if age_test_mode:
			var pick:=button(Rect2(342,y+6,96,46),"Testar",func(): select_test_age(i),TEAL if highlight else GOLD,BG,15,9)
			pick.accessibility_name="Testar idade: "+Pet.GROWTH_STAGES[i]
		var line:String="Fase atual • "+str(pet.milestones()[i]) if highlight else str(pet.milestones()[i]) if age_test_mode else "Concluída • "+str(pet.milestones()[i]) if unlocked else "A partir de "+str(pet.milestones()[i])
		label(Rect2(130,y+34,304,21),line,13,col,BOLD)
		label(Rect2(130,y+55,304,18),Personality.stage_hint(pet.species,i),12,MUTED)
		panel(Rect2(130,y+78,294,7),Color("#34535b"),4)
		var amount:float=1.0 if i<current else pet.growth_progress() if highlight else 0.0
		if amount>0: panel(Rect2(130,y+78,maxf(1,294*amount),7),col,4)
	if age_test_mode:
		label(Rect2(25,748,430,36),age_test_notice if not age_test_notice.is_empty() else "Escolha uma idade para voltar à casa e testar.",14,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	elif pet.ready_to_depart():
		button(Rect2(28,750,424,35),"Celebrar a jornada (opcional)  ›",ask_departure,GOLD,BG,14,9)
	else:
		label(Rect2(25,752,430,28),"Às 100h você pode celebrar uma nova jornada.",14,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,792,424,57),"Voltar para casa",home,TEAL,BG,19)
	footer("Idade fixa até a próxima escolha • Dados de teste" if age_test_mode else "O tempo de crescimento pausa fora do jogo.")

func open_collection() -> void:
	var old_memories:int=pet.legacy.size()
	pet.advance(now())
	if show_loss(): return
	collection_notice="O santuário sofreu uma perda. Veja Memórias." if inactive_loss_notice or pet.legacy.size()>old_memories else ""
	inactive_loss_notice=false
	pet.save()
	screen="collection"
	redraw()

func select_collection(index:int) -> void:
	if pet.owns(index):
		if pet.switch_to(index,now()):
			pet.save()
			attention_elapsed=0
			emotion_until=0
			room=0
			home()
		return
	if incubation_species>=0 and incubation_species!=index:
		collection_notice="Conclua o ovo em incubação primeiro."
		redraw()
		return
	if pet.coins<Pet.EGG_PRICE:
		collection_notice="Ganhe mais moedas nos minijogos ou no Diário."
		redraw()
		return
	selected=index
	start_incubation()

func collection_action(slot:int) -> void:
	if pet.collection.has(str(slot)): visit_slot(slot)
	else: open_egg_shop()

func visit_slot(slot:int) -> void:
	if pet.switch_slot(slot,now()):
		pet.save()
		attention_elapsed=0
		emotion_until=0
		room=0
		home()
	else:
		if not show_loss(): redraw()

func open_egg_shop() -> void:
	if pet.free_slot()<0:
		collection_notice="Seu santuário está cheio."
		redraw()
		return
	if incubation_species>=0: selected=incubation_species
	else:
		for i in range(Pet.SPECIES.size()):
			if not pet.owns(i): selected=i; break
	screen="egg_shop"
	redraw()

func open_memorial() -> void:
	memorial_page=0
	screen="memorial"
	redraw()

func memorial_move(step:int) -> void:
	memorial_page=maxi(0,mini(maxi(0,ceili(float(pet.legacy.size())/5.0)-1),memorial_page+step))
	redraw()

func draw_memorial() -> void:
	brand("ÁLBUM DE MEMÓRIAS")
	label(Rect2(25,151,430,44),"Felidracos que fizeram história",26,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(25,197,430,27),"%d lembrança%s" % [pet.legacy.size(),"" if pet.legacy.size()==1 else "s"],16,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	if pet.legacy.is_empty():
		var m=make_art(Rect2(55,255,370,335),pet.species,"farewell",3)
		m.stage=4
		label(Rect2(28,608,424,40),"As futuras gerações estarão aqui.",18,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	else:
		for i in range(5):
			var index:int=pet.legacy.size()-1-(memorial_page*5+i)
			if index<0: break
			var d:Dictionary=pet.legacy[index]
			var y:=241+i*101
			panel(Rect2(28,y,424,93),PANEL,16,GOLD)
			var icon=make_art(Rect2(39,y+5,85,83),int(d.species),"pet_icon")
			icon.stage=pet.growth_stage_for(float(d.growth_seconds))
			var lost:bool=d.get("outcome","journey")=="neglect"
			if lost: icon.modulate=Color("#b8bac7")
			label(Rect2(135,y+7,301,29),str(d.name),22,CREAM,BOLD)
			label(Rect2(135,y+40,301,24),Pet.SPECIES[int(d.species)].element+" • Geração "+str(d.generation),15,GOLD,BOLD)
			var favorite:=Habits.preference(d.get("habits",{}),"game")
			var memory_line:String=("Uma lembrança • " if lost else "Jornada • ")+pet.format_age(float(d.growth_seconds))
			if not favorite.is_empty(): memory_line+=" • "+str(GAME_INFO[favorite][0])
			label(Rect2(135,y+66,301,20),memory_line,12,Color("#e7a0a0") if lost else MUTED)
	if pet.legacy.size()>5:
		var prev:=button(Rect2(28,759,114,41),"Anterior",func(): memorial_move(-1),PANEL,CREAM,13,10)
		prev.disabled=memorial_page==0
		var more:=button(Rect2(338,759,114,41),"Próxima",func(): memorial_move(1),PANEL,CREAM,13,10)
		more.disabled=(memorial_page+1)*5>=pet.legacy.size()
	button(Rect2(28,813,424,49),"Voltar à coleção" if pet.born else "Voltar à escolha",open_collection if pet.born else home,TEAL,BG,18)

func draw_collection() -> void:
	brand("SANTUÁRIO DOS FELIDRACOS")
	label(Rect2(25,153,430,38),"Minha coleção",30,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(25,195,430,26),"%d/6 elementos • %d no lar • %d moedas" % [pet.discovered_count(),pet.owned_count(),pet.coins],15,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var needs_attention:=0
	for i in range(Pet.COLLECTION_LIMIT):
		var x:=29+(i%2)*213
		var y:=238+floori(float(i)/2)*156
		var c:Dictionary=pet.collection.get(str(i),{})
		var owned:=not c.is_empty()
		var spec:int=int(c.get("species",i))
		var col:=Color(Pet.SPECIES[spec].color)
		var is_active:bool=pet.slot_id==i and pet.born
		button(Rect2(x,y,207,145),"",func(): collection_action(i),PANEL if owned else PANEL_DARK,CREAM,16,16)
		var mini=make_art(Rect2(x+7,y+5,83,102),spec,"pet_icon" if owned else "egg_icon")
		if owned: mini.stage=pet.growth_stage_for(float(c.get("growth_seconds",0.0)))
		label(Rect2(x+91,y+16,109,28),Pet.SPECIES[spec].element if owned else "Novo ovo",16,col,BOLD)
		label(Rect2(x+91,y+46,109,24),str(c.get("name","Felidraco")) if owned else "Vaga livre",14,CREAM,BOLD)
		if owned:
			var diagnosis:String=Catalog.diagnosis(c.needs,str(c.get("condition","healthy")))
			var priority:int=Guide.priority(c.needs,diagnosis,bool(c.sleeping))
			if priority>=0: needs_attention+=1
			var resident_status:String=Guide.SHORT_NEEDS[priority]+"!" if priority>=0 else "Dormindo" if c.sleeping else Pet.GROWTH_STAGES[pet.growth_stage_for(float(c.get("growth_seconds",0.0)))]
			label(Rect2(x+91,y+72,109,22),resident_status,12,Color("#ff9696") if priority>=0 else MUTED,BOLD)
		label(Rect2(x+8,y+106,191,28),"EM CASA" if is_active else "Visitar Felidraco" if owned else "Retomar ovo" if incubation_species>=0 else "Incubar • %d M" % Pet.EGG_PRICE,14,col,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var sanctuary_status:="Cada Felidraco vive sua própria jornada."
	if needs_attention>0:
		sanctuary_status="1 Felidraco precisa de cuidados." if needs_attention==1 else "%d Felidracos precisam de cuidados." % needs_attention
	label(Rect2(25,712,430,35),collection_notice if not collection_notice.is_empty() else sanctuary_status,13,GOLD if needs_attention>0 else MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	icon_button(Rect2(28,760,135,59),"Ateliê","brush",open_wardrobe,GOLD,BG,17)
	button(Rect2(171,760,135,59),"Memórias",open_memorial,PANEL,CREAM,17)
	button(Rect2(314,760,138,59),"Casa",home,TEAL,BG,17)
	footer("Descubra elementos e continue as gerações.")

func open_wardrobe() -> void:
	wardrobe_notice=""
	screen="wardrobe"
	redraw()

func choose_cosmetic(key:String) -> void:
	if pet.wear(key):
		pet.save()
		wardrobe_notice="Visual equipado em "+pet.pet_name+"!"
		vocalize("happy")
	else: wardrobe_notice="Moedas insuficientes. Jogue para ganhar mais."
	redraw()

func draw_wardrobe() -> void:
	brand("ATELIÊ MÁGICO")
	icon_button(Rect2(16,12,120,38),"Decoração","decor",open_decor,PANEL,CREAM,13,11)
	label(Rect2(25,151,430,34),"Personalize "+pet.pet_name,26,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(25,189,430,25),"Saldo: %d moedas" % pet.coins,16,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	panel(Rect2(30,224,420,232),PANEL_DARK,17,Color("#557277"))
	var preview=make_art(Rect2(30,224,420,232),pet.species,"pet",0)
	preview.cosmetic_style=pet.worn
	preview.stage=pet.growth_stage()
	preview.growth_fraction=pet.growth_progress()
	for i in range(Pet.COSMETICS.size()):
		var item:Dictionary=Pet.COSMETICS[i]
		var key:String=item.key
		var col:=Color(item.color)
		var x:=29+(i%2)*213
		var y:=469+floori(float(i)/2)*89
		button(Rect2(x,y,207,80),"",func(): choose_cosmetic(key),PANEL,CREAM,16,14)
		menu_icon(Rect2(x+8,y+17,46,46),{"none":"garden","halo":"sparkle","crystal":"echo","petals":"heart","stars":"daily","flames":"sparkle"}.get(key,"sparkle"))
		label(Rect2(x+60,y+10,141,27),item.name,15,CREAM,BOLD)
		label(Rect2(x+60,y+40,141,24),"Equipado" if pet.worn==key else "Equipar" if key in pet.wardrobe else "%d moedas" % item.price,14,col,BOLD)
	label(Rect2(25,745,430,30),wardrobe_notice,13,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,788,424,57),"Voltar à coleção",open_collection,TEAL,BG,19)
	footer("Acessórios permanentes durante este protótipo.")

func open_decor()->void:
	decor_notice=""
	screen="decor"
	redraw()

func choose_decor(key:String)->void:
	if pet.equip_decor(key):
		pet.save()
		decor_notice="Ambiente de "+pet.pet_name+" personalizado!"
		ping()
	else: decor_notice="Moedas insuficientes."
	redraw()

func draw_decor()->void:
	brand("ATELIÊ DO LAR")
	label(Rect2(28,151,424,36),"Decore o seu lar",27,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(28,194,424,26),"Saldo: %d moedas" % pet.coins,16,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	panel(Rect2(28,232,424,261),PANEL_DARK,16,Color("#557277"))
	var preview=make_art(Rect2(28,232,424,261),pet.species,"pet",room)
	preview.room_decor=pet.room_decor
	preview.stage=pet.growth_stage()
	preview.cosmetic_style=pet.worn
	for i in range(Catalog.DECOR.size()):
		var d:Dictionary=Catalog.DECOR[i]
		var key:String=d.key
		var y:=506+i*69
		var col:=Color(d.color)
		button(Rect2(28,y,424,62),"",func(): choose_decor(key),PANEL,CREAM,15,13)
		menu_icon(Rect2(38,y+8,46,46),{"classic":"garden","fireflies":"sparkle","moonlight":"bed","bloom":"heart"}.get(key,"sparkle"))
		label(Rect2(95,y+4,239,28),d.name,17,CREAM,BOLD)
		label(Rect2(95,y+32,246,24),d.desc,13,MUTED)
		label(Rect2(326,y+9,98,41),"Equipado" if pet.room_decor==key else "Equipar" if key in pet.decor_owned else "%d M" % d.price,14,col,BOLD,HORIZONTAL_ALIGNMENT_RIGHT)
	label(Rect2(28,786,424,26),decor_notice if not decor_notice.is_empty() else "Cada Felidraco escolhe seu próprio ambiente.",13,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,819,424,49),"Voltar ao ateliê",open_wardrobe,PANEL,CREAM,17)

func open_achievements()->void:
	achievement_notice=""
	screen="achievements"
	redraw()

func claim_achievement(key:String)->void:
	if pet.claim_achievement(key):
		pet.save()
		achievement_notice="Conquista resgatada!"
		play_game_foley("achievement",-7)
		vocalize("win")
	else: achievement_notice="Conquista ainda não disponível."
	redraw()

func draw_achievements()->void:
	brand("LIVRO DE CONQUISTAS")
	label(Rect2(28,152,424,39),"Histórias de uma vida",27,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(28,197,424,26),"%d de %d recompensas resgatadas" % [pet.achievement_claimed.size(),Catalog.ACHIEVEMENTS.size()],15,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(Catalog.ACHIEVEMENTS.size()):
		var a:Dictionary=Catalog.ACHIEVEMENTS[i]
		var key:String=a.key
		var y:=237+i*91
		var progress:=mini(int(a.goal),pet.achievement_progress(key))
		var done:bool=key in pet.achievement_claimed
		var col:=Color(a.color)
		panel(Rect2(28,y,424,83),PANEL,13,col.darkened(.45))
		menu_icon(Rect2(38,y+12,50,50),{"care":"heart","food":"food","games":"game","bond":"wave","elements":"egg","journey":"journey"}.get(key,"sparkle"))
		label(Rect2(98,y+5,226,28),a.name,16,CREAM,BOLD)
		label(Rect2(98,y+32,226,21),a.desc,13,MUTED)
		panel(Rect2(98,y+61,159,7),PANEL_DARK,4)
		panel(Rect2(98,y+61,maxf(1,159*float(progress)/int(a.goal)),7),col,4)
		label(Rect2(260,y+51,65,24),"%d/%d" % [progress,a.goal],12,col,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		if done:
			button(Rect2(333,y+15,110,52),"Compartilhar",func(): open_share_achievement(a),TEAL,BG,12,10)
		else:
			var b:=button(Rect2(333,y+15,110,52),"+%d M" % a.reward,func(): claim_achievement(key),GOLD,BG,13,10)
			b.disabled=progress<int(a.goal)
	label(Rect2(28,789,424,24),achievement_notice,13,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,823,424,46),"Voltar ao diário",open_daily,TEAL,BG,17)

func open_daily() -> void:
	daily_notice=""
	pet.ensure_daily()
	screen="daily"
	redraw()

func claim_task(key:String) -> void:
	if pet.claim_daily(key):
		pet.save()
		play_game_foley("coin",-8)
		vocalize("win")
		daily_notice="Recompensa recebida!"
	else: daily_notice="Complete a missão primeiro."
	redraw()

func draw_daily() -> void:
	pet.ensure_daily()
	brand("DIÁRIO MÁGICO")
	icon_button(Rect2(16,12,128,38),"Conquistas","achievements",open_achievements,PANEL,CREAM,13,11)
	button(Rect2(352,12,112,38),"Eventos",func(): open_world("daily"),PANEL,TEAL,14,11)
	label(Rect2(25,151,430,44),"Pequenas aventuras",28,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(25,199,430,28),"Missões de hoje  •  %d moedas" % pet.coins,16,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(Pet.DAILY_TASKS.size()):
		var task:Dictionary=Pet.DAILY_TASKS[i]
		var key:String=task.key
		var y:=241+i*160
		var progress:int=int(pet.daily_progress.get(key,0))
		var goal:int=task.goal
		var claimed:bool=key in pet.daily_claimed
		panel(Rect2(28,y,424,148),PANEL,19,Color("#557277"))
		menu_icon(Rect2(40,y+10,46,46),{"food":"food","joy":"heart","challenge":"daily"}.get(key,"sparkle"))
		label(Rect2(96,y+10,342,32),task.title,22,CREAM,BOLD)
		var desc:String=task.desc if key!="challenge" else "Colete 30 cristais na Disparada" if pet.daily_game()=="dash" else "Faça 10 pontos: "+str(GAME_INFO[pet.daily_game()][0])
		label(Rect2(96,y+44,342,27),desc,14,MUTED,BOLD)
		panel(Rect2(42,y+78,230,12),Color("#35545b"),7)
		panel(Rect2(42,y+78,maxf(1,230*float(progress)/goal),12),TEAL,7)
		label(Rect2(42,y+99,230,30),"%d / %d concluído" % [progress,goal],14,TEAL,BOLD)
		var b:=button(Rect2(285,y+76,152,58),"Recebido" if claimed else "Resgatar +%d" % task.coins,func(): claim_task(key),GOLD,BG,15,13)
		b.disabled=claimed or progress<goal
	button(Rect2(28,724,154,42),"Meu Felidraco  ›",open_habits,PANEL,GOLD,15,11)
	label(Rect2(187,727,265,38),daily_notice if daily_notice!="" else "Sem pressão: jogue quando quiser.",12,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,773,205,59),"Jogo do dia",func(): start_game(pet.daily_game()),GOLD,BG,18)
	button(Rect2(241,773,211,59),"Voltar",home,TEAL,BG,18)
	footer("Moedas resgatadas não expiram.")

func open_habits()->void:
	if not pet.born: return
	screen="habits"
	redraw()

func draw_habits()->void:
	brand("CADERNO DE CONVIVÊNCIA")
	var portrait=make_art(Rect2(32,153,132,130),pet.species,"care_portrait")
	portrait.stage=pet.growth_stage()
	portrait.trust=pet.bond
	label(Rect2(175,153,272,37),pet.pet_name,27,CREAM,DISPLAY_FONT)
	label(Rect2(175,194,272,25),pet.bond_name(),16,TEAL,BOLD)
	label(Rect2(175,224,272,25),pet.stage()+" • "+Pet.SPECIES[pet.species].element,14,GOLD,BOLD)
	var rows:=[["food","Sabor preferido","food"],["game","Minijogo preferido","game"],["contact","Jeito de brincar","heart"],["room","Cantinho preferido","bed"]]
	for i in range(rows.size()):
		var row:Array=rows[i]
		var key:String=pet.learned_preference(row[0])
		var name:String="Ainda descobrindo..."
		if not key.is_empty():
			match row[0]:
				"food": name=str(Catalog.item(key).get("name",""))
				"game": name=str(GAME_INFO[key][0])
				"contact": name=str(Habits.CONTACT_NAMES[key])
				"room": name=ROOM_NAMES[int(key)]
		var y:=294+i*103
		panel(Rect2(28,y,424,94),PANEL,16,Color("#557277") if key.is_empty() else GOLD)
		menu_icon(Rect2(40,y+20,52,52),row[2])
		label(Rect2(106,y+11,326,25),row[1],15,MUTED,BOLD)
		label(Rect2(106,y+39,326,36),name,22,CREAM if key.is_empty() else GOLD,BOLD)
	world_wrap(Rect2(36,714,408,58),"As preferências aparecem com a convivência e podem mudar. Não é preciso completar nenhuma lista.",15,MUTED)
	button(Rect2(28,791,207,55),"Diário",open_daily,PANEL,CREAM,17)
	button(Rect2(246,791,206,55),"Voltar ao lar",home,TEAL,BG,17)
	footer("Cada Felidraco tem sua própria história.")

func open_photo() -> void:
	photo_pose="happy"
	photo_notice=""
	screen="photo"
	redraw()

func photo_caption() -> String:
	return "Conheça "+pet.pet_name+", meu "+Pet.SPECIES[pet.species].kind+" no Encantics! "+pet.stage()+" • Nível "+str(pet.level())+" • "+str(pet.discovered_count())+"/6 Felidracos descobertos. Qual elemento você escolheria?"

func photo_select_pose(pose:String) -> void:
	photo_pose=pose
	if is_instance_valid(photo_art):
		photo_art.mood=pose
		photo_art.sleeping=pose=="sleep"
		photo_art.queue_redraw()
	if is_instance_valid(photo_label): photo_label.text=MOOD_LABELS.get(pose,"Contente")
	vocalize(pose if pose!="happy" else "cuddle")

func copy_caption() -> void:
	DisplayServer.clipboard_set(photo_caption())
	photo_notice="Legenda copiada. Compartilhe junto com a captura!"
	if is_instance_valid(status_label): status_label.text=photo_notice

func share_whatsapp() -> void:
	open_parents_gate("share")

func perform_share()->void:
	var url:="https://wa.me/?text="+photo_caption().uri_encode()
	var err:=OS.shell_open(url)
	photo_notice="Escolha o contato no WhatsApp." if err==OK else "Não foi possível abrir. Use Copiar legenda."
	if is_instance_valid(status_label): status_label.text=photo_notice

# --- Compartilhar conquistas, resultados, foto e Eco ---
# So acao explicita: toque em Compartilhar -> confirmacao com previa ->
# folha nativa (plugin) ou arquivo salvo + legenda copiada (fallback).
# Cartao e legenda nunca levam nome do Felidraco nem dado da crianca.
func share_handoff_active()->bool:
	return share_handoff_until>Time.get_ticks_msec()

func card_payload(title:String,subtitle:String,detail:String,caption:String,filename:String,medal_tier:int=0,icon_kind:String="achievements",accent:Color=GOLD,which_species:int=-1)->Dictionary:
	return {"kind":"card","title":title,"subtitle":subtitle,"detail":detail,"caption":caption,
		"filename":filename,"medal_tier":medal_tier,"icon_kind":icon_kind,"accent":accent,
		"species":pet.species if which_species<0 else which_species,"stage":pet.growth_stage()}

func open_share_result()->void:
	var kind_name:=str(GAME_INFO[game_kind][0])
	open_share(card_payload(kind_name,"Conquista: "+Games.medal_name(game_hits) if game_hits>=5 else "Bela aventura!",
		"%d/20 pontos · Nível %d" % [game_hits,game_difficulty],
		"Encantics ✦ Meu "+str(Pet.SPECIES[pet.species].kind)+" fez %d/20 em %s — %s! #Encantics #MeuFelidraco" % [game_hits,kind_name,Games.medal_name(game_hits)],
		"encantics-"+game_kind,Games.medal(game_hits),"trophy",Games.medal_color(game_hits)))

func open_share_dash()->void:
	var crystals:int=int(dash_result.get("crystals",0))
	var meters:int=int(dash_result.get("meters",0))
	var points:int=int(dash_result.get("points",Games.dash_points(crystals)))
	open_share(card_payload("Disparada dos Cristais","Conquista: "+Games.medal_name(points) if points>=5 else "Corrida concluída!",
		"%d cristais · %d m" % [crystals,meters],
		"Encantics ✦ Meu "+str(Pet.SPECIES[pet.species].kind)+" coletou %d cristais e correu %d m na Disparada dos Cristais! #Encantics #MeuFelidraco" % [crystals,meters],
		"encantics-disparada",Games.medal(points),"trophy",Games.medal_color(points)))

func open_share_competition()->void:
	var values:Array=competition_result.get("scores",[0,0,0,0])
	var rank:int=CompetitionCup.placements(values)[0]
	var kind_name:=str(GAME_INFO[game_kind][0])
	open_share(card_payload(kind_name,"%dº lugar na prova" % rank,
		"Conquista: "+Games.medal_name(game_hits) if game_hits>=5 else "Copa dos Felidracos",
		"Encantics ✦ Meu "+str(Pet.SPECIES[pet.species].kind)+" ficou em %dº lugar em %s! #Encantics #MeuFelidraco" % [rank,kind_name],
		"encantics-"+game_kind,Games.medal(game_hits),"cup_trophy",Games.medal_color(game_hits)))

func open_share_cup()->void:
	var rank:int=CompetitionCup.placements(cup.totals)[0]
	open_share(card_payload("Copa dos Felidracos","Campeão da copa!" if rank==1 else "%dº lugar na copa" % rank,
		"%d pontos em 3 provas" % int(cup.totals[0]),
		"Encantics ✦ Meu "+str(Pet.SPECIES[pet.species].kind)+" terminou a Copa dos Felidracos em %dº lugar, com %d pontos! #Encantics #MeuFelidraco" % [rank,int(cup.totals[0])],
		"encantics-copa",3 if rank==1 else 2 if rank==2 else 1,"cup_trophy",GOLD))

func open_share_medals()->void:
	var golds:int=pet.medal_count(medal_species,3)
	var total:int=pet.medal_count(medal_species,1)
	var tier:=3 if golds>0 else 2 if pet.medal_count(medal_species,2)>0 else 1
	open_share(card_payload("Atlas de Medalhas","Maestria de "+str(Pet.SPECIES[medal_species].element),
		"%d medalhas · %d de ouro" % [total,golds],
		"Encantics ✦ Meu "+str(Pet.SPECIES[medal_species].kind)+" já tem %d medalhas no Atlas, %d de ouro! #Encantics #MeuFelidraco" % [total,golds],
		"encantics-medalhas",tier,"trophy",Color(Pet.SPECIES[medal_species].color),medal_species))

func open_share_achievement(a:Dictionary)->void:
	open_share(card_payload(str(a.name),"Conquista do Livro de Conquistas",str(a.desc),
		"Encantics ✦ Conquista desbloqueada: "+str(a.name)+"! #Encantics #MeuFelidraco",
		"encantics-conquista-"+str(a.key),0,"achievements",Color(str(a.color))))

func open_share_photo()->void:
	open_share(card_payload("Momento Encantado",pet.stage()+" · Nível "+str(pet.level()),
		"%d/6 elementos descobertos" % pet.discovered_count(),
		"Encantics ✦ Conheça meu "+str(Pet.SPECIES[pet.species].kind)+"! Qual elemento você escolheria? #Encantics #MeuFelidraco",
		"encantics-foto",0,"camera",Color(Pet.SPECIES[pet.species].color)))

func open_share_echo()->void:
	if not is_instance_valid(echo_session) or echo_session.clip==null: return
	var style_name:String=EchoDSP.STYLE_NAMES[maxi(0,EchoDSP.STYLES.find(echo_session.style))]
	open_share({"kind":"audio","title":"Eco Encantado","subtitle":"Voz "+style_name,
		"detail":"%.1f segundos de áudio" % echo_session.clip.get_length(),
		"caption":"Encantics ✦ Ouça a voz engraçada do meu "+str(Pet.SPECIES[pet.species].kind)+" no Eco Encantado! #Encantics #MeuFelidraco",
		"filename":"encantics-eco-"+echo_session.style,"species":pet.species,"stage":pet.growth_stage()})

# Renderiza o cartao no proprio jogo (SubViewport 1080x1350).
func make_share_image(payload:Dictionary)->Image:
	var viewport:=SubViewport.new()
	viewport.size=Vector2i(ShareCard.CARD_SIZE)
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	viewport.transparent_bg=false
	var card=ShareCard.new()
	card.size=ShareCard.CARD_SIZE
	card.species=int(payload.get("species",pet.species))
	card.stage=int(payload.get("stage",pet.growth_stage()))
	card.title=str(payload.get("title","Conquista"))
	card.subtitle=str(payload.get("subtitle",""))
	card.detail=str(payload.get("detail",""))
	card.medal_tier=int(payload.get("medal_tier",0))
	card.icon_kind=str(payload.get("icon_kind","achievements"))
	card.accent=payload.get("accent",GOLD)
	viewport.add_child(card)
	add_child(viewport)
	if DisplayServer.get_name()=="headless":
		# Sem GPU (CI headless) frame_post_draw nunca dispara; o cartao de
		# verdade so renderiza com tela. Devolve imagem do tamanho certo
		# para o fluxo de arquivo ser testavel sem travar.
		await get_tree().process_frame
		viewport.queue_free()
		var blank:=Image.create(1080,1350,false,Image.FORMAT_RGBA8)
		blank.fill(BG)
		return blank
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image:=viewport.get_texture().get_image()
	viewport.queue_free()
	return image

func open_share(payload:Dictionary)->void:
	if share_busy or is_instance_valid(share_overlay): return
	share_busy=true
	share_payload=payload
	share_image=null
	if str(payload.get("kind","card"))=="card":
		share_image=await make_share_image(payload)
	share_busy=false
	if not is_inside_tree(): return
	build_share_overlay()

func share_overlay_label(parent:Control,rect:Rect2,text:String,fs:int,color:Color,font:Font=BOLD,align:=HORIZONTAL_ALIGNMENT_CENTER)->Label:
	var l:=Label.new()
	l.position=rect.position
	l.size=rect.size
	l.text=text
	l.add_theme_font_override("font",font)
	l.add_theme_font_size_override("font_size",fs)
	l.add_theme_color_override("font_color",color)
	l.horizontal_alignment=align
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

func share_overlay_button(parent:Control,rect:Rect2,text:String,callback:Callable,fill:Color,font_color:Color)->Button:
	var b:=Button.new()
	b.position=rect.position
	b.size=rect.size
	b.text=text
	b.focus_mode=Control.FOCUS_NONE
	b.add_theme_font_override("font",BOLD)
	b.add_theme_font_size_override("font_size",17)
	for state in ["normal","hover","pressed","disabled"]:
		var s:=StyleBoxFlat.new()
		s.bg_color=fill if state=="normal" else fill.lightened(.12) if state=="hover" else fill.darkened(.12) if state=="pressed" else Color("#3a3358")
		s.set_corner_radius_all(14)
		s.border_color=Color("#9a7434")
		s.set_border_width_all(2 if state!="disabled" else 0)
		b.add_theme_stylebox_override(state,s)
	b.add_theme_color_override("font_color",font_color)
	b.add_theme_color_override("font_hover_color",font_color)
	b.add_theme_color_override("font_pressed_color",font_color)
	b.pressed.connect(callback)
	parent.add_child(b)
	return b

func build_share_overlay()->void:
	# So remove um overlay anterior; payload/imagem sao o que vai mostrar.
	if is_instance_valid(share_overlay):
		share_overlay.queue_free()
		share_overlay=null
	var is_audio:=str(share_payload.get("kind","card"))=="audio"
	share_overlay=Control.new()
	share_overlay.size=Vector2(480,900)
	share_overlay.z_index=90
	share_overlay.mouse_filter=Control.MOUSE_FILTER_STOP
	add_child(share_overlay)
	var dim:=ColorRect.new()
	dim.size=Vector2(480,900)
	dim.color=Color(0.03,0.02,0.10,0.78)
	share_overlay.add_child(dim)
	var panel:=Panel.new()
	panel.position=Vector2(28,96)
	panel.size=Vector2(424,624)
	var style:=StyleBoxFlat.new()
	style.bg_color=PANEL
	style.border_color=GOLD.darkened(.25)
	style.set_border_width_all(2)
	style.set_corner_radius_all(22)
	panel.add_theme_stylebox_override("panel",style)
	share_overlay.add_child(panel)
	share_overlay_label(share_overlay,Rect2(48,112,384,40),"Compartilhar?",26,CREAM,DISPLAY_FONT)
	if is_audio:
		var icon=MenuIcon.new()
		icon.position=Vector2(190,168)
		icon.size=Vector2(100,100)
		icon.kind="echo"
		icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
		share_overlay.add_child(icon)
		share_overlay_label(share_overlay,Rect2(48,282,384,34),str(share_payload.get("title",""))+" · "+str(share_payload.get("subtitle","")),19,GOLD)
		share_overlay_label(share_overlay,Rect2(48,318,384,30),str(share_payload.get("detail","")),16,MUTED)
	elif share_image!=null and not share_image.is_empty():
		var preview:=TextureRect.new()
		preview.position=Vector2(140,162)
		preview.size=Vector2(200,250)
		preview.texture=ImageTexture.create_from_image(share_image)
		preview.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		preview.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
		preview.mouse_filter=Control.MOUSE_FILTER_IGNORE
		share_overlay.add_child(preview)
	share_overlay_label(share_overlay,Rect2(48,424,384,64),str(share_payload.get("caption","")),14,CREAM)
	var note:="Quem receber vai ouvir a voz gravada. Envie só para quem você conhece." if is_audio else "O cartão não leva nome nem dado da criança. Um responsável pode ajudar a escolher para quem enviar."
	share_overlay_label(share_overlay,Rect2(48,492,384,54),note,13,MUTED)
	share_message_label=share_overlay_label(share_overlay,Rect2(48,546,384,34),"",15,TEAL)
	share_action_buttons.clear()
	share_action_buttons.append(share_overlay_button(share_overlay,Rect2(48,588,384,56),"Compartilhar",func(): confirm_share(false),GOLD,BG))
	share_action_buttons.append(share_overlay_button(share_overlay,Rect2(48,654,186,48),"Salvar áudio" if is_audio else "Salvar imagem",func(): confirm_share(true),TEAL,BG))
	share_action_buttons.append(share_overlay_button(share_overlay,Rect2(246,654,186,48),"Cancelar",close_share,PANEL_DARK,CREAM))
	share_close_button=share_overlay_button(share_overlay,Rect2(48,620,384,56),"Fechar",close_share,GOLD,BG)
	share_close_button.visible=false

func close_share()->void:
	if is_instance_valid(share_overlay):
		share_overlay.queue_free()
	share_overlay=null
	share_payload={}
	share_image=null
	share_action_buttons.clear()
	share_message_label=null
	share_close_button=null

func confirm_share(save_only:bool)->void:
	if share_payload.is_empty() or share_busy: return
	share_busy=true
	var is_audio:=str(share_payload.get("kind","card"))=="audio"
	var path:=""
	if is_audio:
		if is_instance_valid(echo_session) and echo_session.clip!=null:
			path=share_bridge.save_wav(echo_session.clip,str(share_payload.get("filename","encantics-eco")))
	else:
		path=share_bridge.save_image(share_image,str(share_payload.get("filename","encantics-cartao")))
	share_busy=false
	if path.is_empty():
		show_share_result("Não consegui preparar o arquivo. Tente de novo.")
		return
	if save_only:
		if DisplayServer.get_name()!="headless":
			DisplayServer.clipboard_set(str(share_payload.get("caption","")))
		show_share_result("Áudio salvo no aparelho e legenda copiada." if is_audio else "Imagem salva no aparelho e legenda copiada.")
		return
	# A folha do sistema pausa o app: protege Eco/autorizacao no retorno.
	share_handoff_until=Time.get_ticks_msec()+600000
	var result:Dictionary=share_bridge.share_file(path,"audio/wav" if is_audio else "image/png",
		str(share_payload.get("caption","")),"Compartilhar do Encantics")
	show_share_result(str(result.get("message","")))

func show_share_result(message:String)->void:
	if is_instance_valid(share_message_label):
		share_message_label.text=message
	for b in share_action_buttons:
		if is_instance_valid(b): b.visible=false
	if is_instance_valid(share_close_button):
		share_close_button.visible=true

func draw_photo() -> void:
	brand("MOMENTO ENCANTADO")
	var col:=Color(Pet.SPECIES[pet.species].color)
	panel(Rect2(30,158,420,516),Color("#2a4651"),23,col,true)
	label(Rect2(47,171,386,35),"✦ ENCANTICS ✦",20,GOLD,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	photo_art=make_art(Rect2(43,211,394,344),pet.species,"pet",3)
	photo_art.cosmetic_style=pet.worn
	photo_art.stage=pet.growth_stage()
	photo_art.growth_fraction=pet.growth_progress()
	photo_art.mood=photo_pose
	photo_art.sleeping=photo_pose=="sleep"
	label(Rect2(43,552,394,40),pet.pet_name,32,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(43,591,394,28),"%s · %s · Nível %d" % [Pet.SPECIES[pet.species].element,pet.stage(),pet.level()],17,col,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(43,622,394,25),"%d/6 elementos • Geração %d" % [pet.discovered_count(),pet.generation],14,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var poses:=["happy","laugh","angry","cry","sleep"]
	var titles:=["Feliz","Risada","Raiva","Choro","Sono"]
	for i in range(poses.size()):
		var pose:String=poses[i]
		button(Rect2(28+86*i,684,80,48),titles[i],func(): photo_select_pose(pose),PANEL,CREAM,14,11)
	photo_label=label(Rect2(25,737,430,22),MOOD_LABELS.get(photo_pose,"Contente"),13,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,762,137,51),"Compartilhar",open_share_photo,GOLD,BG,14,12)
	button(Rect2(173,762,137,51),"Legenda",copy_caption,PANEL,CREAM,14,12)
	button(Rect2(318,762,134,51),"WhatsApp",share_whatsapp,TEAL,BG,14,12)
	status_label=label(Rect2(25,816,430,23),photo_notice if not photo_notice.is_empty() else "O cartão vai sem o nome do Felidraco.",12,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,842,424,42),"Voltar",home,PANEL,CREAM,15,11)

func play_game_foley(kind:String,volume:float=-9.0)->void:
	if not app_active or not pet.sound or DisplayServer.get_name()=="headless" or foley_players.is_empty() or not (GAME_FOLEY.has(kind) or SoundBank.VARIANTS.has(kind)) or screen=="echo": return
	if elapsed-float(foley_clock.get(kind,-100.0))<(.19 if kind=="footstep" else .095): return
	foley_clock[kind]=elapsed
	var fx:AudioStreamPlayer=foley_players[foley_cursor%foley_players.size()]
	foley_cursor+=1
	fx.stream=sound_bank.choose(kind,GAME_FOLEY.get(kind),rng)
	fx.volume_db=volume
	fx.pitch_scale=1.0 if kind in ["ui","confirm","select","door","open","close","toggle","error","coin","achievement"] else ([1.0,.97,1.03,1.06,.98,.93][pet.species] if pet.born else 1.0)*rng.randf_range(.96,1.04)
	fx.play()

func arcade_voice(kind:String)->void:
	if elapsed>=voice_next:
		vocalize(kind);voice_next=elapsed+1.25

func on_game_cue(kind:String)->void:
	if kind.begins_with("note_"):
		# The sequence instrument stays stable so the player can memorize it.
		vocalize(kind);return
	match kind:
		"wing","bolt","burst","landing": play_game_foley(kind,-6)
		"goal": play_game_foley("confirm",-9);vocalize("win")
		"capture": play_game_foley("crystal",-5)
		"kick": play_game_foley("bolt",-8)
		"warning": play_game_foley("error",-19)
		"shield": play_game_foley("bump",-7)
		"card_flip": play_game_foley("open",-19)
		"crystal_swap": play_game_foley("select",-16)
		"flask_pick": play_game_foley("object",-15)
		"piece_turn": play_game_foley("toggle",-19)
		"piece_place": play_game_foley("tile",-8)
		"lantern_pick": play_game_foley("crystal",-11)
		"altar_bank": play_game_foley("confirm",-9)
		"win":
			match game_kind:
				"catch","match","portals": play_game_foley("crystal",-9)
				"memory","alchemy","mosaic","rhythm": play_game_foley("confirm",-12)
				"islands","hurdles": play_game_foley("landing",-12)
				"wings": play_game_foley("wing",-12)
				"lanterns": play_game_foley("tile",-12)
				_: play_game_foley("tile",-11)
		"miss":
			play_game_foley("bump",-10);arcade_voice("miss")
		"pour": play_game_foley("pour")
		"jump":
			play_game_foley("flutter",-11);arcade_voice("jump")
		_: play_game_foley("tile",-12)

func ping()->void:
	play_game_foley("select",-18)

func open_ranking(back:String="network")->void:
	rank_return=back
	rank_notice=""
	rank_practice.clear()
	screen="ranking"
	redraw()

func leave_ranking()->void:
	rank_practice.clear()
	if rank_return=="arcade_menu": open_arcade()
	else: open_network(network_return)

func train_rank(game:String)->void:
	if screen!="ranking" or not game in ["stars","memory"]: return
	rank_notice=""
	if rank_practice.start(game,Time.get_ticks_msec()): redraw()

func play_rank(choice:int)->void:
	if screen!="ranking": return
	var result:String=rank_practice.play(choice,Time.get_ticks_msec())
	if result=="too_fast":
		rank_notice="Aguarde um instante antes de tocar novamente."
	elif result=="invalid_move":
		rank_notice="Escolha outra peça."
	else: rank_notice=""
	redraw()

func rank_time_text(snapshot:Dictionary)->String:
	var line:="%d s de partida" % ceili(float(snapshot.remaining_ms)/1000.0)
	if snapshot.game=="stars" and snapshot.status=="playing":
		var target_left:=maxi(0,5000-(Time.get_ticks_msec()-int(rank_practice.data.turn_at)))
		line+="  ·  alvo: %.1f s" % (float(target_left)/1000.0)
	return line

func draw_ranking()->void:
	brand("ARENA ENCANTADA")
	var practice:Dictionary=rank_practice.view(Time.get_ticks_msec())
	if practice.is_empty():
		label(Rect2(28,150,424,43),"O desafio dos guardiões",27,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
		panel(Rect2(28,204,424,83),PANEL_DARK,16,GOLD.darkened(.5))
		label(Rect2(40,211,400,34),"Competição online em preparação",18,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		label(Rect2(38,246,404,27),"Treino offline • sem publicar pontuação",15,MUTED,REG,HORIZONTAL_ALIGNMENT_CENTER)
		var descriptions:=["10 alvos • toque antes de 5 s","6 pares • até 24 escolhas","10 escolhas • grupos de 3 ou mais"]
		for i in range(2):
			var game:String=["stars","memory"][i]
			var y:=310+i*122
			var tint:=Color(GAME_INFO[game][5])
			panel(Rect2(28,y,424,111),PANEL,17,tint.darkened(.5))
			var station=GameIcon.new()
			station.station=game
			station.species=pet.species
			station.position=Vector2(39,y+18)
			station.size=Vector2(62,62)
			content.add_child(station)
			label(Rect2(111,y+9,330,35),GAME_INFO[game][0],21,CREAM,BOLD)
			label(Rect2(111,y+44,332,22),descriptions[i],14,MUTED)
			button(Rect2(111,y+72,322,31),"Treinar",func(): train_rank(game),tint,BG,15,9)
		label(Rect2(32,682,416,30),"As nove aventuras estão no salão.",15,MUTED,REG,HORIZONTAL_ALIGNMENT_CENTER)
		label(Rect2(32,717,416,28),rank_notice,13,GOLD,REG,HORIZONTAL_ALIGNMENT_CENTER)
		button(Rect2(28,772,424,58),"Voltar",leave_ranking,TEAL,BG,19)
		footer("Sem moedas, experiência ou recordes no treino")
		return
	rank_last_status=practice.status
	var game:String=practice.game
	var tint:=Color(GAME_INFO[game][5])
	label(Rect2(26,150,428,42),GAME_INFO[game][0],28,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	panel(Rect2(28,204,424,105),PANEL,20,tint.darkened(.5))
	label(Rect2(44,211,392,49),"%d / 20 pontos" % int(practice.score),31,tint,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	rank_clock=label(Rect2(40,264,400,31),rank_time_text(practice),17,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	if practice.status!="playing":
		label(Rect2(28,337,424,58),"Treino concluído" if practice.status=="finished" else "Tempo encerrado",30,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
		label(Rect2(28,410,424,34),"Pontuação de treino: %d" % int(practice.score),20,tint,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		label(Rect2(28,459,424,30),"Nenhum recorde ou prêmio registrado.",16,MUTED,REG,HORIZONTAL_ALIGNMENT_CENTER)
		button(Rect2(28,593,424,58),"Treinar novamente",func(): train_rank(game),tint,BG,19)
	else:
		label(Rect2(28,321,424,30),"Jogadas: %d / %d" % [practice.step,practice.max_turns],17,CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		var instructions:Dictionary={"stars":"Encontre a estrela em até 5 segundos.","memory":"Revele dois símbolos iguais.","runes":"Toque em grupos iguais que se encostam."}
		label(Rect2(28,358,424,30),instructions[game],16,MUTED,REG,HORIZONTAL_ALIGNMENT_CENTER)
		var columns:int=3 if game=="stars" else 4 if game=="memory" else 5
		var count:int=9 if game=="stars" else 12 if game=="memory" else 25
		var cell:int=104 if game=="stars" else 78 if game=="memory" else 62
		var gap:=10
		var start_x:=int((480-columns*cell-(columns-1)*gap)/2)
		var symbols:=["✦","●","◆","▲","☾","✿"]
		var colors:=[GOLD,TEAL,Color("#b8a7de"),Color("#e6a3b7"),Color("#87c8dc"),Color("#e7aa6d")]
		for i in range(count):
			var face:=""
			var fill:=PANEL
			var ink:=CREAM
			var locked:=false
			match game:
				"stars":
					face="★" if practice.target==i else "·"
					fill=tint if practice.target==i else PANEL
					ink=BG if practice.target==i else MUTED
				"memory":
					var value:int=practice.cards[i]
					face="?" if value<0 else symbols[value]
					fill=PANEL if value<0 else colors[value]
					ink=CREAM if value<0 else BG
					locked=i in practice.matched or (practice.open.size()==1 and i in practice.open)
				"runes":
					var value:int=practice.board[i]
					face=symbols[value]
					fill=colors[value]
					ink=BG
			var tile:=button(Rect2(start_x+(i%columns)*(cell+gap),400+int(i/columns)*(cell+gap),cell,cell),face,func(): play_rank(i),fill,ink,30 if game!="runes" else 26,12)
			tile.disabled=locked
		label(Rect2(28,767,424,23),rank_notice,13,GOLD,REG,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,800,424,47),"Voltar à arena",func(): rank_practice.clear(); rank_notice=""; redraw(),PANEL,TEAL,18)
	footer("Modo treinamento • 100% offline")

# The social garden is a clearly marked, isolated preview until the pilot is
# authorized. Existing draco assets are used, but not the player's live state.
func open_social()->void:
	social_preview.reset()
	social_view="menu"
	screen="social"
	redraw()

func social_page(page:String)->void:
	if screen!="social" or not page in ["menu","portrait","visit"]: return
	social_view=page
	redraw()

func leave_social()->void:
	social_preview.reset()
	social_view="menu"
	if is_instance_valid(social): social.suspend()
	open_network(network_return)

func social_choose_species(species:int)->void:
	if screen=="social" and social_view=="portrait" and social_preview.choose_species(species): redraw()

func social_choose_room(which:int)->void:
	if screen=="social" and social_view=="portrait" and social_preview.choose_room(which): redraw()

func social_cycle_sample(direction:int)->void:
	if screen=="social" and social_view=="visit" and direction in [-1,1]:
		social_preview.choose_sample(posmod(social_preview.sample+direction,6))
		redraw()

func social_react(kind:String)->void:
	if screen!="social" or social_view!="visit" or not is_instance_valid(social_art): return
	if social_preview.react(kind,Time.get_ticks_msec()):
		var reaction:Array=SocialPreview.GESTURES[kind]
		social_art.react(reaction[1],reaction[0])
		if is_instance_valid(social_feedback): social_feedback.text="Demonstração: "+reaction[0]
	elif is_instance_valid(social_feedback): social_feedback.text="Espere o Felidraco terminar o gesto."

func social_scene(rect:Rect2,species:int,which_room:int)->Control:
	var preview:=Art.new()
	preview.position=rect.position
	preview.size=rect.size
	preview.species=species
	preview.mode="pet"
	preview.room=which_room
	preview.stage=1
	preview.mood="happy"
	preview.clip_contents=true
	content.add_child(preview)
	return preview

func draw_social()->void:
	brand("JARDIM DE AMIZADES")
	match social_view:
		"portrait": draw_social_portrait()
		"visit": draw_social_visit()
		_: draw_social_menu()

func draw_social_menu()->void:
	label(Rect2(28,149,424,39),"Um mundo de amizades",28,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(28,188,424,27),"PRÉVIA OFFLINE · REDE DESATIVADA",13,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	panel(Rect2(28,225,424,269),PANEL,21,Color("#6d937f"),true)
	var left:=make_art(Rect2(60,235,158,135),2,"pet_icon")
	var right:=make_art(Rect2(262,235,158,135),4,"pet_icon")
	left.stage=1
	right.stage=1
	menu_icon(Rect2(215,274,50,50),"heart")
	label(Rect2(40,372,400,35),"Visitas encantadas",24,TEAL,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(39,409,402,26),"Conheça um santuário de exemplo.",16,CREAM,REG,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(42,445,396,39),"Experimentar uma visita",func(): social_page("visit"),TEAL,BG,17,12)
	panel(Rect2(28,512,424,130),PANEL_DARK,18,Color("#776b4b"))
	menu_icon(Rect2(38,524,63,63),"camera")
	label(Rect2(108,524,332,34),"Minha vitrine",22,GOLD,DISPLAY_FONT)
	label(Rect2(108,559,329,24),"Escolha um Felidraco e um cenário.",15,MUTED)
	button(Rect2(108,593,327,36),"Montar prévia",func(): social_page("portrait"),PANEL,CREAM,16,10)
	panel(Rect2(28,658,424,106),Color("#1b3740"),17,Color("#54696a"))
	label(Rect2(38,664,404,29),"Expedições e duelos",20,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(38,695,404,22),"Desafios de runas • sem conexão real",15,MUTED,REG,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(42,722,396,33),"Abrir altar das runas",open_coop,GOLD,BG,16,10)
	button(Rect2(28,791,424,50),"Voltar à Rede Encantada",leave_social,GOLD,BG,18)
	footer("Simulação • sem amigos reais ou dados enviados")

func draw_social_portrait()->void:
	label(Rect2(28,149,424,39),"Minha vitrine",28,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(28,188,424,27),"APENAS VISUAL · NÃO PUBLICADA",13,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	panel(Rect2(28,224,424,286),PANEL,20,TEAL.darkened(.5))
	social_scene(Rect2(37,233,406,268),social_preview.species,social_preview.room)
	label(Rect2(29,520,422,29),"Escolha um Felidraco",19,CREAM,BOLD)
	for i in range(6):
		var x:=28+(i%3)*145
		var y:=555+int(i/3)*48
		var col:=Color(Pet.SPECIES[i].color)
		button(Rect2(x,y,134,41),Pet.SPECIES[i].element,func(): social_choose_species(i),col if social_preview.species==i else PANEL,BG if social_preview.species==i else CREAM,15,11)
	label(Rect2(29,655,422,29),"Cenário da visita",18,CREAM,BOLD)
	for i in range(4):
		var x:=28+(i%2)*218
		var y:=690+int(i/2)*41
		button(Rect2(x,y,206,35),SocialPreview.ROOMS[i],func(): social_choose_room(i),GOLD if social_preview.room==i else PANEL,BG if social_preview.room==i else CREAM,15,10)
	button(Rect2(28,791,424,50),"Voltar ao jardim",func(): social_page("menu"),TEAL,BG,18)
	footer("Escolhas descartadas ao sair • sem publicar")

func draw_social_visit()->void:
	label(Rect2(28,149,424,39),"Santuário de exemplo",28,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(28,188,424,27),"VISITA SIMULADA · NENHUM AMIGO REAL",13,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var spec:int=social_preview.sample
	var col:=Color(Pet.SPECIES[spec].color)
	panel(Rect2(28,224,424,379),PANEL,19,col.darkened(.35),true)
	social_art=social_scene(Rect2(37,233,406,315),spec,social_preview.sample_room())
	button(Rect2(36,552,56,45),"‹",func(): social_cycle_sample(-1),PANEL_DARK,CREAM,28,11)
	button(Rect2(388,552,56,45),"›",func(): social_cycle_sample(1),PANEL_DARK,CREAM,28,11)
	label(Rect2(94,552,292,43),Pet.SPECIES[spec].kind,20,col,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(28,615,424,28),"Experimente um gesto",19,CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var kinds:=["wave","heart","sparkle"]
	var titles:=["Saudar","Carinho","Centelha"]
	var colors:=[TEAL,Color("#efb6c6"),GOLD]
	var icons:=["wave","heart","sparkle"]
	for i in range(3):
		var kind:String=kinds[i]
		var x:=28+i*145
		var gesture_button:=button(Rect2(x,651,134,73),"",func(): social_react(kind),PANEL,CREAM,15,14)
		gesture_button.tooltip_text=titles[i]
		menu_icon(Rect2(x+39,648,56,56),icons[i])
		label(Rect2(x+3,702,128,24),titles[i],15,colors[i],BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	social_feedback=label(Rect2(29,736,422,34),"Toque para ver a reação do Felidraco.",15,MUTED,REG,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,791,424,50),"Voltar ao jardim",func(): social_page("menu"),TEAL,BG,18)
	footer("Nenhuma visita, gesto ou recompensa é registrada")

# Isolated cooperative/duel practice. No save, pet mutation or HTTP request.
func open_coop()->void:
	coop_preview.clear()
	coop_due=-1
	coop_notice=""
	screen="coop"
	redraw()

func start_coop(mode:String)->void:
	if screen!="coop" or not coop_preview.start(mode): return
	coop_partner_species=(pet.species+2)%6
	coop_due=-1
	coop_notice=""
	redraw()

func coop_choose(choice:int)->void:
	if screen!="coop": return
	var result:Dictionary=coop_preview.play(choice)
	if result.is_empty(): return
	coop_notice="Runa encontrada!" if result.correct else "Essa não era a runa certa."
	coop_due=Time.get_ticks_msec()+850
	redraw()

func coop_finish_partner()->void:
	coop_due=-1
	if screen!="coop": return
	var result:Dictionary=coop_preview.partner()
	if result.is_empty(): return
	coop_notice="O parceiro encontrou uma runa!" if result.correct else "O parceiro não encontrou a runa."
	redraw()

func coop_to_menu()->void:
	coop_preview.clear()
	coop_due=-1
	coop_notice=""
	redraw()

func rune_symbol(rect:Rect2,species:int)->void:
	var emblem=ElementSymbol.new()
	emblem.species=species
	emblem.tint=Color(CoopPreview.COLORS[species])
	emblem.position=rect.position
	emblem.size=rect.size
	content.add_child(emblem)

func draw_coop()->void:
	brand("EXPEDIÇÕES DO REINO")
	var view:Dictionary=coop_preview.view()
	if view.is_empty():
		draw_coop_menu()
		return
	draw_coop_match(view)

func draw_coop_menu()->void:
	label(Rect2(28,150,424,39),"Altar das Runas",30,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(28,190,424,26),"TREINO COM PARCEIRO SIMULADO",13,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	panel(Rect2(28,225,424,169),PANEL,22,Color("#766c53"),true)
	var one:=make_art(Rect2(54,237,134,122),0,"pet_icon")
	var two:=make_art(Rect2(292,237,134,122),4,"pet_icon")
	one.stage=1
	two.stage=1
	rune_symbol(Rect2(205,265,70,70),4)
	label(Rect2(39,359,402,25),"8 turnos • 3 tipos de enigmas",17,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	panel(Rect2(28,410,424,115),PANEL_DARK,16,TEAL.darkened(.5))
	menu_icon(Rect2(36,422,61,61),"heart")
	label(Rect2(106,418,330,32),"Expedição em dupla",22,TEAL,DISPLAY_FONT)
	label(Rect2(106,452,330,24),"Encontrem 6 das 8 runas em equipe.",15,MUTED)
	button(Rect2(106,482,329,32),"Treinar expedição",func(): start_coop("expedition"),TEAL,BG,16,10)
	panel(Rect2(28,540,424,115),PANEL_DARK,16,GOLD.darkened(.5))
	menu_icon(Rect2(36,552,61,61),"duel")
	label(Rect2(106,548,330,32),"Duelo amigável",22,GOLD,DISPLAY_FONT)
	label(Rect2(106,582,330,24),"Cada guardião resolve quatro enigmas.",15,MUTED)
	button(Rect2(106,612,329,32),"Treinar duelo",func(): start_coop("duel"),GOLD,BG,16,10)
	panel(Rect2(28,671,424,103),PANEL,16,Color("#5a7976"))
	label(Rect2(39,679,402,29),"Festival das Lanternas",20,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(39,710,402,24),"Meta futura: 100 expedições em equipe.",15,CREAM,REG,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(39,740,402,22),"Evento coletivo ainda desativado.",14,MUTED,REG,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,797,424,47),"Voltar ao jardim",open_social,GOLD,BG,18)
	footer("Nenhum dado, prêmio ou pontuação será enviado")

func draw_coop_match(view:Dictionary)->void:
	var expedition:bool=view.mode=="expedition"
	var done:bool=view.outcome!=null
	label(Rect2(28,148,424,43),"Expedição em dupla" if expedition else "Duelo amigável",27,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(28,188,424,24),"TREINO • PARCEIRO SIMULADO",12,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	panel(Rect2(28,222,206,111),PANEL,17,TEAL.darkened(.45))
	panel(Rect2(246,222,206,111),PANEL,17,GOLD.darkened(.45))
	var own:=make_art(Rect2(36,229,77,94),pet.species,"pet_icon")
	var partner:=make_art(Rect2(254,229,77,94),coop_partner_species,"pet_icon")
	own.stage=1
	partner.stage=1
	label(Rect2(114,230,111,29),"Você",17,TEAL,BOLD)
	label(Rect2(114,265,111,47),"%d / 4" % int(view.your_score),29,CREAM,DISPLAY_FONT)
	label(Rect2(329,230,116,29),"Parceiro",17,GOLD,BOLD)
	label(Rect2(329,265,116,47),"%d / 4" % int(view.friend_score),29,CREAM,DISPLAY_FONT)
	var progress:="Equipe: %d runas  ·  meta 6" % (int(view.your_score)+int(view.friend_score)) if expedition else "Turnos concluídos: %d / 8" % int(view.step)
	label(Rect2(28,342,424,31),progress,18,TEAL if expedition else GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(8):
		var fill:=TEAL if i<int(view.step) else PANEL
		panel(Rect2(58+i*46,381,40,9),fill,4)
	if done:
		var results:Dictionary={"success":["Lanternas acesas!","Vocês concluíram a expedição."],"try_again":["Quase lá!","Tentem encontrar mais runas."],"win":["Você venceu!","Um belo duelo de runas."],"loss":["O parceiro venceu!","Que tal tentar outra vez?"],"tie":["Empate!","Os dois guardiões brilharam."]}
		var result:Array=results[view.outcome]
		panel(Rect2(28,408,424,295),PANEL,22,GOLD.darkened(.35),true)
		rune_symbol(Rect2(189,429,102,102),4)
		label(Rect2(40,552,400,50),result[0],29,GOLD,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
		label(Rect2(40,609,400,32),result[1],18,CREAM,REG,HORIZONTAL_ALIGNMENT_CENTER)
		label(Rect2(40,654,400,26),"Sem alteração no evento ou no pet.",15,MUTED,REG,HORIZONTAL_ALIGNMENT_CENTER)
		button(Rect2(28,729,424,49),"Treinar novamente",func(): start_coop(view.mode),TEAL,BG,18)
	elif view.turn=="friend":
		panel(Rect2(28,408,424,337),PANEL_DARK,20,GOLD.darkened(.5),true)
		var art_partner:=make_art(Rect2(110,435,260,207),coop_partner_species,"pet_icon")
		art_partner.stage=1
		label(Rect2(38,652,404,36),"O parceiro está resolvendo…",21,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		label(Rect2(38,693,404,29),"Aguarde o próximo turno.",16,MUTED,REG,HORIZONTAL_ALIGNMENT_CENTER)
	else:
		var puzzle:Dictionary=view.puzzle
		var clue:=""
		match puzzle.kind:
			"element": clue="Encontre a runa de "+CoopPreview.ELEMENTS[int(puzzle.element)]
			"solo": clue="Encontre a única runa sem par"
			"triple": clue="Toque na runa que aparece 3 vezes"
		label(Rect2(28,402,424,31),clue,20,CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		for i in range(9):
			var x:=50+(i%3)*130
			var y:=445+int(i/3)*102
			var value:int=puzzle.board[i]
			var col:=Color(CoopPreview.COLORS[value])
			var tile:=button(Rect2(x,y,120,93),"",func(): coop_choose(i),PANEL,CREAM,15,13)
			tile.tooltip_text=CoopPreview.ELEMENTS[value]
			rune_symbol(Rect2(x+34,y+6,52,52),value)
			label(Rect2(x+5,y+59,110,26),CoopPreview.ELEMENTS[value],15,col,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	if not done: label(Rect2(28,754,424,29),coop_notice,14,MUTED,REG,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,797,424,47),"Voltar ao altar",coop_to_menu,PANEL,TEAL,18)
	footer("A prática não concede moedas, XP ou recordes")

# A single book brings the previously separate care/arcade/garden systems
# together without presenting daily attendance as a requirement.
func open_journey()->void:
	if show_loss() or not pet.born: return
	journey_notice=""
	screen="journey"
	redraw()

func journey_go(destination:String)->void:
	match destination:
		"food":
			room=1
			home()
		"routine": open_routine()
		"arcade": open_arcade()
		"trail": open_trails()
		"garden": open_garden()
		"collection": open_collection()

func receive_chapter()->void:
	if not pet.claim_chapter(): return
	pet.save()
	play_game_foley("achievement",-7)
	vocalize("win")
	journey_notice="Capítulo concluído! +2 frutas na despensa."
	redraw()

func draw_journey()->void:
	label(Rect2(26,22,428,48),"Livro da jornada",33,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(26,71,428,24),"Seu caminho com "+pet.pet_name,16,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var img:=TextureRect.new()
	img.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	img.clip_contents=true
	img.texture=TRAIL_ART
	img.position=Vector2(27,106)
	img.size=Vector2(426,155)
	img.mouse_filter=Control.MOUSE_FILTER_IGNORE
	content.add_child(img)
	panel(Rect2(29,187,422,71),Color("#211a3edb"),10,GOLD)
	label(Rect2(42,191,260,30),"Trilhas encantadas",23,CREAM,DISPLAY_FONT)
	label(Rect2(42,223,250,24),"%d de 6 relíquias encontradas"%pet.trail_progress("regions"),14,GOLD,BOLD)
	button(Rect2(316,198,126,48),"Explorar",open_trails,GOLD,BG,16,11)
	var chapter:int=pet.trails.chapter
	var all_done:=chapter>=Trails.CHAPTERS.size()
	for i in range(4):
		var x:=29+i*107
		panel(Rect2(x,272,100,40),TEAL.darkened(.5) if i<chapter else PANEL_DARK,10,GOLD if i==chapter else Color("#655071"))
		label(Rect2(x,277,100,30),["I","II","III","IV"][i]+("  ✓" if i<chapter else ""),15,GOLD if i==chapter else TEAL if i<chapter else MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	if all_done:
		panel(Rect2(27,325,426,336),PANEL,16,GOLD)
		var mini=make_art(Rect2(154,340,172,154),pet.species,"pet_icon")
		mini.stage=pet.growth_stage()
		label(Rect2(33,500,414,44),"Lenda de Encantics!",30,GOLD,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
		var msg:=world_wrap(Rect2(50,552,380,75),"Todos os capítulos foram concluídos. Continue cuidando, explorando e colecionando medalhas com seus Felidracos.",17,CREAM,BOLD)
		msg.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	else:
		var ch:Dictionary=Trails.CHAPTERS[chapter]
		label(Rect2(29,320,422,38),ch.name,26,CREAM,DISPLAY_FONT)
		label(Rect2(29,359,422,25),ch.desc,15,MUTED,BOLD)
		for i in range(3):
			var goal:Array=ch.goals[i]
			var progress:int=mini(int(goal[1]),pet.trail_progress(goal[0]))
			var complete:=progress>=int(goal[1])
			var y:=395+i*78
			panel(Rect2(28,y,424,70),PANEL,13,TEAL.darkened(.4) if complete else Color("#655071"))
			label(Rect2(42,y+4,295,27),goal[2],17,CREAM,BOLD)
			panel(Rect2(42,y+39,193,7),PANEL_DARK,4)
			panel(Rect2(42,y+39,maxf(1,193*float(progress)/float(goal[1])),7),TEAL if complete else GOLD,4)
			label(Rect2(247,y+29,61,23),"%d/%d"%[progress,goal[1]],14,TEAL if complete else GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
			var go:=button(Rect2(321,y+12,121,46),"Feito ✓" if complete else "Ir agora",func(): journey_go(goal[3]),TEAL if complete else PANEL_DARK,BG if complete else CREAM,14,11)
			go.disabled=complete
		var prize:=button(Rect2(28,635,424,53),"Receber +%d moedas e 2 frutas"%ch.coins,receive_chapter,GOLD,BG,17,12)
		prize.disabled=not pet.chapter_ready()
	label(Rect2(28,700,424,27),journey_notice if not journey_notice.is_empty() else "Objetivos permanentes · Sem prazo",14,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	icon_button(Rect2(28,739,206,53),"Missões do dia","book",open_daily,PANEL,CREAM,15,11)
	icon_button(Rect2(244,739,208,53),"Álbum de fotos","camera",open_photo,PANEL,CREAM,15,11)
	button(Rect2(28,808,424,52),"Voltar para casa",home,TEAL,BG,18)

func open_trails()->void:
	if show_loss() or not pet.born: return
	trail_confirm=false
	trails_notice=""
	screen="trails"
	redraw()

func abandon_route()->void:
	if pet.trails.active.is_empty(): return
	if not trail_confirm:
		trail_confirm=true
		trails_notice="Cancelar a trilha? As runas desta tentativa serão perdidas."
		redraw()
		return
	if pet.abandon_trail():
		pet.save()
		trail_confirm=false
		trails_notice="Trilha encerrada. Escolha outra quando quiser."
		redraw()

func enter_trail(region:int)->void:
	if screen!="trails" or not app_active: return
	pet.advance(now())
	if show_loss() or not pet.born: return
	if not pet.trail_unlocked(region): return
	if not pet.trails.active.is_empty():
		if int(pet.trails.active.region)!=region:
			trails_notice="Retome ou cancele a trilha em andamento."
			redraw()
			return
		if not pet.trail_ours():
			var slot:int=pet.trails.active.slot
			if not pet.switch_slot(slot,now()) or not pet.trail_ours():
				trails_notice="O Felidraco desta trilha não está no santuário."
				redraw()
				return
	else:
		var reason:String=pet.trail_refusal(true)
		if not reason.is_empty():
			trails_notice=refusal_phrase(reason)
			redraw()
			return
		if not pet.start_trail(region): return
	trail_confirm=false
	trails_notice="Toque em uma casa vizinha. Recolha as 3 runas e volte pelo portal."
	pet.save()
	screen="trail"
	redraw()

func draw_trails()->void:
	label(Rect2(26,20,428,52),"Trilhas encantadas",32,GOLD,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(26,71,428,25),"%d / 6 relíquias  ·  Explore sem cronômetro"%pet.trail_progress("regions"),15,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var accent:=Color(Pet.SPECIES[pet.species].color)
	panel(Rect2(28,108,424,75),PANEL,13,accent.darkened(.4))
	var avatar=make_art(Rect2(34,112,65,65),pet.species,"pet_icon")
	avatar.stage=pet.growth_stage()
	label(Rect2(104,110,229,27),pet.pet_name+" • "+Trails.TALENTS[pet.species],16,CREAM,BOLD)
	label(Rect2(104,137,336,23),"Energia %d%%  ·  Comida %d%%  ·  Magia %d%%"%[roundi(pet.needs[2]),roundi(pet.needs[0]),roundi(pet.needs[5])],13,accent,BOLD)
	label(Rect2(104,158,334,20),Trails.TERRAIN_NAMES[pet.species]+" custam só 1 passo.",12,MUTED,BOLD)
	var active:Dictionary=pet.trails.active
	for i in range(Trails.REGION_COUNT):
		var info:Dictionary=Trails.REGION_DATA[i]
		var col:=Color(info.color)
		var y:=196+i*82
		var unlocked:bool=pet.trail_unlocked(i)
		var underway:bool=not active.is_empty() and int(active.region)==i
		var points:int=pet.trails.medals[i]
		var card:=button(Rect2(28,y,424,74),"",func(): enter_trail(i),PANEL if unlocked else PANEL_DARK,CREAM,14,14)
		card.disabled=not unlocked
		panel(Rect2(37,y+8,57,58),col.darkened(.63),12,col.darkened(.25))
		var emblem:=ElementSymbol.new()
		emblem.species=i
		emblem.tint=col if unlocked else col.darkened(.5)
		emblem.position=Vector2(46,y+17)
		emblem.size=Vector2(39,39)
		content.add_child(emblem)
		label(Rect2(105,y+6,245,27),info.name,19,CREAM if unlocked else MUTED,BOLD)
		label(Rect2(105,y+34,245,26),info.relic if points>0 else "%d passos • 3 runas e um portal"%int(info.steps) if unlocked else "Conclua a trilha anterior",13,col if unlocked else MUTED,BOLD)
		var state:String="RETOMAR" if underway else "BLOQUEADO" if not unlocked else ["ENTRAR","BRONZE","PRATA","OURO"][points]
		panel(Rect2(352,y+18,90,39),col.darkened(.65) if unlocked else PANEL,9,col.darkened(.5))
		if points>0 and unlocked and not underway: medal_icon(Rect2(356,y+17,41,41),points)
		label(Rect2(370 if points>0 and unlocked and not underway else 352,y+21,72 if points>0 and unlocked and not underway else 90,33),state,11,col if unlocked else MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var notice:=world_wrap(Rect2(30,694,420,49),trails_notice if not trails_notice.is_empty() else "Cada terreno é diferente. Encontre o baú opcional para melhorar a medalha.",14,TEAL,BOLD)
	notice.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	if not active.is_empty():
		button(Rect2(28,750,424,45),"Confirmar cancelamento" if trail_confirm else "Cancelar trilha em andamento",abandon_route,Color("#634353"),CREAM,15,11)
	else:
		button(Rect2(28,750,424,45),"Cuidar antes de explorar",open_routine,PANEL,CREAM,15,11)
	button(Rect2(28,810,206,50),"Livro da jornada",open_journey,TEAL,BG,16,12)
	button(Rect2(244,810,208,50),"Voltar ao lar",home,PANEL,CREAM,16,12)

func draw_trail()->void:
	var r:Dictionary=pet.trails.active
	if r.is_empty() or not pet.trail_ours():
		screen="trails"
		draw_trails()
		return
	var info:Dictionary=Trails.REGION_DATA[r.region]
	var accent:=Color(info.color)
	label(Rect2(25,19,430,42),info.name,29,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(25,62,430,25),pet.pet_name+" · "+Trails.TALENTS[pet.species],16,accent,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	panel(Rect2(28,99,424,91),PANEL,13,accent.darkened(.4))
	trail_steps_label=label(Rect2(39,106,191,35),"",23,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	trail_runes_label=label(Rect2(238,106,201,35),"",23,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	trail_need_label=label(Rect2(33,147,414,32),"",14,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var instructions:=world_wrap(Rect2(30,197,420,48),"Toque nas casas vizinhas destacadas. Pegue 3 runas e alcance o portal. O baú é opcional.",15,CREAM,BOLD)
	instructions.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	trail_board=TrailBoard.new()
	trail_board.position=Vector2(30,253)
	trail_board.size=Vector2(420,420)
	trail_board.run=r.duplicate(true)
	trail_board.species=pet.species
	trail_board.stage=pet.growth_stage()
	trail_board.tile_pressed.connect(move_trail)
	content.add_child(trail_board)
	trail_status_label=world_wrap(Rect2(30,681,420,50),"",15,TEAL,BOLD)
	trail_status_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	trail_boost_button=button(Rect2(28,737,233,52),"Magia: +4 passos",use_trail_boost,GOLD,BG,16,12)
	button(Rect2(272,737,180,52),"Pedir pista",hint_trail,PANEL,CREAM,16,12)
	button(Rect2(28,805,206,54),"Pausar trilha",open_trails,TEAL,BG,16,12)
	button(Rect2(245,805,207,54),"Voltar p/ cuidar",open_routine,PANEL,CREAM,16,12)
	refresh_trail()

func refresh_trail()->void:
	if screen!="trail" or not is_instance_valid(trail_steps_label) or not pet.trail_ours(): return
	var r:Dictionary=pet.trails.active
	if is_instance_valid(trail_board) and is_instance_valid(trail_board.marker): trail_board.marker.stage=pet.growth_stage()
	trail_steps_label.text="%d passos"%int(r.steps)
	trail_steps_label.add_theme_color_override("font_color",Color("#ffb7a5") if int(r.steps)<5 else GOLD)
	trail_runes_label.text="%d/3 runas"%Trails.rune_count(r.runes)
	trail_need_label.text="Energia %d%%  ·  Comida %d%%  ·  Magia %d%%"%[roundi(pet.needs[2]),roundi(pet.needs[0]),roundi(pet.needs[5])]
	var reason:String=pet.trail_refusal()
	trail_status_label.text=refusal_phrase(reason)+" A trilha fica salva." if not reason.is_empty() else trails_notice
	trail_boost_button.text="Magia já usada" if r.boost else "+4 passos · 10 magia"
	trail_boost_button.disabled=r.boost or pet.needs[5]<10 or not reason.is_empty()

func move_trail(target:int)->void:
	if screen!="trail" or not app_active: return
	pet.advance(now())
	if show_loss(): return
	var result:Dictionary=pet.trail_move(target)
	match result.get("status",""):
		"won","exhausted":
			trail_result=result
			pet.save()
			if result.status=="won": vocalize("win")
			screen="trail_result"
			redraw()
			return
		"care": trails_notice=refusal_phrase(result.reason)+" A trilha fica salva."
		"owner": trails_notice="Esta trilha pertence a outro Felidraco."
		"adjacent": trails_notice="Escolha uma casa ao lado do Felidraco."
		"wall": trails_notice="A rocha bloqueia essa passagem. Procure outro caminho."
		"closed": trails_notice="O portal abrirá quando você tiver as 3 runas."
		"budget": trails_notice="Faltam passos. Use a magia ou procure outro caminho."
		"move":
			pet.save()
			if is_instance_valid(trail_board): trail_board.set_run(pet.trails.active)
			trails_notice=("As três runas! Portal aberto." if int(pet.trails.active.runes)==7 else "Runa coletada! %d restantes."%(3-Trails.rune_count(pet.trails.active.runes))) if result.rune else "Baú encontrado! Chegue ao portal para levar o presente." if result.chest else "Talento elemental! Só 1 passo." if result.affinity else "Portal aberto!" if int(pet.trails.active.runes)==7 else "Continue seguindo a trilha."
			if result.rune or result.chest: ping()
	refresh_trail()

func use_trail_boost()->void:
	if screen!="trail" or not app_active: return
	if pet.trail_boost():
		pet.save()
		trails_notice="O talento mágico de "+pet.pet_name+" recuperou 4 passos!"
		if is_instance_valid(trail_board): trail_board.set_run(pet.trails.active,false)
		vocalize("magic")
	refresh_trail()

func hint_trail()->void:
	if screen!="trail" or not pet.trail_ours() or not app_active: return
	var route:=Trails.route(pet.trails.active)
	if route.is_empty() or route.path.is_empty(): return
	trail_board.hint=route.path[0]
	trail_board.queue_redraw()
	trails_notice="Siga a casa dourada. Rota até o portal: %d passos."%int(route.cost)
	if int(route.cost)>int(pet.trails.active.steps): trails_notice="A rota pede %d passos. A magia recupera mais 4."%int(route.cost)
	refresh_trail()

func draw_trail_result()->void:
	if trail_result.is_empty():
		draw_trails()
		return
	var won:bool=trail_result.status=="won"
	var region:int=trail_result.region
	var info:Dictionary=Trails.REGION_DATA[region]
	var color:=Color(info.color)
	label(Rect2(26,23,428,62),"Relíquia encontrada!" if won else "Fim da caminhada",31,CREAM,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(26,85,428,32),info.name,20,color,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	art=make_art(Rect2(26,135,428,345),pet.species,"farewell",3)
	art.stage=pet.growth_stage()
	panel(Rect2(28,496,424,206),PANEL,18,color.darkened(.4))
	if won:
		var tier:int=trail_result.medal
		medal_icon(Rect2(52,498,58,58),tier)
		label(Rect2(70,507,400,39),["","Bronze","Prata","Ouro"][tier]+"  ·  "+str(info.relic),23,GOLD,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
		label(Rect2(40,552,400,34),"+%d moedas  •  +%d XP"%[trail_result.coins,12+tier*5],22,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		var chest:Dictionary=Catalog.item(trail_result.item)
		label(Rect2(40,591,400,29),"Presente: "+str(chest.name) if not chest.is_empty() else "Você pode tentar pegar o baú na próxima vez.",15,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		label(Rect2(40,627,400,30),"%d passos restantes • %s"%[trail_result.remaining,"Nova trilha liberada" if trail_result.first and region<5 else "Medalha atualizada" if trail_result.improved else "Relíquia guardada"],14,color,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		label(Rect2(40,660,400,26),"Alegria e vínculo aumentaram!",14,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	else:
		label(Rect2(40,510,400,40),"%d/3 runas encontradas"%int(trail_result.runes),25,color,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		var msg:=world_wrap(Rect2(52,567,376,92),"Os passos acabaram. Seu Felidraco está a salvo. Planeje outro caminho ou use magia na próxima tentativa.",18,CREAM,BOLD)
		msg.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var next_region:=region+1 if won and region<5 else region
	button(Rect2(28,716,424,55),"Próxima trilha" if next_region!=region else "Tentar novamente",func(): screen="trails"; enter_trail(next_region),GOLD,BG,19,13)
	button(Rect2(28,784,206,67),"Ver o mapa",open_trails,TEAL,BG,18,13)
	button(Rect2(244,784,208,67),"Cuidar do Felidraco",home,PANEL,CREAM,17,13)

# A true pause freezes the arena, its timer and touch input without creating
# a new round. App background automatically pauses instead of burning time.
func pause_game(show_help:=false)->void:
	if screen!="game" or game_paused: return
	game_paused=true
	if is_instance_valid(star_board): star_board.clear_gesture()
	if is_instance_valid(arcade):
		if arcade.has_method("clear_gesture"): arcade.clear_gesture()
		arcade.set_process(false)
	game_pause_overlay=Control.new()
	game_pause_overlay.size=Vector2(480,900)
	game_pause_overlay.mouse_filter=Control.MOUSE_FILTER_STOP
	content.add_child(game_pause_overlay)
	render_game_pause(show_help)

func render_game_pause(show_help:bool)->void:
	if not game_paused or not is_instance_valid(game_pause_overlay): return
	for child in game_pause_overlay.get_children():
		game_pause_overlay.remove_child(child);child.queue_free()
	var previous:=content
	content=game_pause_overlay
	var dim:=ColorRect.new()
	dim.color=Color("#160f28f3")
	dim.size=Vector2(480,900)
	dim.mouse_filter=Control.MOUSE_FILTER_IGNORE
	content.add_child(dim)
	if show_help:
		label(Rect2(28,70,424,44),"Como jogar",30,GOLD,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
		draw_tutorial_steps(game_kind,128)
		button(Rect2(28,650,424,57),"Continuar partida",resume_game,TEAL,BG,20)
		button(Rect2(28,721,424,51),"Voltar à pausa",func():render_game_pause(false),PANEL,CREAM,17)
	else:
		panel(Rect2(40,239,400,423),PANEL,22,GOLD,true)
		label(Rect2(52,258,376,52),"Pausa",34,GOLD,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
		label(Rect2(52,319,376,30),"%s · %d %s"%[GAME_INFO[game_kind][0],game_hits,"cristais" if game_kind=="dash" else "pontos"],16,CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		label(Rect2(52,354,376,28),"Tempo e tabuleiro pausados.",16,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		button(Rect2(62,397,356,61),"Continuar partida",resume_game,GOLD,BG,20,15)
		button(Rect2(62,473,356,58),"Como jogar",func():render_game_pause(true),TEAL,BG,18,13)
		button(Rect2(62,546,356,60),"Abandonar prova" if game_kind in Games.COMPETITIONS else "Encerrar e receber pontos",finish_game,PANEL_DARK,CREAM,16,13)
	content=previous

func resume_game()->void:
	if screen!="game" or not game_paused or not app_active: return
	game_paused=false
	if is_instance_valid(game_pause_overlay):
		game_pause_overlay.hide()
		game_pause_overlay.queue_free()
	game_pause_overlay=null
	if is_instance_valid(arcade):
		if arcade.has_method("clear_gesture"): arcade.clear_gesture()
		arcade.set_process(true)

func draw_dash_game()->void:
	# Full-bleed race view: no living-room frame bleeding through the field.
	# The pause screen already offers an explicit way to finish the race.
	panel(Rect2(0,0,480,900),Color("#121b23"),0)
	label(Rect2(18,9,302,38),"Disparada dos Cristais",23,GOLD,DISPLAY_FONT)
	button(Rect2(320,12,38,37),"?",func():pause_game(true),GOLD,BG,19,10)
	button(Rect2(364,12,98,37),"Pausa",pause_game,PANEL,CREAM,14,10)
	game_level_label=label(Rect2(18,47,444,25),("Projeção mágica" if game_projection else pet.pet_name)+"  ·  Nível %d · "%game_difficulty+Games.level_name(game_difficulty),13,TEAL,BOLD)
	arcade=CrystalDash.new()
	arcade.mode="dash"
	arcade.position=Vector2(0,76)
	arcade.size=Vector2(480,798)
	arcade.species=pet.species
	arcade.growth_stage=pet.growth_stage()
	arcade.energy_start=100.0
	arcade.food_start=100.0
	arcade.independent_stamina=true
	arcade.difficulty=game_difficulty
	arcade.scored.connect(on_arcade_score)
	arcade.cue.connect(on_dash_cue)
	var session:=game_session
	arcade.completed.connect(func(): call_deferred("finish_session",session))
	content.add_child(arcade)
	label(Rect2(12,875,456,22),"Encerrar corrida: menu de pausa",16,Color("#8ba8ad"),BOLD,HORIZONTAL_ALIGNMENT_CENTER)

func dash_command(action:String)->void:
	if screen=="game" and game_kind=="dash" and not game_paused and app_active and is_instance_valid(arcade):
		arcade.command(action)

func on_dash_cue(kind:String)->void:
	match kind:
		"footstep": play_game_foley("footstep",-25)
		"landing": play_game_foley("landing",-12)
		"crystal": play_game_foley("crystal",-9)
		"jump","slide":
			play_game_foley("flutter",-11);arcade_voice("jump")
		"lane": play_game_foley("wing",-20)
		"miss":
			play_game_foley("bump",-7);vocalize("huff")
		"magic": play_game_foley("crystal",-5)
		_: vocalize(kind)

func settle_dash_exertion()->void:
	if screen!="game" or game_kind!="dash" or not pet.born or not is_instance_valid(arcade) or game_projection: return
	var state=arcade.run
	var total:=Vector3(state.energy_used,state.food_used,state.dirt_used)
	var spent:Vector3=(total-dash_charged).max(Vector3.ZERO)
	dash_charged=total
	pet.needs[2]=maxf(0,float(pet.needs[2])-spent.x)
	pet.needs[0]=maxf(0,float(pet.needs[0])-spent.y)
	pet.needs[1]=maxf(0,float(pet.needs[1])-spent.z)
	if state.active and not pet.can_play():
		game_projection=true
		if is_instance_valid(game_level_label): game_level_label.text="Projeção mágica · Nível %d"%game_difficulty

func draw_dash_result()->void:
	var crystals:int=int(dash_result.get("crystals",0))
	var meters:int=int(dash_result.get("meters",0))
	var points:int=int(dash_result.get("points",Games.dash_points(crystals)))
	var best:Dictionary=pet.dash_best(pet.species)
	var why:String=str(dash_result.get("reason","manual"))
	var color:=Games.medal_color(points)
	label(Rect2(25,22,430,45),"Novo recorde!" if game_record_new else "Corrida concluída!",32,GOLD,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(25,70,430,26),"Disparada dos Cristais · "+Games.medal_name(points),17,color,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var portal=make_art(Rect2(26,106,428,286),pet.species,"farewell",3)
	portal.stage=pet.growth_stage()
	star_row(Rect2(100,330,280,64),Games.medal(points),true)
	panel(Rect2(28,406,424,156),PANEL,17,color.darkened(.35))
	label(Rect2(39,419,199,46),str(crystals),36,GOLD,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(240,419,200,46),str(meters)+"m",36,TEAL,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(39,466,199,26),"CRISTAIS",14,CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(240,466,200,26),"DISTÂNCIA",14,CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(42,508,396,37),"+%d moedas  ·  +%d XP"%[game_reward,int(dash_result.get("xp",0))],22,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	panel(Rect2(28,573,424,109),PANEL_DARK,13,Color("#655071"))
	label(Rect2(40,580,400,30),"Maior marca: %d cristais  ·  %dm"%[best.crystals,best.meters],16,CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(40,611,400,26),"%d desafios desviados · Combo %d"%[int(dash_result.get("dodged",0)),int(dash_result.get("combo",0))],14,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var msg:String="O Felidraco precisa descansar." if why=="tired" else "Hora de comer antes de correr." if why=="hungry" else "O Felidraco se recuperou dos obstáculos." if why=="collision" else "Uma aventura favorita!" if crystals>0 and pet.learned_preference("game")=="dash" else "Até a próxima corrida!"
	label(Rect2(40,641,400,29),msg,14,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(28,690,424,28),"Energia %d%%  ·  3 estrelas: 60 cristais"%roundi(pet.needs[2]),14,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,733,424,57),"Próximo nível · %d"%next_game_level() if next_game_level()>game_initial_difficulty else "Correr novamente",func(): start_game("dash",next_game_level()),GOLD,BG,20,13)
	button(Rect2(28,804,137,56),"Mais jogos",open_arcade,TEAL,BG,15,12)
	button(Rect2(173,804,137,56),"Compartilhar",open_share_dash,GOLD,BG,14,12)
	button(Rect2(318,804,134,56),"Cuidar",home,PANEL,CREAM,15,12)

# Arenas Míticas: three new original trials. Separate from the old cup
# and its journal; no migration or overwrite of existing records.
func trial_index()->int:return maxi(0,TrialRules.MODES.find(trial_mode))
func trial_thumbnail(rect:Rect2,index:int,phase:=1)->void:
	var image:=TextureRect.new()
	image.position=rect.position;image.size=rect.size;image.texture=TrialArt.background(index,phase)
	image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	image.mouse_filter=Control.MOUSE_FILTER_IGNORE;content.add_child(image)
func open_trials()->void:
	if is_instance_valid(trial_client):trial_client.close_room()
	trial_mission=0;trial_notice="";screen="trials_menu";redraw()
func open_trial_detail(index:int)->void:
	trial_mode=TrialRules.MODES[clampi(index,0,2)];trial_mission=0;trial_notice="";screen="trials_detail";redraw()
func draw_trials_menu()->void:
	label(Rect2(26,18,340,48),"Arenas Míticas",33,GOLD,DISPLAY_FONT)
	button(Rect2(365,23,88,40),"Voltar",open_arcade,PANEL,CREAM,15,11)
	label(Rect2(27,74,426,32),"Campanha de 15 etapas · partidas livres · online",16,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(3):
		var y:=120.0+i*230
		button(Rect2(28,y,424,213),"",func():open_trial_detail(i),PANEL_DARK,CREAM,15,15)
		trial_thumbnail(Rect2(33,y+5,168,203),i)
		var name:=world_wrap(Rect2(214,y+16,221,68),TrialRules.TITLES[i],23,GOLD,DISPLAY_FONT);name.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		var hint:=world_wrap(Rect2(214,y+85,223,64),TRIAL_HINTS[i],15,CREAM,BOLD);hint.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		label(Rect2(214,y+161,220,37),"Escolher prova  ›",16,TEAL,BOLD)
	button(Rect2(28,824,424,44),"Voltar ao salão",open_arcade,TEAL,BG,16)
func draw_trials_detail()->void:
	var i:=trial_index()
	label(Rect2(22,16,350,53),TrialRules.TITLES[i],26,GOLD,DISPLAY_FONT)
	button(Rect2(370,23,83,41),"Voltar",open_trials,PANEL,CREAM,15,10)
	trial_thumbnail(Rect2(28,78,424,267),i)
	panel(Rect2(28,310,424,41),PANEL_DARK,10)
	label(Rect2(32,315,416,32),["Corrida ao cume · 65 s","Coleta competitiva · 60 s","Sobrevivência · 3 vidas"][i],17,CREAM,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	panel(Rect2(28,367,424,188),PANEL,15)
	label(Rect2(45,377,389,28),"Como jogar",20,GOLD,BOLD)
	var rules:=world_wrap(Rect2(45,407,390,136),TRIAL_RULES[i],17,CREAM,BOLD);rules.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	label(Rect2(28,568,424,31),"Partida livre · dificuldade da IA",18,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	for j in range(3):
		var level:=j+1
		button(Rect2(28+j*143,606,137,53),["Fácil","Normal","Difícil"][j],func():trial_level=level;redraw(),GOLD if trial_level==level else PANEL,BG if trial_level==level else CREAM,17,11)
	label(Rect2(34,663,412,27),"Três fases: perigos aumentam para todos.",13,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,700,424,68),"Campanha · 5 etapas",open_trials_campaign,GOLD,BG,22)
	button(Rect2(28,783,207,65),"Jogar livre",start_trial_solo,TEAL,BG,19)
	var online_button:=button(Rect2(245,783,207,65),"Offline (teste)" if age_test_mode else "Online",open_trial_room,PANEL,CREAM,19)
	online_button.disabled=age_test_mode
func trial_can_play()->bool:
	if not pet.born:return false
	pet.advance(now())
	if show_loss():return false
	trial_projection=not pet.can_play()
	return true
func start_trial_solo()->void:
	trial_mission=0
	if not trial_can_play():return
	trial_online=false;trial_local_id=0;trial_result={};trial_reward=0;trial_session+=1
	screen="trials_game";redraw()
func open_trial_room()->void:
	if age_test_mode: return
	trial_mission=0
	if not trial_can_play():return
	trial_client.close_room();trial_notice="";screen="trials_room";redraw()
func join_trial_room()->void:
	if not is_instance_valid(trial_code_input):return
	var code:=trial_code_input.text.strip_edges().to_upper()
	if code.length()!=8:trial_notice="Informe o código de 8 caracteres.";redraw();return
	trial_client.connect_room(trial_mode,pet.species,code,false,pet.growth_stage())
func draw_trials_room()->void:
	label(Rect2(25,20,337,49),"Arena online",32,GOLD,DISPLAY_FONT)
	button(Rect2(366,24,86,42),"Voltar",func():trial_client.close_room();screen="trials_detail";redraw(),PANEL,CREAM,15,11)
	trial_thumbnail(Rect2(28,81,424,219),trial_index())
	var connected:bool=trial_client.status=="lobby"
	panel(Rect2(28,317,424,74),PANEL_DARK,15)
	var title:String="Sala "+trial_client.room_code if connected else "Partidas por código"
	label(Rect2(35,322,410,35),title,24,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(35,357,410,27),"2 a 4 jogadores · sem chat" if connected else "Jogue com 2 a 4 pessoas em tempo real",15,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	if connected:
		for i in range(4):
			var x:=28+i*107;panel(Rect2(x,404,100,114),PANEL,12)
			if i<trial_client.species.size():
				var icon=make_art(Rect2(x+12,408,76,81),trial_client.species[i],"pet_icon")
				icon.stage=1
				label(Rect2(x,491,100,24),"Você" if i==trial_client.slot else "P%d"%(i+1),14,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
			else:label(Rect2(x,437,100,36),"Vaga livre",13,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		button(Rect2(28,539,424,55),"Copiar código da sala",func():DisplayServer.clipboard_set(trial_client.room_code),PANEL,CREAM,17)
		var start:=button(Rect2(28,617,424,65),"Começar partida" if trial_client.is_host else "Aguardando anfitrião",func():trial_client.start_room(),TEAL,BG,20)
		start.disabled=not trial_client.is_host or trial_client.species.size()<2
		button(Rect2(28,706,424,55),"Sair da sala",func():trial_client.close_room();redraw(),PANEL,CREAM,17)
	else:
		var enabled:bool=trial_client.configured()
		var new_room:=button(Rect2(28,421,424,64),"Criar sala privada",func():trial_client.connect_room(trial_mode,pet.species,"",false,pet.growth_stage()),GOLD,BG,20)
		new_room.disabled=not enabled or trial_client.status=="connecting"
		trial_code_input=LineEdit.new();trial_code_input.position=Vector2(28,515);trial_code_input.size=Vector2(424,58);trial_code_input.max_length=8
		trial_code_input.placeholder_text="Código da sala";trial_code_input.add_theme_font_override("font",BOLD);trial_code_input.add_theme_font_size_override("font_size",21)
		trial_code_input.alignment=HORIZONTAL_ALIGNMENT_CENTER;content.add_child(trial_code_input)
		var join:=button(Rect2(28,587,424,60),"Entrar na sala",join_trial_room,TEAL,BG,20);join.disabled=not enabled or trial_client.status=="connecting"
	var message:String=trial_notice if trial_notice!="" else trial_client.notice
	if not trial_client.configured():message="Online em homologação. O servidor público ainda não está configurado. O modo solo funciona sem internet."
	var hint:=world_wrap(Rect2(38,774,404,86),message,15,MUTED,BOLD);hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
func on_trial_connection()->void:
	if screen=="trials_room":
		if trial_client.status=="lobby":trial_mode=trial_client.mode
		redraw()
	elif screen=="trials_game" and trial_online and trial_client.status in ["offline","error"]:
		trial_notice="Conexão encerrada. Partida não contabilizada.";screen="trials_room";redraw()
func on_trial_online_started()->void:
	if screen!="trials_room":return
	trial_mode=trial_client.mode;trial_online=true;trial_local_id=trial_client.slot;trial_projection=not pet.can_play();trial_session+=1
	trial_result={};trial_reward=0;screen="trials_game";redraw()
func draw_trials_game()->void:
	var i:=trial_index()
	var short:String=["Pico das Escamas","Guardião Acorrentado","Voo da Mamãe Felidraco"][i]
	label(Rect2(18,15,354,42),short,24,GOLD,DISPLAY_FONT)
	trial_timer=label(Rect2(365,15,95,42),"%02d s"%int(TrialCampaign.stage(trial_mode,trial_mission).seconds if trial_mission>0 else TrialRules.DURATIONS[i]),20,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(20,61,290,32),"Sala privada · tempo real" if trial_online else "Etapa %d · "%trial_mission+str(TrialCampaign.stage(trial_mode,trial_mission).name) if trial_mission>0 else "Você × 3 rivais · "+["Fácil","Normal","Difícil"][trial_level-1],14,CREAM,BOLD)
	if not trial_online:
		trial_pause_button=button(Rect2(329,61,126,32),"Pausar",toggle_trial_pause,PANEL,CREAM,14,9)
	else:label(Rect2(329,61,126,32),"Sem pausa",13,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	trial_board=TrialBoard.new();trial_board.position=Vector2(18,100);trial_board.size=Vector2(444,706)
	trial_board.mode=trial_mode;trial_board.species=pet.species;trial_board.stage=pet.growth_stage();trial_board.difficulty=trial_level
	trial_board.online=trial_online;trial_board.mission_level=trial_mission
	if trial_online:trial_board.client=trial_client
	var session:=trial_session
	trial_board.completed.connect(func(v):call_deferred("finish_trial",session,v))
	trial_board.cue.connect(on_trial_cue)
	content.add_child(trial_board)
	button(Rect2(28,824,424,44),"Abandonar prova",abandon_trial,PANEL,CREAM,16,11)
func on_trial_cue(kind:String)->void:
	match kind:
		"trial_rock_hit":play_game_foley("bump",-5);play_game_foley("trial_rock_roll",-17);arcade_voice("fall")
		"trial_chain":play_game_foley("trial_sky_chain",-5);play_game_foley("wing",-12);arcade_voice("miss")
		"warning":play_game_foley("error",-17)
		_:play_game_foley(kind,-9 if kind.begins_with("trial_") else -12)
func toggle_trial_pause()->void:
	if trial_online or not is_instance_valid(trial_board):return
	trial_board.set_paused(not trial_board.paused);trial_pause_button.text="Continuar" if trial_board.paused else "Pausar"
func abandon_trial()->void:
	if trial_online:trial_client.close_room()
	trial_session+=1;trial_notice="";screen="trials_mission" if trial_mission>0 else "trials_detail";redraw()
func finish_trial(session:int,v:Dictionary)->void:
	if screen!="trials_game" or session!=trial_session or not bool(v.get("complete",false)):return
	trial_session+=1;trial_result=v.duplicate(true)
	if trial_mission>0 and not trial_online:
		trial_mission_result=TrialCampaign.evaluate(trial_mode,trial_mission,v)
		var outcome:=TrialCampaign.record(campaign_path(),trial_book,trial_mode,trial_mission,trial_mission_result)
		trial_mission_saved=bool(outcome.saved)
		trial_reward=int(outcome.bonus)
		pet.coins+=trial_reward
		pet.save()
		vocalize("win" if int(trial_mission_result.get("stars",0))>0 else "happy")
		screen="trials_result";redraw()
		return
	if not trial_online:
		var rank:int=trial_result.ranks[0]
		trial_reward=pet.reward_trial(rank,float(v.elapsed),not trial_projection)
		pet.save()
	if trial_online:trial_client.close_room()
	vocalize("win" if trial_result.ranks[trial_local_id]==1 else "happy")
	screen="trials_result";redraw()
func draw_trials_result()->void:
	if trial_mission>0:
		draw_trials_mission_result();return
	label(Rect2(25,20,430,42),TrialRules.TITLES[trial_index()],28,GOLD,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	var rank:int=trial_result.ranks[trial_local_id] if not trial_result.is_empty() else 4
	trial_thumbnail(Rect2(28,79,424,193),trial_index())
	star_row(Rect2(120,170,240,62),maxi(0,4-rank),true)
	panel(Rect2(28,237,424,49),PANEL_DARK,10)
	label(Rect2(34,242,412,41),"Campeão!" if rank==1 else "%dº lugar"%rank,30,TEAL,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	var ids:=range(trial_result.get("players",[]).size())
	ids.sort_custom(func(a,b):return int(trial_result.ranks[a])<int(trial_result.ranks[b]) if trial_result.ranks[a]!=trial_result.ranks[b] else a<b)
	for i in range(ids.size()):
		var id:int=ids[i];var a:Dictionary=trial_result.players[id];var y:=306+i*80
		panel(Rect2(28,y,424,72),PANEL if id==trial_local_id else PANEL_DARK,13)
		label(Rect2(38,y+10,45,48),"%dº"%int(trial_result.ranks[id]),23,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
		var icon=make_art(Rect2(86,y+6,64,60),a.species,"pet_icon");icon.stage=int(a.get("stage",1))
		label(Rect2(162,y+9,148,50),"Você" if id==trial_local_id else TrialRules.rival_name(a,trial_local_id),18,TEAL if id==trial_local_id else CREAM,BOLD)
		var score:=str(roundi(a.p.y))+" m" if trial_mode=="mountain" else str(a.crystals)+" cristais" if trial_mode=="vault" else "%d vidas · %ds"%[int(a.lives),roundi(a.survival)]
		label(Rect2(300,y+10,140,48),score,15,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	label(Rect2(28,638,424,42),"Recompensa solo: +%d moedas"%trial_reward if not trial_online else "Partida online de teste · sem prêmios persistentes",16,TEAL,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,705,424,70),"Jogar novamente",open_trial_room if trial_online else start_trial_solo,TEAL,BG,21)
	button(Rect2(28,792,424,60),"Outras arenas",open_trials,PANEL,CREAM,18)

# Expeditions do not alter ranked or private-room competition rules.
func campaign_path()->String:return pet.save_path+".expeditions"
func open_trials_campaign()->void:
	trial_book=TrialCampaign.read_book(campaign_path())
	trial_mission=0;screen="trials_campaign";redraw()
func select_trial_mission(level:int)->void:
	if not TrialCampaign.unlocked(trial_book,trial_mode,level):return
	trial_mission=level;screen="trials_mission";redraw()
func expedition_icon(rect:Rect2,index:int)->void:
	var icon:=TextureRect.new();icon.position=rect.position;icon.size=rect.size
	icon.texture=ExpeditionArt.icon(index);icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
	content.add_child(icon)
func draw_trials_campaign()->void:
	label(Rect2(24,14,335,46),"Expedições",34,GOLD,DISPLAY_FONT)
	button(Rect2(367,20,85,42),"Voltar",func():open_trial_detail(trial_index()),PANEL,CREAM,15)
	trial_thumbnail(Rect2(28,76,424,143),trial_index())
	panel(Rect2(28,180,424,39),PANEL_DARK,10)
	var total:=0
	for level in range(1,6):total+=TrialCampaign.stars_at(trial_book,trial_mode,level)
	label(Rect2(42,183,396,35),"%s · %d/15 estrelas"%[["Escalada","Câmara","Voo"][trial_index()],total],19,GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	for level in range(1,6):
		var y:=236+(level-1)*119
		var cfg:=TrialCampaign.stage(trial_mode,level)
		var allowed:=TrialCampaign.unlocked(trial_book,trial_mode,level)
		var b:=button(Rect2(28,y,424,109),"",func():select_trial_mission(level),PANEL if allowed else PANEL_DARK,CREAM,18,13)
		b.disabled=not allowed
		label(Rect2(43,y+9,42,35),"%02d"%level,24,GOLD if allowed else MUTED,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
		label(Rect2(94,y+8,344,35),str(cfg.name),20,CREAM if allowed else MUTED,BOLD)
		label(Rect2(94,y+48,228,30),TrialCampaign.title_goal(trial_mode,int(cfg.goal)),15,TEAL if allowed else MUTED,BOLD)
		if allowed:star_row(Rect2(321,y+47,112,37),TrialCampaign.stars_at(trial_book,trial_mode,level))
		else:label(Rect2(313,y+49,127,25),"Bloqueado",14,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	button(Rect2(28,838,424,39),"Voltar à arena",func():open_trial_detail(trial_index()),PANEL,CREAM,15)
func draw_trials_mission()->void:
	var cfg:=TrialCampaign.stage(trial_mode,trial_mission)
	if cfg.is_empty():return
	label(Rect2(25,15,340,45),"Etapa %02d / 05"%trial_mission,27,GOLD,DISPLAY_FONT)
	button(Rect2(366,20,86,42),"Voltar",open_trials_campaign,PANEL,CREAM,15)
	trial_thumbnail(Rect2(28,75,424,250),trial_index(),trial_mission)
	panel(Rect2(28,273,424,57),PANEL_DARK,11)
	label(Rect2(35,277,410,45),str(cfg.name),24,GOLD,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	panel(Rect2(28,344,424,238),PANEL,15)
	label(Rect2(44,354,392,36),"Metas da etapa",22,GOLD,BOLD)
	var lines:=[TrialCampaign.title_goal(trial_mode,int(cfg.goal))+" após %ds (limite %ds)"%[int(cfg.hold),int(cfg.seconds)] if trial_mode=="vault" else TrialCampaign.title_goal(trial_mode,int(cfg.goal))+" em %ds"%int(cfg.seconds),"Conclua com até %d impactos"%int(cfg.hits) if int(cfg.hits)>0 else "Conclua sem sofrer impactos","Cumpra as duas metas em até %ds"%int(cfg.par)]
	for j in range(3):
		var y:=399+j*55
		star_row(Rect2(42,y-3,102,42),j+1)
		var line:=world_wrap(Rect2(153,y,285,48),lines[j],16,CREAM,BOLD)
		line.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	panel(Rect2(28,598,424,126),PANEL_DARK,12)
	var hints:=["Arraste o medalhão para subir e desviar. Observe os corredores entre as pedras.","Mova-se e salte sobre a corrente. Pegue cristais, armadura e multiplicador. A corrente continua perigosa em repouso.","Corrente vermelha baixa: PULAR. Corrente amarela alta: ABAIXAR. Observe a aproximação e o tempo do salto."]
	var hint:=world_wrap(Rect2(42,609,310 if trial_mode=="vault" else 396,102),hints[trial_index()],17,CREAM,BOLD);hint.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	if trial_mode=="vault":
		expedition_icon(Rect2(367,606,52,57),3);expedition_icon(Rect2(367,660,52,57),4)
	button(Rect2(28,747,424,73),"Iniciar expedição",start_trial_mission,TEAL,BG,22)
	label(Rect2(28,829,424,35),"Melhor resultado nesta etapa",15,MUTED,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	star_row(Rect2(170,861,140,30),TrialCampaign.stars_at(trial_book,trial_mode,trial_mission))
func start_trial_mission()->void:
	if not TrialCampaign.unlocked(trial_book,trial_mode,trial_mission) or not trial_can_play():return
	trial_online=false;trial_local_id=0;trial_result={};trial_mission_result={};trial_reward=0;trial_session+=1
	screen="trials_game";redraw()
func draw_trials_mission_result()->void:
	var cfg:=TrialCampaign.stage(trial_mode,trial_mission)
	var stars:=int(trial_mission_result.get("stars",0))
	label(Rect2(25,18,430,46),str(cfg.name),28,GOLD,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	trial_thumbnail(Rect2(28,78,424,208),trial_index(),trial_mission)
	if stars>0:expedition_icon(Rect2(159,83,162,104),ExpeditionArt.trophy(trial_mode))
	star_row(Rect2(110,173,260,85),stars,true)
	panel(Rect2(28,249,424,57),PANEL_DARK,12)
	label(Rect2(35,252,410,50),"Etapa concluída!" if stars>0 else "Tente outra vez",30,TEAL if stars>0 else GOLD,DISPLAY_FONT,HORIZONTAL_ALIGNMENT_CENTER)
	panel(Rect2(28,324,424,256),PANEL,15)
	var score:=int(trial_mission_result.get("score",0))
	var hits:=int(trial_mission_result.get("hits",0))
	var elapsed:=float(trial_mission_result.get("time",0))
	var rows:=[["Objetivo","%d / %d %s"%[score,int(cfg.goal),TrialCampaign.unit(trial_mode)]],["Impactos","%d / %d"%[hits,int(cfg.hits)]],["Tempo","%.1fs / %ds"%[elapsed,int(cfg.par)]]]
	for j in range(3):
		var y:=340+j*76
		label(Rect2(43,y,170,34),rows[j][0],19,CREAM,BOLD)
		label(Rect2(215,y,221,34),rows[j][1],19,GOLD,BOLD,HORIZONTAL_ALIGNMENT_RIGHT)
		star_row(Rect2(43,y+35,108,28),j+1 if stars>j else 0)
	label(Rect2(28,597,424,54),"Novas estrelas: +%d moedas"%trial_reward if trial_mission_saved else "Não foi possível salvar. Tente novamente.",18,TEAL if trial_mission_saved else GOLD,BOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var advance:=stars>0 and trial_mission<5 and trial_mission_saved
	if advance:button(Rect2(28,662,424,66),"Próxima etapa",func():select_trial_mission(trial_mission+1),GOLD,BG,21)
	else:button(Rect2(28,662,424,66),"Ver expedições",open_trials_campaign,GOLD,BG,21)
	button(Rect2(28,740,424,63),"Repetir etapa",start_trial_mission,TEAL,BG,20)
	button(Rect2(28,817,424,57),"Mapa de etapas",open_trials_campaign,PANEL,CREAM,17)
