extends RefCounted
# Original painted key poses, with the registered in-between geometry used
# by the living pet. One mesh per competitor keeps the silhouettes distinct.
const Pose=preload("res://scripts/draco_pose_motion.gd")
var rig:=Pose.new()
var presence:=0.0
var facing:=1.0

func advance(dt:float,velocity:Vector2,face:float)->void:
	presence=move_toward(presence,clampf(velocity.length()/75.0,0,1),dt*6.0)
	facing=move_toward(facing,face,dt*13.0)

func width_sign()->float:
	return maxf(.52,absf(facing))*(1.0 if facing>=0 else -1.0)

func frame(resources:Dictionary,spec:int,stage:int,id:int,h:float)->Dictionary:
	var tex:Texture2D=resources.stand
	var region:Rect2=resources.region
	var ratio:=1.0
	if id>=1 and id<=4 and resources.get("walk_frames",[]).size()==20:
		tex=resources.walk
		region=resources.walk_frames[stage*4+id-1]
		var mean:=0.0
		for i in range(4):mean+=resources.walk_frames[stage*4+i].size.y*.25
		ratio=clampf(region.size.y/maxf(1,mean),.94,1.06)
	elif id>=5 and resources.get("jump_frames",[]).size()==20:
		tex=resources.jump
		region=resources.jump_frames[stage*4+(spec%2)*2+id-5]
		ratio=.78 if id==5 else .94
	var hh:=h*ratio
	return {"tex":tex,"region":region,"size":Vector2(hh*region.size.x/maxf(1,region.size.y),hh)}

func paint(canvas:CanvasItem,resources:Dictionary,spec:int,stage:int,h:float,gait:float,jump:float,tint:Color)->void:
	var plan:=Pose.cycle_plan(gait,presence)
	if jump>0:
		var extension:=smoothstep(0.0,.18,minf(jump,1.0-jump))
		plan=Pose.pair_plan(5,6,extension)
	var base:=frame(resources,spec,stage,plan.pose,h)
	var wh:Vector2=base.size
	for i in range(plan.targets.size()):
		wh+=(Vector2(frame(resources,spec,stage,plan.targets[i],h).size)-Vector2(base.size))*float(plan.weights[i])
	var rect:=Rect2(Vector2(-wh.x*.5,-wh.y),wh)
	if rig.load_species(spec):
		rig.prepare(base.region,Vector2(base.tex.get_size()))
		var mesh:=rig.deform(spec,stage,plan,base.size,wh,h)
		canvas.draw_mesh(mesh,base.tex,Transform2D(0.0,rect.size,0.0,rect.position),tint)
	else:canvas.draw_texture_rect_region(base.tex,rect,base.region,tint)
