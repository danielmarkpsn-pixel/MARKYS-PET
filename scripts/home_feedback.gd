extends RefCounted

# Presentation only: actions are routed by the scene, never by this selector.
static func select(save_error:bool, instruction:String, result:String, critical:String, first_visit:bool, reaction:String, fallback:String)->Dictionary:
	if save_error: return {"source":"save","text":"Não foi possível salvar. Tente novamente.","action":""}
	if not instruction.is_empty(): return {"source":"instruction","text":instruction,"action":""}
	if not result.is_empty(): return {"source":"result","text":result,"action":""}
	if not critical.is_empty(): return {"source":"critical","text":critical,"action":"care"}
	if first_visit: return {"source":"welcome","text":"Deslize na cabeça para fazer carinho.","action":"dismiss"}
	if not reaction.is_empty(): return {"source":"reaction","text":reaction,"action":""}
	return {"source":"room","text":fallback,"action":""}

static func live_text(message:String, deadline:float, clock:float)->String:
	return message if clock<deadline else ""

static func reduce_motion(cfg:ConfigFile)->bool:
	var value:Variant=cfg.get_value("display","reduce_motion",false)
	return value if value is bool else false

static func fit_portrait(safe:Rect2, portrait:Vector2)->Transform2D:
	var area:=safe.intersection(Rect2(Vector2.ZERO,portrait))
	if area.size.x<=0 or area.size.y<=0: return Transform2D.IDENTITY
	var factor:=minf(area.size.x/portrait.x,area.size.y/portrait.y)
	var offset:=area.get_center()-portrait*factor*.5
	return Transform2D(0.0,Vector2.ONE*factor,0.0,offset)

# Form is already in the upper half before the keyboard appears. On a
# particularly tall IME, translate the controls together, preserving text.
static func name_keyboard_shift(keyboard:float,window_height:float)->float:
	var usable:=900.0*(1.0-clampf(keyboard/maxf(1.0,window_height),0,1))
	return clampf(382.0+20.0-usable,0,190)
