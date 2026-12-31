extends Control
const RearArt=preload("res://scripts/runner_art.gd")
const Pointer=preload("res://scripts/touch_pointer.gd")
const ArenaArt=preload("res://scripts/arcade_art.gd")
var pointer:=Pointer.new()
var difficulty:=1
# Portrait three-lane runner. Art, pose fields and creature stages come from
# Encantics itself; the road and obstacles are original 2.5D vector scenery.
signal scored(points:int)
signal cue(kind:String)
signal completed
const Run=preload("res://scripts/dash_run.gd")
const Pet=preload("res://scripts/pet_state.gd")
const Frames=preload("res://scripts/draco_motion_frames.gd")
const Pose=preload("res://scripts/draco_pose_motion.gd")
const REALM=preload("res://assets/realm.webp")
const FONT=preload("res://fonts/Nunito_700Bold.ttf")
const DISPLAY_FONT=preload("res://fonts/Fraunces_700Bold.ttf")
const W:=436.0
const H:=650.0
const CX:=218.0
const HORIZON:=188.0
const NEAR:=559.0
const WALK_NAMES:=["flamy","aqualy","leafy","sky","lumy","shadow"]
const JUMP_NAMES:=["fire_water","nature_air","light_shadow"]
const GOLD:=Color("#ffdf92")
const PAPER:=Color("#fff3d7")
const PALETTES:=[
	[Color("#47634d"),Color("#746451"),Color("#a4d6b0"),Color("#e9d6a0"),Color("#534a3e")],
	[Color("#633b41"),Color("#8a5243"),Color("#ffc593"),Color("#edb47c"),Color("#4e2e35")],
	[Color("#42426b"),Color("#5b587a"),Color("#b9cbff"),Color("#b4adf5"),Color("#34344d")]
]
var mode:="dash"
var species:=0
var growth_stage:=0
var energy_start:=100.0
var food_start:=100.0
var fixed_seed:=-1
var run:=Run.new()
var walk_tex:Texture2D
var jump_tex:Texture2D
var walk_regions:Array[Rect2]=[]
var jump_regions:Array[Rect2]=[]
var pose:=Pose.new()
var accent:=Color.WHITE
var last_tilt:=0.0
var last_facing:=1.0
var gesture_down:=false
var gesture_consumed:=false
var gesture_origin:=Vector2.ZERO
var particles:Array[Dictionary]=[]
var notices:=[]
var flash:=0.0
var flash_good:=false
var finish_emitted:=false
var style_cache:Dictionary={}
var active:bool:
	get: return run.active
	set(value): run.active=value
var elapsed:float:
	get: return run.elapsed
var score:int:
	get: return run.crystals

func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_STOP
	clip_contents=true
	accent=Color(Pet.SPECIES[species].color)
	var walk_path:String="res://assets/motion_walk_"+WALK_NAMES[species]+".webp"
	var jump_path:String="res://assets/motion_jump_"+JUMP_NAMES[species/2]+".webp"
	walk_tex=load(walk_path)
	jump_tex=load(jump_path)
	walk_regions=Frames.for_path(walk_path)
	jump_regions=Frames.for_path(jump_path)
	var seed_value:int=fixed_seed if fixed_seed>=0 else int(Time.get_ticks_usec())+randi()
	run.difficulty=difficulty
	run.start(seed_value,energy_start,food_start)
	queue_redraw()

func clear_gesture()->void:
	gesture_down=false
	gesture_consumed=false
	pointer.reset()

func command(action:String)->void:
	if not is_processing() or not active: return
	run.command(action)
	queue_redraw()

func _gui_input(event:InputEvent)->void:
	if not active or not is_processing(): return
	var ev:=pointer.read(event,size,Vector2(W,H))
	if ev.is_empty(): return
	match ev.phase:
		"down":
			gesture_origin=ev.position;gesture_down=true;gesture_consumed=false
		"move":
			if gesture_down and not gesture_consumed: swipe(ev.position-gesture_origin)
		"up":
			if gesture_down and not gesture_consumed:
				swipe(ev.position-gesture_origin)
				if not gesture_consumed: command("jump")
			clear_gesture()
		"cancel": clear_gesture()
	accept_event()

func swipe(delta:Vector2)->void:
	if maxf(absf(delta.x),absf(delta.y))<27.0: return
	gesture_consumed=true
	if absf(delta.x)>absf(delta.y):
		command("left" if delta.x<0 else "right")
	else: command("jump" if delta.y<0 else "slide")

func _unhandled_key_input(event:InputEvent)->void:
	if not active or not is_processing() or not event is InputEventKey or not event.pressed or event.echo: return
	var action:=""
	match event.keycode:
		KEY_LEFT,KEY_A: action="left"
		KEY_RIGHT,KEY_D: action="right"
		KEY_UP,KEY_W,KEY_SPACE: action="jump"
		KEY_DOWN,KEY_S: action="slide"
	if action!="":
		command(action)
		get_viewport().set_input_as_handled()

func _process(delta:float)->void:
	if not active and finish_emitted: return
	var before:=run.lane_pos
	run.advance(delta)
	var direction:=run.lane_pos-before
	last_tilt=lerpf(last_tilt,clampf(direction/maxf(.001,delta)*.025,-.19,.19),1.0-exp(-delta*18.0))
	if absf(direction)>.005: last_facing=signf(direction)
	flash=maxf(0,flash-delta)
	for i in range(particles.size()-1,-1,-1):
		var particle:=particles[i]
		particle.ttl-=delta
		particle.pos+=particle.vel*delta
		particle.vel.y+=delta*120
		if particle.ttl<=0: particles.remove_at(i)
	for i in range(notices.size()-1,-1,-1):
		notices[i].ttl-=delta
		if notices[i].ttl<=0: notices.remove_at(i)
	for event in run.events:
		match event.kind:
			"crystal":
				scored.emit(run.crystals)
				cue.emit("crystal")
				burst(Vector2(project_x(run.lane_pos,0),NEAR-45),GOLD,7)
			"jump","slide":
				cue.emit(event.kind)
			"hit":
				flash=.33
				flash_good=false
				cue.emit("miss")
				notice("Cuidado!","hit")
			"shield_break":
				flash=.3
				flash_good=true
				cue.emit("magic")
				notice("Escudo protegeu!","good")
			"shield":
				cue.emit("magic")
				notice("Escudo mágico · 12 s","good")
			"magnet":
				cue.emit("magic")
				notice("Ímã de cristais · 8 s","good")
			"dodge":
				notice("Mandou bem!","good")
	run.events.clear()
	queue_redraw()
	if not active and not finish_emitted:
		finish_emitted=true
		completed.emit()

func notice(message:String,kind:String)->void:
	notices=[{"text":message,"type":kind,"ttl":1.35}]

func burst(center:Vector2,col:Color,n:int)->void:
	for i in range(n):
		var angle:=TAU*float(i)/maxi(1,n)+run.elapsed*2.0
		particles.append({"pos":center,"vel":Vector2.from_angle(angle)*(60+float(i%3)*24),"ttl":.38,"color":col})
	while particles.size()>60: particles.pop_front()

func depth(z:float)->float:
	return pow(clampf(1.0-z/Run.LOOK,0,1.30),1.65)

func project_x(lane_value:float,z:float)->float:
	var d:=depth(z)
	return CX+(lane_value-1.0)*(12.0+124.0*d)

func project(lane_value:float,z:float)->Vector2:
	var d:=depth(z)
	return Vector2(project_x(lane_value,z),lerpf(HORIZON,NEAR,d))

func obj_scale(z:float)->float:
	return .12+.88*depth(z)

func polygon(coords:Array,col:Color)->void:
	draw_colored_polygon(PackedVector2Array(coords),col)

func quad(a:Vector2,b:Vector2,c:Vector2,d:Vector2,col:Color)->void:
	polygon([a,b,c,d],col)

func box(rect:Rect2,col:Color,edge:Color,radius:=10,width:=1)->void:
	var key:=str(col)+str(edge)+str(radius)+str(width)
	if not style_cache.has(key):
		var s:=StyleBoxFlat.new()
		s.bg_color=col
		s.border_color=edge
		s.set_corner_radius_all(radius)
		s.set_border_width_all(width)
		style_cache[key]=s
	draw_style_box(style_cache[key],rect)

func txt(value:String,rect:Rect2,col:Color,fs:int=15,font:Font=FONT)->void:
	draw_string(font,Vector2(rect.position.x,rect.get_center().y+fs*.35),value,HORIZONTAL_ALIGNMENT_CENTER,rect.size.x,fs,col)

func gem(p:Vector2,s:float,col:Color)->void:
	var u:=Vector2(0,-1.25)*s
	var r:=Vector2(.77,-.42)*s
	var v:=Vector2(.58,.61)*s
	var b:=Vector2(0,1.1)*s
	var l:=Vector2(-.77,-.42)*s
	var q:=Vector2(-.58,.61)*s
	draw_circle(p,s*1.25,Color(col,.13))
	polygon([p+u,p+r,p+v,p+b,p+q,p+l],col)
	polygon([p+u,p+l,p+q,p+b,p+Vector2(0,-.35)*s],col.lightened(.38))
	polygon([p+u,p+r,p+Vector2(0,-.35)*s],col.lightened(.67))
	draw_line(p+u,p+b,PAPER,maxf(.6,s*.055),true)
	draw_polyline(PackedVector2Array([p+u,p+r,p+v,p+b,p+q,p+l,p+u]),col.lightened(.52),maxf(.7,s*.065),true)

func heart(p:Vector2,col:Color)->void:
	draw_circle(p+Vector2(-5,-3),6,col)
	draw_circle(p+Vector2(5,-3),6,col)
	polygon([p+Vector2(-11,0),p+Vector2(11,0),p+Vector2(0,12)],col)

func draw_track(palette:Array)->void:
	# Existing illustrated portal scene remains visible in the sky/sides.
	var index:int=run.biome()
	var blend:=1.0 if run.distance<Run.BIOME_LENGTH else smoothstep(0.0,36.0,fposmod(run.distance,Run.BIOME_LENGTH))
	if blend<1.0:
		ArenaArt.scenario(self,Rect2(0,0,W,H),[1,4,5][posmod(index-1,3)])
	ArenaArt.scenario(self,Rect2(0,0,W,H),[1,4,5][index],blend)
	draw_rect(Rect2(0,0,W,H),Color(palette[0],.28))
	# Project road and sides beyond the collision plane so the Draco stands
	# on actual ground. Every stripe is attached to world distance.
	var far_left:=project(-.50,Run.LOOK)
	var far_right:=project(2.50,Run.LOOK)
	var near_left:=project(-.50,-15)
	var near_right:=project(2.50,-15)
	quad(far_left,far_right,near_right,near_left,palette[4])
	var stripe_length:=7.0
	var first:=floori((run.distance-15.0)/stripe_length)
	var last:=ceili((run.distance+Run.LOOK)/stripe_length)
	for n in range(last,first-1,-1):
		var far_z:=clampf((n+1)*stripe_length-run.distance,-15,Run.LOOK)
		var near_z:=clampf(n*stripe_length-run.distance,-15,Run.LOOK)
		if far_z<=near_z: continue
		for i in range(3):
			var lo:=float(i)-.5
			var hi:=float(i)+.5
			var left:=project(lo,far_z)
			var right:=project(hi,far_z)
			var lower_right:=project(hi,near_z)
			var lower_left:=project(lo,near_z)
			var tint:Color=palette[1].darkened(.12 if (n+i)%2==0 else .21)
			tint=tint.lerp(palette[0],.24*(1.0-depth(near_z)))
			quad(left,right,lower_right,lower_left,tint)
			# Bevel each stone slab. Small subdivisions grow with perspective.
			var upper:=left.lerp(right,.50)
			var lower:=lower_left.lerp(lower_right,.50)
			draw_line(left,right,Color(palette[3],.22),maxf(.6,depth(near_z)*1.4),true)
			draw_line(lower_left,lower_right,Color(palette[0],.54),maxf(.8,depth(near_z)*2.1),true)
			if (n+i)%2==0: draw_line(upper,lower,Color(palette[0],.21),maxf(.6,depth(near_z)*1.2),true)
			if i<2 and n%2==0:
				var middle:=hi
				var z1:=near_z+.30*(far_z-near_z)
				draw_line(project(middle,far_z),project(middle,z1),Color(palette[3],.63),maxf(1.0,depth(near_z)*3.0),true)
	for edge in [-.5,2.5]:
		draw_line(project(edge,Run.LOOK),project(edge,-15),palette[3],2.5,true)
	# Lanterns and faceted flagstones along the edges move with the road.
	var deco:float=14.0
	for n in range(ceili((run.distance+Run.LOOK)/deco),floori((run.distance-9)/deco)-1,-1):
		var z:=float(n)*deco-run.distance
		if z>Run.LOOK or z< -9: continue
		var s:=obj_scale(z)
		for side in [-.61,2.61]:
			var p:=project(side,z)
			draw_circle(p,7*s,Color("#272739"))
			draw_line(p,p-Vector2(0,27*s),Color("#604936"),maxf(1,4*s),true)
			if not RearArt.prop(self,p-Vector2(0,24*s),5,20*s): gem(p-Vector2(0,29*s),6*s,palette[2])
			draw_circle(p-Vector2(0,29*s),12*s,Color(palette[2],.12))
	# Soft horizon fog makes deep objects legible, not a solid opaque overlay.
	draw_rect(Rect2(0,0,W,95),Color("#130d26a8"))

func draw_rock(p:Vector2,s:float,col:Color)->void:
	var base:=p
	draw_circle(base-Vector2(0,3*s),26*s,Color("#211d2c70"))
	var a:=base+Vector2(-33,-2)*s
	var b:=base+Vector2(-26,-36)*s
	var c:=base+Vector2(-5,-59)*s
	var d:=base+Vector2(20,-49)*s
	var e:=base+Vector2(34,-14)*s
	var f:=base+Vector2(16,2)*s
	polygon([a,b,c,d,e,f],col)
	polygon([a,b,c,base+Vector2(-9,-22)*s],col.lightened(.29))
	polygon([c,d,e,base+Vector2(-9,-22)*s],col.darkened(.24))
	polygon([a,base+Vector2(-9,-22)*s,e,f],col.darkened(.08))
	draw_polyline(PackedVector2Array([a,b,c,d,e,f,a]),col.lightened(.38),maxf(.8,1.8*s),true)
	# A rune fracture hints at the magic of the obstacle.
	draw_polyline(PackedVector2Array([c,base+Vector2(-9,-24)*s,base+Vector2(6,-31)*s,base+Vector2(10,-8)*s]),Color("#e3c79c"),maxf(.7,1.5*s),true)

func flame(p:Vector2,s:float,phase:float)->void:
	var flicker:=sin(run.elapsed*10.0+phase)*4.0
	polygon([p+Vector2(-15,0)*s,p+Vector2(-20,-19)*s,p+Vector2(-7,-36)*s,p+Vector2(-9,-13)*s,p+Vector2(3,-52+flicker)*s,p+Vector2(16,-25)*s,p+Vector2(23,-12)*s,p+Vector2(13,0)*s],Color("#ff8352"))
	polygon([p+Vector2(-9,0)*s,p+Vector2(-10,-14)*s,p+Vector2(3,-32+flicker*.5)*s,p+Vector2(12,-13)*s,p+Vector2(8,0)*s],Color("#ffe29a"))

func draw_hazard(ob:Dictionary,z:float,palette:Array)->void:
	var p:=project(ob.lane,z)
	var s:=obj_scale(z)
	var id:int={"rock":0,"fire":1,"thorns":2,"arch":3}.get(ob.kind,-1)
	if id>=0:
		var height:float=[65.0,72.0,47.0,102.0][id]*s
		if RearArt.prop(self,p,id,height):
			if id==1:
				draw_circle(p-Vector2(0,25*s),26*s,Color(1,.47,.12,.12+.05*sin(run.elapsed*7.0)))
			return
	match ob.kind:
		"rock":
			draw_rock(p,s,palette[4].lightened(.17))
		"fire":
			draw_circle(p-Vector2(0,5)*s,35*s,Color("#fd783444"))
			for i in range(3): flame(p+Vector2((i-1)*20,0)*s,s*(.8 if i!=1 else 1.0),float(i)*1.7)
			draw_line(p+Vector2(-35,0)*s,p+Vector2(35,0)*s,Color("#ffdb87"),maxf(1,2*s),true)
		"thorns":
			for i in range(5):
				var x:float=(i-2)*13.0
				polygon([p+Vector2(x-8,0)*s,p+Vector2(x+4,-36-4*(i%2))*s,p+Vector2(x+9,0)*s],Color("#688d6c").lightened(.05*(i%2)))
				draw_line(p+Vector2(x-8,0)*s,p+Vector2(x+4,-36-4*(i%2))*s,Color("#b8d5ab"),maxf(.8,1.4*s),true)
		"arch":
			var col:Color=palette[4].lightened(.25)
			for sign_value in [-1,1]:
				var x:float=sign_value*37.0
				quad(p+Vector2(x-7,0)*s,p+Vector2(x+7,0)*s,p+Vector2(x+7,-69)*s,p+Vector2(x-7,-69)*s,col)
				draw_line(p+Vector2(x,-2)*s,p+Vector2(x,-69)*s,palette[3],maxf(.7,2*s),true)
			var top:=p+Vector2(0,-55)*s
			quad(top+Vector2(-45,-14)*s,top+Vector2(45,-14)*s,top+Vector2(45,10)*s,top+Vector2(-45,10)*s,col)
			draw_line(top+Vector2(-45,10)*s,top+Vector2(45,10)*s,GOLD,maxf(.7,2*s),true)
			gem(top,9*s,palette[2])
			# Down arrow tells the player to slide beneath (not jump).
			polygon([top+Vector2(-6,16)*s,top+Vector2(6,16)*s,top+Vector2(0,24)*s],GOLD)

func draw_pickup(ob:Dictionary,z:float)->void:
	var s:=obj_scale(z)
	var p:=project(ob.lane,z)-Vector2(0,(57.0 if ob.high else 24.0)+sin(run.elapsed*5+float(ob.at)) * 2.0)*s
	if ob.kind=="crystal":
		if RearArt.prop(self,p+Vector2(0,12*s),4,29*s): return
		gem(p,16*s,GOLD if not ob.high else Color("#92f8e8"))
	elif ob.kind=="shield":
		draw_circle(p,21*s,Color("#82e6f035"))
		draw_arc(p,21*s,0,TAU,32,Color("#8ee9f4"),maxf(.8,2*s),true)
		polygon([p+Vector2(-12,-12)*s,p+Vector2(12,-12)*s,p+Vector2(10,5)*s,p+Vector2(0,15)*s,p+Vector2(-10,5)*s],Color("#64b9dc"))
		gem(p,7*s,Color("#ddf8ff"))
	elif ob.kind=="magnet":
		draw_circle(p,21*s,Color("#c68fff40"))
		draw_arc(p,14*s,0,PI,20,Color("#d8a5ff"),maxf(.8,6*s),true)
		draw_line(p+Vector2(-14,0)*s,p+Vector2(-14,-12)*s,Color("#d8a5ff"),maxf(.8,6*s),true)
		draw_line(p+Vector2(14,0)*s,p+Vector2(14,-12)*s,Color("#d8a5ff"),maxf(.8,6*s),true)

func pose_info(id:int)->Dictionary:
	var region:Rect2
	var tex:Texture2D
	var ratio:=1.0
	if id in [5,6]:
		region=jump_regions[growth_stage*4+(species%2)*2+id-5]
		tex=jump_tex
		ratio=.64 if id==5 else .92
	else:
		region=walk_regions[growth_stage*4+clampi(id-1,0,3)]
		tex=walk_tex
		var mean:=0.0
		for i in range(4): mean+=walk_regions[growth_stage*4+i].size.y*.25
		ratio=clampf(region.size.y/maxf(1,mean),.95,1.05)
	var h:float=[86.0,96.0,103.0,110.0,115.0][growth_stage]*ratio
	return {"tex":tex,"region":region,"size":Vector2(h*region.size.x/region.size.y,h),"ratio":ratio}

func draw_draco()->void:
	var foot:=Vector2(project_x(run.lane_pos,0),NEAR)
	var l:=run.lift()
	var scene_scale:=size/Vector2(W,H)
	draw_set_transform(foot*scene_scale,0,Vector2(1,.23)*scene_scale)
	draw_circle(Vector2.ZERO,49.0*(1-l*.28),Color("#0f0b2259"))
	draw_set_transform(Vector2.ZERO,0,scene_scale)
	# True rear view, not a sideways creature pasted on a perspective road.
	# The planted feet are the pivot; the alternating keyframes supply
	# the running gait. Jumping/slide never distorts the whole sprite.
	var phase:=run.distance*.36
	var bob:float=-absf(sin(phase*PI*2.0))*2.2 if run.jump_age<0 and not run.sliding() else 0.0
	var height:float=[91.0,103.0,113.0,123.0,134.0][growth_stage]
	if run.sliding(): height*=.69
	var pos:=foot+Vector2(0,bob-l*96.0)
	var alpha:=.48 if run.invul>0 and int(run.invul*11)%2==0 else 1.0
	draw_set_transform(pos*scene_scale,last_tilt,scene_scale)
	RearArt.rear(self,Vector2.ZERO,species,height,phase if run.jump_age<0 and not run.sliding() else 0.0,alpha)
	draw_set_transform(Vector2.ZERO,0,scene_scale)
	if run.shield_left>0:
		draw_arc(pos-Vector2(0,height*.48),height*.60,0,TAU,46,Color("#91e5f5b0"),2.2,true)
		draw_arc(pos-Vector2(0,height*.48),height*.65,run.elapsed*2.3,run.elapsed*2.3+PI,28,Color("#c6ffff"),1.2,true)
	if run.magnet_left>0:
		draw_arc(pos-Vector2(0,30),52,run.elapsed*4,run.elapsed*4+PI*1.5,34,Color("#e1a6ee"),2.1,true)

func draw_hud()->void:
	box(Rect2(8,8,420,86),Color("#20182fe9"),Color("#b99864"),14,2)
	gem(Vector2(32,35),12,GOLD)
	txt(str(run.crystals),Rect2(48,19,95,34),GOLD,25,DISPLAY_FONT)
	txt("%dm"%floori(run.distance),Rect2(154,17,126,35),PAPER,24,DISPLAY_FONT)
	for i in range(3): heart(Vector2(317+i*36,32),Color("#f09aaa") if i<run.lives else Color("#59455f"))
	txt(Run.BIOMES[run.biome()],Rect2(15,55,406,28),PAPER,15)
	# True stamina, not a time limit. It belongs to the same virtual pet.
	var energy:=maxf(0,run.energy_start-run.energy_used)
	box(Rect2(12,101,412,13),Color("#20182fe0"),Color("#806951"),6)
	var fill:=maxf(1.0,406.0*energy/100.0)
	box(Rect2(15,104,fill,7),Color("#8fdfb7") if energy>=40 else Color("#f4ac8d"),Color.TRANSPARENT,3,0)
	var effect_text:=""
	if run.shield_left>0: effect_text="Escudo %ds"%ceili(run.shield_left)
	if run.magnet_left>0: effect_text+=("  •  " if effect_text!="" else "")+"Ímã %ds"%ceili(run.magnet_left)
	if effect_text!="":
		box(Rect2(87,122,262,29),Color("#251c44eb"),Color("#a4dcb9"),9)
		txt(effect_text,Rect2(87,122,262,29),PAPER,13)
	if run.countdown>0:
		box(Rect2(55,266,326,122),Color("#1e1539eb"),GOLD,16,2)
		txt("Prepare-se!",Rect2(55,273,326,35),PAPER,20,DISPLAY_FONT)
		txt(str(ceili(run.countdown)),Rect2(55,305,326,72),GOLD,49,DISPLAY_FONT)
	elif not notices.is_empty():
		var note:Dictionary=notices[0]
		box(Rect2(85,129 if effect_text=="" else 156,266,30),Color("#281c40e8"),Color("#bca383"),9)
		txt(note.text,Rect2(85,129 if effect_text=="" else 156,266,30),Color("#ffb5a9") if note.type=="hit" else Color("#b1f5d1"),14)
	# One succinct instruction always available at the bottom.
	box(Rect2(9,600,418,42),Color("#211931e9"),Color("#b99864"),10)
	txt("Deslize para desviar · toque para pular · ↓ abaixar",Rect2(12,601,412,39),PAPER,15)

func _draw()->void:
	if size.x<1 or size.y<1: return
	draw_set_transform(Vector2.ZERO,0,size/Vector2(W,H))
	var palette:Array=PALETTES[run.biome()].duplicate()
	if run.distance>=Run.BIOME_LENGTH:
		var mix:=smoothstep(0.0,36.0,fposmod(run.distance,Run.BIOME_LENGTH))
		var previous:Array=PALETTES[posmod(run.biome()-1,3)]
		for i in range(palette.size()): palette[i]=previous[i].lerp(palette[i],mix)
	draw_track(palette)
	var visible:Array[Dictionary]=[]
	for ob in run.objects:
		var z:float=float(ob.at)-run.distance
		if z>=0 and z<=Run.LOOK: visible.append(ob)
	visible.sort_custom(func(a:Dictionary,b:Dictionary): return float(a.at)>float(b.at))
	for ob in visible:
		var z:float=float(ob.at)-run.distance
		if ob.kind in Run.HAZARDS: draw_hazard(ob,z,palette)
		else: draw_pickup(ob,z)
	draw_draco()
	for sparkle in particles:
		draw_circle(sparkle.pos,maxf(1,sparkle.ttl*9),Color(sparkle.color,clampf(sparkle.ttl*3,0,1)))
	if flash>0: draw_rect(Rect2(0,0,W,H),Color(0.52,.88,.80,flash*.13) if flash_good else Color(.96,.36,.28,flash*.27))
	draw_hud()
	draw_set_transform(Vector2.ZERO)
