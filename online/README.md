# Rede Encantada — etapas 1 a 3

Status e mural públicos, somente leitura, sem identificação. A v0.13 acrescenta
contas opcionais com banco exclusivo, em piloto ativo. Nenhum endpoint
recebe progresso, nome de Draco ou voz. O Worker não registra telemetria própria.
Como todo serviço HTTPS, o provedor recebe metadados técnicos da conexão
(por exemplo IP); revisar sua política de logs antes da produção.

## Ambiente publicado

- Worker: `encantics-api` (Cloudflare Workers).
- Status público validado em 24/12/2026: [https://encantics-api.danielmarkpsn.workers.dev/v1/status](https://encantics-api.danielmarkpsn.workers.dev/v1/status).
- Publicação inicial: `4e3194e9`; versão ativa da etapa 2: `58409f0b`,
  validada em 24/12/2026 (Manaus).
- Mural publicado: [`GET /v1/world`](https://encantics-api.danielmarkpsn.workers.dev/v1/world).
  HTTPS respondeu com os dois eventos do calendário e duas notícias;
  `/v1/status` também foi validado após a atualização.
- A URL base do jogo já aponta para esse domínio. A publicação inicial foi manual,
  sem token de deploy no GitHub; o workflow continua disponível para futuras atualizações
  quando as credenciais estiverem configuradas. Não é preciso compilar APK agora.

## Publicação (separada do jogo)

1. Com Node e Wrangler, autentique sua própria conta Cloudflare: `npx wrangler login`.
2. Nesta pasta: `node --test *.test.mjs (Node 22+)` e `npx wrangler deploy`.
   Confira se o nome novo `encantics-api` não está em uso antes da publicação.
3. Use o endereço HTTPS gerado pelo Cloudflare (ou configure um subdomínio
   exclusivo, sugestão: `encantics-api.markysconvites.com`).
4. Verifique `GET https://SEU-ENDERECO/v1/status`. Resposta esperada:
   `{"service":"encantics","api_version":1,"status":"ok"}`.
5. No `project.godot`, defina `[encantics]` e `network/api_base_url` com
   a URL base HTTPS real, sem caminho. Se ainda não houver servidor
   publicado, deixe o valor vazio. Nunca colocar secrets/token do Cloudflare no jogo.
6. Abra o jogo, vá a Preferências → Rede Encantada → Testar conexão.
   Testar no modo avião, reconectar e conferir acesso às ações de cuidado.
   O botão faz um único GET, com timeout de 5 segundos; não há polling.
7. Para manutenção, definir variável `MAINTENANCE_MODE=true` no Worker.
   O status `maintenance` nunca bloqueia o cuidado offline.

### Alternativa pelo GitHub Actions

O workflow **Encantics - Publicar API Cloudflare** permite a publicação
sem acessar o dashboard pelo navegador:

1. Crie um token de API Cloudflare com permissões de Workers necessárias
   para o deploy, limitado à conta correta (não use a Global API Key).
2. Em Settings → Secrets and variables → Actions do repositório,
   configure `CLOUDFLARE_API_TOKEN` e `CLOUDFLARE_ACCOUNT_ID`.
   Nunca envie o token por chat nem faça commit do valor.
3. Na aba Actions, selecione o workflow e execute `Run workflow` na main.
   O push inicial do arquivo do workflow também tenta a publicação caso
   as credenciais já estejam configuradas.
4. Se já existir um Worker com o nome `encantics-api`, confirme que é
   deste projeto antes de executar novamente com `update_existing`.
5. Após validar HTTPS e JSON, o resumo da execução mostra a URL real.
   Use apenas essa URL para configurar o aplicativo.

O deploy inicial não precisa
de banco, assinatura de loja ou alterações nos outros projetos MARKYS.
A API não recebe gravações do Eco Encantado. Nenhuma mudança no save v09.

## Mural público v1 (etapa 2)

`GET /v1/world` entrega `service`, `api_version`, `feed_version`, `status`,
`server_time` (Unix UTC), até duas notícias e dois eventos atuais/próximos.
O fim de evento é exclusivo; notícias futuras e eventos encerrados não são
enviados. O status original `/v1/status` continua idêntico.

O calendário reside em `worker.mjs` (NEWS e EVENTS). Publique novos avisos
e janelas editando essas listas; nunca reutilize um identificador de evento.
Os textos são dados, não código. Tipos locais permitidos:

- `welcome`: 25 moedas, requer Draco adotado e saudável o suficiente para estar vivo.
- `arcade10`: 40 moedas, requer Draco vivo e recorde de 10 pontos em qualquer minijogo.

Não enviar valores monetários, URLs, scripts nem comandos. Tipos desconhecidos
são apenas informativos. O aplicativo nunca envia o resultado de um resgate;
a recompensa e seu identificador são gravados juntos no save de protótipo.
Não há garantia de resgate único entre aparelhos ou após reset do save.
Futuras contas e economia real precisarão de validação e transações no servidor.

A consulta ocorre ao abrir ou atualizar o mural; não há polling. Resgates exigem
uma leitura bem-sucedida com menos de cinco minutos, tempo monotônico local e
janela confirmada pelo servidor. Manutenção, erro, saída ou pausa invalidam
a leitura para fins de resgate. O cuidado offline segue independente.

## Evolução

1. Status e diagnóstico.
2. Notícias/eventos públicos (sem código ou conteúdo executável remoto).
3. Identidade opcional por código aleatório (implementada; piloto ativo).
4. Sincronização versionada e resolução de conflitos; autoridade do servidor.
5. Recordes online com validação e proteção contra abuso.
6. Amigos e visitas com consentimento, bloqueio e moderação.
7. Presentes e economia com transações idempotentes e logs.
8. Multiplayer e eventos coletivos.

## Conta Encantada v1 (etapa 3)

Ativação segura (apenas para Encantics, não altere outros Workers ou bancos):

1. Criar um D1 exclusivo `encantics-accounts` e executar `accounts.sql`.
   Verificar a existência da tabela; não reutilizar banco do RH ou outros jogos.
2. Vincular esse banco ao Worker como `ACCOUNTS_DB`. Criar um rate limiter
   exclusivo `ACCOUNTS_RATE` com namespace numérico próprio, limite 20 e período
   60 segundos; a chave do piloto é compartilhada por localização de borda
   (não é garantia de limite global).
3. Confirmar que as opções de logs/invocações/traces não registram credenciais
   de requests no Worker. `[observability] enabled = false` no Wrangler.
   Não logar corpos, cabeçalhos, credenciais ou dados pessoais.
4. Somente após as verificações, definir `ACCOUNTS_ENABLED=true`. A configuração
   versionada de produção reflete os bindings reais e a flag true.
   Sem ambos bindings, o Worker falha fechado mesmo com a flag true.
5. Confirmar `/v1/account/status` com `available:true`, revalidar status/mural
   e rejeição de sessão ausente. Antes de ampliar o piloto, testar criação, sessão e
   exclusão de conta descartável no ambiente real. Se o teste falhar, retornar a
   flag a false. Monitorar limites e custo do provedor.

API v1: `GET /v1/account/status`, `POST /v1/account/register`,
`POST /v1/account/login`, `GET /v1/account/me`, `POST /v1/account/logout`,
`POST /v1/account/delete`. Cadastro/login/exclusão aceitam JSON contendo
exclusivamente `recovery_code`; operações de sessão usam Authorization Bearer.
Nunca incluir credenciais em URL. O código é a única chave de acesso; a perda
dele implica perda de acesso. O cliente gera 32 bytes aleatórios e o servidor
armazena SHA-256 do código, não o segredo. Sessão aleatória de 32 bytes com hash
no D1, expiração absoluta em 30 minutos, renovação a cada login.
Logout offline elimina a sessão local, mas o token remoto pode durar até expirar.
A exclusão é definitiva e exige código e sessão válidos; não afeta o save local.
Não há sincronização de progresso, ranking ou economia online nesta etapa.

### Publicação do piloto — 24/12/2026 (Manaus)

- Código do Worker publicado manualmente na versão `1f3dbf15`; implantação ativa
  `f551b21b` (100% do tráfego) com a flag `ACCOUNTS_ENABLED=true` em produção.
- D1 `encantics-accounts` criado, vínculo `ACCOUNTS_DB` confirmado; migração
  `accounts.sql` executada com sucesso no console desse banco.
- `ACCOUNTS_RATE`: namespace próprio, 20 requisições/60 segundos por localização
  de borda. Logs e traces do Worker desativados, sem destinos de exportação.
- Verificados por HTTPS: `/v1/account/status` retornou `available:true`;
  `/v1/account/me` sem sessão retornou `invalid_session`. Status e mural
  continuaram funcionando após o deploy do código.
- Validação local: 739 verificações Godot + 13 testes Node, sem falhas.
  Os testes usam SQLite local e loopback; o ciclo de cadastro/login/exclusão
  ainda deve ser exercitado com uma conta descartável na D1 real, e o app
  em aparelho Android/iOS. Não foi compilado APK nem criada conta de jogador.
- Nenhuma mudança em outros projetos MARKYS. Nenhum token da Cloudflare
  foi inserido no jogo ou no repositório. A ativação não sincroniza saves.

## Cofre Encantado v1 (etapa 4 — preparado, desativado)

**A produção ainda executa a Conta Encantada da v0.13.** Nenhum progresso de
jogador é enviado nesta versão. O código novo no GitHub não altera sozinho o
Worker existente. Não execute a migração nem publique com a flag de backup
ligada até concluir a validação de lançamento.

### Contrato técnico

- `GET /v1/cloud/status`: disponibilidade pública, sem informação de jogador.
- `GET /v1/cloud/backup`: sessão Bearer válida, retorna versão 1 e revisão,
  horário UTC do servidor, SHA-256 e o JSON do backup. Revisão 0 significa
  inexistente. Não há busca por ID de outro jogador, nem lista pública.
- `PUT /v1/cloud/backup`: corpo JSON com apenas `expected_revision` (0 para
  primeiro backup) e `archive_json` (texto do arquivo no formato 1). Requisição
  limitada, modelo validado e normalizado pelo servidor antes de armazenar.
  O digest do pedido permite confirmar a resposta; o digest do arquivo
  normalizado protege a integridade do download.
- Revisão incrementa atomicamente usando operação condicional no banco e
  sessão ainda válida. Duas alterações concorrentes produzem conflito HTTP 409,
  em vez de sobrescrita silenciosa. Reenvio idêntico não gera outra revisão.
  O cliente descarta a observação após conflito, erro ou troca de sessão.
- `cloud_saves.sql`: tabela isolada no banco do Encantics, uma linha por
  conta com limite de 64 KiB. A chave estrangeira remove a linha ativa junto
  com a exclusão da conta; avaliar retenção de backups do provedor antes
  da publicação, pois exclusão da linha não é garantia de apagar históricos
  do provedor imediatamente.
- A própria sessão de 30 minutos e o limitador existente protegem as rotas
  (chave separada `cloud-v1`); sem credencial válida não há leitura/escrita.
- Modelo do arquivo compartilhado: `cloud_schema.json` e a constante
  equivalente em `scripts/cloud_schema.gd` têm consistência testada.
  Aceita apenas campos conhecidos do save v9/v10 e do ovo, inclusive gerações,
  perdas e incubação independente. Arquivos inválidos/incompatíveis ou
  grandes demais são recusados sem truncamento. Nome do Draco faz parte do
  arquivo; orientar a não usar informações pessoais. O arquivo futuro será
  protegido em trânsito por HTTPS e por autorização de conta; não é cifrado
  ponta a ponta e seu conteúdo normalizado fica legível no D1. Não incluir
  voz, dados de identidade, credenciais, caminhos ou identificadores de aparelho.
- No cliente, a restauração grava os arquivos em nova pasta local, verifica
  ambos e cria marcador de conclusão; só depois de nova confirmação é possível
  trocar o ponteiro atômico para o perfil restaurado (lido no próximo início).
  O perfil anterior permanece no aparelho e há operação de reversão.
  As regras únicas de cuidado e proteção do Draco são aplicadas ao carregar.
  As telas de ativação/rollback em produção ficam para a liberação futura.
- Sem sincronização em segundo plano, merge de inventário, moedas reais,
  ranking validado ou confiança em valores de progresso enviados pelo cliente.
  Uma restauração substitui o perfil escolhido, não soma valores.

### Checklist de futura publicação

1. Validar o código e os testes localmente (`node --test online/*.test.mjs`,
   Node 22+; suíte Godot `tests/test_cloud.gd` e regressões).
2. Manter `CLOUD_SAVES_ENABLED=false` em `wrangler.toml` e
   `CloudClient.RELEASED=false`. Não alterar o D1 de produção neste estágio.
3. Na etapa de publicação, usar Wrangler para empacotar `worker.mjs`,
   `cloud_backup.mjs` e o schema JSON (não colar somente o arquivo de entrada).
   Aplicar migração apenas no banco exclusivo após validação local e autorização
   do piloto. Confirmar os vínculos e logs desativados. Verificar status/mural,
   conta e backup desativado.
4. Em ambiente controlado, testar cadastro, acesso, duas revisões concorrentes,
   troca de aparelho, recuperação de ovo, exclusão e retenção; revisar custos
   e política de privacidade. Implementar interface de consentimento,
   conflito, ativação e reversão. Só então liberar explicitamente as duas flags.

O modo offline não depende desse serviço. O piloto de identidade continua ativo
separadamente e não foi alterado em produção.

## Ranking competitivo v0.15 — não publicado

A API planejada usa as mesmas contas opcionais, mas não acessa o arquivo
de progresso ou a voz. Temporada inicial fixa `pilot-01`. O cliente Godot
`ranking_client.gd` está bloqueado por `RELEASED=false`. O Worker exige
`RANKINGS_ENABLED=true`, `ACCOUNTS_ENABLED=true`, ausência de manutenção,
`ACCOUNTS_DB` e um binding dedicado `RANKINGS_RATE`.

| Endpoint | Autorização | Entrada |
| --- | --- | --- |
| GET /v1/rank/status | pública | nenhuma |
| GET /v1/rank/board?game=stars | pública | game = stars, memory ou runes |
| GET /v1/rank/match | Bearer | nenhuma; retoma a partida da sessão |
| POST /v1/rank/start | Bearer | game e publish:true |
| POST /v1/rank/act | Bearer | match_id, step e choice |
| POST /v1/rank/cancel | Bearer | match_id e step |

O servidor aceita uma partida por conta, não recebe pontuação, relógio ou
identidade declarados pelo celular e não revela cartas não escolhidas.
Transições concorrentes usam compare-and-swap por sessão/partida/jogada;
a mesma escolha imediatamente anterior pode ser repetida após perda de
resposta, sem duplicar pontos. O trigger SQL grava o melhor placar na
mesma operação que conclui a partida; desistências, prazo expirado e
partidas com 0 pontos não geram classificação. Excluir conta também
remove suas partidas e classificações. Nenhum progresso do pet é alterado.

O ranking público retorna até 20 registros sem ID de conta, nome do Draco,
token ou atividade detalhada. Pseudônimo por jogo/temporada, mantido quando
o recorde melhora. O consentimento deve informar que concluintes positivos
serão visíveis publicamente; não há prêmio ou moeda por colocação.

### Antes de qualquer piloto (não executar agora)

1. Criar ambiente e banco D1 de teste isolados; aplicar accounts.sql e
   rankings.sql. Validar trigger, chaves estrangeiras, concorrência e falhas
   de rede no D1 real. Nunca migrar a base de produção sem autorização.
2. Configurar binding de rate limiting exclusivo `RANKINGS_RATE` com
   namespace novo, testar inicialmente 180 requisições/60 s por chave e
   revisar o orçamento agregado. O limitador é por localização e não
   substitui os controles persistidos; o limite global pode afetar usuários
   legítimos sob carga. Medir latência e testar abuso antes de liberar.
3. Finalizar interface explícita de consentimento, classificação, retomar
   e cancelar partida; validar no Android/iOS, com perda de conexão.
4. Somente com autorização e após validar o piloto, habilitar ambas as
   chaves. Não ativar o Cofre Encantado só por habilitar a Arena.

O servidor reduz manipulação de pontuação mas não garante jogo humano:
bots podem processar desafios visíveis, e latência de rede afeta a partida.
Sem premiação competitiva ou comercial nesta versão. Os testes locais
usam SQLite e não substituem a validação no D1.

## Jardim de Amizades v0.16 — piloto privado não publicado

`social.sql`, `social.mjs` e `scripts/social_client.gd` preparam a
camada social separada da conta, do backup e do ranking. A API exige
`SOCIAL_ENABLED=true`, contas ativas, ausência de manutenção,
`ACCOUNTS_DB` e um limitador independente `SOCIAL_RATE`.
O Worker tem `SOCIAL_ENABLED=false`; o cliente tem `RELEASED=false`.
Sem binding novo em produção e sem migração remota. A tela atual é apenas
um exemplo local, sem amigos ou convites simulando players reais.

| Rota /v1/social/… | Método | Entrada |
| --- | --- | --- |
| status | GET | nenhuma (pública) |
| state | GET | nenhuma; vitrine própria, até 20 amigos e bloqueios próprios |
| profile | POST | species (0–5), room (0–3), share:true |
| leave | POST | confirm:true; desativa vitrine e relações |
| invite | POST | confirm:true; gera um código descartável e válido por 900 s |
| revoke | POST | confirm:true; revoga o convite atual |
| accept | POST | invite_code, confirm:true |
| visit | POST | friend_id |
| gesture | POST | friend_id, gesture (wave, heart ou sparkle) |
| remove | POST | friend_id, confirm:true |
| block | POST | friend_id, confirm:true |
| unblock | POST | block_id, confirm:true |

Exceto status, todas exigem Bearer válido. Requisições têm limite de
512 bytes, campos estritos e sem query string. Os códigos ECF1 contêm
128 bits aleatórios, são diferentes do código de recuperação, nunca
integram URL e apenas o hash é persistido. Gerar novo código revoga o
anterior (intervalo mínimo de 10 s enquanto uma emissão anterior existe).
Aceitação usa INSERT condicionado a prazo, sessões, perfil dos dois
participantes, capacidade, bloqueios e unicidade; o trigger consome o
convite na mesma operação. O código pode permanecer ativo até expirar
mesmo se o emissor sair da sessão, a menos que seja revogado.
Não há endpoint de busca ou diretório público.

A vitrine contém exclusivamente tag aleatória do módulo social (não
correlacionada intencionalmente à tag do ranking), espécie e cenário
escolhidos; não é um espelho do pet ativo. A amizade tem identificador
aleatório próprio; cada leitura e cada gravação verificam o vínculo e a
sessão. Bloquear encerra a relação, apaga gestos e invalida convites
vigentes dos dois participantes. Remover também invalida os convites
dos dois lados. É preciso novo convite para reconectar; bloquear impede
conectar mesmo com um código novo. Só o autor vê seu bloqueio e pode
retirá-lo; deixar a rede mantém os bloqueios até remoção expressa ou
exclusão da conta. Desbloquear não refaz a relação.

Sem chat de texto/áudio, presença, timestamps públicos, contato externo,
histórico de visitas ou recompensas. Cada amizade guarda até dois gestos
fixos mais recentes, um em cada direção, com intervalo mínimo de 60 s.
Não existe efeito no progresso do pet. As FKs e triggers removem relações,
gestos e convites quando uma vitrine ou conta é excluída; blocos têm FK
das contas dos dois participantes. A lista só é uma fotografia temporária;
um vínculo removido pode deixar de existir entre consultar e visitar.

### Pré-requisitos para um piloto futuro (não executar agora)

1. Criar Worker/banco D1 de homologação independente e aplicar accounts.sql
   e social.sql. Ensaiar integridade, concorrência, consumo atômico, cascatas,
   revogação de sessão, indisponibilidade e remoção entre dispositivos
   usando D1 real. Os testes atuais usam SQLite local como adaptação.
2. Provisionar namespace dedicado SOCIAL_RATE e validar inicialmente
   120 req/60 s por chave em homologação; o limite global compartilhado
   por localização pode atingir tráfego legítimo, então medir sob carga.
   As regras persistidas de expiração, amizade e gestos não dependem só
   do limitador. Não habilitar o módulo sem o binding.
3. Finalizar interface de consentimento, convite/revogação, aceite,
   lista/visita, remoção/bloqueio/desbloqueio e exclusão da vitrine,
   com explicações claras dos dados compartilhados. Nunca pedir dados
   reais, livre comunicação ou código de recuperação para amizade.
4. Avaliar segurança e privacidade para público jovem, testar abuso
   e definir canal de denúncia/suporte antes de liberar qualquer piloto
   público. Validar dispositivos Android/iOS e falhas de rede.
5. Só habilitar as duas chaves após autorização expressa e ensaios.
   Não publicar o backup/ranking em decorrência desta funcionalidade.

## Altar das Runas v0.17 — expedições e duelos (não publicado)

Camada separada de perfil, ranking e cofre. Requer `COOP_ENABLED=true`,
`SOCIAL_ENABLED=true`, contas ativas, ausência de manutenção, D1 e bindings
`SOCIAL_RATE` e `COOP_RATE`. Ambos os clientes têm gate de lançamento
desligado e o Worker do repositório tem `COOP_ENABLED=false`.
Não executar migração em produção nesta etapa.

| Rota /v1/coop/… | Método | Entrada |
| --- | --- | --- |
| status | GET | nenhuma (pública) |
| event | GET | nenhuma; agregado público da temporada ativa |
| state | GET | nenhuma; até 40 partidas do guardião |
| start | POST | friend_id, mode (expedition ou duel), confirm:true |
| accept | POST | match_id, confirm:true (somente convidado) |
| act | POST | match_id, step, choice (0–8) |
| cancel | POST | match_id, confirm:true |

Exceto status e event, é necessário Bearer válido e vínculo de amizade
ativo. Nenhuma entrada de pontuação, relógio do celular, identidade
declarada, chat livre ou estado do pet. A escolha é validada segundo
o enigma produzido pelo servidor: elemento único, símbolo sem par,
ou símbolo presente três vezes. O tabuleiro é enviado somente ao
participante da vez. Cada pessoa joga quatro dos oito turnos. No modo
expedition, pelo menos seis acertos completam a missão; no duelo os
placares individuais determinam vitória, derrota ou empate. Não há
prêmio virtual, ranking, telemetria de visita ou mensagem livre.

O convite expira em 24 horas e, se aceito, a disputa tem mais 24 horas.
É possível reconectar com uma sessão renovada; cada escrita verifica
autorização, vínculo, turno, prazo e status. Uma ação imediatamente
anterior idêntica é idempotente. Convites concorrentes retornam a
mesma partida. Cancelamento ou falha permitem nova tentativa após
intervalo de cinco minutos desde a última gravação; uma expedição
bem-sucedida permanece como contribuição única daquela amizade na
temporada. Duelos podem ser repetidos após o intervalo. O agregado
`lanternas-do-reino` conta somente missões bem-sucedidas existentes;
não guarda eventos individuais anônimos em tabelas adicionais, nem
IDs de jogador, e não é uma contagem acumulada irreversível. Remover
amizade, bloquear, desativar vitrine ou excluir conta remove partidas
por FK e pode reduzir o agregado. Não há contagem simulada publicada.

### Antes de habilitar (não executar agora)

- Aplicar accounts.sql, social.sql e coop.sql nesta ordem apenas em D1
  de teste isolado. Ensaiar concorrência, expiração, perda de conexão,
  cascatas e reconexão com nova sessão em dois dispositivos reais.
- Configurar namespace dedicado COOP_RATE em homologação (inicialmente
  120 requisições/60 s por chave), observar carga e abuso. A política
  de turno e unicidade é persistida; ainda assim bots podem automatizar
  enigmas e contas coordenadas podem inflar agregados. Não monetizar
  esta competição nem atribuir prêmios valiosos.
- Finalizar telas de autorização, convite, aceite, lista de desafios,
  cancelamento e evento real. O aplicativo atual usa treino local com
  parceiro simulado e nenhuma conexão. Revisar privacidade e segurança
  do público jovem antes de qualquer piloto.
- Autorizar expressamente a ativação e seguir as etapas do módulo social.
  Não habilitar funcionalidades de cofre/ranking por consequência.
