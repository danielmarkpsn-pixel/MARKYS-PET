# Rede Encantada — etapa 1

API pública, somente leitura; não usa banco, login, cookies, identificadores,
nome de Draco, progresso nem voz. O Worker não registra telemetria própria.
Como todo serviço HTTPS, o provedor recebe metadados técnicos da conexão
(por exemplo IP); revisar sua política de logs antes da produção.

## Ambiente publicado

- Worker: `encantics-api` (Cloudflare Workers).
- Status público validado em 24/12/2026: [https://encantics-api.danielmarkpsn.workers.dev/v1/status](https://encantics-api.danielmarkpsn.workers.dev/v1/status).
- Versão publicada pelo painel Cloudflare: `4e3194e9`.
- A URL base do jogo já aponta para esse domínio. A publicação inicial foi manual,
  sem token de deploy no GitHub; o workflow continua disponível para futuras atualizações
  quando as credenciais estiverem configuradas. Não é preciso compilar APK agora.

## Publicação (separada do jogo)

1. Com Node e Wrangler, autentique sua própria conta Cloudflare: `npx wrangler login`.
2. Nesta pasta: `node --test worker.test.mjs` e `npx wrangler deploy`.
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

## Evolução

1. Status e diagnóstico.
2. Notícias/eventos públicos (sem código ou conteúdo executável remoto).
3. Identidade e autenticação segura, privacidade e recuperação de conta.
4. Sincronização versionada e resolução de conflitos; autoridade do servidor.
5. Recordes online com validação e proteção contra abuso.
6. Amigos e visitas com consentimento, bloqueio e moderação.
7. Presentes e economia com transações idempotentes e logs.
8. Multiplayer e eventos coletivos.
