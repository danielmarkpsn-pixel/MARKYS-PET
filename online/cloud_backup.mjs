// Prototype backup transport, not an authoritative game economy.
import schema from "./cloud_schema.json" with { type: "json" };
const encoder = new TextEncoder();
const MAX_ARCHIVE = 65536;
const MAX_BODY = 2 * MAX_ARCHIVE + 1024;
const MAX_REVISION = 2147483647;
const validToken = /^[0-9a-f]{64}$/;
const fields = (value) => value !== null && typeof value === "object" && !Array.isArray(value);
const has = (obj,key) => Object.prototype.hasOwnProperty.call(obj,key);
const length = s => [...s].length;
export function validateRule(v,r) {
  switch(r[0]){
    case "null": return v === null;
    case "bool": return typeof v === "boolean";
    case "n": return typeof v === "number" && Number.isFinite(v) && v >= r[1] && v <= r[2] && (!r[3] || Number.isInteger(v));
    case "enum": return r[1].includes(v);
    case "s": {
      if(typeof v !== "string" || length(v)>r[1] || /[\u0000-\u001f\u007f-\u009f]/u.test(v)) return false;
      if(r[2]==="name") return length(v)>0 && !/^\s*$/u.test(v);
      if(r[2]==="date") return v==="" || /^\d{4}-\d{2}-\d{2}$/.test(v);
      if(r[2]==="id") return /^[a-z0-9][a-z0-9-]*$/.test(v);
      return true;
    }
    case "or": return r[1].some(rule=>validateRule(v,rule));
    case "arr": return Array.isArray(v) && v.length>=r[1] && v.length<=r[2] &&
      (!r[4] || new Set(v).size===v.length) && v.every(item=>validateRule(item,r[3]));
    case "map": return fields(v) && Object.keys(v).length<=r[1].length &&
      Object.keys(v).every(k=>r[1].includes(k) && validateRule(v[k],r[2]));
    case "obj": return fields(v) &&
      Object.keys(r[1]).every(k=>has(v,k) && validateRule(v[k],r[1][k])) &&
      Object.keys(v).every(k=>has(r[1],k) || (has(r[2],k) && validateRule(v[k],r[2][k])));
    default: return false;
  }
}
export function validateArchive(value) {
  if(!validateRule(value,schema) || (value.pet===null && value.egg===null)) return false;
  const p=value.pet, e=value.egg;
  if(!p) return e.legacy===false;
  const pending=Object.keys(p.pending_legacy).length>0, loss=Object.keys(p.pending_loss).length>0;
  if(pending && loss) return false;
  if(p.born){
    if(pending || loss || !has(p.collection,String(p.slot_id))) return false;
    const current=p.collection[String(p.slot_id)];
    if(has(p,"habits")!==has(current,"habits")) return false;
    for(const k of Object.keys(current)) if(JSON.stringify(p[k])!==JSON.stringify(current[k])) return false;
    if(p.needs[4]<=0) return false;
  } else if(!pending && !loss && !Object.keys(p.collection).length && !p.legacy.length) return false;
  if(pending && (has(p.collection,String(p.pending_legacy.slot)) || p.pending_legacy.species===p.pending_legacy.parent_species)) return false;
  if(!p.wardrobe.includes("none") || !p.wardrobe.includes(p.worn) ||
     !p.decor_owned.includes("classic") || !p.decor_owned.includes(p.room_decor)) return false;
  if(e && (e.legacy!==pending || (pending && e.species!==p.pending_legacy.species) ||
      (p.born && Object.values(p.collection).some(d=>d.species===e.species)))) return false;
  return true;
}
const json=(data,status=200,extra={})=>new Response(JSON.stringify(data),{status,headers:{
  "Content-Type":"application/json; charset=utf-8","Cache-Control":"no-store","X-Content-Type-Options":"nosniff",...extra}});
const error=(name,status,extra)=>json({error:name},status,extra);
const digest=async s=>Array.from(new Uint8Array(await crypto.subtle.digest("SHA-256",encoder.encode(s))),n=>n.toString(16).padStart(2,"0")).join("");
async function readBody(request){
  if(request.headers.get("Content-Type")?.split(";")[0].trim().toLowerCase()!=="application/json") return null;
  const len=request.headers.get("Content-Length");
  if(len!==null && (!/^\d+$/.test(len)||Number(len)>MAX_BODY)) return null;
  const reader=request.body?.getReader();
  if(!reader)return null;
  const buffer=new Uint8Array(MAX_BODY); let size=0;
  try{
    while(true){const {done,value}=await reader.read();if(done)break;
      if(size+value.byteLength>MAX_BODY){await reader.cancel();return null;}
      buffer.set(value,size);size+=value.byteLength;
    }
    return JSON.parse(new TextDecoder("utf-8",{fatal:true,ignoreBOM:false}).decode(buffer.subarray(0,size)));
  }catch{return null;}finally{reader.releaseLock();}
}
const active=env=>env.CLOUD_SAVES_ENABLED==="true" && env.ACCOUNTS_ENABLED==="true" &&
  env.MAINTENANCE_MODE!=="true" && typeof env.ACCOUNTS_DB?.prepare==="function" && typeof env.ACCOUNTS_RATE?.limit==="function";
const envelope=(row)=>({service:"encantics",cloud_version:1,revision:row?.revision??0,updated_at:row?.updated_at??0,digest:row?.digest??null});
async function current(db,hash,now){
  return db.prepare("SELECT a.public_id, s.revision, s.archive_json, s.digest, s.updated_at FROM accounts a LEFT JOIN cloud_saves s ON s.account_id=a.public_id WHERE a.session_hash=? AND a.session_expires_at>?").bind(hash,now).first();
}
export async function cloudBackup(request,env,url){
  if(url.search) return error("unexpected_query",400);
  const status=url.pathname==="/v1/cloud/status";
  if(status && request.method!=="GET")return error("method_not_allowed",405,{Allow:"GET"});
  if(!status && !["GET","PUT"].includes(request.method))return error("method_not_allowed",405,{Allow:"GET, PUT"});
  if(status)return json({service:"encantics",cloud_version:1,available:active(env)});
  if(!active(env))return error("cloud_unavailable",503);
  try{
    const limit=await env.ACCOUNTS_RATE.limit({key:"cloud-v1"});
    if(!limit.success)return error("rate_limited",429,{"Retry-After":"60"});
    const token=(request.headers.get("Authorization")||"").match(/^Bearer ([0-9a-f]{64})$/)?.[1];
    if(!token || !validToken.test(token))return error("invalid_session",401);
    const hash=await digest(token),db=env.ACCOUNTS_DB;
    // Recheck authorization inside every write statement too, so rotation/deletion
    // during the read cannot allow a stale session to write another profile.
    let now=Math.floor(Date.now()/1000);
    let row=await current(db,hash,now);
    if(!row)return error("invalid_session",401);
    if(request.method==="GET") return json({...envelope(row),archive_json:row.archive_json??null});
    const input=await readBody(request);
    if(!fields(input)||Object.keys(input).length!==2||!has(input,"expected_revision")||!has(input,"archive_json") ||
        !Number.isInteger(input.expected_revision)||input.expected_revision<0||input.expected_revision>=MAX_REVISION||
        typeof input.archive_json!=="string"||encoder.encode(input.archive_json).byteLength>MAX_ARCHIVE)
      return error("invalid_archive",400);
    let parsed;
    try{parsed=JSON.parse(input.archive_json);}catch{return error("invalid_archive",400);}
    if(!validateArchive(parsed))return error("invalid_archive",400);
    // Canonicalize parsed/validated data: never retain redundant or hidden duplicate JSON fields.
    const normalized=JSON.stringify(parsed);
    if(encoder.encode(normalized).byteLength>MAX_ARCHIVE)return error("invalid_archive",400);
    const key=await digest(normalized),requestDigest=await digest(input.archive_json),rev=input.expected_revision;
    const ack=r=>json({...envelope(r),request_digest:requestDigest});
    now=Math.floor(Date.now()/1000);
    // Retry of the same exact archive is harmless even if the prior response was lost.
    row=await current(db,hash,now);
    if(!row)return error("invalid_session",401);
    if(row.digest===key)return ack(row);
    let result;
    if(rev===0){
      result=await db.prepare("INSERT INTO cloud_saves (account_id,revision,archive_json,digest,updated_at) SELECT public_id,1,?,?,? FROM accounts WHERE session_hash=? AND session_expires_at>? ON CONFLICT(account_id) DO NOTHING RETURNING revision,digest,updated_at").bind(normalized,key,now,hash,now).first();
    }else{
      result=await db.prepare("UPDATE cloud_saves SET revision=revision+1,archive_json=?,digest=?,updated_at=? WHERE revision=? AND account_id=(SELECT public_id FROM accounts WHERE session_hash=? AND session_expires_at>?) RETURNING revision,digest,updated_at").bind(normalized,key,now,rev,hash,now).first();
    }
    if(result)return ack(result);
    row=await current(db,hash,Math.floor(Date.now()/1000));
    if(!row)return error("invalid_session",401);
    if(row.digest===key)return ack(row);
    // Never last-write-wins. The caller must get the other copy and explicitly decide.
    return json({...envelope(row),error:"revision_conflict"},409);
  }catch{return error("cloud_unavailable",503);}
}
