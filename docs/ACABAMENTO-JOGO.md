# Encantics — padrão de produção e roteiro de acabamento

Objetivo: cada atividade deve ter identidade própria, controle responsivo, evolução
compreensível e animações que demonstrem intenção. Não considerar pronto apenas
porque abre sem erros. Referências externas são analisadas por mecânicas,
ritmo, telegráfos, câmera e legibilidade; não copiar personagens, telas, mapas,
músicas ou fases de outros títulos.

## Marco 0.59 — Expedições Míticas
- Cinco etapas por arena com metas próprias, critérios de estrelas, desbloqueio,
  padrões de perigos determinados pela etapa e persistência local.
- Partidas livres e online continuam em caminhos independentes; os rivais não
  determinam as estrelas da campanha.
- Rotas de escalada com aberturas que mudam; câmara com retenção de cristais
  após tempo mínimo; voo com sequências de correntes e intervalo progressivo.
- Props próprios, poses traseiras de repouso, passada intermediária e ápice.
- Validação automática de todas as 15 etapas com controlador de QA, sem
  aumentar contadores diretamente na rodada de jogabilidade completa.

## Próximos blocos (pendentes; não confundir com funcionalidades entregues)
1. **Atlas dos Felidracos**: para cada uma das seis espécies e cinco idades,
   inventariar repouso, caminhada, corrida, curvas, antecipação, salto, queda,
   aterrissagem, reação, refeição, banho, sono e carinho. Medir registro da
   silhueta, pés, cauda, asas e orientação por grupo de poses. Não substituir
   arte aprovada por poses incompatíveis. Onde necessário usar rig 2D/mesh
   para interpolar; exigir revisão de animação no dispositivo.
2. **Minijogos de ação** — Disparada, Ilhas, Asas, Obstáculos, Alvos:
   rotas autorais, introdução demonstrada, checkpoint físico, perigos de
   leitura antecipada, finais de etapa claros e novos obstáculos por bioma;
   controlar aceleração, recuperação ao errar e resposta tátil.
3. **Minijogos de habilidade** — Estrelas, Caça, Memória, Ritmo, Alquimia,
   Mosaico, Portais, Cristais e Lanternas: regras que evoluem, metas
   individualizadas, conjuntos de peças pintadas, níveis curados e
   progressão que não depende de apenas acelerar o cronômetro.
4. **Competições** — Runas, Orbes e Tempestade: identidade, contrajogo,
   inteligência dos rivais, controles multidirecionais, indicadores de
   estado e recompensas compreensíveis. Manter o modo online compatível.
5. **Casa Viva**: nascimento em sequência de ações, movimentos com transições,
   reações contextuais, sons específicos de ação e espécie, acessórios e
   decoração úteis. Preservar o layout e o cuidado existentes.
6. **Áudio e acessibilidade**: Foley original por evento, variações de
   vocalização, níveis independentes, modo de movimento reduzido e
   contraste para perigos. Testar pausas e interrupções do Android.

## Critério de aceite para cada bloco
- Design: objetivos claros antes da partida e progresso visível durante jogo;
  falhas explicam a consequência e permitem tentar novamente.
- Gameplay: ao menos um percurso completo por etapa sem atalhos de teste;
  aferir jogabilidade real em celular de entrada e intermediário, não apenas IA.
- Assets: não usar marcador geométrico provisório no lugar de objeto
  importante; sprites isolados, pivôs registrados e tamanho coerente.
- Estado: teste de salvar, restaurar, desbloquear e não duplicar prêmio.
- Performance: medir tempos de quadro e carregamento no aparelho físico.
- Visual: capturas de briefing, fase, impacto, transição, vitória e derrota;
  verificar conteúdo cortado em telas estreitas.
- Publicar por blocos, com relatório de regressões e alterações pendentes.
