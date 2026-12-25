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
