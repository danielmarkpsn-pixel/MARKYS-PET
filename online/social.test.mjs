import test from "node:test";
import assert from "node:assert/strict";
import {DatabaseSync} from "node:sqlite";
import {readFileSync} from "node:fs";
import worker from "./worker.mjs";
function setup(t,migrate=true){
 const db=new DatabaseSync(":memory:");db.exec("PRAGMA foreign_keys=ON");db.exec(readFileSync(new URL("./accounts.sql",import.meta.url),"utf8"));
 if(migrate)db.exec(readFileSync(new URL("./social.sql",import.meta.url),"utf8"));
 const adapter={prepare(sql){return {bind(...args){return {async first(){return db.prepare(sql).get(...args)??null;},async all(){return{results:db.prepare(sql).all(...args)};},async run(){return db.prepare(sql).run(...args);}};}};}};
 const rate={async limit(){return {success:true};}};
 const env={ACCOUNTS_ENABLED:"true",ACCOUNTS_DB:adapter,ACCOUNTS_RATE:rate,SOCIAL_ENABLED:"true",SOCIAL_RATE:rate};
 const real=Date.now;let clock=real();Date.now=()=>clock;t.after(()=>{Date.now=real;db.close();});
 return {db,env,tick:s=>clock+=1000*s};
}
function req(env,path,method="GET",data,token,extra={}){
 return worker.fetch(new Request("https://encantics.invalid/v1/"+path,{method,headers:{...(data===undefined?{}:{"Content-Type":"application/json"}),...(token?{Authorization:"Bearer "+token}:{}),...extra},...(data===undefined?{}:{body:typeof data==="string"?data:JSON.stringify(data)})}),env);
}
async function ok(response){assert.equal(response.status,200,await response.clone().text());return response.json();}
async function account(env){
 const key="ECA1-"+Buffer.from(crypto.getRandomValues(new Uint8Array(32))).toString("hex");
 return {...await ok(await req(env,"account/register","POST",{recovery_code:key})),key};
}
const call=(e,a,op,data)=>req(e,"social/"+op,data===undefined?"GET":"POST",data,a?.session_token);
const profile=(e,a,species=0,room=0)=>call(e,a,"profile",{species,room,share:true});
const invite=(e,a)=>call(e,a,"invite",{confirm:true});
const accept=(e,a,code)=>call(e,a,"accept",{invite_code:code,confirm:true});
const state=(e,a)=>call(e,a,"state");
const visit=(e,a,id)=>call(e,a,"visit",{friend_id:id});
const gesture=(e,a,id,g)=>call(e,a,"gesture",{friend_id:id,gesture:g});
const confirm=(e,a,op,id)=>call(e,a,op,{friend_id:id,confirm:true});
const link=async(e,a,b)=>{
 const code=(await ok(await invite(e,a))).invite_code;
 return (await ok(await accept(e,b,code))).friend_id;
};
test("gate, authentication, consent and bounded strict inputs",async t=>{
 const {db,env}=setup(t),a=await account(env);
 for(const e of [{...env,SOCIAL_ENABLED:"false"},{...env,SOCIAL_RATE:undefined},{...env,ACCOUNTS_ENABLED:"false"},{...env,MAINTENANCE_MODE:"true"}]){
  assert.equal((await ok(await call(e,null,"status"))).available,false);
  assert.equal((await profile(e,a)).status,503);
 }
 assert.equal((await ok(await call(env,null,"status"))).friend_limit,20);
 assert.equal((await state(env,null)).status,401);
 assert.equal((await req(env,"social/state?account=other","GET",undefined,a.session_token)).status,400);
 assert.equal((await req(env,"social/profile","GET",undefined,a.session_token)).status,405);
 assert.equal((await req(env,"social/unknown")).status,404);
 assert.equal((await profile({...env,SOCIAL_RATE:{async limit(){return{success:false};}}},a)).status,429);
 for(const v of [{species:0,room:0,share:false},{species:6,room:0,share:true},{species:0,room:4,share:true},{species:"1",room:0,share:true},{species:0,room:0,share:true,name:"Jane"},{species:0,room:0,share:true,age:50}]){
  assert.equal((await call(env,a,"profile",v)).status,400);
 }
 assert.equal((await req(env,"social/profile","POST"," ".repeat(600),a.session_token)).status,400);
 assert.equal((await req(env,"social/profile","POST",{species:0,room:0,share:true},a.session_token,{"Content-Type":"text/plain"})).status,400);
 assert.equal((await invite(env,a)).status,409);
 assert.equal(db.prepare("SELECT count(*) n FROM social_profiles").get().n,0);
 assert.equal((await ok(await state(env,a))).profile,null);
});
test("single use invite, explicit consent, private visit, fixed gestures, no raw credentials",async t=>{
 const {env,db,tick}=setup(t),a=await account(env),b=await account(env),c=await account(env);
 const ap=(await ok(await profile(env,a,2,3))).profile,bp=(await ok(await profile(env,b,4,1))).profile;
 assert.match(ap.tag,/^Guardião-[a-f0-9]{16}$/);
 assert.deepEqual(Object.keys(ap).sort(),["room","species","tag"]);
 assert.equal((await call(env,a,"invite",{confirm:false})).status,400);
 const code=(await ok(await invite(env,a))).invite_code;
 assert.match(code,/^ECF1-[a-f0-9]{32}$/);
 assert(!JSON.stringify(db.prepare("SELECT * FROM social_invites").all()).includes(code));
 assert.equal((await accept(env,a,code)).status,409);
 assert.equal((await accept(env,c,code)).status,409);
 assert.equal((await call(env,b,"accept",{invite_code:code,confirm:false})).status,400);
 await profile(env,c);
 const result=await Promise.all([accept(env,b,code),accept(env,c,code)]);
 assert.deepEqual(result.map(x=>x.status).sort(),[200,409]);
 const winner=result[0].status===200?b:c, stranger=winner===b?c:b;
 const id=(await result.find(x=>x.status===200).json()).friend_id;
 assert.equal((await accept(env,stranger,code)).status,409);
 assert.equal(db.prepare("SELECT count(*) n FROM social_invites").get().n,0);
 const ast=await ok(await state(env,a));
 assert.equal(ast.friends.length,1);
 assert.equal(ast.friends[0].friend_id,id);
 assert.equal((await ok(await state(env,winner))).friends[0].tag,ap.tag);
 assert.deepEqual((await ok(await state(env,stranger))).friends,[]);
 assert.equal((await visit(env,stranger,id)).status,404);
 assert.equal((await gesture(env,stranger,id,"wave")).status,409);
 const v=await ok(await visit(env,winner,id));assert.deepEqual(v.friend,{friend_id:id,...ap,gesture:null});
 for(const secret of [a.account_id,a.key,a.session_token,winner.account_id,code])assert(!JSON.stringify(v).includes(secret));
 assert.equal((await gesture(env,winner,id,"hello world")).status,400);
 assert.equal((await call(env,winner,"gesture",{friend_id:id,gesture:"heart",text:"secret"})).status,400);
 await ok(await gesture(env,winner,id,"heart"));
 assert.equal((await ok(await visit(env,a,id))).friend.gesture,"heart");
 assert.equal((await gesture(env,winner,id,"sparkle")).status,409);
 tick(60);await ok(await gesture(env,winner,id,"sparkle"));
 assert.equal((await ok(await visit(env,a,id))).friend.gesture,"sparkle");
 assert.equal(db.prepare("SELECT count(*) n FROM social_gestures").get().n,1);
 await ok(await gesture(env,a,id,"wave"));
 assert.equal((await ok(await visit(env,winner,id))).friend.gesture,"wave");
 assert.equal((await ok(await profile(env,a,1,0))).profile.tag,ap.tag);
 assert.equal((await ok(await visit(env,winner,id))).friend.species,1);
 assert.equal((await call(env,stranger,"block",{friend_id:id,confirm:true})).status,404);
 assert.equal((await confirm(env,stranger,"remove",id)).status,404);
});
test("rotation, expiry and revoke invalidate invitations; already-friends cannot duplicate",async t=>{
 const {env,tick,db}=setup(t),a=await account(env),b=await account(env);
 await profile(env,a);await profile(env,b);
 const first=(await ok(await invite(env,a))).invite_code;
 assert.equal((await invite(env,a)).status,409);
 tick(10);const second=(await ok(await invite(env,a))).invite_code;assert.notEqual(first,second);
 assert.equal((await accept(env,b,first)).status,409);
 await ok(await call(env,a,"revoke",{confirm:true}));
 assert.equal((await accept(env,b,second)).status,409);
 const expired=(await ok(await invite(env,a))).invite_code;tick(900);
 assert.equal((await accept(env,b,expired)).status,409);
 const id=await link(env,a,b);
 const duplicate=(await ok(await invite(env,b))).invite_code;
 assert.equal((await accept(env,a,duplicate)).status,409);
 assert.equal(db.prepare("SELECT count(*) n FROM social_friends").get().n,1);
 await ok(await confirm(env,a,"remove",id));
 assert.equal((await visit(env,b,id)).status,404);
 assert.equal(db.prepare("SELECT count(*) n FROM social_friends").get().n,0);
 // Previously unused invite remains valid but cannot bypass a fresh decision to remove.
 // The removal must invalidate both participants' outstanding invitations.
 assert.equal((await accept(env,a,duplicate)).status,409);
});
test("block prevents either direction, survives opt-out; unblock never restores contact",async t=>{
 const {env,db,tick}=setup(t),a=await account(env),b=await account(env),c=await account(env);
 for(const x of [a,b,c])await profile(env,x);
 const id=await link(env,a,b);await ok(await gesture(env,b,id,"heart"));
 await ok(await confirm(env,a,"block",id));
 assert.equal(db.prepare("SELECT count(*) n FROM social_gestures").get().n,0);
 assert.equal((await visit(env,b,id)).status,404);
 const blocks=(await ok(await state(env,a))).blocks;assert.equal(blocks.length,1);
 assert.deepEqual(Object.keys(blocks[0]).sort(),["block_id","tag"]);
 assert.deepEqual((await ok(await state(env,b))).blocks,[]);
 const bi=(await ok(await invite(env,b))).invite_code;
 assert.equal((await accept(env,a,bi)).status,409);
 const ai=(await ok(await invite(env,a))).invite_code;
 assert.equal((await accept(env,b,ai)).status,409);
 await ok(await call(env,a,"leave",{confirm:true}));
 assert.equal((await ok(await state(env,a))).profile,null);
 assert.equal((await ok(await state(env,a))).blocks.length,1);
 await profile(env,a,5,2);
 assert.equal((await accept(env,a,bi)).status,409);
 assert.equal((await call(env,b,"unblock",{block_id:blocks[0].block_id,confirm:true})).status,404);
 await ok(await call(env,a,"unblock",{block_id:blocks[0].block_id,confirm:true}));
 assert.deepEqual((await ok(await state(env,a))).friends,[]);
 tick(10);const newId=await link(env,b,a);assert.notEqual(newId,id);
 await ok(await call(env,a,"leave",{confirm:true}));
 assert.equal((await visit(env,b,newId)).status,404);
 assert.equal((await ok(await state(env,b))).friends.length,0);
});
test("one-session enforcement and account deletion cascade",async t=>{
 const {env,db}=setup(t),a=await account(env),b=await account(env);
 await profile(env,a);await profile(env,b);
 const id=await link(env,a,b);await ok(await gesture(env,b,id,"wave"));
 const login=await ok(await req(env,"account/login","POST",{recovery_code:a.key}));
 assert.equal((await state(env,a)).status,401);
 assert.equal((await confirm(env,a,"block",id)).status,401);
 assert.equal((await ok(await state(env,login))).friends.length,1);
 await ok(await confirm(env,login,"block",id));
 const code=(await ok(await invite(env,login))).invite_code;
 await ok(await req(env,"account/delete","POST",{recovery_code:a.key},login.session_token));
 assert.equal((await accept(env,b,code)).status,409);
 for(const table of ["social_invites","social_friends","social_gestures","social_blocks"])assert.equal(db.prepare("SELECT count(*) n FROM "+table).get().n,0);
 assert.equal(db.prepare("SELECT count(*) n FROM social_profiles").get().n,1);
});
test("friend cap enforced on both sides and missing migration fails closed",async t=>{
 const {env,db}=setup(t),center=await account(env);await profile(env,center);
 for(let i=0;i<20;i++){const a=await account(env);await profile(env,a);await link(env,a,center);}
 assert.equal((await ok(await state(env,center))).friends.length,20);
 const extra=await account(env);await profile(env,extra);
 const ic=(await ok(await invite(env,extra))).invite_code;
 assert.equal((await accept(env,center,ic)).status,409);
 const cc=(await ok(await invite(env,center))).invite_code;
 assert.equal((await accept(env,extra,cc)).status,409);
 assert.equal(db.prepare("SELECT count(*) n FROM social_friends").get().n,20);
});
test("missing migration fails closed without SQL details",async t=>{
 const {env}=setup(t,false),a=await account(env);const r=await profile(env,a);assert.equal(r.status,503);assert.deepEqual(await r.json(),{error:"social_unavailable"});
});
