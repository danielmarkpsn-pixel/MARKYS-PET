// Private garden pilot. No discovery, public player directory, free text,
// contact details, progress, audio, presence, or economy effects.
const METHODS=new Map([
 ["status","GET"],["state","GET"],["profile","POST"],["leave","POST"],
 ["invite","POST"],["revoke","POST"],["accept","POST"],["visit","POST"],
 ["gesture","POST"],["remove","POST"],["block","POST"],["unblock","POST"],
]);
const LIMIT=20, INVITE_TTL=900, INVITE_COOLDOWN=10, GESTURE_COOLDOWN=60;
const HEX32=/^[a-f0-9]{32}$/, TOKEN=/^Bearer ([a-f0-9]{64})$/, INVITE=/^ECF1-[a-f0-9]{32}$/;
const GESTURES=["wave","heart","sparkle"];
const ready=e=>e.SOCIAL_ENABLED==="true"&&e.ACCOUNTS_ENABLED==="true"&&e.MAINTENANCE_MODE!=="true"&&typeof e.ACCOUNTS_DB?.prepare==="function"&&typeof e.SOCIAL_RATE?.limit==="function";
const json=(v,status=200,extra={})=>new Response(JSON.stringify(v),{status,headers:{"Content-Type":"application/json; charset=utf-8","Cache-Control":"no-store","X-Content-Type-Options":"nosniff",...extra}});
const error=(e,s,h)=>json({error:e},s,h);
const envelope=v=>({service:"encantics",social_version:1,...v});
const hex=a=>Array.from(a,x=>x.toString(16).padStart(2,"0")).join("");
const random=n=>hex(crypto.getRandomValues(new Uint8Array(n)));
const digest=async v=>hex(new Uint8Array(await crypto.subtle.digest("SHA-256",new TextEncoder().encode(v))));
const now=()=>Math.floor(Date.now()/1000);
const exact=(v,keys)=>v!==null&&typeof v==="object"&&!Array.isArray(v)&&Object.keys(v).length===keys.length&&keys.every(k=>Object.hasOwn(v,k));
const integer=(v,min,max)=>Number.isInteger(v)&&v>=min&&v<=max;
const tag=v=>"Guardião-"+v;
const portrait=row=>({tag:tag(row.public_tag),species:row.species,room:row.room});
const card=row=>({friend_id:row.friend_id,...portrait(row),gesture:row.gesture??null});
const authenticated=(db,hash,t)=>db.prepare("SELECT public_id FROM accounts WHERE session_hash=? AND session_expires_at>?").bind(hash,t).first();
const auth="EXISTS(SELECT 1 FROM accounts WHERE public_id=? AND session_hash=? AND session_expires_at>?)";
const friendRead=`SELECT f.friend_id,p.public_tag,p.species,p.room,g.gesture
 FROM social_friends f JOIN social_profiles p ON p.account_id=CASE WHEN f.a=? THEN f.b ELSE f.a END
 LEFT JOIN social_gestures g ON g.friend_id=f.friend_id AND g.sender_id=p.account_id
 WHERE (f.a=? OR f.b=?)`;
async function readBody(request){
 if(request.headers.get("Content-Type")?.split(";")[0].trim().toLowerCase()!=="application/json")return null;
 const size=request.headers.get("Content-Length");
 if(size!==null&&(!/^\d+$/.test(size)||Number(size)>512))return null;
 const reader=request.body?.getReader();if(!reader)return null;
 const buf=new Uint8Array(512);let count=0;
 try{
  while(true){const {done,value}=await reader.read();if(done)break;
   if(count+value.byteLength>512){await reader.cancel();return null;}buf.set(value,count);count+=value.byteLength;}
  return JSON.parse(new TextDecoder("utf-8",{fatal:true}).decode(buf.subarray(0,count)));
 }catch{return null;}finally{reader.releaseLock();}
}
export async function social(request,env,url){
 const op=url.pathname.slice("/v1/social/".length);
 if(!METHODS.has(op))return error("not_found",404);
 if(request.method!==METHODS.get(op))return error("method_not_allowed",405,{Allow:METHODS.get(op)});
 if(url.search)return error("unexpected_query",400);
 if(op==="status")return json(envelope({available:ready(env),friend_limit:LIMIT}));
 if(!ready(env))return error("social_unavailable",503);
 try{
  if(!(await env.SOCIAL_RATE.limit({key:"social-global-v1"})).success)return error("rate_limited",429,{"Retry-After":"60"});
  const token=request.headers.get("Authorization")?.match(TOKEN)?.[1];
  if(!token)return error("invalid_session",401);
  const hash=await digest(token),db=env.ACCOUNTS_DB;
  const user=await authenticated(db,hash,now());
  if(!user)return error("invalid_session",401);
  const id=user.public_id;
  if(!(await env.SOCIAL_RATE.limit({key:"social-account-"+id})).success)return error("rate_limited",429,{"Retry-After":"60"});
  const args=()=>[id,hash,now()];
  const valid=async()=>!!(await authenticated(db,hash,now()));
  const reject=async(e,s)=>await valid()?error(e,s):error("invalid_session",401);
  const ack=()=>json(envelope({status:"ok"}));
  if(op==="state"){
   const profile=await db.prepare("SELECT public_tag,species,room FROM social_profiles WHERE account_id=? AND "+auth).bind(id,...args()).first();
   const friends=await db.prepare(friendRead+" AND "+auth+" ORDER BY p.public_tag LIMIT "+LIMIT).bind(id,id,id,...args()).all();
   const blocks=await db.prepare("SELECT block_id,target_tag FROM social_blocks WHERE owner_id=? AND "+auth+" ORDER BY target_tag LIMIT 500").bind(id,...args()).all();
   if(!await valid())return error("invalid_session",401);
   return json(envelope({profile:profile?portrait(profile):null,friends:profile?friends.results.map(card):[],blocks:blocks.results.map(b=>({block_id:b.block_id,tag:tag(b.target_tag)}))}));
  }
  const input=await readBody(request);
  if(!await valid())return error("invalid_session",401);
  if(op==="profile"){
   if(!exact(input,["species","room","share"])||input.share!==true||!integer(input.species,0,5)||!integer(input.room,0,3))return error("invalid_request",400);
   const row=await db.prepare(`INSERT INTO social_profiles(account_id,public_tag,species,room)
    SELECT public_id,?,?,? FROM accounts WHERE public_id=? AND session_hash=? AND session_expires_at>?
    ON CONFLICT(account_id) DO UPDATE SET species=excluded.species,room=excluded.room RETURNING public_tag,species,room`).bind(random(8),input.species,input.room,...args()).first();
   return row?json(envelope({profile:portrait(row)})):reject("profile_unavailable",409);
  }
  if(op==="leave"||op==="revoke"){
   if(!exact(input,["confirm"])||input.confirm!==true)return error("invalid_request",400);
   const sql=op==="leave"?"DELETE FROM social_profiles WHERE account_id=?":"DELETE FROM social_invites WHERE owner_id=?";
   await db.prepare(sql+" AND "+auth).bind(id,...args()).run();
   return await valid()?ack():error("invalid_session",401);
  }
  if(op==="invite"){
   if(!exact(input,["confirm"])||input.confirm!==true)return error("invalid_request",400);
   const code="ECF1-"+random(16),secret=await digest(code),t=now();
   const row=await db.prepare(`INSERT INTO social_invites(owner_id,invite_hash,created_at,expires_at)
    SELECT account_id,?,?,? FROM social_profiles WHERE account_id=? AND ${auth}
    ON CONFLICT(owner_id) DO UPDATE SET invite_hash=excluded.invite_hash,created_at=excluded.created_at,expires_at=excluded.expires_at
    WHERE social_invites.created_at<=? RETURNING expires_at`).bind(secret,t,t+INVITE_TTL,id,...args(),t-INVITE_COOLDOWN).first();
   return row?json(envelope({invite_code:code,expires_in:INVITE_TTL})):reject("invite_unavailable",409);
  }
  if(op==="accept"){
   if(!exact(input,["invite_code","confirm"])||input.confirm!==true||typeof input.invite_code!=="string"||!INVITE.test(input.invite_code))return error("invalid_request",400);
   const secret=await digest(input.invite_code);
   // Insert and consume in one SQLite statement. Both sides must still have opted-in
   // profiles; concurrent, expired, self, blocked and over-cap invites never connect.
   const row=await db.prepare(`INSERT INTO social_friends(friend_id,a,b,inviter_id)
    SELECT ?,min(i.owner_id,?),max(i.owner_id,?),i.owner_id FROM social_invites i
    JOIN social_profiles p ON p.account_id=?
    WHERE i.invite_hash=? AND i.expires_at>? AND i.owner_id<>? AND ${auth}
      AND NOT EXISTS(SELECT 1 FROM social_blocks x WHERE (x.owner_id=i.owner_id AND x.target_id=?) OR (x.owner_id=? AND x.target_id=i.owner_id))
      AND (SELECT count(*) FROM social_friends f WHERE f.a=i.owner_id OR f.b=i.owner_id)<?
      AND (SELECT count(*) FROM social_friends f WHERE f.a=? OR f.b=?)<?
    ON CONFLICT(a,b) DO NOTHING RETURNING friend_id`).bind(random(16),id,id,id,secret,now(),id,...args(),id,id,LIMIT,id,id,LIMIT).first();
   return row?json(envelope({friend_id:row.friend_id})):reject("invite_unavailable",409);
  }
  if(op==="unblock"){
   if(!exact(input,["block_id","confirm"])||typeof input.block_id!=="string"||!HEX32.test(input.block_id)||input.confirm!==true)return error("invalid_request",400);
   const row=await db.prepare("DELETE FROM social_blocks WHERE owner_id=? AND block_id=? AND "+auth+" RETURNING block_id").bind(id,input.block_id,...args()).first();
   return row?ack():reject("not_found",404);
  }
  const keys=op==="gesture"?["friend_id","gesture"]:op==="visit"?["friend_id"]:["friend_id","confirm"];
  if(!exact(input,keys)||typeof input.friend_id!=="string"||!HEX32.test(input.friend_id)||
    (op==="gesture"&&!GESTURES.includes(input.gesture))||
    (["remove","block"].includes(op)&&input.confirm!==true))return error("invalid_request",400);
  if(op==="visit"){
   const row=await db.prepare(friendRead+" AND f.friend_id=? AND "+auth).bind(id,id,id,input.friend_id,...args()).first();
   return row?json(envelope({friend:card(row)})):reject("not_found",404);
  }
  if(op==="gesture"){
   const t=now();
   const row=await db.prepare(`INSERT INTO social_gestures(friend_id,sender_id,gesture,sent_at)
    SELECT friend_id,?,?,? FROM social_friends WHERE friend_id=? AND (a=? OR b=?) AND ${auth}
    ON CONFLICT(friend_id,sender_id) DO UPDATE SET gesture=excluded.gesture,sent_at=excluded.sent_at
    WHERE social_gestures.sent_at<=? RETURNING friend_id`).bind(id,input.gesture,t,input.friend_id,id,id,...args(),t-GESTURE_COOLDOWN).first();
   // Same generic response for unauthorized friend ID and cooldown, no discovery.
   return row?ack():reject("gesture_unavailable",409);
  }
  if(op==="remove"){
   const row=await db.prepare("DELETE FROM social_friends WHERE friend_id=? AND (a=? OR b=?) AND "+auth+" RETURNING friend_id").bind(input.friend_id,id,id,...args()).first();
   return row?ack():reject("not_found",404);
  }
  if(op==="block"){
   const row=await db.prepare(`INSERT INTO social_blocks(block_id,owner_id,target_id,target_tag)
    SELECT ?,?,p.account_id,p.public_tag FROM social_friends f
    JOIN social_profiles p ON p.account_id=CASE WHEN f.a=? THEN f.b ELSE f.a END
    WHERE f.friend_id=? AND (f.a=? OR f.b=?) AND ${auth}
    ON CONFLICT(owner_id,target_id) DO NOTHING RETURNING block_id`).bind(random(16),id,id,input.friend_id,id,id,...args()).first();
   return row?ack():reject("not_found",404);
  }
  return error("not_found",404);
 }catch{return error("social_unavailable",503);}
}
