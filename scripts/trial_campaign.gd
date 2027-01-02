extends RefCounted
# Solo expeditions are authored independently of the competitive simulation.
# All thresholds are visible before launching a stage. Stable seeds make retrying
# a route deliberate practice, not a lottery.
const MODES:=["mountain","vault","sky"]
const STAGES:={
 "mountain":[
  {"name":"Trilha dos musgos","goal":600,"seconds":25,"par":12,"hits":2,"speed":.72,"interval":2.65,"wave":1,"seed":59011},
  {"name":"Desfiladeiro de quartzo","goal":900,"seconds":31,"par":16,"hits":2,"speed":.85,"interval":2.20,"wave":2,"seed":59012},
  {"name":"Encosta das sentinelas","goal":1200,"seconds":37,"par":21,"hits":1,"speed":.96,"interval":1.95,"wave":2,"seed":59013},
  {"name":"Passagem glacial","goal":1600,"seconds":43,"par":27,"hits":1,"speed":1.08,"interval":1.70,"wave":3,"seed":59014},
  {"name":"Coroa da tempestade","goal":2000,"seconds":49,"par":34,"hits":0,"speed":1.15,"interval":1.48,"wave":4,"seed":59015}],
 "vault":[
  {"name":"Tesouro adormecido","goal":8,"seconds":40,"par":21,"hold":12,"hits":2,"speed":.65,"interval":1.2,"wave":1,"seed":59021},
  {"name":"Câmara das chaves","goal":16,"seconds":45,"par":27,"hold":18,"hits":2,"speed":.80,"interval":1.35,"wave":2,"seed":59022},
  {"name":"Vigília ametista","goal":27,"seconds":50,"par":34,"hold":24,"hits":1,"speed":.92,"interval":1.5,"wave":3,"seed":59023},
  {"name":"Correntes rubras","goal":40,"seconds":55,"par":42,"hold":30,"hits":1,"speed":1.06,"interval":1.7,"wave":4,"seed":59024},
  {"name":"Coração do guardião","goal":55,"seconds":60,"par":49,"hold":36,"hits":0,"speed":1.16,"interval":1.85,"wave":5,"seed":59025}],
 "sky":[
  {"name":"Primeira decolagem","goal":6,"seconds":35,"par":24,"hits":2,"speed":.75,"interval":3.15,"wave":1,"seed":59031},
  {"name":"Arcos sobre as nuvens","goal":9,"seconds":40,"par":29,"hits":2,"speed":.9,"interval":2.65,"wave":2,"seed":59032},
  {"name":"Mar de correntes","goal":12,"seconds":45,"par":34,"hits":1,"speed":1.0,"interval":2.28,"wave":3,"seed":59033},
  {"name":"Travessia dourada","goal":15,"seconds":49,"par":39,"hits":1,"speed":1.12,"interval":2.02,"wave":4,"seed":59034},
  {"name":"Horizonte das asas","goal":20,"seconds":58,"par":46,"hits":0,"speed":1.25,"interval":1.72,"wave":5,"seed":59035}]
}
static func stage(mode:String,level:int)->Dictionary:
 if not mode in MODES or level<1 or level>5:return {}
 return STAGES[mode][level-1].duplicate(true)
static func metric(mode:String,player:Dictionary)->int:
 match mode:
  "mountain":return floori(float(player.get("p",Vector2.ZERO).y))
  "vault":return int(player.get("crystals",0))
  "sky":return int(player.get("evaded",0))
 return 0
static func unit(mode:String)->String:
 return {"mountain":"m","vault":"cristais","sky":"correntes"}.get(mode,"")
static func title_goal(mode:String,goal:int)->String:
 return {"mountain":"Alcance %d m","vault":"Guarde %d cristais","sky":"Desvie de %d correntes"}[mode]%goal
static func evaluate(mode:String,level:int,view:Dictionary)->Dictionary:
 var cfg:=stage(mode,level)
 if cfg.is_empty() or not bool(view.get("complete",false)) or int(view.get("mission_level",0))!=level or view.get("mode","")!=mode or view.get("players",[]).is_empty():return {}
 var p:Dictionary=view.players[0]
 var score:=metric(mode,p)
 var hits:=int(p.get("hits",0))
 var elapsed:=float(view.get("elapsed",0))
 var passed:bool=score>=int(cfg.goal) and bool(p.get("alive",false)) and elapsed<=float(cfg.seconds)+.05 and elapsed>=float(cfg.get("hold",0))-.01
 var stars:=int(passed)
 if passed and hits<=int(cfg.hits):stars+=1
 if passed and hits<=int(cfg.hits) and elapsed<=float(cfg.par):stars+=1
 return {"stars":stars,"score":score,"hits":hits,"time":elapsed,"goal":cfg.goal}
static func sanitize(raw:Variant)->Dictionary:
 var result:Dictionary={}
 if not raw is Dictionary:return result
 for mode in MODES:
  var row:Variant=raw.get(mode,[])
  if not row is Array:continue
  var scores:Array[int]=[]
  for i in range(5):
   var value:Variant=row[i] if i<row.size() else 0
   scores.append(clampi(int(value),0,3) if (value is int or value is float) and is_finite(float(value)) else 0)
  # A locked stage cannot have a record: preserve only contiguous progression.
  for i in range(1,5):
   if scores[i-1]==0:scores[i]=0
  result[mode]=scores
 return result
static func stars_at(book:Dictionary,mode:String,level:int)->int:
 if level<1 or level>5 or not mode in MODES:return 0
 var row:Array=book.get(mode,[0,0,0,0,0])
 return int(row[level-1])
static func unlocked(book:Dictionary,mode:String,level:int)->bool:
 return mode in MODES and level>=1 and level<=5 and (level==1 or stars_at(book,mode,level-1)>0)
static func next_level(book:Dictionary,mode:String)->int:
 for i in range(1,6):
  if stars_at(book,mode,i)==0:return i
 return 5
static func read_book(path:String)->Dictionary:
 for candidate in [path,path+".bak"]:
  if not FileAccess.file_exists(candidate):continue
  var f:=FileAccess.open(candidate,FileAccess.READ)
  if f==null:continue
  var data:Variant=JSON.parse_string(f.get_as_text())
  if data is Dictionary:return sanitize(data)
 return {}
static func write_book(path:String,book:Dictionary)->bool:
 var temp:=path+".tmp"
 var f:=FileAccess.open(temp,FileAccess.WRITE)
 if f==null:return false
 f.store_string(JSON.stringify(sanitize(book)));f.flush();f.close()
 var absolute:=ProjectSettings.globalize_path(path)
 if FileAccess.file_exists(path):
  if DirAccess.copy_absolute(absolute,absolute+".bak")!=OK:
   DirAccess.remove_absolute(ProjectSettings.globalize_path(temp));return false
 return DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),absolute)==OK
static func record(path:String,book:Dictionary,mode:String,level:int,result:Dictionary)->Dictionary:
 if not unlocked(book,mode,level) or result.is_empty():return {"saved":false,"bonus":0}
 var new_star:=clampi(int(result.get("stars",0)),0,3)
 var old:=stars_at(book,mode,level)
 if new_star<=old:return {"saved":true,"bonus":0}
 var revised:=sanitize(book)
 if not revised.has(mode):revised[mode]=[0,0,0,0,0]
 revised[mode][level-1]=new_star
 if not write_book(path,revised):return {"saved":false,"bonus":0}
 book.clear();book.merge(revised,true)
 return {"saved":true,"bonus":(new_star-old)*10+ (10 if old==0 else 0)}
