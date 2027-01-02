extends RefCounted
# Coordinates correspond to actual illustrated furniture, not invisible buttons.
const HOTSPOTS:=[
	[["bed",Rect2(19,113,211,145),Vector2(123,208)],["lamp",Rect2(360,119,75,91),Vector2(411,160)],["window",Rect2(195,22,131,151),Vector2(263,101)]],
	[["cauldron",Rect2(12,120,79,73),Vector2(46,155)],["hearth",Rect2(185,180,102,60),Vector2(238,205)],["pantry",Rect2(322,148,118,186),Vector2(381,241)]],
	[["tub",Rect2(19,131,213,108),Vector2(124,178)],["mirror",Rect2(341,43,95,124),Vector2(390,102)],["faucet",Rect2(315,160,115,57),Vector2(398,182)]],
	[["plot_0",Rect2(100,175,60,75),Vector2(130,230)],["plot_1",Rect2(190,185,60,55),Vector2(220,220)],["plot_2",Rect2(280,175,60,75),Vector2(310,230)],["flowers",Rect2(0,65,121,163),Vector2(53,132)],["fountain",Rect2(323,92,116,143),Vector2(382,173)],["arch",Rect2(152,67,133,169),Vector2(217,169)]],
	[["toys",Rect2(7,34,139,208),Vector2(70,112)],["arcade",Rect2(322,55,115,181),Vector2(384,164)],["window",Rect2(157,22,145,152),Vector2(233,111)]]
]
static func at(room:int,p:Vector2)->String:
	for e in HOTSPOTS[clampi(room,0,4)]:
		if e[1].has_point(p): return e[0]
	return ""
static func point(room:int,key:String)->Vector2:
	for e in HOTSPOTS[clampi(room,0,4)]:
		if e[0]==key: return e[2]
	return Vector2(220,200)
static func approach(room:int,key:String)->Vector2:
	var p:=point(room,key)
	return Vector2(clampf(p.x,76,364),306)
static func floor_depth(p:Vector2)->float:
	return clampf((338.0-p.y)/40.0,0.0,1.0) if p.y>=273 else 0.0
