// Local-only integration server: executes the real Worker with an in-memory
// SQLite-backed D1 adapter. No production accounts, data, or external host.
import {createServer} from "node:http";
import {DatabaseSync} from "node:sqlite";
import {readFileSync,writeFileSync} from "node:fs";
import worker from "./worker.mjs";
const output=process.argv[2];
if(!output) throw Error("Use a temporary port-file path.");
const db=new DatabaseSync(":memory:");
db.exec("PRAGMA foreign_keys=ON");
for(const f of ["accounts.sql","social.sql","coop.sql"])db.exec(readFileSync(new URL(f,import.meta.url),"utf8"));
const adapter={prepare(sql){return{bind(...args){return{
 async first(){return db.prepare(sql).get(...args)??null;},
 async all(){return {results:db.prepare(sql).all(...args)};},
 async run(){return db.prepare(sql).run(...args);}
};}};}};
const limiter={async limit(){return {success:true};}};
const env={ACCOUNTS_ENABLED:"true",SOCIAL_ENABLED:"true",COOP_ENABLED:"true",ACCOUNTS_DB:adapter,ACCOUNTS_RATE:limiter,SOCIAL_RATE:limiter,COOP_RATE:limiter};
const server=createServer(async(req,res)=>{
 try{
  const chunks=[];let size=0;
  for await(const chunk of req){size+=chunk.length;if(size>65536){res.writeHead(413);res.end();return;}chunks.push(chunk);}
  const body=Buffer.concat(chunks);
  const request=new Request("http://127.0.0.1"+req.url,{method:req.method,headers:req.headers,...(body.length?{body}:{} )});
  const result=await worker.fetch(request,env);
  res.writeHead(result.status,Object.fromEntries(result.headers));
  res.end(Buffer.from(await result.arrayBuffer()));
 }catch {res.writeHead(500,{"content-type":"application/json"});res.end('{"error":"test_server"}');}
});
server.listen(0,"127.0.0.1",()=>{let url="http://127.0.0.1:"+server.address().port;writeFileSync(output,url,{mode:0o600});console.log("Loopback test server ready");});
function stop(){server.close(()=>{db.close();process.exit(0);});}
process.on("SIGINT",stop);process.on("SIGTERM",stop);
