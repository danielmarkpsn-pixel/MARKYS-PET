// Shared rune puzzles. Each of two players gets four alternating moves.
// The server generates the board and counts results; no score input.
export const MODES=Object.freeze(["expedition","duel"]);
export const SEASON="luzes-piloto";
export const TURNS=8;
export const TTL=86400;
export const COOLDOWN=300;
export const EVENT_GOAL=100;
export const KINDS=Object.freeze(["element","solo","triple"]);
export function randomInt(max){
 const limit=Math.floor(4294967296/max)*max;let n;
 do{n=crypto.getRandomValues(new Uint32Array(1))[0]}while(n>=limit);
 return n%max;
}
function shuffle(a,rng){
 for(let i=a.length-1;i>0;i--){let j=rng(i+1);[a[i],a[j]]=[a[j],a[i]];}
 return a;
}
export function puzzle(step,rng=randomInt){
 if(!Number.isInteger(step)||step<0||step>=TURNS)throw Error("invalid turn");
 const kind=KINDS[step%3],symbols=shuffle([0,1,2,3,4,5],rng);
 const target=symbols[0];let board=[];
 if(kind==="element"){
  board=[target];for(let i=1;i<9;i++)board.push(symbols[1+rng(5)]);
 }else if(kind==="solo"){
  board=[target,...symbols.slice(1,5).flatMap(v=>[v,v])];
 }else{
  board=[target,target,target,...symbols.slice(1,4).flatMap(v=>[v,v])];
 }
 return {kind,element:kind==="element"?target:null,board:shuffle(board,rng)};
}
export function initial(mode,rng=randomInt){
 if(!MODES.includes(mode))throw Error("invalid mode");
 return {mode,step:0,scores:[0,0],puzzle:puzzle(0,rng),last_choice:-1};
}
export function advance(previous,role,choice,rng=randomInt){
 if(previous.step>=TURNS||role!==previous.step%2||!Number.isInteger(choice)||choice<0||choice>=9)return {error:"invalid_move"};
 const s=structuredClone(previous),p=s.puzzle,value=p.board[choice];
 const frequency=p.board.filter(v=>v===value).length;
 const correct=p.kind==="element"?value===p.element:p.kind==="solo"?frequency===1:frequency===3;
 if(correct)s.scores[role]++;
 s.step++;s.last_choice=choice;
 s.puzzle=s.step===TURNS?null:puzzle(s.step,rng);
 return {state:s,correct};
}
export function publicView(row,viewer,now){
 const s=JSON.parse(row.state_json),role=row.host_id===viewer?0:1;
 const status=row.status===2?"finished":row.status===3?"cancelled":row.expires_at<=now?"expired":row.status===0?"pending":"playing";
 const finished=status==="finished";
 const outcome=finished?(s.mode==="expedition"?(s.scores[0]+s.scores[1]>=6?"success":"try_again"):
   s.scores[role]===s.scores[1-role]?"tie":s.scores[role]>s.scores[1-role]?"win":"loss"):null;
 return {friend_id:row.friend_id,match_id:row.match_id,mode:s.mode,status,role:role===0?"host":"guest",
  step:s.step,your_score:s.scores[role],friend_score:s.scores[1-role],
  turn:status==="playing"?(s.step%2===role?"you":"friend"):null,
  puzzle:status==="playing"&&s.step%2===role?s.puzzle:null,
  remaining_seconds:status==="pending"||status==="playing"?Math.max(0,row.expires_at-now):0,outcome};
}
