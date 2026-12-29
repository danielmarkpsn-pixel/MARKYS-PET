import test from "node:test";
import assert from "node:assert/strict";
import { DatabaseSync } from "node:sqlite";
import { readFileSync } from "node:fs";
import worker from "./worker.mjs";
import schema from "./cloud_schema.json" with {type:"json"};
import {validateArchive} from "./cloud_backup.mjs";
const fixtureJson=()=>JSON.parse(readFileSync(new URL("../tests/fixtures/cloud_v1.json",import.meta.url),"utf8"));
function setup(migrate=true){
  const sqlite=new DatabaseSync(":memory:");
  sqlite.exec("PRAGMA foreign_keys=ON;");
  sqlite.exec(readFileSync(new URL("./accounts.sql",import.meta.url),"utf8"));
  if(migrate)sqlite.exec(readFileSync(new URL("./cloud_saves.sql",import.meta.url),"utf8"));
  const db={prepare(sql){return {bind(...args){return {
    async first(){return sqlite.prepare(sql).get(...args)??null;},
    async run(){return sqlite.prepare(sql).run(...args);}
  };}};}};
  return {sqlite,env:{ACCOUNTS_ENABLED:"true",CLOUD_SAVES_ENABLED:"true",ACCOUNTS_DB:db,ACCOUNTS_RATE:{async limit(){return{success:true};}}}};
}
const request=(env,path,method="GET",body,token,extra={})=>worker.fetch(new Request("https://encantics.invalid/v1/"+path,{method,headers:{
  ...(body!==undefined?{"Content-Type":"application/json"}:{}),...(token?{Authorization:"Bearer "+token}:{}),...extra},
  ...(body!==undefined?{body:typeof body==="string"?body:JSON.stringify(body)}:{})}),env);
const register=async env=>{
  const key="ECA1-"+Buffer.from(crypto.getRandomValues(new Uint8Array(32))).toString("hex");
  const res=await request(env,"account/register","POST",{recovery_code:key});
  assert.equal(res.status,200);return {...await res.json(),key};
};
const get=(env,token)=>request(env,"cloud/backup","GET",undefined,token);
const put=(env,token,rev,archive=fixtureJson())=>request(env,"cloud/backup","PUT",{expected_revision:rev,archive_json:JSON.stringify(archive)},token);
const hash=async raw=>Buffer.from(await crypto.subtle.digest("SHA-256",new TextEncoder().encode(raw))).toString("hex");
test("same strict schema in server and Godot client",()=>{
  const source=readFileSync(new URL("../scripts/cloud_schema.gd",import.meta.url),"utf8");
  assert.deepEqual(JSON.parse(source.split("const RULE=")[1]),schema);
  assert.equal(validateArchive(fixtureJson()),true);
  assert.equal(validateArchive({format:1,pet:null,egg:{species:3,elapsed:123,legacy:false}}),true);
});
test("cloud is gated and existing account/public routes remain unchanged",async()=>{
  const {sqlite,env}=setup();
  const a=await register(env);
  for(const e of [{...env,CLOUD_SAVES_ENABLED:"false"},{...env,CLOUD_SAVES_ENABLED:undefined},
    {...env,ACCOUNTS_ENABLED:"false"},{...env,MAINTENANCE_MODE:"true"},{...env,ACCOUNTS_RATE:undefined}]){
    assert.equal((await (await request(e,"cloud/status")).json()).available,false);
    assert.equal((await get(e,a.session_token)).status,503);
    assert.equal((await put(e,a.session_token,0)).status,503);
  }
  assert.equal(sqlite.prepare("SELECT COUNT(*) AS n FROM cloud_saves").get().n,0);
  assert.equal((await (await request(env,"cloud/status")).json()).available,true);
  assert.equal((await request(env,"status")).status,200);
  assert.equal((await request(env,"world")).status,200);
  sqlite.close();
});
test("authenticated bounded backup, exact digest and other account isolation",async()=>{
  const {sqlite,env}=setup(),a=await register(env),b=await register(env);
  assert.equal((await get(env)).status,401);
  assert.equal((await put(env,"a".repeat(64),0)).status,401);
  assert.equal((await request(env,"cloud/backup?user=other","GET",undefined,a.session_token)).status,400);
  assert.equal((await request(env,"cloud/backup","POST",{},a.session_token)).status,405);
  const empty=await(await get(env,a.session_token)).json();assert.equal(empty.revision,0);assert.equal(empty.archive_json,null);
  const raw=JSON.stringify(fixtureJson(),null,2);
  const res=await request(env,"cloud/backup","PUT",{expected_revision:0,archive_json:raw},a.session_token);
  assert.equal(res.status,200);const ack=await res.json();assert.equal(ack.revision,1);assert.equal(ack.request_digest,await hash(raw));
  const download=await(await get(env,a.session_token)).json();
  assert.deepEqual(JSON.parse(download.archive_json),fixtureJson());assert.equal(download.digest,await hash(download.archive_json));
  assert.equal((await(await get(env,b.session_token)).json()).revision,0);
  assert.equal(sqlite.prepare("SELECT count(*) n FROM cloud_saves").get().n,1);
  const row=sqlite.prepare("SELECT * FROM cloud_saves").get();
  assert(!row.archive_json.includes(a.session_token));assert(!row.archive_json.includes(a.key));
  sqlite.close();
});
test("revision conflict and lost-response retry do not overwrite, concurrent writers only one wins",async()=>{
  const {sqlite,env}=setup(),a=await register(env);
  assert.equal((await(await put(env,a.session_token,0)).json()).revision,1);
  assert.equal((await(await put(env,a.session_token,0)).json()).revision,1);
  const one=fixtureJson(),two=fixtureJson();one.pet.coins=250;two.pet.coins=350;
  const results=await Promise.all([put(env,a.session_token,1,one),put(env,a.session_token,1,two)]);
  assert.deepEqual(results.map(x=>x.status).sort(),[200,409]);
  const latest=await(await get(env,a.session_token)).json();assert.equal(latest.revision,2);
  const old=await put(env,a.session_token,0);assert.equal(old.status,409);assert.equal((await old.json()).error,"revision_conflict");
  assert.equal((await(await get(env,a.session_token)).json()).digest,latest.digest);
  sqlite.close();
});
test("strict archive rejects arbitrary personal data, inconsistent saves, oversize and malformed bodies",async()=>{
  const {sqlite,env}=setup(),a=await register(env);
  const variants=[
    v=>v.voice="audio",v=>v.pet.email="x",v=>v.pet.collection["0"].token="secret",
    v=>v.pet.needs[0]=101,v=>v.pet.records.stars=21,v=>v.pet.xp=true,
    v=>v.egg.legacy=true,v=>v.egg.species=0,v=>v.pet.name="\n",
    v=>delete v.pet.coins,v=>v.pet.legacy=Array(1025).fill({}),v=>v.pet.collection["0"].xp=9
  ];
  for(const change of variants){const x=fixtureJson();change(x);assert.equal((await put(env,a.session_token,0,x)).status,400);}
  assert.equal((await put(env,a.session_token,-1)).status,400);
  assert.equal((await request(env,"cloud/backup","PUT",{expected_revision:0,archive_json:" ".repeat(65537)},a.session_token)).status,400);
  assert.equal((await request(env,"cloud/backup","PUT","x".repeat(134000),a.session_token)).status,400);
  assert.equal((await request(env,"cloud/backup","PUT",{expected_revision:0,archive_json:"{}"},a.session_token,{"Content-Type":"text/plain"})).status,400);
  assert.equal(sqlite.prepare("SELECT count(*) n FROM cloud_saves").get().n,0);
  // Duplicate JSON keys cannot smuggle discarded bytes into stored data.
  const source=JSON.stringify(fixtureJson()).replace('"format":1','"format":"discarded-secret-value","format":1');
  assert.equal((await request(env,"cloud/backup","PUT",{expected_revision:0,archive_json:source},a.session_token)).status,200);
  assert(!sqlite.prepare("SELECT archive_json FROM cloud_saves").get().archive_json.includes("discarded-secret-value"));
  sqlite.close();
});
test("session rotation, expiry, account deletion cascade and rate limiter",async()=>{
  const {sqlite,env}=setup(),a=await register(env),b=await register(env);
  await put(env,a.session_token,0);await put(env,b.session_token,0);
  const login=await(await request(env,"account/login","POST",{recovery_code:a.key})).json();
  assert.equal((await get(env,a.session_token)).status,401);
  assert.equal((await put(env,a.session_token,1)).status,401);
  assert.equal((await get(env,login.session_token)).status,200);
  assert.equal((await get({...env,ACCOUNTS_RATE:{async limit(){return{success:false};}}},login.session_token)).status,429);
  assert.equal((await request(env,"account/delete","POST",{recovery_code:a.key},login.session_token)).status,200);
  assert.equal(sqlite.prepare("SELECT count(*) n FROM cloud_saves").get().n,1);
  assert.equal((await get(env,login.session_token)).status,401);
  assert.equal((await(await get(env,b.session_token)).json()).revision,1);
  sqlite.prepare("UPDATE accounts SET session_expires_at=0 WHERE public_id=?").run(b.account_id);
  assert.equal((await get(env,b.session_token)).status,401);
  sqlite.close();
});
test("missing migration fails closed, with no SQL/error disclosure",async()=>{
  const {sqlite,env}=setup(false),a=await register(env);
  const r=await get(env,a.session_token);assert.equal(r.status,503);assert.deepEqual(await r.json(),{error:"cloud_unavailable"});
  sqlite.close();
});

test("optional individual habits stay bounded, private and consistent with the active resident",()=>{
  const archive=fixtureJson();
  const p=archive.pet, current=p.collection[String(p.slot_id)];
  assert.equal(validateArchive(archive),true);
  p.habits={food:{forest_fruit:6},contact:{cuddle:5},room:{"3":9},game:{dash:7}};
  current.habits=structuredClone(p.habits);
  assert.equal(validateArchive(archive),true);
  for(const bad of [{food:{unknown:5}},{room:{"6":1}},{game:{dash:33}},{contact:{cuddle:1.5}},{voice:"recording"}]){
    p.habits=bad; current.habits=structuredClone(bad);
    assert.equal(validateArchive(archive),false);
  }
  p.habits={food:{valley_fruit:5}}; current.habits={food:{valley_fruit:1}};
  assert.equal(validateArchive(archive),false);
  delete p.habits; current.habits={};
  assert.equal(validateArchive(archive),false);
  p.habits={}; delete current.habits;
  assert.equal(validateArchive(archive),false);
});
