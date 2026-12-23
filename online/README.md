# Rede Encantada — etapa 1

API pública, somente leitura; não usa banco, login, cookies, identificadores,
nome de Draco, progresso nem voz. O Worker não registra telemetria própria.
Como todo serviço HTTPS, o provedor recebe metadados técnicos da conexão
(por exemplo IP); revisar sua política de logs antes da produção.

## Publicação (separada do jogo)

1. Com Node e Wrangler, autentique sua própria conta Cloudflare: `npx wrangler login`.
2. Nesta pasta: `node --test worker.test.mjs` e `npx wrangler deploy`.
   Confira se o nome novo `encantics-api` não está em uso antes da publicação.
3. Use o endereço HTTPS gerado pelo Cloudflare (ou configure um subdomínio
   exclusivo, sugestão: `encantics-api.markysconvites.com`).
4. Verifique `GET https://SEU-ENDERECO/v1/status`. Resposta esperada:
   `{"service":"encantics","api_version":1,"status":"ok"}`.
5. No `project.godot`, defina `[encantics]` e `network/api_base_url` com
   a URL base HTTPS real, sem caminho. O padrão vazio evita chamar servidor
   não publicado. Nunca colocar secrets/token do Cloudflare no jogo.
6. Abra o jogo, vá a Preferências → Rede Encantada → Testar conexão.
   Testar no modo avião, reconectar e conferir acesso às ações de cuidado.
   O botão faz um único GET, com timeout de 5 segundos; não há polling.
7. Para manutenção, definir variável `MAINTENANCE_MODE=true` no Worker.
   O status `maintenance` nunca bloqueia o cuidado offline.

Nenhum deploy automático neste repositório. O deploy inicial não precisa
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
