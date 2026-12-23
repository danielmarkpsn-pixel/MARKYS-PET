// Rede Encantada — public read-only status. No identity, database or telemetry.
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

export default {
  async fetch(request, env = {}) {
    const url = new URL(request.url);
    if (url.pathname !== "/v1/status") return json({ error: "not_found" }, 404);
    if (request.method !== "GET") return json({ error: "method_not_allowed" }, 405, { Allow: "GET" });
    if (url.search) return json({ error: "unexpected_query" }, 400);
    return json({
      service: "encantics",
      api_version: 1,
      status: env.MAINTENANCE_MODE === "true" ? "maintenance" : "ok",
    });
  },
};
