import test from "node:test";
import assert from "node:assert/strict";
import {DatabaseSync} from "node:sqlite";
import {readFileSync} from "node:fs";
import worker from "./worker.mjs";
import {puzzle,initial,advance,TTL,COOLDOWN} from "./coop_rules.mjs";
function setup(t,migrate=true){
 const db=new DatabaseSync(":memory:");db.exec("PRAGMA foreign_keys=ON");
 for(const file of ["accounts.sql","social.sql",...(migrate?["coop.sql"]:[])])db.exec(readFileSync(new URL(file,import.meta.url),"utf8"));
 const adapter={prepare(sql){return{bind(...args){return{async first(){return db.prepare(sql).get(...args)??null;},async all(){return{results:db.prepare(sql).all(...args)};},async run(){return db.prepare(sql).run(...args);}};}};}};
 const rate={async limit(){return{success:true};}};
 const env={ACCOUNTS_ENABLED:"true",ACCOUNTS_DB:adapter,ACCOUNTS_RATE:rate,SOCIAL_ENABLED:"true",SOCIAL_RATE:rate,COOP_ENABLED:"true",COOP_RATE:rate};
 const real=Date.now;let clock=real();Date.now=()=>clock;t.after(()=>{Date.now=real;db.close();});
 return {db,env,tick:s=>clock+=1000*s};
}
const request=(e,path,method="GET",body,token)=>worker.fetch(new Request("https://encantics.invalid/v1/"+path,{method,headers:{...(body===undefined?{}:{"Content-Type":"application/json"}),...(token?{Authorization:"Bearer "+token}:{})},...(body===undefined?{}:{body:JSON.stringify(body)})}),e);
const call=(e,a,path,data)=>request(e,path,data===undefined?"GET":"POST",data,a?.session_token);
async function ok(r){assert.equal(r.status,200,await r.clone().text());return r.json();}
async function account(e){
 const key="ECA1-"+Buffer.from(crypto.getRandomValues(new Uint8Array(32))).toString("hex");
 return {...await ok(await request(e,"account/register","POST",{recovery_code:key})),key};
}
async function login(e,a){return {...await ok(await request(e,"account/login","POST",{recovery_code:a.key})),key:a.key};}
async function link(e,a,b){
 for(const x of [a,b])await ok(await call(e,x,"social/profile",{species:2,room:3,share:true}));
 const code=(await ok(await call(e,a,"social/invite",{confirm:true}))).invite_code;
 return (await ok(await call(e,b,"social/accept",{invite_code:code,confirm:true}))).friend_id;
}
const start=(e,a,f,mode="expedition")=>call(e,a,"coop/start",{friend_id:f,mode,confirm:true});
const state=(e,a)=>call(e,a,"coop/state");
const accept=(e,a,m)=>call(e,a,"coop/accept",{match_id:m.match_id,confirm:true});
const move=(e,a,m,choice)=>call(e,a,"coop/act",{match_id:m.match_id,step:m.step,choice});
const cancel=(e,a,m)=>call(e,a,"coop/cancel",{match_id:m.match_id,confirm:true});
const event=e=>call(e,null,"coop/event");
const correct=p=>{
 const n=v=>p.board.filter(x=>x===v).length;
 return p.board.findIndex(x=>p.kind==="element"?x===p.element:p.kind==="solo"?n(x)===1:n(x)===3);
};
async function get(e,a,id){
 const result=await ok(await state(e,a));const m=result.matches.find(x=>x.match_id===id);assert(m);return m;
}
async function finish(e,a,b,m,shouldCorrect){
 const id=m.match_id;
 for(let i=0;i<8;i++){
  const actor=i%2===0?a:b,other=i%2===0?b:a;
  m=await get(e,actor,id);assert.equal(m.turn,"you");assert(m.puzzle);
  const wait=await get(e,other,id);assert.equal(wait.turn,"friend");assert.equal(wait.puzzle,null);
  const c=correct(m.puzzle);assert(c>=0);
  const choice=shouldCorrect(i)?c:m.puzzle.board.findIndex((_v,k)=>k!==c&&!(m.puzzle.kind==="triple"&&m.puzzle.board[k]===m.puzzle.board[c]));
  assert(choice>=0);m=(await ok(await move(e,actor,m,choice))).match;
  assert.equal(m.step,i+1);
 }
 return m;
}
test("all puzzle boards have intended solution, immutability and turn validation",()=>{
 for(let i=0;i<80;i++){
  const p=puzzle(i%8);assert.equal(p.board.length,9);assert(p.board.every(v=>v>=0&&v<6));
  const n=p.board.filter(x=>x===p.board[correct(p)]).length;
  assert.equal(n,p.kind==="triple"?3:1);
  assert.equal(p.element===null,p.kind!=="element");
 }
 const s=initial("expedition"),copy=structuredClone(s);
 assert.equal(advance(s,1,0).error,"invalid_move");assert.equal(advance(s,0,9).error,"invalid_move");
 const next=advance(s,0,correct(s.puzzle)).state;assert.equal(next.step,1);assert.deepEqual(next.scores,[1,0]);assert.deepEqual(s,copy);
});
test("dual gate, methods, privacy, strict consent and cross-friend isolation",async t=>{
 const {env,db}=setup(t),a=await account(env),b=await account(env),c=await account(env),f=await link(env,a,b);
 for(const e of [{...env,COOP_ENABLED:"false"},{...env,SOCIAL_ENABLED:"false"},{...env,COOP_RATE:undefined},{...env,SOCIAL_RATE:undefined},{...env,MAINTENANCE_MODE:"true"}]){
  assert.equal((await ok(await call(e,null,"coop/status"))).available,false);
  assert.equal((await start(e,a,f)).status,503);assert.equal((await event(e)).status,503);
 }
 assert.deepEqual((await ok(await call(env,null,"coop/status"))).modes,["expedition","duel"]);
 assert.equal((await state(env,null)).status,401);
 assert.equal((await request(env,"coop/state?friend_id="+f,"GET",undefined,a.session_token)).status,400);
 assert.equal((await request(env,"coop/event","POST",{})).status,405);
 assert.equal((await start({...env,COOP_RATE:{async limit(){return{success:false};}}},a,f)).status,429);
 assert.equal((await call(env,a,"coop/start",{friend_id:f,mode:"expedition",confirm:false})).status,400);
 assert.equal((await call(env,a,"coop/start",{friend_id:f,mode:"expedition",confirm:true,score:8})).status,400);
 assert.equal((await call(env,a,"coop/start",{friend_id:f,mode:"race",confirm:true})).status,400);
 assert.equal((await start(env,c,f)).status,409);
 assert.equal(db.prepare("SELECT count(*) n FROM coop_matches").get().n,0);
 const m=(await ok(await start(env,a,f))).match;
 assert.equal(m.status,"pending");assert.equal(m.puzzle,null);assert.equal(m.role,"host");
 assert.equal((await accept(env,a,m)).status,409);assert.equal((await accept(env,c,m)).status,404);
 assert.equal((await move(env,a,m,0)).status,409);assert.equal((await move(env,c,m,0)).status,404);
 assert.deepEqual((await ok(await state(env,c))).matches,[]);
 const accepted=(await ok(await accept(env,b,m))).match;
 assert.equal(accepted.status,"playing");assert.equal(accepted.turn,"friend");assert.equal(accepted.puzzle,null);
 assert.equal((await ok(await accept(env,b,m))).match.match_id,m.match_id);
 const host=await get(env,a,m.match_id);assert.equal(host.turn,"you");
 for(const secret of [a.account_id,b.account_id,a.session_token,b.session_token])assert(!JSON.stringify(host).includes(secret));
 assert.equal((await call(env,a,"coop/act",{match_id:m.match_id,step:0,choice:0,score:8})).status,400);
});
test("concurrent create/turn, exact retry, cooperative success and one anonymous contribution",async t=>{
 const {env,db}=setup(t),a=await account(env),b=await account(env),f=await link(env,a,b);
 const [x,y]=await Promise.all([start(env,a,f),start(env,a,f)]);
 const first=(await ok(x)).match,second=(await ok(y)).match;assert.equal(first.match_id,second.match_id);
 await ok(await accept(env,b,first));const m=await get(env,a,first.match_id);
 assert.equal((await move(env,b,m,0)).status,409);
 const good=correct(m.puzzle),wrong=m.puzzle.board.findIndex(v=>v!==m.puzzle.board[good]);
 const results=await Promise.all([move(env,a,m,good),move(env,a,m,wrong)]);
 assert.deepEqual(results.map(r=>r.status).sort(),[200,409]);
 const row=db.prepare("SELECT state_json FROM coop_matches").get(),last=JSON.parse(row.state_json).last_choice;
 const replay=(await ok(await move(env,a,m,last))).match;assert.equal(replay.step,1);assert.equal(replay.your_score,last===good?1:0);
 for(let i=1;i<8;i++){
  const actor=i%2===0?a:b;const turn=await get(env,actor,m.match_id);assert.equal(turn.step,i);
  await ok(await move(env,actor,turn,correct(turn.puzzle)));
 }
 const done=await get(env,a,m.match_id);assert.equal(done.outcome,"success");assert.equal(done.status,"finished");assert.equal(done.your_score+done.friend_score,last===good?8:7);
 const feed=await ok(await event(env));assert.deepEqual(feed.event,{id:"lanternas-do-reino",goal:100,completed:1});
 assert.equal((await ok(await start(env,b,f))).match.match_id,m.match_id);
 assert.equal((await ok(await event(env))).event.completed,1);
 assert.equal((await cancel(env,a,done)).status,409);
 await ok(await call(env,b,"social/block",{friend_id:f,confirm:true}));
 assert.equal((await ok(await state(env,a))).matches.length,0);
 assert.equal((await ok(await event(env))).event.completed,0);
 assert.equal(db.prepare("SELECT count(*) n FROM coop_matches").get().n,0);
});
test("friendly duel outcome is viewer-relative and never contributes to public event",async t=>{
 const {env,tick}=setup(t),a=await account(env),b=await account(env),f=await link(env,a,b);
 const m=(await ok(await start(env,a,f,"duel"))).match;await ok(await accept(env,b,m));
 await finish(env,a,b,m,i=>i%2===0);
 const host=await get(env,a,m.match_id),guest=await get(env,b,m.match_id);
 assert.equal(host.outcome,"win");assert.equal(host.your_score,4);assert.equal(guest.outcome,"loss");assert.equal(guest.your_score,0);
 assert.equal((await ok(await event(env))).event.completed,0);
 assert.equal((await start(env,a,f,"duel")).status,409);
 tick(COOLDOWN);const rematch=(await ok(await start(env,b,f,"duel"))).match;assert.notEqual(rematch.match_id,m.match_id);
 await ok(await accept(env,a,rematch));await finish(env,b,a,rematch,()=>true);
 assert.equal((await get(env,a,rematch.match_id)).outcome,"tie");
 assert.equal((await get(env,b,rematch.match_id)).outcome,"tie");
});
test("expiry, cancellation, failed expedition and session rotation never manufacture contribution",async t=>{
 const {env,tick,db}=setup(t);let a=await account(env),b=await account(env),f=await link(env,a,b);
 let m=(await ok(await start(env,a,f))).match;
 tick(TTL);a=await login(env,a);b=await login(env,b);
 assert.equal((await get(env,b,m.match_id)).status,"expired");assert.equal((await accept(env,b,m)).status,409);
 m=(await ok(await start(env,a,f))).match;await ok(await accept(env,b,m));await ok(await cancel(env,b,m));
 assert.equal((await get(env,a,m.match_id)).status,"cancelled");
 assert.equal((await cancel(env,a,m)).status,200);
 assert.equal((await start(env,a,f)).status,409);
 tick(COOLDOWN);m=(await ok(await start(env,a,f))).match;await ok(await accept(env,b,m));
 await finish(env,a,b,m,()=>false);
 assert.equal((await get(env,a,m.match_id)).outcome,"try_again");
 assert.equal((await ok(await event(env))).event.completed,0);
 const rotated=await login(env,a);
 assert.equal((await state(env,a)).status,401);
 assert.equal((await ok(await state(env,rotated))).matches.length,1);
 await ok(await request(env,"account/delete","POST",{recovery_code:a.key},rotated.session_token));
 assert.equal(db.prepare("SELECT count(*) n FROM coop_matches").get().n,0);
});
test("missing migration fails closed",async t=>{
 const {env}=setup(t,false),a=await account(env),b=await account(env),f=await link(env,a,b);
 assert.deepEqual(await (await start(env,a,f)).json(),{error:"coop_unavailable"});
 assert.equal((await event(env)).status,503);
});
