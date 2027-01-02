extends SceneTree
const R=preload("res://scripts/dragon_trials_state.gd")
const C=preload("res://scripts/trial_campaign.gd")
const Art=preload("res://scripts/dragon_trials_art.gd")
const Props=preload("res://scripts/expedition_art.gd")
const Runner=preload("res://scripts/runner_art.gd")
const S=preload("res://main.tscn")
var failures:=0
func _initialize()->void:call_deferred("run")
func check(ok:bool,msg:String)->void:
 if ok:print("PASS: "+msg)
 else:failures+=1;printerr("FAIL: "+msg)
func run()->void:
 for arena in range(3):
  for level in range(1,6):
   var bg:Texture2D=Art.background(arena,level)
   check(bg!=null and bg.get_width()>0 and bg.get_height()>0,"stage backdrop %d/%d"%[arena,level])
 for i in range(9):
  var icon:Texture2D=Props.icon(i)
  check(icon!=null and icon.get_width()>0 and icon.get_height()>0,"painted object atlas region %d"%i)
 for spec in range(6):
  var idle:=Runner.frame_info(spec,50,0,"idle")
  var stride:=Runner.frame_info(spec,50,.3)
  check(idle.path==Runner.IDLE_PATH and stride.path==Runner.STRIDE_PATH and Runner.atlas(Runner.APEX_PATH)!=null,"three added character keyframes %d"%spec)
 var p:="user://expedition_regression.json"
 for suffix in ["",".bak",".tmp"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(p+suffix))
 var book:Dictionary={}
 check(C.unlocked(book,"sky",1) and not C.unlocked(book,"sky",2),"only first stage starts unlocked")
 check(not C.record(p,book,"sky",2,{"stars":3}).saved,"cannot claim locked stage")
 check(C.record(p,book,"sky",1,{"stars":2}).bonus==30 and C.unlocked(book,"sky",2),"complete opens next stage, first-clear bonus")
 check(C.record(p,book,"sky",1,{"stars":1}).bonus==0 and C.stars_at(book,"sky",1)==2,"weaker replay cannot overwrite or farm")
 check(C.record(p,book,"sky",1,{"stars":3}).bonus==10 and C.stars_at(C.read_book(p),"sky",1)==3,"star improvement persists and awards only difference")
 check(C.sanitize({"sky":[1,0,3,3,3]}).sky==[1,0,0,0,0],"corrupt noncontiguous progress sanitized")
 for mode in C.MODES:
  var previous_goal:=0
  for level in range(1,6):
   var cfg:=C.stage(mode,level)
   check(int(cfg.goal)>previous_goal and cfg.par<cfg.seconds,"authored rising goal %s %d"%[mode,level])
   previous_goal=int(cfg.goal)
   var g=R.new();g.setup(mode,[0],[],3,int(cfg.seed),[1],level);g.begin()
   check(g.players.size()==1 and g.mission_level==level,"solo expedition starts without competitors "+mode)
   var a:Dictionary=g.players[0]
   g.spawn_due=99
   if mode=="mountain":
    a.p.y=float(cfg.goal)-.2;g.command(0,Vector2(0,1));a.v=Vector2(0,100)
   elif mode=="vault":
    a.crystals=int(cfg.goal)
    g.elapsed=float(cfg.hold)
   else:a.evaded=int(cfg.goal)
   g.tick()
   var result:=C.evaluate(mode,level,g.snapshot())
   check(g.complete and result.get("stars",0)==3,"objective completion, three stars %s %d"%[mode,level])
   a.hits=int(cfg.hits)+1
   check(C.evaluate(mode,level,g.snapshot()).stars==1,"impact star condition enforced")
   a.hits=0;g.elapsed=float(cfg.par)+1
   check(C.evaluate(mode,level,g.snapshot()).stars==2,"time star condition enforced")
   var timed=R.new();timed.setup(mode,[0],[],1,int(cfg.seed),[1],level);timed.begin()
   timed.elapsed=float(cfg.seconds)-R.STEP;timed.spawn_due=99;timed.tick()
   check(timed.complete and C.evaluate(mode,level,timed.snapshot()).stars==0,"timeout fails without goal")
 # Execute complete authored hazard streams without teleporting or
 # editing counters. Strong controller is only a reproducible QA stand-in.
 for mode in C.MODES:
  for level in range(1,6):
   var cfg:=C.stage(mode,level)
   var g=R.new();g.setup(mode,[0],[],3,int(cfg.seed),[1],level);g.begin()
   var a:Dictionary=g.players[0]
   if mode!="sky":a.bot=true
   for tick in range(4000):
    if g.complete:break
    if mode=="sky":
     for chain in g.chains:
      var time:float=(a.p.y-chain.y)/g.chain_speed()
      if time<.42 and time>.35 and a.jump<=0 and a.duck<=0:g.command(0,Vector2.ZERO,"jump" if chain.kind=="low" else "duck")
    g.tick()
   check(g.complete and int(C.evaluate(mode,level,g.snapshot()).get("stars",0))>=1,"complete real hazard stream %s %d"%[mode,level])
 # Physical sky metrics, wrong vs right action.
 var flight=R.new();flight.setup("sky",[0],[],1,59,[1],1);flight.begin();flight.spawn_due=99
 var rider:Dictionary=flight.players[0]
 flight.command(0,Vector2.ZERO,"jump")
 for i in range(22):flight.tick()
 flight.chains.assign([{"id":1,"kind":"low","y":rider.p.y-.5,"hit":[]}]);flight.tick()
 check(rider.evaded==1 and rider.hits==0,"physical leap earns one dodge")
 for i in range(60):flight.tick()
 flight.chains.assign([{"id":2,"kind":"high","y":rider.p.y-.5,"hit":[]}]);flight.tick()
 check(rider.hits==1 and rider.lives==2,"unavoided chain counts impact")
 # Real UI click chain: campaign screen, locked stage, briefing, result.
 var ui=S.instantiate();ui.pet.save_path="user://campaign_ui_regression.json";root.add_child(ui);await process_frame
 ui.pet.start(0,"Flamy",ui.now());ui.pet.needs=[95.,95.,95.,75.,100.,60.]
 ui.open_trial_detail(0);ui.open_trials_campaign()
 check(ui.screen=="trials_campaign","campaign map is accessible")
 ui.select_trial_mission(2);check(ui.screen=="trials_campaign","locked stage is not selectable")
 ui.select_trial_mission(1);check(ui.screen=="trials_mission","briefing is accessible")
 ui.start_trial_mission();await process_frame
 check(ui.screen=="trials_game" and ui.trial_board.sim.players.size()==1,"campaign board contains one rider")
 var g=ui.trial_board.sim;g.begin();g.players[0].p.y=g.summit;g.tick()
 var coins:int=ui.pet.coins
 ui.finish_trial(ui.trial_session,g.snapshot())
 check(ui.screen=="trials_result" and ui.trial_mission_result.stars==3 and ui.pet.coins==coins+40,"result gives three stars and first-clear reward")
 ui.finish_trial(ui.trial_session,g.snapshot())
 check(ui.pet.coins==coins+40,"duplicate result cannot award twice")
 ui.release_presentation_audio();ui.queue_free();await process_frame
 for path in [p,"user://campaign_ui_regression.json","user://campaign_ui_regression.json.expeditions"]:
  for suffix in ["",".bak",".tmp"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
 print("CAMPAIGN: %d failures"%failures);quit(1 if failures else 0)
