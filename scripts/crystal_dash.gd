extends Control
const RearArt=preload("res://scripts/runner_art.gd")
const Pointer=preload("res://scripts/touch_pointer.gd")
const ControlArt=preload("res://scripts/control_art.gd")
const Landscape=preload("res://scripts/dash_landscape.gd")
var pointer:=Pointer.new()
var difficulty:=1
# Portrait three-lane runner. Art, pose fields and creature stages come from
# Encantics itself; the road and obstacles are original 2.5D vector scenery.
signal scored(points:int)
signal cue(kind:String)
signal completed
const Run=preload("res://scripts/dash_run.gd")
const Pet=preload("res://scripts/pet_state.gd")
const FONT=preload("res://fonts/Nunito_700Bold.ttf")
const DISPLAY_FONT=preload("res://fonts/Fraunces_700Bold.ttf")
const W:=436.0
const H:=725.0
const CX:=218.0
const HORIZON:=156.0
const NEAR:=582.0
const CAMERA_DEPTH:=20.0
const FAR:=250.0
const LANE_WIDTH:=112.0
const ROAD_HALF:=1.57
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
var independent_stamina:=false
var energy_start:=100.0
var food_start:=100.0
var fixed_seed:=-1
var run:=Run.new()
var last_tilt:=0.0
var camera_lane:=0.0
var camera_curve:=0.0
var run_phase:=0.0
var hit_pose:=0.0
var landed:=0.0
var dust_clock:=0.0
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
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var seed_value:int=fixed_seed if fixed_seed>=0 else int(Time.get_ticks_usec())+randi()
	run.difficulty=difficulty
	run.independent_stamina=independent_stamina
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

func swipe(delta:Vector2)->bool:
	if gesture_consumed or maxf(absf(delta.x),absf(delta.y))<21.0: return false
	gesture_consumed=true
	if absf(delta.x)>absf(delta.y):
		command("left" if delta.x<0 else "right")
	else: command("jump" if delta.y<0 else "slide")
	return true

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
	var was_airborne:=run.airborne()
	var old_step:=floori(run_phase*2.0)
	run.advance(delta)
	var direction:=run.lane_pos-before
	last_tilt=lerpf(last_tilt,clampf(direction/maxf(.001,delta)*.033,-.22,.22),1.0-exp(-delta*15.0))
	camera_lane=lerpf(camera_lane,run.lane_pos-1.0,1.0-exp(-delta*5.5))
	camera_curve=lerpf(camera_curve,curve_slope(run.distance),1.0-exp(-delta*3.0))
	if run.countdown<=0 and not run.airborne() and not run.sliding():
		run_phase+=delta*(2.9+run.speed*.035)
		if floori(run_phase*2.0)!=old_step: cue.emit("footstep")
	if was_airborne and not run.airborne():
		landed=.22
		cue.emit("landing")
	landed=maxf(0,landed-delta)
	hit_pose=maxf(0,hit_pose-delta)
	if run.countdown<=0 and not run.airborne() and not run.sliding():
		dust_clock+=delta
		if dust_clock>=.095:
			dust_clock=0
			var p:=project(run.lane_pos,-.7)
			particles.append({"pos":p+Vector2(randf_range(-17,17),-3),"vel":Vector2(randf_range(-20,20),24),"ttl":.26,"color":Color("#d2c5a2"),"dust":true})
	flash=maxf(0,flash-delta)
	for i in range(particles.size()-1,-1,-1):
		var particle:=particles[i]
		particle.ttl-=delta
		particle.pos+=particle.vel*delta
		particle.vel.y+=delta*(50 if particle.get("dust",false) else 120)
		if particle.ttl<=0: particles.remove_at(i)
	for i in range(notices.size()-1,-1,-1):
		notices[i].ttl-=delta
		if notices[i].ttl<=0: notices.remove_at(i)
	for event in run.events:
		match event.kind:
			"crystal":
				scored.emit(run.crystals)
				cue.emit("crystal")
				burst(project(run.lane_pos,0)-Vector2(0,45+run.lift()*88),GOLD,7)
			"jump","slide","lane":
				cue.emit(event.kind)
			"hit":
				flash=.22
				hit_pose=.65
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

# A pinhole perspective camera looking along the road. A single distance
# controls ground, shadows, roadside decoration, obstacle depth and the Felidraco.
func curve_at(world:float)->float:
	return 2.3*sin(world/72.0)+1.12*sin(world/41.0)

func curve_slope(world:float)->float:
	return 2.3/72.0*cos(world/72.0)+1.12/41.0*cos(world/41.0)

func depth(z:float)->float:
	return CAMERA_DEPTH/maxf(10.0,CAMERA_DEPTH+z)

func project_x(lane_value:float,z:float)->float:
	var q:=depth(z)
	var bend:=curve_at(run.distance+z)-curve_at(run.distance)-z*curve_slope(run.distance)*.80
	bend/=1.0+maxf(0,z)*.0045
	return CX+((lane_value-1.0+bend)*LANE_WIDTH-camera_lane*26.0)*q

func project(lane_value:float,z:float)->Vector2:
	return Vector2(project_x(lane_value,z),HORIZON+(NEAR-HORIZON)*depth(z))

func obj_scale(z:float)->float:
	return depth(z)

func fog_alpha(z:float)->float:
	return 1.0-smoothstep(120.0,FAR,z)

func shoulder_width(world:float,side:int)->float:
	return .85+.17*sin(world*.16+side*2.7)+.13*cos(world*.31+side)

func polygon(coords:Array,col:Color)->void:
	draw_colored_polygon(PackedVector2Array(coords),col)

func quad(a:Vector2,b:Vector2,c:Vector2,d:Vector2,col:Color)->void:
	polygon([a,b,c,d],col)

func track_strip_visible(far_z:float,near_z:float)->bool:
	return far_z>near_z and project(1.0,near_z).y-project(1.0,far_z).y>=.17

func ground_shadow(p:Vector2,radius:float,opacity:=.38)->void:
	# Ellipse lies on the road, not a circular sticker floating behind art.
	var pts:=PackedVector2Array()
	for i in range(24):
		var a:=TAU*float(i)/24.0
		pts.append(p+Vector2(cos(a)*radius,sin(a)*radius*.25))
	draw_colored_polygon(pts,Color(.055,.042,.065,opacity))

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

func draw_track()->void:
	var index:int=run.biome()
	var blend:=1.0 if run.distance<Run.BIOME_LENGTH else smoothstep(0.0,65.0,fposmod(run.distance,Run.BIOME_LENGTH))
	var pan:=clampf(-camera_curve*150.0-camera_lane*7.0,-20.0,20.0)
	var scene_rect:=Rect2(-35+pan,0,W+70,H)
	if blend<1.0: Landscape.background(self,scene_rect,posmod(index-1,3))
	Landscape.background(self,scene_rect,index,blend)
	# Atmospheric aerial perspective: distant surfaces naturally merge into
	# the realm, instead of converging into a hard trapezoid pasted on a photo.
	draw_rect(Rect2(0,0,W,108),Color("#130d2650"))
	# Level of detail anchored to the masonry tiles: the nearby surface
	# retains six perspective strips, the distant road needs only two.
	const TILE:=15.0
	var first:=floori((run.distance-8.0)/TILE)
	var last:=ceili((run.distance+FAR)/TILE)
	for tile in range(last,first-1,-1):
		var center:=float(tile)*TILE+TILE*.5-run.distance
		var cuts:=6 if center<62.0 else 3 if center<122.0 else 2
		var step:=TILE/float(cuts)
		for segment in range(cuts-1,-1,-1):
			var world:=float(tile)*TILE+float(segment)*step
			var far_z:=clampf(world+step-run.distance,-8,FAR)
			var near_z:=clampf(world-run.distance,-8,FAR)
			if not track_strip_visible(far_z,near_z): continue
			var zone:=posmod(floori(world/Run.BIOME_LENGTH)+run.origin_biome,3)
			var theme:Array=PALETTES[zone]
			var q:=depth(near_z)
			var haze:=smoothstep(52.0,FAR,far_z)*.78
			var fog:Color=theme[0].lightened(.12)
			var fade:=fog_alpha(far_z)
			var stone:Color=Color(Color.WHITE.lerp(fog,haze),fade)
			var road_l:=1.0-ROAD_HALF
			var road_r:=1.0+ROAD_HALF
			var far_left:=project(road_l,far_z)
			var far_right:=project(road_r,far_z)
			var near_right:=project(road_r,near_z)
			var near_left:=project(road_l,near_z)
			var v0:=fposmod(world,15.0)/15.0
			var v1:=v0+step/15.0
			var v_far:=lerpf(v0,v1,(far_z+run.distance-world)/step)
			var v_near:=lerpf(v0,v1,(near_z+run.distance-world)/step)
			# Raised masonry shoulders, with a stone lip and dark bevel, follow
			# the very same curve. No static outline or checkerboard lane tiles.
			for side in [-1,1]:
				var inner:float=1.0+side*ROAD_HALF
				var outer_far:float=1.0+side*(ROAD_HALF+shoulder_width(run.distance+far_z,side))
				var outer_near:float=1.0+side*(ROAD_HALF+shoulder_width(run.distance+near_z,side))
				var a:=project(inner,far_z)
				var b:=project(outer_far,far_z)
				var c:=project(outer_near,near_z)
				var d:=project(inner,near_z)
				var thickness:=Vector2(0,17*q)
				var bank:Color=theme[0].lightened(.26).lerp(fog,haze)
				Landscape.road(self,PackedVector2Array([a,b,c,d] if side>0 else [b,a,d,c]),zone,v_far,v_near,tile%2==0,Color(bank,fade))
				var col:Color=theme[1].darkened(.27).lerp(fog,haze)
				# At a tangent the vertical stone face becomes edge-on; its
				# polygon has no screen area and must not be submitted.
				if absf(b.x-c.x)>.35:
					quad(b,c,c+thickness,b+Vector2(0,17*depth(far_z)),Color(col,fade))
				var lip:float=inner+side*.10
				quad(a,project(lip,far_z),project(lip,near_z),d,Color(theme[3].darkened(.42).lerp(fog,haze),fade))
			var corners:=PackedVector2Array([far_left,far_right,near_right,near_left])
			# Small projected strips sample a continuous world-space material.
			# Subdividing the material corrects affine texture warping near camera.
			Landscape.road(self,corners,zone,v_far,v_near,tile%2==0,stone)
			# A small inlaid guide between drivable lanes; attached to the road
			# rather than a stripe scrolling vertically at fixed screen speed.
			if segment in [1,2] and q>.30 and cuts==6:
				for boundary in [.5,1.5]:
					var half:=.013
					quad(project(boundary-half,far_z),project(boundary+half,far_z),project(boundary+half,near_z),project(boundary-half,near_z),Color(theme[3].lightened(.1),.48*(1.0-haze)))
	# Physical roadside features are sorted with on-road objects in _draw.
	# Here distant arches/coast always use the projection and biome palette.

func draw_roadside(z:float,side:int,serial:int)->void:
	var s:=obj_scale(z)
	var fade:=fog_alpha(z)
	if fade<.08: return
	var x:=1.0+side*(ROAD_HALF+.43+(float(posmod(serial,3))*.10))
	var p:=project(x,z)
	if p.x < -95 or p.x>W+95: return
	var zone:=posmod(floori((run.distance+z)/Run.BIOME_LENGTH)+run.origin_biome,3)
	var col:Color=PALETTES[zone][2]
	ground_shadow(p,22*s,.30*fade)
	if serial%3==0:
		Landscape.prop(self,p,7,116*s,51*s,Color(1,1,1,fade))
		draw_circle(p-Vector2(0,75*s),13*s,Color(col,(.12+.03*sin(run.elapsed*3+serial))*fade))
	else:
		# Alternating ruined stone clusters and mineral outcrops, not an
		# endless row of the exact same lantern.
		Landscape.prop(self,p,0,(42.0+float(posmod(serial+side,4))*9)*s,72*s,Color(col.lightened(.37),.90*fade))
		if serial%3==1:
			Landscape.prop(self,p+Vector2(side*15*s,-7*s),4,24*s,18*s,Color(col.lightened(.45),.92*fade))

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
	var height:float=[99.0,47.0,54.0,130.0][id]*s if id>=0 else 60.0*s
	var width:float=[105.0,105.0,104.0,112.0][id]*s if id>=0 else 90.0*s
	ground_shadow(p,42*s,.36)
	if id>=0 and Landscape.prop(self,p,id,height,width,Color.WHITE):
		if id==1:
			# A bed of glowing embers and little dancing tongues of flame.
			draw_circle(p-Vector2(0,9*s),28*s,Color(1,.32,.08,.12+.07*sin(run.elapsed*7.0)))
			for i in range(3):
				var offset:=float(i-1)*21*s
				var y:=13.0+5.0*sin(run.elapsed*8.0+float(ob.at)+i*3)
				draw_circle(p+Vector2(offset,-y*s),maxf(1.0,2.1*s),Color("#fff3b8"))
		return
	if id==0: draw_rock(p,s,palette[4].lightened(.17))
	elif id==1:
		for i in range(3): flame(p+Vector2((i-1)*20,0)*s,s*.73,float(i)*1.7)
	elif id==2:
		for i in range(5):
			var x:float=(i-2)*13.0
			polygon([p+Vector2(x-8,0)*s,p+Vector2(x+4,-36-4*(i%2))*s,p+Vector2(x+9,0)*s],Color("#688d6c"))
	elif id==3:
		for side in [-1,1]:
			draw_rect(Rect2(p+Vector2(side*37-5,-76)*s,Vector2(11,76)*s),palette[4])
		draw_rect(Rect2(p+Vector2(-44,-83)*s,Vector2(88,22)*s),palette[3])

func draw_pickup(ob:Dictionary,z:float)->void:
	var s:=obj_scale(z)
	var base:=project(ob.lane,z)
	var lift:float=64.0 if ob.high else 22.0
	var p:=base-Vector2(0,lift+sin(run.elapsed*4.2+float(ob.at)*.43)*3.8)*s
	ground_shadow(base,11*s,.21)
	if ob.kind=="crystal":
		var glow:Color=Color("#72fde0") if ob.high else Color("#f8da88")
		draw_circle(p,14*s,Color(glow,.11))
		if not Landscape.prop(self,p+Vector2(0,12*s),4,32*s,22*s,Color("#a1ffe9") if ob.high else Color.WHITE):
			gem(p,13*s,glow)
		if s>.25:
			draw_line(p+Vector2(-2,-10)*s,p+Vector2(2,-10)*s,Color("#fff8d6"),maxf(.6,s),true)
	else:
		var id:=5 if ob.kind=="shield" else 6
		var tint:=Color("#90e4ff") if id==5 else Color("#e1b2ff")
		draw_circle(p,23*s,Color(tint,.12))
		if not Landscape.prop(self,p+Vector2(0,17*s),id,43*s,39*s,Color.WHITE):
			if id==5: gem(p,17*s,tint)
			else: draw_arc(p,14*s,0,PI,20,tint,maxf(1.5,6*s),true)

func runner_height()->float:
	return [91.0,103.0,113.0,123.0,134.0][growth_stage]

func draw_draco()->void:
	var foot:=project(run.lane_pos,0)
	var l:=run.lift()
	var scene_scale:=size/Vector2(W,H)
	draw_set_transform(foot*scene_scale,0,Vector2(1,.23)*scene_scale)
	draw_circle(Vector2.ZERO,49.0*(1-l*.28),Color("#0f0b2259"))
	draw_set_transform(Vector2.ZERO,0,scene_scale)
	# True rear view, not a sideways creature pasted on a perspective road.
	# The planted feet are the pivot; the alternating keyframes supply
	# the running gait. Jumping/slide never distorts the whole sprite.
	var phase:=run_phase
	var bob:float=-absf(sin(phase*PI*2.0))*3.3 if not run.airborne() and not run.sliding() else 0.0
	var height:=runner_height()
	var pos:=foot+Vector2(0,bob-l*96.0+sin(landed/.22*PI)*2.8)
	var alpha:=.48 if run.invul>0 and int(run.invul*11)%2==0 else 1.0
	var stagger:=sin(hit_pose*13.0)*hit_pose*.37
	draw_set_transform(pos*scene_scale,last_tilt+stagger,scene_scale)
	RearArt.rear(self,Vector2.ZERO,species,height,phase,alpha,"slide" if run.sliding() else "jump" if run.airborne() else "run")
	draw_set_transform(Vector2.ZERO,0,scene_scale)
	if run.shield_left>0:
		draw_arc(pos-Vector2(0,height*.48),height*.60,0,TAU,46,Color("#91e5f5b0"),2.2,true)
		draw_arc(pos-Vector2(0,height*.48),height*.65,run.elapsed*2.3,run.elapsed*2.3+PI,28,Color("#c6ffff"),1.2,true)
	if run.magnet_left>0:
		draw_arc(pos-Vector2(0,30),52,run.elapsed*4,run.elapsed*4+PI*1.5,34,Color("#e1a6ee"),2.1,true)

func draw_hud()->void:
	box(Rect2(8,8,420,81),Color("#20182fdc"),Color("#b99864"),14,1)
	gem(Vector2(32,35),12,GOLD)
	txt(str(run.crystals),Rect2(48,19,95,34),GOLD,25,DISPLAY_FONT)
	txt("%dm"%floori(run.distance),Rect2(154,17,126,35),PAPER,24,DISPLAY_FONT)
	for i in range(3): heart(Vector2(317+i*36,32),Color("#f09aaa") if i<run.lives else Color("#59455f"))
	txt("Trecho %d · "%(floori(run.distance/Run.BIOME_LENGTH)+1)+Run.BIOMES[run.biome()],Rect2(15,55,406,28),PAPER,15)
	if not independent_stamina:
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
	if run.elapsed<12.0:
		# Um medalhão por gesto, com o cristal do Felidraco e a direção do dedo.
		var hints:=[["Desviar",[Vector2.LEFT,Vector2.RIGHT]],["Pular",[Vector2.UP]],["Abaixar",[Vector2.DOWN]]]
		for i in range(3):
			var x:=12.0+i*139.0
			box(Rect2(x,662,134,56),Color("#231d3de6"),Color("#b99864"),18)
			var c:=Vector2(x+34,690)
			ControlArt.medallion(self,c,17,species)
			ControlArt.arrows(self,c,17,hints[i][1])
			txt(hints[i][0],Rect2(x+62,662,70,56),PAPER,15)
	elif run.combo>=5:
		txt("Sequência ×%d"%run.combo,Rect2(110,676,216,35),GOLD,18,DISPLAY_FONT)
	# Context cue matches the actual obstacle at the chosen lane.
	if run.countdown<=0 and run.elapsed<28.0:
		var nearest:Dictionary={}
		for ob in run.objects:
			if not ob.kind in Run.HAZARDS or int(ob.lane)!=run.lane: continue
			if ob.kind in ["fire","thorns"] and run.airborne(): continue
			if ob.kind=="arch" and run.sliding(): continue
			var gap:float=float(ob.at)-run.distance
			if gap>0 and gap/run.speed<=1.65 and (nearest.is_empty() or float(ob.at)<float(nearest.at)): nearest=ob
		if not nearest.is_empty():
			var action:String= "DESVIE ← →" if nearest.kind=="rock" else "ABAIXE ↓" if nearest.kind=="arch" else "PULE ↑"
			var anchor:=project(nearest.lane,float(nearest.at)-run.distance)
			var x:=clampf(anchor.x-57.0,4.0,W-118.0)
			var y:=maxf(176.0,anchor.y-110.0*obj_scale(float(nearest.at)-run.distance)-27.0)
			box(Rect2(x,y,114,26),Color("#281a36df"),GOLD,8,1)
			txt(action,Rect2(x,y,114,26),PAPER,14)

func _draw()->void:
	if size.x<1 or size.y<1: return
	draw_set_transform(Vector2.ZERO,0,size/Vector2(W,H))
	var palette:Array=PALETTES[run.biome()].duplicate()
	draw_track()
	# One painter's queue for roadside vegetation, obstacles and gems. Near
	# geometry is allowed to move past the player then out of the screen.
	var visible:Array[Dictionary]=[]
	for list in [run.objects,run.passed]:
		for ob in list:
			var z:float=float(ob.at)-run.distance
			if z>=-8 and z<=Run.LOOK: visible.append(ob)
	const SPACING:=14.0
	for n in range(floori((run.distance-8.0)/SPACING),ceili((run.distance+FAR)/SPACING)):
		var at:=float(n)*SPACING
		var z:=at-run.distance
		if z < -8.0 or z>FAR: continue
		for side in [-1,1]:
			visible.append({"at":at,"kind":"scenery","side":side,"serial":n+side})
	visible.sort_custom(func(a:Dictionary,b:Dictionary): return float(a.at)>float(b.at))
	var drawn_player:=false
	for ob in visible:
		var z:float=float(ob.at)-run.distance
		if z<0.0 and not drawn_player:
			draw_draco()
			drawn_player=true
		if ob.kind=="scenery": draw_roadside(z,int(ob.side),int(ob.serial))
		elif ob.kind in Run.HAZARDS: draw_hazard(ob,z,palette)
		else: draw_pickup(ob,z)
	if not drawn_player: draw_draco()
	for sparkle in particles:
		var alpha:=clampf(sparkle.ttl*3,0,1)
		draw_circle(sparkle.pos,maxf(1,sparkle.ttl*9),Color(sparkle.color,alpha*.35 if sparkle.get("dust",false) else alpha))
	if flash>0: draw_rect(Rect2(0,0,W,H),Color(0.52,.88,.80,flash*.08) if flash_good else Color(.96,.36,.28,flash*.17))
	draw_hud()
	draw_set_transform(Vector2.ZERO)
