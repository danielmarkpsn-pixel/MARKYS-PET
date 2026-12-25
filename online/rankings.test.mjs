import test from "node:test";
import assert from "node:assert/strict";
import {DatabaseSync} from "node:sqlite";
import {readFileSync} from "node:fs";
import worker from "./worker.mjs";
import {createMatch,advanceMatch,publicState,group} from "./rank_rules.mjs";
function setup(t,migrate=true){
 const db=new DatabaseSync(":memory:");
 db.exec("PRAGMA foreign_keys=ON");
 db.exec(readFileSync(new URL("./accounts.sql",import.meta.url),"utf8"));
 if(migrate)db.exec(readFileSync(new URL("./rankings.sql",import.meta.url),"utf8"));
 const adaptor={prepare(sql){return {bind(...args){return {async first(){return db.prepare(sql).get(...args)??null;},async run(){return db.prepare(sql).run(...args);},async all(){return {results:db.prepare(sql).all(...args)};}};}};}};
 const limiter={async limit(){return {success:true};}};
 const env={ACCOUNTS_ENABLED:"true",ACCOUNTS_DB:adaptor,ACCOUNTS_RATE:limiter,RANKINGS_ENABLED:"true",RANKINGS_RATE:limiter};
 const real=Date.now;let now=real();Date.now=()=>now;
 t.after(()=>{Date.now=real;db.close();});
 return {db,env,tick:(ms=200)=>now+=ms};
}
const req=(env,path,method="GET",data,token)=>worker.fetch(new Request("https://encantics.invalid/v1/"+path,{method,headers:{...(data===undefined?{}:{"Content-Type":"application/json"}),...(token?{Authorization:"Bearer "+token}:{})},...(data===undefined?{}:{body:JSON.stringify(data)})}),env);
async function account(env){const key="ECA1-"+Buffer.from(crypto.getRandomValues(new Uint8Array(32))).toString("hex");const r=await req(env,"account/register","POST",{recovery_code:key});assert.equal(r.status,200);return {...await r.json(),key};}
async function ok(r){assert.equal(r.status,200,await r.clone().text());return r.json();}
const start=(e,a,g)=>req(e,"rank/start","POST",{game:g,publish:true},a.session_token);
const act=(e,a,m,choice)=>req(e,"rank/act","POST",{match_id:m.match_id,step:m.match.step,choice},a.session_token);
const board=(e,g)=>req(e,"rank/board?game="+g);
test("rank pilot remains gated; validates methods, consent, credentials and rate limits",async t=>{
 const {env,db}=setup(t),a=await account(env);
 for(const e of [{...env,RANKINGS_ENABLED:"false"},{...env,RANKINGS_RATE:undefined},{...env,MAINTENANCE_MODE:"true"}]){
  assert.equal((await ok(await req(e,"rank/status"))).available,false);assert.equal((await start(e,a,"stars")).status,503);
 }
 assert.equal((await req(env,"rank/status","POST",{})).status,405);
 assert.equal((await req(env,"rank/status?x=1")).status,400);
 assert.equal((await board(env,"unknown")).status,400);
 assert.equal((await req(env,"rank/start","POST",{game:"stars",publish:true})).status,401);
 for(const input of [{game:"stars",publish:false},{game:"other",publish:true},{game:"stars",publish:true,score:20}]){
  assert.equal((await req(env,"rank/start","POST",input,a.session_token)).status,400);
 }
 assert.equal((await start({...env,RANKINGS_RATE:{async limit(){return{success:false};}}},a,"stars")).status,429);
 assert.equal(db.prepare("SELECT count(*) AS n FROM rank_matches").get().n,0);
});
test("stars: server clock, idempotence, score injection, concurrent stale turns, best only and ties",async t=>{
 const {env,tick,db}=setup(t),a=await account(env),b=await account(env);
 let m=await ok(await start(env,a,"stars"));
 assert.equal(m.match.score,0);assert.equal(m.match.step,0);assert.equal(m.match.status,"playing");assert(!JSON.stringify(m).includes(a.account_id));assert(!("state_json" in m));
 assert.equal((await ok(await start(env,a,"stars"))).match_id,m.match_id);
 assert.equal((await start(env,a,"memory")).status,409);
 assert.equal((await act(env,a,m,m.match.target)).status,429);
 assert.equal((await req(env,"rank/act","POST",{match_id:m.match_id,step:0,choice:m.match.target,score:20},a.session_token)).status,400);
 assert.equal((await act(env,b,m,m.match.target)).status,404);
 tick(); const target=m.match.target;
 const parallel=await Promise.all([act(env,a,m,target),act(env,a,m,(target+1)%9)]);
 assert.deepEqual(parallel.map(x=>x.status).sort(),[200,409]);
 const saved=await ok(await req(env,"rank/match","GET",undefined,a.session_token));assert.equal(saved.match.step,1);
 const chosen=JSON.parse(db.prepare("SELECT state_json FROM rank_matches WHERE account_id=?").get(a.account_id).state_json).last_choice;
 const replay=await ok(await act(env,a,m,chosen));assert.equal(replay.match.step,1);assert.equal(replay.match.score,saved.match.score);
 m=saved;
 tick(5200);m=await ok(await act(env,a,m,m.match.target));assert.equal(m.match.score,saved.match.score);
 while(m.match.status==="playing"){tick();m=await ok(await act(env,a,m,m.match.target));}
 assert.equal(m.match.step,10);assert(m.match.score>=16&&m.match.score<=18);
 const first=m.match.score;
 let entries=(await ok(await board(env,"stars"))).entries;assert.equal(entries.length,1);assert.equal(entries[0].score,first);assert.match(entries[0].tag,/^Guardião-[0-9a-f]{16}$/);
 assert.deepEqual(Object.keys(entries[0]).sort(),["position","score","tag"]);
 tick(9000);m=await ok(await start(env,a,"stars"));
 while(m.match.status==="playing"){tick();m=await ok(await act(env,a,m,(m.match.target+1)%9));}
 assert.equal(m.match.score,0);assert.deepEqual((await ok(await board(env,"stars"))).entries,entries);
 let n=await ok(await start(env,b,"stars"));
 for(let i=0;i<10;i++){tick();n=await ok(await act(env,b,n,i<first/2?n.match.target:(n.match.target+1)%9));}
 entries=(await ok(await board(env,"stars"))).entries;
 assert.equal(entries.length,2);assert(entries.every(v=>v.position===1&&v.score===first));
 assert.equal((await req(env,"account/delete","POST",{recovery_code:a.key},a.session_token)).status,200);
 assert.equal((await ok(await board(env,"stars"))).entries.length,1);
 assert.equal(db.prepare("SELECT count(*) AS n FROM rank_best WHERE account_id=?").get(a.account_id).n,0);
});
test("memory hides deck, reveals only selected cards and publishes only completed match",async t=>{
 const {env,tick,db}=setup(t),a=await account(env);
 let m=await ok(await start(env,a,"memory"));
 assert.deepEqual(m.match.cards,Array(12).fill(-1));
 const deck=JSON.parse(db.prepare("SELECT state_json FROM rank_matches").get().state_json).cards;
 for(let value=0;value<6;value++){
  const pair=deck.flatMap((v,i)=>v===value?[i]:[]);
  tick();m=await ok(await act(env,a,m,pair[0]));
  assert.equal(m.match.cards[pair[0]],value);
  assert.equal(m.match.cards[pair[1]],-1);
  tick();m=await ok(await act(env,a,m,pair[1]));
  assert.equal(m.match.cards[pair[1]],value);
  assert.equal(m.match.matched.length,(value+1)*2);
  if(value<5)assert.equal((await ok(await board(env,"memory"))).entries.length,0);
 }
 assert.equal(m.match.score,20);assert.equal(m.match.status,"finished");
 assert.equal((await ok(await board(env,"memory"))).entries[0].score,20);
});
test("runes: actual orthogonal groups, server refill and bounded score",async t=>{
 const {env,tick}=setup(t),a=await account(env);
 let m=await ok(await start(env,a,"runes"));
 while(m.match.status==="playing"){
  const choice=m.match.board.findIndex((_,i)=>group(m.match.board,i).length>=3);
  assert(choice>=0);const expected=Math.min(20,m.match.score+Math.min(5,group(m.match.board,choice).length-2));
  tick();m=await ok(await act(env,a,m,choice));assert.equal(m.match.score,expected);assert(m.match.board.every(v=>Number.isInteger(v)&&v>=0&&v<5));
 }
 assert.equal((await ok(await board(env,"runes"))).entries[0].score,m.match.score);
});
test("expiry/cancel/session rotation/delete never publish unfinished games",async t=>{
 const {env,tick,db}=setup(t),a=await account(env);
 let m=await ok(await start(env,a,"stars"));tick();m=await ok(await act(env,a,m,m.match.target));
 const canceled=await ok(await req(env,"rank/cancel","POST",{match_id:m.match_id,step:m.match.step},a.session_token));
 assert.equal(canceled.match.status,"cancelled");assert.equal((await ok(await board(env,"stars"))).entries.length,0);
 tick(9000);m=await ok(await start(env,a,"stars"));tick(91000);
 assert.equal((await act(env,a,m,m.match.target)).status,409);
 assert.equal((await ok(await req(env,"rank/match","GET",undefined,a.session_token))).match.status,"expired");
 const login=await ok(await req(env,"account/login","POST",{recovery_code:a.key}));
 assert.equal((await act(env,a,m,0)).status,401);
 assert.equal((await ok(await req(env,"rank/match","GET",undefined,login.session_token))).match,null);
 assert.equal((await req(env,"account/delete","POST",{recovery_code:a.key},login.session_token)).status,200);
 assert.equal(db.prepare("SELECT count(*) AS n FROM rank_matches").get().n,0);assert.equal(db.prepare("SELECT count(*) AS n FROM rank_best").get().n,0);
});
test("missing rank migration fails closed",async t=>{const {env}=setup(t,false),a=await account(env);assert.equal((await start(env,a,"stars")).status,503);assert.equal((await board(env,"stars")).status,503);});
test("memory mismatch can be picked again; no hidden cards; invalid actions immutable",()=>{
 const s=createMatch("memory",0,()=>0);
 const first=0,second=s.cards.findIndex(v=>v!==s.cards[first]);
 const one=advanceMatch(s,first,200).state;
 assert.equal(advanceMatch(one,first,400).error,"invalid_move");
 const two=advanceMatch(one,second,400).state;assert.equal(two.open.length,2);
 const three=advanceMatch(two,first,600).state;assert.deepEqual(three.open,[first]);assert.equal(publicState(three,600).cards[second],-1);
 assert.deepEqual(s.open,[]);assert.equal(s.score,0);
});
