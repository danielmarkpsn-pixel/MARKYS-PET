extends RefCounted
const CROP_ORDER:=["valley","elemental","nectar"]
# Growing is real time; the middle watering checkpoint must be attended.
const CROPS:={
	"valley":{"name":"Fruta do vale","price":3,"seconds":720.0,"yield":2,"item":"valley_fruit","color":"#e99a6b"},
	"elemental":{"name":"Semente elemental","price":8,"seconds":2100.0,"yield":2,"item":"elemental","color":"#9dd29e"},
	"nectar":{"name":"Néctar de cristal","price":10,"seconds":3600.0,"yield":2,"item":"crystal_nectar","color":"#b8b9ec"}
}
const FAVORITES:=["solar_pepper","spring_berry","forest_fruit","cloud_peach","gold_honey","moon_berry"]
const PLOTS:=3
const WATER_AT:=.33

static func crop_item(key:String,species:int)->String:
	if not CROPS.has(key): return ""
	return FAVORITES[clampi(species,0,5)] if key=="elemental" else str(CROPS[key].item)
static func new_plot(key:String,species:int,now:float)->Dictionary:
	if not CROPS.has(key) or not is_finite(now) or now<0: return {}
	return {"crop":key,"item":crop_item(key,species),"planted":now,"watered":-1.0}
static func progress(plot:Dictionary,now:float)->float:
	if plot.is_empty() or not CROPS.has(plot.get("crop","")) or not is_finite(now): return 0
	var duration:float=CROPS[plot.crop].seconds
	var start:float=plot.planted
	var watered:float=plot.watered
	if watered<0: return clampf((now-start)/duration,0,WATER_AT)
	return clampf(WATER_AT+maxf(0,now-watered)/duration,WATER_AT,1)
static func phase(plot:Dictionary,now:float)->String:
	if plot.is_empty(): return "empty"
	var amount:=progress(plot,now)
	if amount>=1.0-.000001: return "ripe"
	if float(plot.watered)<0: return "thirsty" if amount>=WATER_AT-.000001 else "sprout"
	return "growing"
static func remaining(plot:Dictionary,now:float)->float:
	if plot.is_empty() or not CROPS.has(plot.get("crop","")): return 0
	var goal:=WATER_AT if float(plot.watered)<0 else 1.0
	return maxf(0,(goal-progress(plot,now))*float(CROPS[plot.crop].seconds))
static func sanitize(plot:Variant,now:float)->Dictionary:
	if not plot is Dictionary or not CROPS.has(plot.get("crop","")): return {}
	var item:String=str(plot.get("item",""))
	var key:String=plot.crop
	if key=="elemental" and not item in FAVORITES: return {}
	if key!="elemental" and item!=str(CROPS[key].item): return {}
	var planted:=clampf(float(plot.get("planted",now)),0,now)
	var watered:=float(plot.get("watered",-1))
	if not is_finite(planted) or not is_finite(watered): return {}
	if watered>=0: watered=clampf(watered,planted,now)
	return {"crop":key,"item":item,"planted":planted,"watered":watered}
