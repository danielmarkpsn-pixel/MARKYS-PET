import {MODES,SEASON,TURNS,TTL,COOLDOWN,EVENT_GOAL,initial,advance,publicView} from "./coop_rules.mjs";
const METHODS=new Map([["status","GET"],["event","GET"],["state","GET"],["start","POST"],["accept","POST"],["act","POST"],["cancel","POST"]]);
const HEX32=/^[0-9a-f]{32}$/,TOKEN=/^Bearer ([0-9a-f]{64})$/;
const ready=e=>e.COOP_ENABLED==="true"&&e.SOCIAL_ENABLED==="true"&&e.ACCOUNTS_ENABLED==="true"&&e.MAINTENANCE_MODE!=="true"&&typeof e.ACCOUNTS_DB?.prepare==="function"&&typeof e.SOCIAL_RATE?.limit==="function"&&typeof e.COOP_RATE?.limit==="function";
const json=(v,status=200,extra={})=>new Response(JSON.stringify(v),{status,headers:{"Content-Type":"application/json; charset=utf-8","Cache-Control":"no-store","X-Content-Type-Options":"nosniff",...extra}});
const err=(e,s,h)=>json({error:e},s,h);
const envelope=v=>({service:"encantics",coop_version:1,season:SEASON,...v});
const hex=a=>Array.from(a,v=>v.toString(16).padStart(2,"0")).join("");
const random=n=>hex(crypto.getRandomValues(new Uint8Array(n)));
const hash=async v=>hex(new Uint8Array(await crypto.subtle.digest("SHA-256",new TextEncoder().encode(v))));
const now=()=>Math.floor(Date.now()/1000);
const exact=(v,k)=>v&&typeof v==="object"&&!Array.isArray(v)&&Object.keys(v).length===k.length&&k.every(x=>Object.hasOwn(v,x));
const idOk=x=>typeof x==="string"&&HEX32.test(x);
const integer=(v,lo,hi)=>Number.isInteger(v)&&v>=lo&&v<=hi;
const auth="EXISTS(SELECT 1 FROM accounts WHERE public_id=? AND session_hash=? AND session_expires_at>?)";
const read=`SELECT m.* FROM coop_matches m JOIN social_friends f ON f.friend_id=m.friend_id WHERE (f.a=? OR f.b=?) AND m.season=? AND ${auth}`;
const connected=`EXISTS(SELECT 1 FROM social_friends f WHERE f.friend_id=coop_matches.friend_id AND (f.a=? OR f.b=?))`;
const session=(db,h,t)=>db.prepare("SELECT public_id FROM accounts WHERE session_hash=? AND session_expires_at>?").bind(h,t).first();
async function body(request){
 if(request.headers.get("Content-Type")?.split(";")[0].trim().toLowerCase()!=="application/json")return null;
 const n=request.headers.get("Content-Length");if(n!==null&&(!/^\d+$/.test(n)||Number(n)>512))return null;
 const r=request.body?.getReader();if(!r)return null;
 const buf=new Uint8Array(512);let size=0;
 try{while(true){const {done,value}=await r.read();if(done)break;if(size+value.byteLength>512){await r.cancel();return null;}buf.set(value,size);size+=value.byteLength;}
 return JSON.parse(new TextDecoder("utf-8",{fatal:true}).decode(buf.subarray(0,size)));
 }catch{return null;}finally{r.releaseLock();}
}
export async function coop(request,env,url){
 const op=url.pathname.slice("/v1/coop/".length);
 if(!METHODS.has(op))return err("not_found",404);
 if(request.method!==METHODS.get(op))return err("method_not_allowed",405,{Allow:METHODS.get(op)});
 if(url.search)return err("unexpected_query",400);
 if(op==="status")return json(envelope({available:ready(env),modes:MODES}));
 if(!ready(env))return err("coop_unavailable",503);
 try{
  if(!(await env.COOP_RATE.limit({key:"coop-global-v1"})).success)return err("rate_limited",429,{"Retry-After":"60"});
  const db=env.ACCOUNTS_DB;
  if(op==="event"){
   const row=await db.prepare("SELECT count(*) AS total FROM coop_matches WHERE season=? AND mode='expedition' AND status=2 AND score_total>=6").bind(SEASON).first();
   return json(envelope({event:{id:"lanternas-do-reino",goal:EVENT_GOAL,completed:row.total}}));
  }
  const token=request.headers.get("Authorization")?.match(TOKEN)?.[1];if(!token)return err("invalid_session",401);
  const h=await hash(token),account=await session(db,h,now());if(!account)return err("invalid_session",401);
  const id=account.public_id;
  if(!(await env.COOP_RATE.limit({key:"coop-account-"+id})).success)return err("rate_limited",429,{"Retry-After":"60"});
  const args=()=>[id,h,now()];
  const readArgs=()=>[id,id,SEASON,...args()];
  const valid=async()=>!!(await session(db,h,now()));
  const reject=async(e,s)=>await valid()?err(e,s):err("invalid_session",401);
  const view=row=>json(envelope({match:publicView(row,id,now())}));
  const get=match=>db.prepare(read+" AND m.match_id=?").bind(...readArgs(),match).first();
  if(op==="state"){
   const rows=await db.prepare(read+" ORDER BY m.friend_id,m.mode LIMIT 40").bind(...readArgs()).all();
   if(!await valid())return err("invalid_session",401);
   return json(envelope({matches:rows.results.map(r=>publicView(r,id,now()))}));
  }
  const input=await body(request);if(!await valid())return err("invalid_session",401);
  if(op==="start"){
   if(!exact(input,["friend_id","mode","confirm"])||!idOk(input.friend_id)||!MODES.includes(input.mode)||input.confirm!==true)return err("invalid_request",400);
   const old=()=>db.prepare(read+" AND m.friend_id=? AND m.mode=?").bind(...readArgs(),input.friend_id,input.mode).first();
   let current=await old(),t=now();
   if(current&&((current.status<=1&&current.expires_at>t)||(current.mode==="expedition"&&current.status===2&&current.score_total>=6)))return view(current);
   const s=initial(input.mode);
   // The current relationship, session and restart rule are checked again in the write.
   const row=await db.prepare(`INSERT INTO coop_matches(friend_id,mode,match_id,host_id,guest_id,season,state_json,status,step,score_total,expires_at,updated_at)
    SELECT f.friend_id,?,?,?,CASE WHEN f.a=? THEN f.b ELSE f.a END,?,?,0,0,0,?,?
    FROM social_friends f WHERE f.friend_id=? AND (f.a=? OR f.b=?) AND ${auth}
    ON CONFLICT(friend_id,mode) DO UPDATE SET match_id=excluded.match_id,host_id=excluded.host_id,guest_id=excluded.guest_id,
     season=excluded.season,state_json=excluded.state_json,status=0,step=0,score_total=0,expires_at=excluded.expires_at,updated_at=excluded.updated_at
    WHERE (coop_matches.status IN (2,3) OR coop_matches.expires_at<=?)
     AND NOT (coop_matches.mode='expedition' AND coop_matches.status=2 AND coop_matches.score_total>=6)
     AND coop_matches.updated_at<=? RETURNING *`).bind(input.mode,random(16),id,id,SEASON,JSON.stringify(s),t+TTL,t,input.friend_id,id,id,...args(),t,t-COOLDOWN).first();
   if(row)return view(row);
   current=await old();
   if(current&&((current.status<=1&&current.expires_at>now())||(current.mode==="expedition"&&current.status===2&&current.score_total>=6)))return view(current);
   return reject("challenge_unavailable",409);
  }
  const keys=op==="act"?["match_id","step","choice"]:["match_id","confirm"];
  if(!exact(input,keys)||!idOk(input.match_id)||(op==="act"?(!integer(input.step,0,TURNS-1)||!integer(input.choice,0,8)):input.confirm!==true))return err("invalid_request",400);
  let row=await get(input.match_id);
  if(!row)return reject("not_found",404);
  let t=now(),role=row.host_id===id?0:1,previous=JSON.parse(row.state_json);
  if(op==="accept"){
   if(role!==1)return err("challenge_unavailable",409);
   if(row.status===1&&row.expires_at>t)return view(row);
   if(row.status!==0||row.expires_at<=t)return err("challenge_unavailable",409);
   const result=await db.prepare(`UPDATE coop_matches SET status=1,expires_at=?,updated_at=? WHERE match_id=? AND guest_id=? AND status=0 AND expires_at>?
     AND ${connected} AND ${auth} RETURNING *`).bind(t+TTL,t,input.match_id,id,t,id,id,...args()).first();
   if(result)return view(result);
   row=await get(input.match_id);if(row&&row.status===1&&row.expires_at>now())return view(row);
   return reject("challenge_unavailable",409);
  }
  if(op==="cancel"){
   if(row.status===3)return view(row);
   if(row.status>1||row.expires_at<=t)return err("challenge_unavailable",409);
   const result=await db.prepare(`UPDATE coop_matches SET status=3,updated_at=? WHERE match_id=? AND status<=1 AND expires_at>?
     AND ${connected} AND ${auth} RETURNING *`).bind(t,input.match_id,t,id,id,...args()).first();
   if(result)return view(result);
   row=await get(input.match_id);if(row?.status===3)return view(row);
   return reject("challenge_unavailable",409);
  }
  // Exact previous step replay by the same participant is safe. No other
  // previous action, injected score, wrong turn, or expired move can advance.
  const retry=r=>r&&r.status!==3&&(r.status===2||r.expires_at>now())&&r.step===input.step+1&&input.step%2===role&&JSON.parse(r.state_json).last_choice===input.choice;
  if(retry(row))return view(row);
  if(row.status!==1||row.expires_at<=t||row.step!==input.step||row.step%2!==role)return err("turn_conflict",409);
  const next=advance(previous,role,input.choice);
  if(next.error)return err("invalid_move",400);
  t=now();
  const s=next.state,status=s.step===TURNS?2:1;
  const result=await db.prepare(`UPDATE coop_matches SET status=?,step=?,score_total=?,state_json=?,updated_at=?
    WHERE match_id=? AND status=1 AND step=? AND expires_at>? AND ${connected} AND ${auth} RETURNING *`)
    .bind(status,s.step,s.scores[0]+s.scores[1],JSON.stringify(s),t,input.match_id,input.step,t,id,id,...args()).first();
  if(result)return view(result);
  row=await get(input.match_id);if(retry(row))return view(row);
  return reject("turn_conflict",409);
 }catch{return err("coop_unavailable",503);}
}
