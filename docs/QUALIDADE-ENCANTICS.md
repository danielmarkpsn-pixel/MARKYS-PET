# Encantics — pesquisa de qualidade e plano de evolução
Atualização v0.45. O objetivo não é copiar personagens, cenários, sons ou níveis:
é estudar por que certos ciclos de cuidado, brincadeira e descoberta funcionam e
criar equivalentes originais no mundo dos Dracos.

## Referências de produto
| Referência | Aprendizado | Aplicação original proposta |
|---|---|---|
| [Tamagotchi Uni](https://tamagotchi-official.com/us/series/uni/news/02_86/) | Personalidades, reações a objetos favoritos, decoração | Preferências que mudam com fase, hábitos individuais, brinquedos que o Draco procura espontaneamente |
| [My Tamagotchi Forever](https://en.bandainamcoent.eu/tamagotchi/my-tamagotchi-forever) | Rotina de higiene/sono, exploração e evolução por cuidado | Casa com objetos ativos, trilhas, praça; diferentes histórias por geração e lembranças da partida |
| [Pou](https://play.google.com/store/apps/details?id=me.pou.app) | Personalização e brincadeiras rápidas em um pet familiar | Sessões touch rápidas, entrada em um toque e cartas de desafio com regras claras |
| [My Talking Tom 2](https://outfit7.com/blog/news/talking-tom-teams-up-with-rovios-angry-birds-for-an-epic-crossover-event) | Eventos especiais e modalidades variadas | Semanas de festival dos Dracos, desafios de domínio elemental e partidas com IA local |
| [Neko Atsume](https://play.google.com/store/apps/details?id=jp.co.hit_point.nekoatsume) | Encontros por alimento/brinquedo, visitas raras, álbum | Visitantes raros ligados a clima, decoração e comportamento; fotos voluntárias com lembranças da geração |

## Motor e recursos técnicos
- Manter Godot: o jogo já conta com 17 minijogos, 51 níveis, sprites, controles
  touch, sensores, save e testes. Migrar agora para outro motor seria reescrever
  boa parte do produto e não garante mais naturalidade.
- [Godot AnimationTree](https://docs.godotengine.org/en/stable/tutorials/animation/animation_tree.html):
  experimentar blends de animações para repouso, caminhada, corrida, salto,
  pouso, susto, medo, fome e recusa; eventos sincronizados com pés, mandíbula e asas.
- [Cutout/Skeleton2D](https://docs.godotengine.org/en/stable/tutorials/animation/cutout_animation.html):
  prototipar um único Draco com membros independentes e IK para pés/patas;
  preservar os desenhos e silhuetas exclusivos. Só expandir a todos depois de
  comparar com as animações atuais no aparelho.
- [Audio buses](https://docs.godotengine.org/en/stable/tutorials/audio/audio_buses.html),
  [áudio aleatório](https://docs.godotengine.org/en/stable/classes/class_audiostreamrandomizer.html)
  e [efeitos](https://docs.godotengine.org/en/stable/tutorials/audio/audio_effects.html):
  separar música, efeitos e criatura; variar gravações reais, reduzir música
  durante as vozes e evitar picos de volume.
- [Profiler Godot](https://docs.godotengine.org/en/stable/tutorials/performance/cpu_optimization.html):
  medir CPU, GPU, memória, bateria e FPS em aparelhos Android de entrada e iPhone.
  Objetivo proposto: 60 FPS no aparelho capaz, resolução adaptável e modo econômico.
- Alternativas pesquisadas: [Unity 2D Animation](https://docs.unity3d.com/es/current/Manual/com.unity.2d.animation.html)
  tem ferramentas de rig de sprites; [Defold](https://defold.com/) usa Lua e
  possui motor compacto multiplataforma. Ambas exigiriam migração de lógica,
  testes, pipeline e integração Android. Não há bloqueio técnico que justifique
  abandonar Godot hoje.

## Implementado na v0.45
- Três peças musicais originais (lar, arcade, descanso), processadas em loops
  Ogg Vorbis estéreo; duas fontes persistentes para crossfade de música.
- Música reduzida enquanto o Draco vocaliza ou interage com alimento; sem música
  no estúdio de eco, em segundo plano ou sob mudo. Preferência de música salva
  independentemente. Todos os sons ainda têm mudo geral.
- 18 efeitos CC0 Kenney Interface Sounds com licença embutida, mais duas amostras
  de mordida originais. Pools sem repetição imediatamente consecutiva e feedback
  apropriado a clique, seleção, ação de objeto, acerto, erro e passagem de local.
  Os 16 arquivos anteriores, vozes e Foley de cuidados procedurais são mantidos.
- Crossfade de 340 ms entre locais, preservando o cômodo inteiro anterior até
  a próxima cena estar construída; bloqueio temporário de toques; caminhada de
  saída/entrada nos quartos mantida. Não animar a tela inteira novamente por
  ajustes internos como seleção de objeto ou preferências.
- A música não reinicia ao navegar no mesmo contexto. Sem alterações em crescimento,
  economia, regras de cuidado, dados de progresso ou funcionalidades online.
- Amostras de uma tomada adicional não cumpriram o nível/isolamento requerido,
  por isso foram descartadas. Validação auditiva em celular permanece necessária.

## Ordem de implementação sugerida
1. **Draco expressivo e orgânico:** rig por espécie, cauda e asas com atraso
   controlado, pés fixados ao chão durante apoio, respiração, olhar e pupilas,
   mandíbula e alimentos com contato, bocejo, tropeço, espreguiçar,
   antecipação/recuperação de saltos. Sem esticar o sprite inteiro.
2. **Casa e mundo que respondem:** amortecimento de câmera sem prejudicar toque,
   camadas de profundidade e oclusão, iluminação dia/noite, partículas locais,
   janelas, tapetes, portas e objetos com respostas e sons próprios; trajetos
   até os objetos em vez de teleporte.
3. **Biblioteca sonora próxima de estúdio:** mais vocalizações por espécie/idade,
   choro, sorriso, resmungo, ronco, respiração, diferentes pisos, água/espuma e
   alimentos, paisagens sonoras por ambiente e loops longos. Efeitos curtos em
   WAV mono e trilhas em Ogg. Verificar licença de cada arquivo e gravar
   sons autorais sempre que possível. Ajustar em fones e alto-falante do celular.
4. **Qualidade dos jogos antes da quantidade:** testar cada modalidade com
   toque real, função de pausa, início explícito, feedback de acerto/erro,
   curvas de desafio e cenários próprios, tutorial visual e pontuação inequívoca.
   Rejeitar jogos que se repetem. Novas originais: corrida de obstáculos em
   dupla, corrida de revezamento por cristais, orbes cooperativas e trilha de
   memória com sinais elementais.
5. **Vínculo de longo prazo:** adolescência, hábitos por histórico de cuidado,
   despedida com álbum de lembranças e novo ovo; visitantes raros e eventos
   offline não obrigatórios, sem pressão diária ou perda econômica artificial.
6. **Lançamento móvel real:** medir sensores, latência touch, áudio, uso de
   memória, permissões e retomada em diferentes aparelhos; verificar exportação
   iOS no ambiente Xcode disponível. Preservar caminho offline e privacidade.

## Critério de aceitação
Em aparelho: sem música ou efeitos durante gravação; voltar da permissão do
microfone na mesma sessão; sem clique duplo, tela piscando ou Draco deitado
migrando para outro cômodo; volume equilibrado; 20–30 minutos de brincadeira
sem travamentos. Gerar APK e executar lista de testes apenas quando solicitado.
