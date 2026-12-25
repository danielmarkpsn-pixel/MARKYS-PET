extends RefCounted
# Local training only. No pet rewards, records, saves or network requests.
const GAMES:=["stars","memory","runes"]
const TURNS:={"stars":10,"memory":24,"runes":10}
const TTL:={"stars":90000,"memory":150000,"runes":180000}
var rng:=RandomNumberGenerator.new()
var data:Dictionary={}

func draw_int(maximum:int)->int:
	return rng.randi_range(0,maximum-1)

func start(game:String,now:int,seed_value:int=-1)->bool:
	if not game in GAMES: return false
	if seed_value>=0: rng.seed=seed_value
	else: rng.randomize()
	data={"game":game,"score":0,"step":0,"status":"playing","deadline":now+TTL[game],"turn_at":now}
	match game:
		"stars": data.target=draw_int(9)
		"memory":
			data.cards=[0,1,2,3,4,5,0,1,2,3,4,5]
			for i in range(11,0,-1):
				var j:=draw_int(i+1)
				var old:int=data.cards[i]
				data.cards[i]=data.cards[j]
				data.cards[j]=old
			data.matched=[]
			data.open=[]
		"runes":
			data.board=[]
			for i in range(25): data.board.append(draw_int(5))
			make_playable(data.board)
	return true

func clear()->void:
	data.clear()

static func group(board:Array,index:int)->Array:
	if index<0 or index>=board.size(): return []
	var found:Array=[index]
	var cursor:=0
	while cursor<found.size():
		var i:int=found[cursor]
		var neighbors:Array=[]
		if i%5>0: neighbors.append(i-1)
		if i%5<4: neighbors.append(i+1)
		if i>=5: neighbors.append(i-5)
		if i<20: neighbors.append(i+5)
		for n in neighbors:
			if board[n]==board[index] and not found.has(n): found.append(n)
		cursor+=1
	return found

func make_playable(board:Array)->void:
	for i in range(25):
		if group(board,i).size()>=3: return
	var a:=draw_int(4)*5+draw_int(4)
	var value:=draw_int(5)
	board[a]=value
	board[a+1]=value
	board[a+5]=value

func view(now:int)->Dictionary:
	if data.is_empty(): return {}
	var status:String=data.status
	if status=="playing" and now>=data.deadline: status="expired"
	var result:Dictionary={"game":data.game,"score":data.score,"step":data.step,"max_turns":TURNS[data.game],"status":status,"remaining_ms":maxi(0,data.deadline-now) if status=="playing" else 0}
	match data.game:
		"stars": result.target=data.target if status=="playing" else -1
		"memory":
			result.cards=[]
			for i in range(12): result.cards.append(data.cards[i] if i in data.open or i in data.matched else -1)
			result.open=data.open.duplicate()
			result.matched=data.matched.duplicate()
		"runes": result.board=data.board.duplicate()
	return result

func play(choice:int,now:int)->String:
	if data.is_empty() or data.status!="playing" or now>=data.deadline: return "expired"
	if now-data.turn_at<180: return "too_fast"
	var size:int=9 if data.game=="stars" else 12 if data.game=="memory" else 25
	if choice<0 or choice>=size: return "invalid_move"
	match data.game:
		"stars":
			if choice==data.target and now-data.turn_at<=5000: data.score+=2
			data.target=(data.target+1+draw_int(8))%9
		"memory":
			if choice in data.matched or (data.open.size()==1 and choice in data.open): return "invalid_move"
			if data.open.size()==2: data.open=[]
			data.open.append(choice)
			if data.open.size()==2 and data.cards[data.open[0]]==data.cards[data.open[1]]:
				data.matched.append_array(data.open)
				data.open=[]
				data.score+=5 if data.matched.size()==12 else 3
		"runes":
			var cells:=group(data.board,choice)
			if cells.size()>=3:
				data.score+=mini(5,cells.size()-2)
				for i in cells: data.board[i]=-1
				for column in range(5):
					var values:Array=[]
					for row in range(4,-1,-1):
						var value:int=data.board[row*5+column]
						if value>=0: values.append(value)
					for row in range(4,-1,-1):
						data.board[row*5+column]=values.pop_front() if not values.is_empty() else draw_int(5)
				make_playable(data.board)
	data.score=mini(20,data.score)
	data.step+=1
	data.turn_at=now
	if data.score>=20 or data.step>=TURNS[data.game]: data.status="finished"
	return "ok"
