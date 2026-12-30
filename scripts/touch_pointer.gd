extends RefCounted
# Direct single-finger touch for gameplay. Standard Godot buttons still use
# mouse emulation; boards explicitly ignore the duplicate emulated event.
var finger:=-1
var mouse_down:=false
func reset()->void:
	finger=-1
	mouse_down=false
func read(event:InputEvent,extent:Vector2,logical:Vector2)->Dictionary:
	if extent.x<=0 or extent.y<=0: return {}
	var phase:=""
	var pos:=Vector2.ZERO
	if event is InputEventScreenTouch:
		if event.pressed:
			if finger!=-1 or mouse_down: return {}
			finger=event.index;phase="down"
		elif event.index==finger:
			finger=-1;phase="cancel" if event.canceled else "up"
		else: return {}
		pos=event.position
	elif event is InputEventScreenDrag:
		if event.index!=finger: return {}
		phase="move";pos=event.position
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.device!=InputEvent.DEVICE_ID_EMULATION:
		if finger!=-1: return {}
		if event.pressed:
			if mouse_down: return {}
			mouse_down=true;phase="down"
		elif mouse_down:
			mouse_down=false;phase="up"
		pos=event.position
	elif event is InputEventMouseMotion and mouse_down and finger==-1 and event.device!=InputEvent.DEVICE_ID_EMULATION:
		phase="move";pos=event.position
	if phase.is_empty(): return {}
	return {"phase":phase,"position":pos*logical/extent}
