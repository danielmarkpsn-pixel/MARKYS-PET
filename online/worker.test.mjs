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
