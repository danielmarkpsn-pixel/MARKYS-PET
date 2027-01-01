// Teste de carga local das Arenas Míticas (só loopback, sem custo).
// Uso: node online/load_test.mjs --rooms=50 --players=4 --seconds=25 --port=8795
// Sobe salas privadas reais contra online/trials_server.gd: cria, entra com
// código, anfitrião começa e todos mandam input no ritmo do cliente real
// (a cada 65 ms). Mede bytes/pacotes recebidos. Não decodifica snapshot:
// conta o fio, que é o que importa pra capacidade.
const arg = (name, fallback) => {
  const hit = process.argv.find((a) => a.startsWith(`--${name}=`));
  return hit ? hit.slice(name.length + 3) : fallback;
};
const ROOMS = Number(arg("rooms", "10"));
const PLAYERS = Math.min(4, Math.max(2, Number(arg("players", "4"))));
const SECONDS = Number(arg("seconds", "25"));
const PORT = Number(arg("port", "8795"));
const MODES = ["mountain", "vault"]; // 65 s / 60 s: não terminam no meio da medição
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

let bytesIn = 0, packetsIn = 0, bytesOut = 0, failures = 0;

function connect() {
  return new Promise((resolve, reject) => {
    const ws = new WebSocket(`ws://127.0.0.1:${PORT}`);
    ws.binaryType = "arraybuffer";
    const peer = { ws, code: null, lobby: 0, open: false };
    const timer = setTimeout(() => reject(new Error("connect timeout")), 15000);
    ws.onopen = () => { peer.open = true; clearTimeout(timer); resolve(peer); };
    ws.onerror = () => { failures += 1; clearTimeout(timer); reject(new Error("ws error")); };
    ws.onclose = () => { peer.open = false; };
    ws.onmessage = (ev) => {
      const buf = Buffer.from(ev.data);
      bytesIn += buf.length; packetsIn += 1;
      // Lobby é pequeno; snapshot é grande. Só decodifica o pequeno, senão
      // o próprio medidor vira o gargalo.
      if (buf.length < 2000) {
        const text = buf.toString("latin1");
        if (text.includes("lobby")) {
          peer.lobby += 1;
          if (!peer.code) { const m = text.match(/[0-9A-F]{8}/); if (m) peer.code = m[0]; }
        }
      }
    };
  });
}
function send(peer, obj) {
  if (!peer.open) return;
  const text = JSON.stringify(obj);
  bytesOut += Buffer.byteLength(text);
  peer.ws.send(text);
}
async function waitFor(fn, seconds, label) {
  const until = Date.now() + seconds * 1000;
  while (Date.now() < until) { if (fn()) return true; await sleep(50); }
  throw new Error(`timeout: ${label}`);
}

const rooms = [];
const t0 = Date.now();
// Cria em lotes pra não estourar o accept de uma vez (como jogadores reais).
for (let base = 0; base < ROOMS; base += 25) {
  const batch = [];
  for (let i = base; i < Math.min(ROOMS, base + 25); i += 1) {
    batch.push((async () => {
      const mode = MODES[i % MODES.length];
      const host = await connect();
      send(host, { op: "create", mode, species: i % 6, stage: 1 });
      await waitFor(() => host.code, 15, "room code");
      const peers = [host];
      for (let j = 1; j < PLAYERS; j += 1) {
        const guest = await connect();
        send(guest, { op: "join", code: host.code, species: (i + j) % 6, stage: 1 });
        peers.push(guest);
      }
      await waitFor(() => host.lobby >= PLAYERS, 15, "full lobby");
      rooms.push({ mode, peers, host });
    })().catch((e) => { failures += 1; console.error("room failed:", e.message); }));
  }
  await Promise.all(batch);
}
const setupSeconds = (Date.now() - t0) / 1000;
for (const room of rooms) send(room.host, { op: "start" });
await sleep(3500); // contagem regressiva de 3 s do servidor
bytesIn = 0; packetsIn = 0; bytesOut = 0;
const measureStart = Date.now();
let seq = 0;
const inputTimer = setInterval(() => {
  seq += 1;
  const t = seq * 0.065;
  for (const room of rooms) {
    room.peers.forEach((peer, idx) => {
      send(peer, { op: "input", seq, x: Math.sin(t + idx * 1.7), y: Math.cos(t * 0.8 + idx) });
    });
  }
}, 65);
const pingTimer = setInterval(() => {
  for (const room of rooms) for (const peer of room.peers) send(peer, { op: "ping", t: Date.now() });
}, 3000);
await sleep(SECONDS * 1000);
clearInterval(inputTimer); clearInterval(pingTimer);
const measured = (Date.now() - measureStart) / 1000;
const peersTotal = rooms.length * PLAYERS;
console.log(JSON.stringify({
  rooms_requested: ROOMS, rooms_started: rooms.length, players_per_room: PLAYERS,
  peers: peersTotal, setup_seconds: +setupSeconds.toFixed(2),
  measured_seconds: +measured.toFixed(2), failures,
  bytes_in_per_peer_s: Math.round(bytesIn / measured / Math.max(1, peersTotal)),
  bytes_out_per_peer_s: Math.round(bytesOut / measured / Math.max(1, peersTotal)),
  packets_in_per_peer_s: +(packetsIn / measured / Math.max(1, peersTotal)).toFixed(2),
  total_mbit_s_out_of_server: +(bytesIn * 8 / measured / 1e6).toFixed(3),
}));
for (const room of rooms) for (const peer of room.peers) { try { peer.ws.close(); } catch {} }
await sleep(300);
process.exit(rooms.length === ROOMS && failures === 0 ? 0 : 1);
