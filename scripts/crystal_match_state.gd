extends RefCounted
# Original six-element match-3 rules, deterministic with a seed for tests.
const N:=7
const TYPES:=6
const MAX_MOVES:=18
const GOAL:=60
var board:Array[int]=[]
var powers:Array[int]=[] # 0 normal, 1 row, 2 column, 3 nova
var drops:Array[int]=[]
var rng:=RandomNumberGenerator.new()
var goal:=GOAL
var move_limit:=MAX_MOVES
var moves:=MAX_MOVES
var cleared:=0
var points:=0
var combo:=0
var best_combo:=0
var phase:="idle"
var timer:=0.0
var duration:=0.0
var first:=-1
var second:=-1
var pending:Array[int]=[]
var special_at:=-1
var special_kind:=0
var notice:=""
var active:=true
var reshuffles:=0
var effects:Array[int]=[]
var invalid_swaps:=0

func start(seed_value:int,level:int=1)->void:
	rng.seed=seed_value
	goal=GOAL+(clampi(level,1,3)-1)*12
	move_limit=MAX_MOVES-(clampi(level,1,3)-1)
	moves=move_limit;cleared=0;points=0;combo=0;best_combo=0
	active=true;phase="idle";timer=0;notice="Troque dois cristais vizinhos."
	reshuffles=0;invalid_swaps=0
	make_playable()

func neighbor(a:int,b:int)->bool:
	return a>=0 and b>=0 and a<N*N and b<N*N and absi(a%N-b%N)+absi(a/N-b/N)==1

func flip(a:int,b:int)->void:
	var temp:=board[a];board[a]=board[b];board[b]=temp
	temp=powers[a];powers[a]=powers[b];powers[b]=temp

func runs()->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	for axis in range(2):
		for line in range(N):
			var begin:=0
			while begin<N:
				var pos:=line*N+begin if axis==0 else begin*N+line
				var value:=board[pos]
				var end:=begin+1
				while end<N and board[line*N+end if axis==0 else end*N+line]==value: end+=1
				if value>=0 and end-begin>=3:
					var group:Array[int]=[]
					for k in range(begin,end): group.append(line*N+k if axis==0 else k*N+line)
					out.append({"cells":group,"axis":axis})
				begin=end
	return out

func legal_pair()->Vector2i:
	for a in range(N*N):
		for b in [a+1,a+N]:
			if not neighbor(a,b) or board[a]==board[b]: continue
			flip(a,b)
			var found:=not runs().is_empty()
			flip(a,b)
			if found: return Vector2i(a,b)
	return Vector2i(-1,-1)

func make_playable()->void:
	board.resize(N*N);powers.resize(N*N);drops.resize(N*N)
	powers.fill(0);drops.fill(0)
	for attempt in range(80):
		board.fill(-1)
		for i in range(N*N):
			var choices:Array[int]=[]
			for gem in range(TYPES):
				if i%N>=2 and board[i-1]==gem and board[i-2]==gem: continue
				if i>=2*N and board[i-N]==gem and board[i-2*N]==gem: continue
				choices.append(gem)
			board[i]=choices[rng.randi_range(0,choices.size()-1)]
		if legal_pair().x>=0: return
	# Construct a guaranteed pattern if a random board repeatedly fails.
	for i in range(N*N): board[i]=(i%N+2*(i/N))%TYPES
	board[0]=0;board[1]=1;board[2]=0;board[N+1]=0

func set_phase(next:String,seconds:float)->void:
	phase=next;duration=seconds;timer=seconds

func progress()->float:
	return clampf(1.0-timer/maxf(.001,duration),0,1)

func request_swap(a:int,b:int)->bool:
	if not active or phase!="idle" or not neighbor(a,b): return false
	first=a;second=b
	combo=0
	notice=""
	set_phase("swap",.16)
	return true

func schedule_clear()->void:
	var groups:=runs()
	if groups.is_empty():
		finish_round()
		return
	combo+=1;best_combo=maxi(best_combo,combo)
	pending.clear();effects.clear();special_at=-1;special_kind=0
	var occurrences:Dictionary={}
	var longest:Array[int]=[]
	var axis:=0
	for group in groups:
		var cells:Array=group.cells
		if cells.size()>longest.size(): longest.assign(cells);axis=group.axis
		for i in cells:
			if not i in pending: pending.append(i)
			occurrences[i]=int(occurrences.get(i,0))+1
	# A crossing or five creates an original nova; four forms an elemental beam.
	for i in pending:
		if int(occurrences[i])>=2 and powers[i]==0:
			special_at=i;special_kind=3;break
	if special_at<0 and longest.size()>=4:
		for i in [second,first,longest[longest.size()/2]]:
			if i in longest and powers[i]==0:
				special_at=i;special_kind=3 if longest.size()>=5 else axis+1
				break
	# Expand existing magic in a bounded queue. A new special isn't fired in
	# its own creation; it stays in the board for the next matching move.
	var cursor:=0
	while cursor<pending.size():
		var i:int=pending[cursor];cursor+=1
		if powers[i]==0: continue
		effects.append(i)
		var kind:int=powers[i]
		for j in range(N*N):
			var same_row:=j/N==i/N
			var same_col:=j%N==i%N
			var near:=absi(j%N-i%N)<=1 and absi(j/N-i/N)<=1
			if (kind==1 and same_row or kind==2 and same_col or kind==3 and near) and not j in pending: pending.append(j)
	if special_at>=0: pending.erase(special_at)
	notice="Nova elemental!" if special_kind==3 else "Runa de poder!" if special_kind>0 else "Cascata ×%d!"%combo if combo>1 else "Cristais combinados!"
	set_phase("clear",.23)

func collapse()->void:
	for i in pending:
		board[i]=-1;powers[i]=0
	if special_at>=0: powers[special_at]=special_kind
	cleared+=pending.size();points=mini(20,floori(float(cleared)*20.0/goal))
	drops.fill(0)
	for x in range(N):
		var target:=N-1
		for y in range(N-1,-1,-1):
			var from:=y*N+x
			if board[from]<0: continue
			var to:=target*N+x
			board[to]=board[from];powers[to]=powers[from];drops[to]=target-y
			target-=1
		var new_count:=target+1
		for y in range(target,-1,-1):
			var to:=y*N+x
			board[to]=rng.randi_range(0,TYPES-1);powers[to]=0;drops[to]=new_count
	set_phase("fall",.31)

func finish_round()->void:
	if points>=20 or moves<=0:
		active=false;phase="end"
		notice="Tesouro despertado!" if points>=20 else "Fim das jogadas."
	elif legal_pair().x<0:
		reshuffles+=1;make_playable()
		notice="O santuário renovou os cristais!"
		set_phase("renew",.38)
	else:
		phase="idle";timer=0

func advance(delta:float)->void:
	if phase in ["idle","end"]: return
	timer-=maxf(0,delta)
	if timer>0: return
	match phase:
		"swap":
			flip(first,second)
			if runs().is_empty():
				invalid_swaps+=1;notice="Essa troca não forma uma combinação."
				set_phase("back",.16)
			else:
				moves-=1;schedule_clear()
		"back":
			flip(first,second);phase="idle"
		"clear": collapse()
		"fall":
			drops.fill(0)
			if combo>=12:
				reshuffles+=1;make_playable();finish_round()
			else: schedule_clear()
		"renew": phase="idle"
