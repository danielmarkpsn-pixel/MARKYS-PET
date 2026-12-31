extends RefCounted
# Only scenery changes: the same board, cursor, hazards and score survive.
const Art=preload("res://scripts/arcade_art.gd")
const DURATION:=.95
var from:=-1
var target:=-1
var elapsed:=DURATION
func reset(index:int)->void:
	from=index;target=index;elapsed=DURATION
func change(index:int)->void:
	if target<0:reset(index);return
	if target==index:return
	from=target;target=index;elapsed=0.0
func advance(dt:float)->void:
	elapsed=minf(DURATION,elapsed+maxf(dt,0))
func mix_value()->float:
	return smoothstep(0.0,1.0,elapsed/DURATION)
func draw(canvas:CanvasItem,rect:Rect2,index:int,opacity:=1.0)->void:
	if target<0:reset(index)
	elif target!=index:change(index)
	if from!=target and elapsed<DURATION:
		Art.scenario(canvas,rect,from,opacity)
		Art.scenario(canvas,rect,target,opacity*mix_value())
	else:Art.scenario(canvas,rect,target,opacity)
