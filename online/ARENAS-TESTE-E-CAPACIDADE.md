# Arenas Míticas online — teste local e capacidade (2027-01-01)

Servidor autoritativo Godot em `online/trials_server.gd`, cliente em
`scripts/dragon_trials_client.gd`, simulação compartilhada em
`scripts/dragon_trials_state.gd` (60 passos/s, snapshot ~12/s, input do
cliente a cada 65 ms). Salas privadas por código de 8 caracteres, 2–4
jogadores, 3 provas. Sem conta, sem chat, sem prêmio persistente. A Copa
dos Dracos continua offline; o Worker da Rede Encantada não participa.

O endpoint publicado segue vazio (`encantics/trials_url` no
`project.godot`): botão online desligado no APK até existir WSS validado.

## Testar no PC (mesma máquina, custo zero)

```bash
godot --headless --path . --script res://online/trials_server.gd -- --port=8791 --stats=5
# outro terminal: jogo apontando pro servidor local, sem editar arquivo
godot --path . -- --trials-url=ws://127.0.0.1:8791
```

Também aceita a variável `ENCANTICS_TRIALS_URL`. Abra Arenas Míticas →
prova → Competir online → Criar sala privada; o código aparece na tela.

## Testar com celular no mesmo Wi-Fi (build de teste)

1. Servidor escutando na rede local:
   `godot --headless --path . --script res://online/trials_server.gd -- --port=8791 --bind=0.0.0.0`
2. Num build de teste, ponha no `project.godot`:
   `trials_url="ws://192.168.x.x:8791"` (IP do PC na rede local).
3. Cliente aceita `ws://` sem TLS só em loopback/rede privada
   (10/8, 172.16/12, 192.168/16). IP/host público sem TLS é recusado;
   público de verdade é só `wss://` atrás de proxy TLS.

Não exponha a porta do servidor direto na internet.

## Capacidade medida (VM compartilhada, 1 núcleo pro servidor)

Carga com `node online/load_test.mjs --rooms=N --players=4 --seconds=20`
(salas reais, input no ritmo do cliente). Snapshot é o estado inteiro
serializado: mediana 6,4–12,2 KB conforme a prova, ~85–123 KB/s de
download por jogador (≈6–8 MB por partida) e ~1 KB/s de upload.

| Salas ×4 | CPU (1 núcleo) | Snapshot/jogador/s | Estado |
|---|---|---|---|
| 10 | ~8% | ~10,7 | saudável |
| 25 | ~18% | ~11,0 | saudável |
| 50 | ~32% | ~10,5 | saudável |
| 100 | ~40% | ~6,6 | degradado (frames do servidor caem) |
| 150 | ~44% | ~4,5 | degradado |
| 250 | — | ~2,0 | jogadores caindo (timeout/rate-limit) |

Memória: ~123 MB parado, +~0,1 MB por sala. Teto saudável medido:
**~50 salas simultâneas por instância** (200 jogadores). O teto padrão
do servidor (16 salas / 48 jogadores) está bem dentro disso e não mudou;
`--max-rooms=`/`--max-peers=` só existem pra teste de carga.

Pra escalar além: várias instâncias (1 por núcleo) atrás de proxy WSS,
com roteamento do código da sala pra instância dona — isso ainda não
existe. Antes de abrir pro público, vale enxugar o snapshot (hoje vai o
estado inteiro, incluindo eventos antigos): é o maior custo de banda e
de dados móveis do jogador.

## Opções de hospedagem (preços consultados em 2027-01-01)

- **VPS pequeno** (roda o servidor Godot como está, atrás de proxy TLS):
  Hetzner 2 vCPU/4 GB/20 TB ≈ €4,49/mês (EU/EUA, latência maior do
  Brasil); VPS em São Paulo 2 vCPU/4 GB ≈ R$ 36–100/mês conforme o
  fornecedor. Um VPS de 2 vCPU = 2 instâncias ≈ 100 salas saudáveis.
- **Cloudflare Durable Objects**: exige reescrever a simulação em
  JS/TS (o servidor Godot não roda lá). Workers Paid US$ 5/mês +
  duração US$ 12,50/milhão de GB-s (128 MB por sala acordada) +
  requests US$ 0,15/milhão (mensagem WS entrante conta 20:1).
  Estimativa: teste com amigos ≈ só a base; 100 salas em pico 4 h/dia
  ≈ US$ 89/mês; 1.000 salas no mesmo regime ≈ US$ 890/mês.

Detalhe, premissas e contas no relatório do lote
(`online-capacidade.md` entregue ao dan).
