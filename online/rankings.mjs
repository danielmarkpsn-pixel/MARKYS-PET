import {GAMES,SEASON,START_COOLDOWN,createMatch,advanceMatch,publicState} from "./rank_rules.mjs";
const encoder=new TextEncoder();
const MAX_BODY=512;
const HEX32=/^[0-9a-f]{32}$/;
const tokenPattern=/^Bearer ([0-9a-f]{64})$/;
const methods=new Map([["status","GET"],["board","GET"],["match","GET"],["start","POST"],["act","POST"],["cancel","POST"]]);
const json=(data,status=200,extra={})=>new Response(JSON.stringify(data),{status,headers:{
  "Content-Type":"application/json; charset=utf-8","Cache-Control":"no-store","X-Content-Type-Options":"nosniff",...extra}});
const err=(error,status,extra)=>json({error},status,extra);
const envelope=value=>({service:"encantics",rank_version:1,season:SEASON,...value});
const ready=env=>env.RANKINGS_ENABLED==="true"&&env.ACCOUNTS_ENABLED==="true"&&env.MAINTENANCE_MODE!=="true"&&
  typeof env.ACCOUNTS_DB?.prepare==="function"&&typeof env.RANKINGS_RATE?.limit==="function";
const hex=arr=>Array.from(arr,b=>b.toString(16).padStart(2,"0")).join("");
const random=bytes=>hex(crypto.getRandomValues(new Uint8Array(bytes)));
const digest=async s=>hex(new Uint8Array(await crypto.subtle.digest("SHA-256",encoder.encode(s))));
const keys=(value,names)=>value!==null&&typeof value==="object"&&!Array.isArray(value)&&Object.keys(value).length===names.length&&names.every(k=>Object.hasOwn(value,k));
const session=(db,hash,now)=>db.prepare("SELECT public_id FROM accounts WHERE session_hash=? AND session_expires_at>?").bind(hash,Math.floor(now/1000)).first();
const getMatch=(db,id,hash,now)=>db.prepare("SELECT m.* FROM rank_matches m JOIN accounts a ON a.public_id=m.account_id WHERE m.account_id=? AND m.session_hash=? AND a.session_hash=? AND a.session_expires_at>? AND m.season=?").bind(id,hash,hash,Math.floor(now/1000),SEASON).first();
const view=(row,now)=>envelope({match_id:row.match_id,match:publicState(JSON.parse(row.state_json),now)});
async function body(request){
  if(request.headers.get("Content-Type")?.split(";")[0].trim().toLowerCase()!=="application/json")return null;
  const len=request.headers.get("Content-Length");
  if(len!==null&&(!/^\d+$/.test(len)||Number(len)>MAX_BODY))return null;
  const reader=request.body?.getReader();if(!reader)return null;
  const buffer=new Uint8Array(MAX_BODY);let size=0;
  try{
    while(true){const {done,value}=await reader.read();if(done)break;
      if(size+value.byteLength>MAX_BODY){await reader.cancel();return null;}buffer.set(value,size);size+=value.byteLength;}
    return JSON.parse(new TextDecoder("utf-8",{fatal:true,ignoreBOM:false}).decode(buffer.subarray(0,size)));
  }catch{return null;}finally{reader.releaseLock();}
}
export async function rankings(request,env,url){
  const route=url.pathname.slice("/v1/rank/".length);
  if(!methods.has(route))return err("not_found",404);
  if(request.method!==methods.get(route))return err("method_not_allowed",405,{Allow:methods.get(route)});
  if(route==="board"){
    if([...url.searchParams.keys()].length!==1||!GAMES.includes(url.searchParams.get("game")))return err("invalid_game",400);
  }else if(url.search)return err("unexpected_query",400);
  if(route==="status")return json(envelope({available:ready(env),games:GAMES}));
  if(!ready(env))return err("rankings_unavailable",503);
  try{
    const rate=await env.RANKINGS_RATE.limit({key:"rank-global-v1"});
    if(!rate.success)return err("rate_limited",429,{"Retry-After":"60"});
    const db=env.ACCOUNTS_DB;
    if(route==="board"){
      const game=url.searchParams.get("game");
      const result=await db.prepare("SELECT public_tag,score FROM rank_best WHERE season=? AND game=? ORDER BY score DESC,public_tag ASC LIMIT 20").bind(SEASON,game).all();
      let last=-1,place=0;
      return json(envelope({game,entries:result.results.map((row,index)=>{
        if(row.score!==last){place=index+1;last=row.score;}
        return {position:place,tag:"Guardião-"+row.public_tag,score:row.score};
      })}));
    }
    const token=request.headers.get("Authorization")?.match(tokenPattern)?.[1];
    if(!token)return err("invalid_session",401);
    const hash=await digest(token);
    let now=Date.now(),account=await session(db,hash,now);
    if(!account)return err("invalid_session",401);
    if(!(await env.RANKINGS_RATE.limit({key:"rank-account-"+account.public_id})).success)return err("rate_limited",429,{"Retry-After":"60"});
    const id=account.public_id;
    if(route==="match"){
      const row=await getMatch(db,id,hash,Date.now());
      if(!await session(db,hash,Date.now()))return err("invalid_session",401);
      return json(row?view(row,Date.now()):envelope({match_id:null,match:null}));
    }
    const input=await body(request);
    now=Date.now();
    if(!await session(db,hash,now))return err("invalid_session",401);
    if(route==="start"){
      if(!keys(input,["game","publish"])||!GAMES.includes(input.game)||input.publish!==true)return err("invalid_request",400);
      let old=await getMatch(db,id,hash,now);
      if(old&&old.status===0&&old.expires_at_ms>now){
        if(old.game!==input.game)return err("match_active",409);
        return json(view(old,now)); // idempotent start/resume, not another roll
      }
      if(old&&now-old.created_at_ms<START_COOLDOWN)return err("start_cooldown",429,{"Retry-After":"8"});
      const s=createMatch(input.game,now);
      const row=await db.prepare(`INSERT INTO rank_matches
        (account_id,match_id,session_hash,season,game,public_tag,state_json,step,score,status,created_at_ms,expires_at_ms,updated_at_ms)
        SELECT public_id,?,?,?,?,?,?,0,0,0,?,?,? FROM accounts WHERE public_id=? AND session_hash=? AND session_expires_at>?
        ON CONFLICT(account_id) DO UPDATE SET match_id=excluded.match_id,session_hash=excluded.session_hash,season=excluded.season,
        game=excluded.game,public_tag=excluded.public_tag,state_json=excluded.state_json,step=0,score=0,status=0,
        created_at_ms=excluded.created_at_ms,expires_at_ms=excluded.expires_at_ms,updated_at_ms=excluded.updated_at_ms
        WHERE (rank_matches.status<>0 OR rank_matches.expires_at_ms<=? OR rank_matches.session_hash<>excluded.session_hash)
        AND (rank_matches.created_at_ms<=? OR rank_matches.session_hash<>excluded.session_hash)
        RETURNING *`).bind(random(16),hash,SEASON,input.game,random(8),JSON.stringify(s),now,s.expires_at,now,id,hash,Math.floor(now/1000),now,now-START_COOLDOWN).first();
      if(row)return json(view(row,now));
      old=await getMatch(db,id,hash,Date.now());
      if(!await session(db,hash,Date.now()))return err("invalid_session",401);
      if(old&&old.status===0&&old.expires_at_ms>Date.now()&&old.game===input.game)return json(view(old,Date.now()));
      return err("match_active",409);
    }
    const required=route==="act"?["match_id","step","choice"]:["match_id","step"];
    if(!keys(input,required)||typeof input.match_id!=="string"||!HEX32.test(input.match_id)||
      !Number.isInteger(input.step)||input.step<0||input.step>24||
      (route==="act"&&(!Number.isInteger(input.choice)||input.choice<0||input.choice>24)))return err("invalid_request",400);
    let row=await getMatch(db,id,hash,now);
    if(!await session(db,hash,Date.now()))return err("invalid_session",401);
    if(!row||row.match_id!==input.match_id)return err("match_not_found",404);
    const previous=JSON.parse(row.state_json);
    if(route==="cancel"&&row.status===2)return json(view(row,now));
    // A lost response can be retried once with the exact prior choice.
    if(route==="act"&&input.step===row.step-1&&input.choice===previous.last_choice)return json(view(row,now));
    if(row.step!==input.step||row.status!==0)return err("turn_conflict",409);
    if(now>=row.expires_at_ms)return err("expired",409);
    let next;
    if(route==="act"){
      const result=advanceMatch(previous,input.choice,now);
      if(result.error)return err(result.error,result.error==="too_fast"?429:400);
      next=result.state;
    }else next={...previous,status:"cancelled",turn_at:now};
    const status=next.status==="finished"?1:next.status==="cancelled"?2:0;
    const writeNow=Date.now();
    if(writeNow>=row.expires_at_ms)return err("expired",409);
    // Authorization, match/step CAS and expiry rechecked in the write statement.
    const updated=await db.prepare(`UPDATE rank_matches SET state_json=?,step=?,score=?,status=?,updated_at_ms=?
      WHERE account_id=? AND session_hash=? AND match_id=? AND step=? AND status=0 AND expires_at_ms>?
      AND EXISTS(SELECT 1 FROM accounts WHERE public_id=? AND session_hash=? AND session_expires_at>?)
      RETURNING *`).bind(JSON.stringify(next),next.step,next.score,status,writeNow,id,hash,input.match_id,input.step,writeNow,id,hash,Math.floor(writeNow/1000)).first();
    if(updated)return json(view(updated,Date.now()));
    if(!await session(db,hash,Date.now()))return err("invalid_session",401);
    row=await getMatch(db,id,hash,Date.now());
    if(row&&row.match_id===input.match_id){
      const latest=JSON.parse(row.state_json);
      if(route==="act"&&row.step===input.step+1&&latest.last_choice===input.choice)return json(view(row,Date.now()));
      if(route==="cancel"&&row.status===2)return json(view(row,Date.now()));
    }
    return err("turn_conflict",409);
  }catch{return err("rankings_unavailable",503);}
}
