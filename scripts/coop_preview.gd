extends RefCounted
# Disposable local practice. The companion is explicitly simulated.
const MODES:=["expedition","duel"]
const KINDS:=["element","solo","triple"]
const TURNS:=8
const EVENT_GOAL:=100
const ELEMENTS:=["Fogo","Água","Natureza","Ar","Luz","Sombra"]
const SYMBOLS:=["▲","●","✿","≋","✦","☾"]
const COLORS:=["#f2964e","#5bbdcb","#83bd65","#b3cbe2","#efbd65","#ab91ca"]
var rng:=RandomNumberGenerator.new()
var data:Dictionary={}

func shuffled(values:Array)->Array:
	var a:=values.duplicate()
	for i in range(a.size()-1,0,-1):
		var j:=rng.randi_range(0,i)
		var temp:Variant=a[i]
		a[i]=a[j]
		a[j]=temp
	return a

func make_puzzle(step:int)->Dictionary:
	var kind:String=KINDS[step%3]
	var symbols:=shuffled([0,1,2,3,4,5])
	var target:int=symbols[0]
	var board:Array=[target]
	if kind=="element":
		for i in range(8): board.append(symbols[rng.randi_range(1,5)])
	elif kind=="solo":
		for i in range(1,5): board.append_array([symbols[i],symbols[i]])
	else:
		board.append_array([target,target])
		for i in range(1,4): board.append_array([symbols[i],symbols[i]])
	return {"kind":kind,"element":target if kind=="element" else null,"board":shuffled(board)}

func start(mode:String,seed_value:int=-1)->bool:
	if not mode in MODES: return false
	if seed_value>=0: rng.seed=seed_value
	else: rng.randomize()
	data={"mode":mode,"step":0,"scores":[0,0],"puzzle":make_puzzle(0)}
	return true

func clear()->void:
	data.clear()

static func correct(p:Dictionary,choice:int)->bool:
	if choice<0 or choice>=9: return false
	var v:Variant=p.board[choice]
	if p.kind=="element": return v==p.element
	var count:int=p.board.count(v)
	return count==1 if p.kind=="solo" else count==3

func advance(role:int,choice:int)->Dictionary:
	if data.is_empty() or data.step>=TURNS or data.step%2!=role or choice<0 or choice>=9: return {}
	var hit:=correct(data.puzzle,choice)
	if hit: data.scores[role]+=1
	data.step+=1
	data.puzzle=make_puzzle(data.step) if data.step<TURNS else null
	return {"correct":hit,"role":role,"step":data.step}

func play(choice:int)->Dictionary:
	return advance(0,choice)

func partner()->Dictionary:
	if data.is_empty() or data.step>=TURNS or data.step%2!=1: return {}
	var candidates:Array=[]
	var aim_correct:=rng.randf()<0.78
	for i in range(9):
		if correct(data.puzzle,i)==aim_correct: candidates.append(i)
	if candidates.is_empty(): return {}
	return advance(1,candidates[rng.randi_range(0,candidates.size()-1)])

func view()->Dictionary:
	if data.is_empty(): return {}
	var done:bool=data.step==TURNS
	var outcome:Variant=null
	if done:
		if data.mode=="expedition": outcome="success" if data.scores[0]+data.scores[1]>=6 else "try_again"
		else: outcome="tie" if data.scores[0]==data.scores[1] else "win" if data.scores[0]>data.scores[1] else "loss"
	return {"mode":data.mode,"step":data.step,"your_score":data.scores[0],"friend_score":data.scores[1],
		"turn":null if done else "you" if data.step%2==0 else "friend","puzzle":data.puzzle.duplicate(true) if not done and data.step%2==0 else null,"outcome":outcome}
