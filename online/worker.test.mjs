import test from "node:test";
import assert from "node:assert/strict";
import worker from "./worker.mjs";
const request = (path, options) => new Request("https://encantics.invalid" + path, options);
test("status contract, no tracking fields", async () => {
  const response = await worker.fetch(request("/v1/status"));
  assert.equal(response.status, 200);
  assert.equal(response.headers.get("Cache-Control"), "no-store");
  assert.match(response.headers.get("Content-Type"), /^application\/json/);
  assert.deepEqual(await response.json(), { service: "encantics", api_version: 1, status: "ok" });
});
test("maintenance affects only network status", async () => {
  const response = await worker.fetch(request("/v1/status"), { MAINTENANCE_MODE: "true" });
  assert.equal(response.status, 200);
  assert.equal((await response.json()).status, "maintenance");
});
test("unknown routes are rejected", async () => {
  for (const path of ["/", "/v1/profile", "/v2/status", "/v1/status/"]) {
    assert.equal((await worker.fetch(request(path))).status, 404);
  }
});
test("write methods are not supported", async () => {
  for (const method of ["POST", "PUT", "DELETE", "OPTIONS", "HEAD"]) {
    const response = await worker.fetch(request("/v1/status", { method }));
    assert.equal(response.status, 405);
    assert.equal(response.headers.get("Allow"), "GET");
  }
});
test("query parameters are refused", async () => {
  assert.equal((await worker.fetch(request("/v1/status?player=example"))).status, 400);
});

import { worldAt } from "./worker.mjs";
const at = (date) => Date.parse(date + "T00:00:00Z") / 1000;
test("world feed is public, versioned, small, read only and has no player data", async () => {
  const response = await worker.fetch(request("/v1/world"));
  assert.equal(response.status, 200);
  assert.equal(response.headers.get("Cache-Control"), "no-store");
  const data = await response.json();
  assert.deepEqual(Object.keys(data), ["service","api_version","feed_version","status","server_time","news","events"]);
  assert.equal(data.feed_version, 1);
  assert.equal(data.service, "encantics");
  assert.equal(typeof data.server_time, "number");
  assert.ok(JSON.stringify(data).length < 4096);
  assert.equal((await worker.fetch(request("/v1/world", { method: "POST" }))).status, 405);
  assert.equal((await worker.fetch(request("/v1/world?name=draco"))).status, 400);
});
test("world event windows use UTC exclusive end and stable reward templates", () => {
  const first = worldAt(at("2026-12-24"));
  assert.equal(first.events[0].id,"aurora-2026");
  assert.equal(first.events[0].reward,"welcome");
  assert.equal(first.events[1].reward,"arcade10");
  assert.equal(first.news.length,2);
  assert.equal(worldAt(at("2026-12-23")).news.length,0);
  const next = worldAt(at("2027-01-07"));
  assert.deepEqual(next.events.map(e=>e.id),["estrelas-2027"]);
  assert.equal(worldAt(at("2027-01-22")).events.length,0);
});
test("maintenance provides no claimable events", async () => {
  const response = await worker.fetch(request("/v1/world"), { MAINTENANCE_MODE:"true" });
  const data = await response.json();
  assert.equal(data.status,"maintenance");
  assert.deepEqual(data.events,[]);
  assert.deepEqual(data.news,[]);
});
