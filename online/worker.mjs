// Rede Encantada — public mural, optional identity and gated backup transport.
import { cloudBackup } from "./cloud_backup.mjs";
import { coop } from "./coop.mjs";
import { social } from "./social.mjs";
import { rankings } from "./rankings.mjs";
const json = (data, status = 200, extraHeaders = {}) =>
  new Response(JSON.stringify(data), {
    status,
    headers: {
      "Content-Type": "application/json; charset=utf-8",
      "Cache-Control": "no-store",
      "X-Content-Type-Options": "nosniff",
      ...extraHeaders,
    },
  });

const epoch = (date) => Math.floor(Date.parse(date + "T00:00:00Z") / 1000);
// UTC dates; ids are permanent and must never be reused for another event.
const NEWS = [
  { id: "rede-inauguracao", title: "O portal se abriu!", body: "A Rede Encantada chegou. Descubra celebrações e presentes sem deixar de cuidar do seu Felidraco.", published_at: epoch("2026-12-24") },
  { id: "desafio-anuncio", title: "Estrelas no horizonte", body: "Prepare seus minijogos: em janeiro, um novo desafio celebrará os talentos dos Felidracos.", published_at: epoch("2026-12-24") },
];
const EVENTS = [
  { id: "aurora-2026", title: "Festival da Aurora", body: "Celebre a abertura da Rede Encantada com um presente para o seu santuário.", starts_at: epoch("2026-12-24"), ends_at: epoch("2027-01-07"), reward: "welcome" },
  { id: "estrelas-2027", title: "Desafio das Estrelas", body: "Tenha um recorde de pelo menos 10 pontos em qualquer minijogo para receber o prêmio.", starts_at: epoch("2027-01-07"), ends_at: epoch("2027-01-22"), reward: "arcade10" },
];

export function worldAt(now, maintenance = false) {
  return {
    service: "encantics", api_version: 1, feed_version: 1,
    status: maintenance ? "maintenance" : "ok", server_time: now,
    news: maintenance ? [] : NEWS.filter(item => item.published_at <= now).slice(-2).reverse(),
    events: maintenance ? [] : EVENTS.filter(item => item.ends_at > now).slice(0, 2),
  };
}

// A recovery code is a 256-bit random credential, not a user-chosen password.
const CODE = /^ECA1-[0-9a-f]{64}$/;
const TOKEN = /^[0-9a-f]{64}$/;
const SESSION_SECONDS = 1800;
const ACCOUNT_LIMIT = 500;
const MAX_REQUEST = 512;
const paths = new Map([
  ["/v1/account/status", "GET"],
  ["/v1/account/register", "POST"],
  ["/v1/account/login", "POST"],
  ["/v1/account/me", "GET"],
  ["/v1/account/logout", "POST"],
  ["/v1/account/delete", "POST"],
]);
const ready = (env) => env.ACCOUNTS_ENABLED === "true" && env.MAINTENANCE_MODE !== "true" &&
  typeof env.ACCOUNTS_DB?.prepare === "function" && typeof env.ACCOUNTS_RATE?.limit === "function";
const err = (error, status, headers) => json({error}, status, headers);
const hex = (array) => Array.from(array, value => value.toString(16).padStart(2, "0")).join("");
const random = (bytes) => hex(crypto.getRandomValues(new Uint8Array(bytes)));
const digest = async (value) => hex(new Uint8Array(await crypto.subtle.digest("SHA-256", new TextEncoder().encode(value))));
const tokenFrom = (request) => {
  const header = request.headers.get("Authorization") || "";
  const token = header.startsWith("Bearer ") ? header.slice(7) : "";
  return TOKEN.test(token) ? token : null;
};

async function readCode(request) {
  if (request.headers.get("Content-Type")?.split(";")[0].trim().toLowerCase() !== "application/json") return null;
  const length = request.headers.get("Content-Length");
  if (length !== null && (!/^\d+$/.test(length) || Number(length) > MAX_REQUEST)) return null;
  const reader = request.body?.getReader();
  if (!reader) return null;
  const buffer = new Uint8Array(MAX_REQUEST);
  let size = 0;
  try {
    while (true) {
      const {done, value} = await reader.read();
      if (done) break;
      if (size + value.byteLength > MAX_REQUEST) { await reader.cancel(); return null; }
      buffer.set(value, size); size += value.byteLength;
    }
    const data = JSON.parse(new TextDecoder("utf-8", {fatal:true}).decode(buffer.subarray(0, size)));
    if (!data || typeof data !== "object" || Array.isArray(data) || Object.keys(data).length !== 1 ||
        typeof data.recovery_code !== "string" || !CODE.test(data.recovery_code)) return null;
    return data.recovery_code;
  } catch { return null; }
  finally { reader.releaseLock(); }
}

async function accounts(request, env, path) {
  const allowed = paths.get(path);
  if (request.method !== allowed) return err("method_not_allowed", 405, {Allow:allowed});
  if (path === "/v1/account/status") {
    return json({service:"encantics",api_version:1,account_version:1,available:ready(env)});
  }
  if (!ready(env)) return err("accounts_unavailable", 503);
  try {
    // A global per-location bucket, no IP storage and no raw credentials in limiter keys.
    const limit = await env.ACCOUNTS_RATE.limit({key:"pilot-v1"});
    if (!limit.success) return err("rate_limited", 429, {"Retry-After":"60"});
    const db = env.ACCOUNTS_DB;
    const now = Math.floor(Date.now()/1000);
    if (path === "/v1/account/register" || path === "/v1/account/login") {
      const code = await readCode(request);
      if (!code) return err("invalid_request", 400);
      const recovery = await digest(code);
      const session = random(32), sessionHash = await digest(session), expiry = now + SESSION_SECONDS;
      // One session per account. Retrying registration with the same key is safe.
      const renew = () => db.prepare("UPDATE accounts SET session_hash=?, session_expires_at=? WHERE recovery_hash=? RETURNING public_id")
        .bind(sessionHash, expiry, recovery).first();
      let row = await renew();
      if (!row && path.endsWith("/register")) {
        row = await db.prepare("INSERT INTO accounts (public_id,recovery_hash,session_hash,session_expires_at,created_at) SELECT ?,?,?,?,? WHERE (SELECT COUNT(*) FROM accounts) < ? ON CONFLICT(recovery_hash) DO NOTHING RETURNING public_id")
          .bind(random(16),recovery,sessionHash,expiry,now,ACCOUNT_LIMIT).first();
        if (!row) row = await renew();
        if (!row) return err("pilot_full", 409);
      }
      if (!row) return err("invalid_credentials", 401);
      return json({service:"encantics",account_version:1,account_id:row.public_id,session_token:session,expires_in:SESSION_SECONDS});
    }
    const token = tokenFrom(request);
    if (!token) return err("invalid_session", 401);
    const hash = await digest(token);
    if (path.endsWith("/me")) {
      const row = await db.prepare("SELECT public_id, session_expires_at FROM accounts WHERE session_hash=? AND session_expires_at>?").bind(hash,now).first();
      if (!row) return err("invalid_session",401);
      return json({service:"encantics",account_version:1,account_id:row.public_id,expires_in:row.session_expires_at-now});
    }
    if (path.endsWith("/logout")) {
      // Idempotent, including an expired or previously revoked token.
      await db.prepare("UPDATE accounts SET session_hash=NULL, session_expires_at=0 WHERE session_hash=?").bind(hash).run();
      return json({service:"encantics",account_version:1,status:"logged_out"});
    }
    if (path.endsWith("/delete")) {
      const code = await readCode(request);
      if (!code) return err("invalid_request",400);
      const recovery = await digest(code);
      const deleted = await db.prepare("DELETE FROM accounts WHERE session_hash=? AND session_expires_at>? AND recovery_hash=? RETURNING public_id")
        .bind(hash,now,recovery).first();
      if (!deleted) return err("invalid_credentials",401);
      return json({service:"encantics",account_version:1,status:"deleted"});
    }
    return err("not_found",404);
  } catch {
    // Never return database errors or log request data/secrets.
    return err("accounts_unavailable",503);
  }
}

export default {
  async fetch(request, env = {}) {
    const url = new URL(request.url);
    if (["/v1/cloud/status","/v1/cloud/backup"].includes(url.pathname)) return cloudBackup(request,env,url);
    if (url.pathname.startsWith("/v1/coop/")) return coop(request,env,url);
    if (url.pathname.startsWith("/v1/social/")) return social(request,env,url);
    if (url.pathname.startsWith("/v1/rank/")) return rankings(request,env,url);
    if (paths.has(url.pathname)) {
      if (url.search) return err("unexpected_query",400);
      return accounts(request,env,url.pathname);
    }
    if (!["/v1/status", "/v1/world"].includes(url.pathname)) return json({ error: "not_found" }, 404);
    if (request.method !== "GET") return json({ error: "method_not_allowed" }, 405, { Allow: "GET" });
    if (url.search) return json({ error: "unexpected_query" }, 400);
    const maintenance = env.MAINTENANCE_MODE === "true";
    if (url.pathname === "/v1/world") return json(worldAt(Math.floor(Date.now() / 1000), maintenance));
    return json({ service: "encantics", api_version: 1, status: maintenance ? "maintenance" : "ok" });
  },
};
