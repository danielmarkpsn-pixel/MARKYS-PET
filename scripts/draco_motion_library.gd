extends RefCounted
# Sampled from the Blender armature source in tools/bake_draco_motion.py.
# No engine dependency on Blender on-device. Every profile is cyclic except jump.
const PATH:="res://assets/draco_motion_library.json"
static var data:Dictionary={}
static func sample(motion:String,phase:float)->PackedFloat32Array:
	if data.is_empty():
		var file:=FileAccess.open(PATH,FileAccess.READ)
		if file!=null:
			var parsed:Variant=JSON.parse_string(file.get_as_text())
			if parsed is Dictionary:data=parsed
	if data.is_empty():return PackedFloat32Array([0,0,0,0,0,0,0,0,0])
	var frames:Array=data.motions.get(motion,data.motions.idle)
	var u:=clampf(phase,0,1) if motion=="jump" else fposmod(phase,1)
	var f:=u*float(frames.size()-1)
	var a:=floori(f)
	var b:=mini(a+1,frames.size()-1)
	var result:=PackedFloat32Array()
	for i in range(9):result.append(lerpf(float(frames[a][i]),float(frames[b][i]),f-a))
	return result
