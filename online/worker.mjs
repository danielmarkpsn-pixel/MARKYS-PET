// Rede Encantada — public read-only API. No identity, database or player telemetry.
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
  { id: "rede-inauguracao", title: "O portal se abriu!", body: "A Rede Encantada chegou. Descubra celebrações e presentes sem deixar de cuidar do seu Draco.", published_at: epoch("2026-12-24") },
  { id: "desafio-anuncio", title: "Estrelas no horizonte", body: "Prepare seus minijogos: em janeiro, um novo desafio celebrará os talentos dos Dracos.", published_at: epoch("2026-12-24") },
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

export default {
  async fetch(request, env = {}) {
    const url = new URL(request.url);
    if (!["/v1/status", "/v1/world"].includes(url.pathname)) return json({ error: "not_found" }, 404);
    if (request.method !== "GET") return json({ error: "method_not_allowed" }, 405, { Allow: "GET" });
    if (url.search) return json({ error: "unexpected_query" }, 400);
    const maintenance = env.MAINTENANCE_MODE === "true";
    if (url.pathname === "/v1/world") return json(worldAt(Math.floor(Date.now() / 1000), maintenance));
    return json({ service: "encantics", api_version: 1, status: maintenance ? "maintenance" : "ok" });
  },
};
