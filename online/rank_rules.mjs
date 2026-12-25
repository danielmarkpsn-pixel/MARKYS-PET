// Competitive variants of three original arcade stations. The server owns the
// private board, every target, the clock and the score. No client score input.
export const GAMES=Object.freeze(["stars","memory","runes"]);
export const SEASON="pilot-01";
export const MAX_SCORE=20;
export const MAX_TURNS=Object.freeze({stars:10,memory:24,runes:10});
const TTL=Object.freeze({stars:90000,memory:150000,runes:180000});
export const MIN_INTERVAL=180;
export const STAR_WINDOW=5000;
export const START_COOLDOWN=8000;
export function randomInt(max){
  const limit=Math.floor(4294967296/max)*max;
  let x;
  do{x=crypto.getRandomValues(new Uint32Array(1))[0];}while(x>=limit);
  return x%max;
}
export function neighbors(i,n){
  const result=[];
  if(i%n>0)result.push(i-1);if(i%n<n-1)result.push(i+1);
  if(i>=n)result.push(i-n);if(i<n*(n-1))result.push(i+n);
  return result;
}
export function group(board,i){
  if(i<0||i>=board.length)return [];
  const seen=[i];
  for(let j=0;j<seen.length;j++)for(const k of neighbors(seen[j],5))
    if(board[k]===board[i]&&!seen.includes(k))seen.push(k);
  return seen;
}
function makePlayable(board,rng){
  if(board.some((_,i)=>group(board,i).length>=3))return board;
  const a=rng(4)*5+rng(4),v=rng(5);board[a]=board[a+1]=board[a+5]=v;return board;
}
function nextTarget(old,rng){return old<0?rng(9):(old+1+rng(8))%9;}
function shuffle(a,rng){for(let i=a.length-1;i>0;i--){const j=rng(i+1);[a[i],a[j]]=[a[j],a[i]];}return a;}
export function createMatch(game,now,rng=randomInt){
  if(!GAMES.includes(game)||!Number.isSafeInteger(now)||now<0)throw Error("invalid game");
  const state={game,score:0,step:0,status:"playing",created_at:now,expires_at:now+TTL[game],turn_at:now,last_choice:-1};
  if(game==="stars")state.target=nextTarget(-1,rng);
  if(game==="memory"){state.cards=shuffle([...Array(6).keys(),...Array(6).keys()],rng);state.matched=[];state.open=[];}
  if(game==="runes")state.board=makePlayable(Array.from({length:25},()=>rng(5)),rng);
  return state;
}
export function advanceMatch(previous,choice,now,rng=randomInt){
  if(previous.status!=="playing"||now>=previous.expires_at)return {error:"expired"};
  if(now-previous.turn_at<MIN_INTERVAL)return {error:"too_fast"};
  if(!Number.isInteger(choice)||choice<0||choice>=(previous.game==="stars"?9:previous.game==="memory"?12:25))return {error:"invalid_move"};
  const s=structuredClone(previous);
  if(s.game==="stars"){
    if(choice===s.target&&now-s.turn_at<=STAR_WINDOW)s.score+=2;
    s.target=nextTarget(s.target,rng);
  }else if(s.game==="memory"){
    if(s.matched.includes(choice)||(s.open.length===1&&s.open.includes(choice)))return {error:"invalid_move"};
    // A mismatched pair remains displayed until the next valid selection.
    if(s.open.length===2)s.open=[];
    s.open.push(choice);
    if(s.open.length===2&&s.cards[s.open[0]]===s.cards[s.open[1]]){
      s.matched.push(...s.open);s.open=[];
      s.score+=s.matched.length===12?5:3;
    }
  }else if(s.game==="runes"){
    const cells=group(s.board,choice);
    if(cells.length>=3){
      s.score+=Math.min(5,cells.length-2);
      for(const i of cells)s.board[i]=-1;
      // Gravity fills each column from bottom to top; refills belong to server.
      for(let c=0;c<5;c++){
        const values=[];for(let row=4;row>=0;row--){const v=s.board[row*5+c];if(v>=0)values.push(v);}
        for(let row=4;row>=0;row--)s.board[row*5+c]=values.length?values.shift():rng(5);
      }
      makePlayable(s.board,rng);
    }
  }else return {error:"invalid_move"};
  s.score=Math.min(MAX_SCORE,s.score);
  s.step++;s.turn_at=now;s.last_choice=choice;
  if(s.score>=MAX_SCORE||s.step>=MAX_TURNS[s.game])s.status="finished";
  return {state:s};
}
export function publicState(state,now){
  const status=state.status==="playing"&&now>=state.expires_at?"expired":state.status;
  const base={game:state.game,score:state.score,step:state.step,max_turns:MAX_TURNS[state.game],status,
    remaining_ms:status==="playing"?Math.max(0,state.expires_at-now):0};
  if(state.game==="stars")base.target=status==="playing"?state.target:-1;
  if(state.game==="memory"){
    // Only cards legitimately revealed in the current pair or matched are exposed.
    base.cards=Array.from({length:12},(_,i)=>state.open.includes(i)||state.matched.includes(i)?state.cards[i]:-1);
    base.matched=[...state.matched];base.open=[...state.open];
  }
  if(state.game==="runes")base.board=[...state.board];
  return base;
}
