extends RefCounted
# Encantics original elementaldragon anatomy. The same body is used in home,
# birth, portraits and games; animation bends individual regions, not the photo.
const Rig=preload("res://scripts/draco_motion_library.gd")
const YOUNG:="res://assets/dracos_young_51.webp"
const MATURE:="res://assets/dracos_mature_51.webp"
const REST:="res://assets/dracos_rest_51.webp"
const REAR:="res://assets/dracos_rear_51.webp"
static var atlas:Dictionary={}
# Coordinates in original equal atlas cells, before transparent margins.
const Y_MOUTH:=[Vector2(.31,.41),Vector2(.32,.40),Vector2(.32,.40),Vector2(.30,.43),Vector2(.32,.41),Vector2(.30,.40)]
const Y_HEAD:=[Vector2(.32,.28),Vector2(.34,.27),Vector2(.34,.28),Vector2(.30,.28),Vector2(.34,.28),Vector2(.32,.28)]
const M_MOUTH:=[Vector2(.62,.33),Vector2(.60,.35),Vector2(.65,.33),Vector2(.65,.35),Vector2(.62,.33),Vector2(.65,.35)]
const M_HEAD:=[Vector2(.54,.25),Vector2(.52,.26),Vector2(.55,.25),Vector2(.53,.26),Vector2(.53,.25),Vector2(.54,.25)]
static func form(spec:int,stage:int,pose:="front")->Dictionary:
	var path:=MATURE if stage>=3 else YOUNG
	if pose=="rest" and ResourceLoader.exists(REST):path=REST
	elif pose=="rear" and ResourceLoader.exists(REAR):path=REAR
	if not atlas.has(path):
		var tex:Texture2D=load(path)
		var img:=tex.get_image()
		var tile:=Vector2i(img.get_width()/3,img.get_height()/2)
		var cells:Array=[]
		for i in range(6):
			var cell:=Rect2i(Vector2i(i%3,i/3)*tile,tile)
			var used:=img.get_region(cell).get_used_rect()
			if not used.has_area():used=Rect2i(Vector2i.ZERO,tile)
			cells.append({"tex":tex,"region":Rect2(cell.position+used.position,used.size),"cell":Rect2(cell)})
		atlas[path]=cells
	return atlas[path][clampi(spec,0,5)]
static func landmark(info:Dictionary,spec:int,stage:int,mouth:bool)->Vector2:
	var u:Vector2=(M_MOUTH if mouth else M_HEAD)[spec] if stage>=3 else (Y_MOUTH if mouth else Y_HEAD)[spec]
	var cell:Rect2=info.cell
	var region:Rect2=info.region
	return (cell.position+u*cell.size-region.position)/region.size
static func draw(canvas:CanvasItem,info:Dictionary,rect:Rect2,clock:float,gait:float,activity:float,tint:=Color.WHITE,jaw:=0.0,eyes:=0.0,head:=Vector2.ZERO,spec:=0,stage:=1,pose:="front",motion:="auto",motion_phase:=-1.0)->void:
	var tex:Texture2D=info.tex
	var region:Rect2=info.region
	var mouth:=landmark(info,spec,stage,true)
	var center:=landmark(info,spec,stage,false)
	var blend:=clampf(activity,0.0,1.0)
	var motion_name:=motion if motion!="auto" else "walk" if blend>.08 else "idle"
	var phase:=motion_phase if motion_phase>=0 else gait if motion_name=="walk" else clock*.63 if motion_name=="flight" else clock*.29
	var curve:=Rig.sample(motion_name,phase)
	var mesh:=ArrayMesh.new()
	var vertices:=PackedVector2Array()
	var uv:=PackedVector2Array()
	var indices:=PackedInt32Array()
	const COLS:=12
	const ROWS:=14
	for j in range(ROWS+1):
		for i in range(COLS+1):
			var n:=Vector2(float(i)/COLS,float(j)/ROWS)
			var q:=n
			var wing:=smoothstep(.13,.47,absf(n.x-.5))*smoothstep(.28,.47,n.y)*(1.0-smoothstep(.74,.97,n.y))
			var paw:=smoothstep(.75,.99,n.y)
			var stride:=lerpf(curve[5],curve[6],smoothstep(.35,.65,n.x))
			var wing_angle:=curve[3] if n.x<.5 else curve[4]
			var strength:=1.0 if motion_name in ["flight","jump"] else blend
			q.y+=wing*wing_angle*.095*strength
			q.x+=wing*wing_angle*.030*signf(n.x-.5)*strength
			q.y-=paw*maxf(0.0,stride)*.092*strength
			q.x+=paw*stride*.053*strength
			q.y+=curve[0]*.14*sin(PI*n.y)+sin(clock*2.0)*.004*sin(PI*n.y)
			q.x+=smoothstep(.66,.98,n.x)*smoothstep(.52,.83,n.y)*curve[2]*.08
			if pose=="front":
				var weight:=exp(-Vector2((n.x-center.x)/.24,(n.y-center.y)/.25).length_squared()*2.0)
				q+=(head*.028+Vector2(0,curve[1]*.035))*weight
				var oral:=exp(-Vector2((n.x-mouth.x)/.15,(n.y-mouth.y)/.095).length_squared()*1.5)
				q.y+=signf(n.y-mouth.y)*jaw*oral*.040
				var eye:=center+Vector2(0,.035)
				var eyelid:=exp(-Vector2((n.x-eye.x)/.20,(n.y-eye.y)/.075).length_squared()*2.0)
				q.y-=clampf(eyes,0,1)*(n.y-eye.y)*eyelid*.86
			vertices.append(q)
			uv.append((region.position+n*region.size)/tex.get_size())
	for j in range(ROWS):
		for i in range(COLS):
			var a:=j*(COLS+1)+i
			indices.append_array(PackedInt32Array([a,a+1,a+COLS+2,a,a+COLS+2,a+COLS+1]))
	var arrays:=[];arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices;arrays[Mesh.ARRAY_TEX_UV]=uv;arrays[Mesh.ARRAY_INDEX]=indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},Mesh.ARRAY_FLAG_USE_2D_VERTICES)
	# Canvas draw commands are consumed after _draw returns: retain the
	# mesh for this frame (and the previous one) instead of freeing its RID.
	var frame:=Engine.get_process_frames()
	var retained:Dictionary=canvas.get_meta("encantics_design_meshes",{})
	if int(retained.get("frame",-1))!=frame:
		retained={"frame":frame,"old":retained.get("current",[]),"current":[]}
	retained.current.append(mesh)
	canvas.set_meta("encantics_design_meshes",retained)
	canvas.draw_mesh(mesh,tex,Transform2D(0.0,rect.size,0.0,rect.position),tint)
