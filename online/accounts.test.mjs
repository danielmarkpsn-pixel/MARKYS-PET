import test from "node:test";
import assert from "node:assert/strict";
import { DatabaseSync } from "node:sqlite";
import { readFileSync } from "node:fs";
import worker from "./worker.mjs";

function fixture() {
  const sqlite = new DatabaseSync(":memory:");
  sqlite.exec(readFileSync(new URL("./accounts.sql", import.meta.url), "utf8"));
  // D1-shaped adapter using real SQLite, not a mock of SQL semantics.
  const db = { prepare(sql) { return { bind(...args) { return {
    async first() { return sqlite.prepare(sql).get(...args) ?? null; },
    async run() { return sqlite.prepare(sql).run(...args); },
  }; } }; } };
  const env = { ACCOUNTS_ENABLED:"true", ACCOUNTS_DB:db, ACCOUNTS_RATE:{ async limit({key}) {
    assert.equal(key,"pilot-v1"); return {success:true};
  }} };
  return {sqlite,env};
}
const code = () => "ECA1-" + Buffer.from(crypto.getRandomValues(new Uint8Array(32))).toString("hex");
const base = "https://encantics.invalid/v1/account/";
const get = (route,env,token) => worker.fetch(new Request(base+route,{headers:token?{Authorization:"Bearer "+token}:{}}),env);
const post = (route,env,body,token,headers={}) => worker.fetch(new Request(base+route,{method:"POST",
  headers:{"Content-Type":"application/json",...(token?{Authorization:"Bearer "+token}:{}),...headers},
  ...(body===undefined?{}:{body:typeof body==="string"?body:JSON.stringify(body)})}),env);
const register = async (env,key) => {
  const res=await post("register",env,{recovery_code:key});
  assert.equal(res.status,200);
  return res.json();
};

test("account pilot defaults closed without enablement, database or edge limiter",async()=>{
  const {env,sqlite}=fixture();
  for (const config of [{},{...env,ACCOUNTS_ENABLED:"false"},{...env,ACCOUNTS_DB:undefined},{...env,ACCOUNTS_RATE:undefined},{...env,MAINTENANCE_MODE:"true"}]){
    assert.deepEqual(await (await get("status",config)).json(),{service:"encantics",api_version:1,account_version:1,available:false});
    assert.equal((await post("register",config,{recovery_code:code()})).status,503);
  }
  assert.equal(sqlite.prepare("SELECT COUNT(*) AS n FROM accounts").get().n,0);
  assert.equal((await get("status",env)).status,200);
  assert.equal((await (await get("status",env)).json()).available,true);
  sqlite.close();
});
test("bounded JSON, no extra fields, correct methods and query refusal",async()=>{
  const {env,sqlite}=fixture();
  const key=code();
  assert.equal((await get("register",env)).status,405);
  assert.equal((await post("status",env)).status,405);
  assert.equal((await get("status?recovery_code=fake",env)).status,400);
  for(const body of [{recovery_code:"short"},{recovery_code:key,email:"no"},[],null,{"recovery_code":123}, "x".repeat(513)]){
    assert.equal((await post("register",env,body)).status,400);
  }
  assert.equal((await post("register",env,{recovery_code:key},undefined,{"Content-Type":"text/plain"})).status,400);
  assert.equal((await post("register",env,{recovery_code:key},undefined,{"Content-Length":"999"})).status,400);
  assert.equal(sqlite.prepare("SELECT COUNT(*) AS n FROM accounts").get().n,0);
  sqlite.close();
});
test("registration persists only digests, retry is idempotent, login rotates session",async()=>{
  const {env,sqlite}=fixture();
  const key=code();
  let a=await register(env,key);
  assert.match(a.account_id,/^[0-9a-f]{32}$/);
  assert.match(a.session_token,/^[0-9a-f]{64}$/);
  assert.equal(a.expires_in,1800);
  const row=sqlite.prepare("SELECT * FROM accounts").get();
  assert.deepEqual(Object.keys(row),["public_id","recovery_hash","session_hash","session_expires_at","created_at"]);
  assert.notEqual(row.recovery_hash,key);
  assert.notEqual(row.session_hash,a.session_token);
  assert.match(row.recovery_hash,/^[0-9a-f]{64}$/);
  assert.match(row.session_hash,/^[0-9a-f]{64}$/);
  const me=await get("me",env,a.session_token);
  assert.equal(me.status,200);
  assert.equal((await me.json()).account_id,a.account_id);
  const again=await register(env,key);
  assert.equal(again.account_id,a.account_id);
  assert.notEqual(again.session_token,a.session_token);
  assert.equal((await get("me",env,a.session_token)).status,401);
  const login=await post("login",env,{recovery_code:key});
  assert.equal(login.status,200);
  const logged=await login.json();
  assert.equal(logged.account_id,a.account_id);
  assert.equal((await get("me",env,again.session_token)).status,401);
  assert.equal((await get("me",env,logged.session_token)).status,200);
  assert.equal((await post("login",env,{recovery_code:code()})).status,401);
  assert.equal(sqlite.prepare("SELECT COUNT(*) AS n FROM accounts").get().n,1);
  sqlite.close();
});
test("logout, expiration and account deletion are server-side and scoped",async()=>{
  const {env,sqlite}=fixture();
  const k1=code(), k2=code();
  const a=await register(env,k1), b=await register(env,k2);
  assert.equal((await get("me",env)).status,401);
  assert.equal((await post("delete",env,{recovery_code:k2},a.session_token)).status,401);
  assert.equal((await get("me",env,b.session_token)).status,200);
  assert.equal((await post("logout",env,undefined,a.session_token)).status,200);
  assert.equal((await post("logout",env,undefined,a.session_token)).status,200);
  assert.equal((await get("me",env,a.session_token)).status,401);
  sqlite.prepare("UPDATE accounts SET session_expires_at=0 WHERE public_id=?").run(b.account_id);
  assert.equal((await get("me",env,b.session_token)).status,401);
  assert.equal((await post("delete",env,{recovery_code:k2},b.session_token)).status,401);
  const fresh=await (await post("login",env,{recovery_code:k2})).json();
  assert.equal((await post("delete",env,{recovery_code:k2},fresh.session_token)).status,200);
  assert.equal((await get("me",env,fresh.session_token)).status,401);
  assert.equal((await post("login",env,{recovery_code:k2})).status,401);
  assert.equal(sqlite.prepare("SELECT COUNT(*) AS n FROM accounts").get().n,1);
  sqlite.close();
});
test("edge limiter fails closed, database errors never leak, pilot cap constrains creation",async()=>{
  const {env,sqlite}=fixture();
  const blocked={...env,ACCOUNTS_RATE:{async limit(){return {success:false}}}};
  assert.equal((await post("register",blocked,{recovery_code:code()})).status,429);
  assert.equal(sqlite.prepare("SELECT COUNT(*) AS n FROM accounts").get().n,0);
  const broken={...env,ACCOUNTS_DB:{prepare(){throw Error("private internal error")}}};
  const unavailable=await post("register",broken,{recovery_code:code()});
  assert.equal(unavailable.status,503);
  assert.deepEqual(await unavailable.json(),{error:"accounts_unavailable"});
  const key=code(); const a=await register(env,key);
  const seed=sqlite.prepare("INSERT INTO accounts(public_id,recovery_hash,created_at) VALUES(?,?,0)");
  for(let i=0;i<499;i++) seed.run(i.toString(16).padStart(32,"0"),i.toString(16).padStart(64,"0"));
  assert.equal((await post("register",env,{recovery_code:code()})).status,409);
  assert.equal((await register(env,key)).account_id,a.account_id);
  assert.equal(sqlite.prepare("SELECT COUNT(*) AS n FROM accounts").get().n,500);
  sqlite.close();
});
