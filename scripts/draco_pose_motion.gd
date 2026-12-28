extends RefCounted
# Distance-driven in-betweens of the original art. Each direction of each
# illustrated pair has a measured, constrained vertex field. At the midpoint
# the dominant painting changes; only ONE texture is drawn, never a double
# face, double shadow, or cross-dissolved pair of legs.
const Data=preload("res://scripts/draco_pose_data.gd")
const N:=Data.GRID
const FIELD_BYTES:=N*N*2
const Motion=preload("res://scripts/draco_motion.gd")
var species_data:=-1
var bytes:=PackedByteArray()
var geometry_key:=""
var mesh:=ArrayMesh.new()
var points:=PackedVector2Array()
var uvs:=PackedVector2Array()
var indices:=PackedInt32Array()
var frame:=PackedVector2Array()

static func pair_plan(a:int,b:int,progress:float)->Dictionary:
	var u:=clampf(progress,0,1)
	var s:=smoothstep(0.0,1.0,u)
	if s<.5:
		return {"pose":a,"targets":[b],"weights":[s]}
	return {"pose":b,"targets":[a],"weights":[1.0-s]}

static func cycle_plan(gait:float,presence:float)->Dictionary:
	# One continuous travel phase; at a stop the remaining visible stride
	# settles to the idle illustration, without adding steps to the game.
	var phase:=fposmod(gait,Motion.STEPS_PER_CYCLE)*4.0/Motion.STEPS_PER_CYCLE
	var i:=floori(phase)
	var a:=i+1
	var b:=(i+1)%4+1
	# A small ease at painted keyframes, without pausing the stride.
	var u:=fposmod(phase,1.0)
	u=lerpf(u,smoothstep(0.0,1.0,u),.28)
	var pose:=a if u<.5 else b
	var other:=b if pose==a else a
	var walk_weight:=minf(u,1.0-u)
	var p:=clampf(presence,0,1)
	if p<.5:
		return {"pose":0,"targets":[pose],"weights":[p]}
	# Blend towards rest AND the neighboring step using a convex bound.
	# Combined field weight never exceeds .5, keeping triangles connected.
	return {"pose":pose,"targets":[0,other],"weights":[1.0-p,walk_weight*(2*p-1.0)]}

func load_species(spec:int)->bool:
	if species_data==spec: return bytes.size()==Data.RAW_SIZE
	var raw:=Marshalls.base64_to_raw(Data.PACKED[spec])
	bytes=raw.decompress(Data.RAW_SIZE,FileAccess.COMPRESSION_DEFLATE)
	species_data=spec
	return bytes.size()==Data.RAW_SIZE

static func field_index(stage:int,a:int,b:int)->int:
	for k in range(Data.PAIRS.size()):
		var pair:Vector2i=Data.PAIRS[k]
		if pair.x==a and pair.y==b: return (stage*Data.PAIRS.size()*2+k*2)*FIELD_BYTES
		if pair.x==b and pair.y==a: return (stage*Data.PAIRS.size()*2+k*2+1)*FIELD_BYTES
	return -1

func offset_at(index:int,point:int)->Vector2:
	if index<0 or index+point*2+1>=bytes.size(): return Vector2.ZERO
	var x:=int(bytes[index+point*2])
	var y:=int(bytes[index+point*2+1])
	return Vector2(x-256 if x>127 else x,y-256 if y>127 else y)/Data.QUANTIZATION

func prepare(region:Rect2,texture_size:Vector2)->void:
	var key:="%s:%s"%[region,texture_size]
	if key==geometry_key: return
	geometry_key=key
	points.clear(); uvs.clear(); indices.clear()
	for y in range(N):
		for x in range(N):
			var p:=Vector2(x,y)/float(N-1)
			points.append(p)
			uvs.append((region.position+Vector2(.5,.5)+p*(region.size-Vector2.ONE))/texture_size)
	for y in range(N-1):
		for x in range(N-1):
			var a:=y*N+x
			indices.append_array(PackedInt32Array([a,a+1,a+N,a+1,a+N+1,a+N]))
	frame=points.duplicate()
	var arrays:Array=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=frame
	arrays[Mesh.ARRAY_TEX_UV]=uvs
	arrays[Mesh.ARRAY_INDEX]=indices
	mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},Mesh.ARRAY_FLAG_USE_DYNAMIC_UPDATE)

func deform(spec:int,stage:int,plan:Dictionary,base_size:Vector2,blended_size:Vector2,unit:float)->ArrayMesh:
	if not load_species(spec): return mesh
	var pose:int=plan.pose
	var fields:Array[int]=[]
	for target in plan.targets: fields.append(field_index(stage,pose,target))
	# The shared envelope (width/height) is continuous across the texture
	# handoff. Correct the interior with measured local motion, subtracting
	# the envelope component so a change of height is not applied twice.
	for i in range(points.size()):
		var p:=points[i]
		var delta:=Vector2.ZERO
		for k in range(fields.size()):
			delta+=offset_at(fields[k],i)*float(plan.weights[k])*unit
		var envelope:Vector2=(p-Vector2(.5,1.0))*(blended_size-base_size)
		var edge:=smoothstep(0.0,.18,minf(minf(p.x,1-p.x),minf(p.y,1-p.y)))
		frame[i]=p+(delta-envelope)*.68*edge/blended_size

	# The source art includes an occasional occluded paw and different
	# silhouette proportions. Bound the normalized displacement gradient
	# so even an extreme registration cannot invert a triangle. A bound of
	# .52 per axis makes the 2D displacement Jacobian a contraction.
	var steepest:=0.0
	for y in range(N):
		for x in range(N):
			var i:=y*N+x
			var d:=frame[i]-points[i]
			if x<N-1: steepest=maxf(steepest,(d-(frame[i+1]-points[i+1])).length()*(N-1))
			if y<N-1: steepest=maxf(steepest,(d-(frame[i+N]-points[i+N])).length()*(N-1))
	if steepest>.52:
		var safe:=.52/steepest
		for i in range(frame.size()): frame[i]=points[i]+(frame[i]-points[i])*safe
	if mesh.get_surface_count()>0: mesh.surface_update_vertex_region(0,0,frame.to_byte_array())
	return mesh
