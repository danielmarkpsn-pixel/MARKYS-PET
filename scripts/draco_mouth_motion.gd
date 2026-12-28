extends RefCounted
# Hand-measured lip anchors on the ORIGINAL standing atlas. Values are
# [center x, upper lip y, half width, original opening height, lip slope]
# in the reference coordinate system used by DracoRigProfiles.
# The four naturally smiling species stretch their own painted tongue/teeth.
# Leafy and Shadow have a closed W-shaped smile; only their oral cavity
# needs to be filled. No fur, muzzle patch, sticker or replacement nose.
const Profiles=preload("res://scripts/draco_rig_profiles.gd")
const BOUNDS:=[
	[[132,132,10.5,8.5,-.12],[291,135,11,9,-.02],[470,145.5,10,2.0,.02],[132,345,10,9,-.14],[284,348,9,8,-.06],[458,352,10,2.0,.06]],
	[[226,159,21,13,-.13],[520,165,23,16,.01],[878,184,21,5,.03],[215,497,21,18,-.13],[493,514,17,14,-.04],[850,508,22,5,.06]],
	[[141,560,8,7,-.18],[305,562,8.5,7,-.14],[479,572,8,2,-.12],[134,791,8,8,-.16],[295,797,8,6,-.14],[474,796,8,2,-.12]],
	[[138,1006,9,8,-.14],[306,1013,8.5,7,-.14],[490,1019,8.5,2,-.14],[125,1227,8.5,6,-.14],[280,1230,8,7,-.12],[478,1225,9,2,-.06]],
	[[242,84,14,10,-.14],[555,93,15,12,-.13],[911,103,14,3,-.10],[219,470,13,13,-.13],[524,482,14,10,-.10],[884,475,15,3,-.08]]
]

static func profile(species:int,stage:int,region:Rect2,texture_width:float)->Dictionary:
	var a:Array=BOUNDS[stage][species]
	var f:float=texture_width/Profiles.WIDTHS[stage]
	var c:Vector2=(Vector2(a[0],a[1])*f-region.position)/region.size
	var radius:float=float(a[2])*f/region.size.x
	var depth:float=float(a[3])*f/region.size.y
	# Comic bite, scaled to the individual actual snout. Older guardians
	# still have a large bite but don't swallow their entire own face.
	var wide:float=float(a[2])*f/region.size.y*[1.94,1.91,1.86,1.82,1.75][stage]
	var closed_species:=species in [2,5]
	return {"center":c,"radius":radius,"depth":depth,"wide":wide,
		"slope":float(a[4])*region.size.x/region.size.y,"closed_species":closed_species,
		"support":maxf(depth*3.6,wide*2.05)}

static func displacement(p:Vector2,m:Dictionary)->Array[Vector2]:
	# Monotonic vertical warp: the upper lip stays anchored; texture under
	# it stretches or compresses, then eases into the original lower jaw.
	# The original face pixels form the lips, rather than a second face
	# pasted over the old one. Horizontal weights taper into both cheeks.
	var c:Vector2=m.center
	var r:float=m.radius
	var dx:=p.x-c.x
	var top:float=c.y+dx*float(m.slope)
	var depth:float=m.depth
	var support:float=m.support
	var y:=p.y-top
	var side:=1.0-smoothstep(.74,1.85,absf(dx)/maxf(.001,r))
	var vertical:=0.0
	if y>0 and y<=depth:
		vertical=y/depth
	elif y>depth and y<depth+support:
		vertical=1.0-(y-depth)/support
	var factor:=side*vertical
	var closed:=Vector2(0.0,-depth*.71*factor if not m.closed_species else 0.0)
	var opened:=Vector2(0.0,(float(m.wide)-depth)*factor)
	# At the maximum bite, the corners widen a little with the jaw.
	# Do not move the nose, eyes, ears or hair above the upper lip.
	opened.x=dx*.12*factor
	return [closed,opened]

static func cavity_points(m:Dictionary,opening:float)->PackedVector2Array:
	# Closed-smile species only: variable opening BELOW the original W
	# lip, no surrounding muzzle artwork. Each point is in atlas UV space
	# and follows the same deformation as the original texture.
	if opening<=.015: return PackedVector2Array()
	var c:Vector2=m.center
	var r:float=m.radius*.93
	var d:float=m.depth
	var poly:=PackedVector2Array()
	# Top edge traces a shallow upper lip. Do not stretch the W-shaped
	# closed smile into two giant fur spikes inside the open mouth.
	for i in range(17):
		var u:float=lerpf(-1.0,1.0,i/16.0)
		var x:=c.x+r*u
		var lip:=.045+.070*pow(absf(sin(u*PI)),1.4)
		poly.append(Vector2(x,c.y+(x-c.x)*float(m.slope)+d*lip))
	# Rounded lower lip, wide when about to bite, almost shut when chewing.
	for i in range(17):
		var u:float=lerpf(1.0,-1.0,i/16.0)
		var x:=c.x+r*u
		var lower:=.06+.92*sqrt(maxf(0.0,1.0-u*u))
		poly.append(Vector2(x,c.y+(x-c.x)*float(m.slope)+d*lower))
	return poly
