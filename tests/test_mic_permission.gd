extends SceneTree
const Session=preload("res://scripts/echo_session.gd")
const Scene=preload("res://main.tscn")
class FakeMic extends Session:
	var ticks:=1000
	var granted:=false
	var requests:=0
	var starts:=0
	var fail_starts:=1
	var packets:=0
	var native_active:=false
	func clock_ms()->int: return ticks
	func mic_available()->bool: return true
	func android_mic()->bool: return true
	func mic_granted()->bool: return granted
	func request_mic()->bool: requests+=1;return granted
	func activate_mic(value:bool)->int:
		if value:
			starts+=1
			if starts<=fail_starts: return ERR_CANT_OPEN
		native_active=value
		return OK
	func mic_rate()->int: return 24000
	func mic_frames()->int: return packets if native_active else 0
	func read_mic(count:int)->PackedVector2Array:
		var frames:=PackedVector2Array()
		frames.resize(count);frames.fill(Vector2(.05,.05));packets=maxi(0,packets-count)
		return frames
var failures:=0
func check(ok:bool,msg:String)->void:
	if ok: print("PASS: "+msg)
	else: failures+=1;printerr("FAIL: "+msg)
func _initialize()->void: call_deferred("run")
func run()->void:
	var m=FakeMic.new()
	root.add_child(m);m.set_process(false);m.enter(0,1)
	check(not m.begin() and m.permission_wait and m.requests==1 and m.starts==0,"explicit request waits and never activates ungranted mic")
	m.suspend()
	m.granted=true
	m._permission_result(Session.MIC_PERMISSION,true)
	check(m.permission_handoff() and not m.input_active and m.starts==0,"grant before activity resume preserves handoff without capture")
	m.ticks+=500;m.resume_permission()
	check(m.begin() and m.state=="opening" and not m.input_active,"second explicit gesture prepares granted mic without restart")
	m.ticks+=500;m._process(.1)
	check(m.starts==1 and m.state=="opening" and not m.native_active,"first driver failure schedules retry")
	m.ticks+=500;m._process(.1)
	check(m.starts==2 and m.state=="opening" and m.input_active,"driver reopened, waits for actual frames")
	m.packets=1024;m._process(.1)
	check(m.state=="recording" and m.source.size()==1024,"real buffered frames start capture within same session")
	m.suspend(false)
	check(not m.input_active and m.source.is_empty() and not m.native_active,"real pause discards audio")
	# Driver opens but never gives frames: bounded retries, not permanent lock.
	m.fail_starts=0;m.begin()
	for i in range(15): m.ticks+=1200;m._process(.1)
	check(m.state=="idle" and not m.native_active and m.starts==5,"stalled device retries at most three times")
	m.granted=false;m.begin();m.suspend()
	m._permission_result(Session.MIC_PERMISSION,false);m.resume_permission()
	check(m.state=="idle" and not m.input_active,"denial is recoverable without recording")
	m.begin();m.suspend();m.ticks+=92000
	check(not m.permission_handoff(),"abandoned permission handoff expires")
	m.clear();m.queue_free();await process_frame
	var ui=Scene.instantiate()
	ui.pet.save_path="user://encantics_permission_test.json"
	for suffix in ["",".bak",".egg",".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.pet.save_path+suffix))
	root.add_child(ui);await process_frame
	ui.pet.start(1,"Gota",ui.now());ui.parent_unlocked=true
	ui.open_echo()
	var session=ui.echo_session
	session.state="permission";session.permission_wait=true;session.permission_started=session.clock_ms()
	ui._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	ui._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	check(ui.echo_permission_pause and ui.consent_scope=="echo" and not session.input_active,"Android system pause preserves only pending permission")
	session._permission_result(Session.MIC_PERMISSION,true)
	ui._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	check(ui.screen=="echo" and ui.app_active and ui.parent_unlocked and session.state=="idle" and not session.input_active,"first permission returns directly to voice activity")
	session.clear(true)
	ui._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	ui._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	check(ui.screen=="house" and not ui.parent_unlocked and not ui.echo_session.enabled,"real background revokes scoped access")
	var path:String=ui.pet.save_path
	root.remove_child(ui);ui.queue_free();await process_frame
	for suffix in ["",".bak",".egg",".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("PERMISSION TESTS: %d failures"%failures)
	quit(1 if failures else 0)
