## v0.61 — Bola, profundidade e movimentos da casa

- 72 poses pintadas em seis atlas: três faixas de crescimento, seis espécies, quatro quadros exclusivos de preparação, pata erguida, chute e recuperação. Malhas de interpolação com correspondência medida, sem duplicar silhuetas.
- Cinco bolas ilustradas e um efeito de grama, física real de restituição, atrito, rolagem, colisão contínua e som de contato associadas à superfície. A bola acompanha o plano de profundidade e o Felidraco se aproxima da posição real, olha, chuta e aguarda a devolução.
- Projeção, sombras e ordem de desenho em profundidade, limites físicos por cômodo e materiais distintos no centro e nas bordas da área de circulação.
- Teste automatizado da física, 72 quadros e sequência real de contato; captura de cada fase e de cinco cômodos no CI. Ajuste do encerramento das capturas das Expedições e do jardim para permitir a liberação de áudio e recursos.

## v0.60 — Jardim vivo e banho com contato

- 24 quadros de oito cultivos, mais vaso, sementes, regador e cesta ilustrados. Estados reais de semente, broto, sede, flor, fruto e colheita; tempo e inventário preservados.
- Os três canteiros aparecem no jardim da casa e abrem a ficha correspondente ao toque. Transições de plantio, rega e colheita não repetem transações.
- Entrada e saída da banheira com preparação, poses reais de salto, oclusão da borda, respingo no contato e secagem após pouso. Troca de cômodo aguarda o fim do cuidado.
- Teste de regressão de cultivo e trajetória de banho.

## v0.59 — Expedições Míticas
- 15 etapas solo autorais, com desbloqueio sequencial, objetivos específicos, até três estrelas por etapa, melhorias persistentes e bônus sem repetição.
- Pico: distância e ondas de pedras com ritmo, abertura e material distintos.
- Guardião: preserve a quantidade de cristais após o tempo mínimo; corrente, frequência de itens e velocidade crescem conforme a etapa.
- Voo: sequência de correntes aprendível, velocidade e intervalos próprios; metas de esquiva, vidas e tempo.
- Nove objetos ilustrados: variedades de pedras, 2 power-ups, portal e 3 troféus. 18 poses traseiras novas: repouso, passada, ápice. Seis cenários adicionais completos, um ambiente próprio por etapa.
- Progressão local, sem alterar protocolo multiplayer ou backup em nuvem. Não substitui o modo livre.
- Teste de todas as etapas com controlador de QA, validade de metas, desbloqueio, persistência e recompensas sem duplicação.

# v0.58 — Casa Viva, controles e Arenas Míticas
- Nascimento com luz no ninho, pouso mais legível, saudação por elemento e indicação de quando o ovo pode ser aquecido de novo.
- Primeira visita com convite opcional para acariciar; casa com valores visíveis e uma área única para instruções, resultados e alertas.
- Preferência local de movimento reduzido para a casa e o nascimento. Arte original, economia, regras de cuidado e formato do save preservados.
- Nome e confirmação na metade superior; ajuste para teclados mais altos e preservação do texto digitado.
- Seis novos fundos por fase com transições, correntes em perspectiva, pedras com aceleração, giro gradual do guardião, multiplicadores/armadura alternados, in-betweens originais na arena e nomes elementais na Copa.
- Homologação Android: comparar com v0.57, percorrer nascimento e cinco cômodos em modo avião, com e sem som/movimento reduzido, e conferir toque, teclado e retomada em aparelho.

# v0.57 — Felidracos e retorno ao visual original
- Felidracos é a identidade oficial das criaturas felinas com características dracônicas, em toda a interface, espécies, tutoriais e catálogo.
- Retorna à arte original e às animações específicas de caminhada, salto, repouso e corrida, preservando a biblioteca de poses por espécie e fase de crescimento.
- Mantém nascimento com a tampa do ovo, balões de conversa, Foley, física, fases, joystick, nomes dos rivais e desafios da v0.56.
- Mantém dados, identificadores internos, nomes personalizados e recordes. Os atlas experimentais ficam no histórico de desenvolvimento e não são exportados no APK.

# v0.56 — Dracos, nascimento e Arenas Míticas
- Seis espécies remodeladas em arte original: focinho reptiliano, escamas, chifres, asas e cauda; versões juvenil, madura, repouso e traseira.
- Nascimento em seis segundos: ovo trinca em três etapas, tampa tomba, filhote emerge, explora, emite seu primeiro som e salta.
- Biblioteca Blender com curvas articulares de caminhada, salto, voo e repouso; Godot aplica deformações locais às ilustrações 2D.
- Seis efeitos de criatura contextualizados, com variação por espécie e idade; balões de conversa vinculados às necessidades e aos toques.
- Guardião: corrente perigosa em repouso e durante o giro, impacto com perda de cristais, salto/armadura, itens exclusivos e duração no HUD; rivais nomeados por espécie.
- Pico: joystick direcional, câmera mais suave, pedras com aceleração progressiva e três regiões de altura.
- Voo: corrente vermelha baixa (pular), amarela alta (abaixar), colisão vertical, asas e profundidade de voo, três fases.
- Fases nomeadas nas 17 estações, evolução por recorde/partida conforme as regras de cada jogo e cenários por nível.
- Mantém saves, economia, recursos locais e rede pública desativada. Requer playtest em celular real.

# v0.55 — Nascimento, dispensa, banho, som de verdade, compartilhar, layout
- Lote 2: glifo losango em código fora das telas (brasão e ícones ilustrados esmalte/ouro), medalhas Bronze/Prata/Ouro ilustradas, troféu alado da Copa, Jornada com mapa/bússola, símbolos elementais viram cristais ilustrados.
- Nascimento encenado: rachaduras ilustradas em 3 estágios, casca abre em duas metades sem buraco negro, Draco empurra, pisca, boceja/espreguiça com primeiro som e salta pra fora olhando pra câmera.
- Comida sai da dispensa ilustrada ao lado do Draco: portas abrem, item voa em arco até a boca, refeição de sempre. Banho: pula pra dentro da banheira com splash, chuveiro sobre ele lá dentro, sai e balança se secando com gotas voando.
- Som refeito com gravações CC0 (OpenGameArt/Freesound, fontes em docs/SONS-FONTES-E-LICENCAS.md): voz de criatura fofa por espécie/fase/emoção, Foley e UI sem apito nem estoque Kenney.
- Compartilhar conquistas/resultados/foto/Eco: cartão ilustrado 1080x1350 sem nome nem dado da criança, confirmação com prévia; ponte pra folha nativa Android pronta em fonte, falta compilar plugin e testar no aparelho (fallback salva arquivo e copia legenda).
- Layout refinado tela a tela: patinha de saudação no lugar da mão cartoon, Jornada legível, chips fora do título, alvos de toque maiores, textos sem corte.
- Online das Arenas: caminho de teste local/Wi-Fi pronto e capacidade medida (~50 salas simultâneas saudáveis por instância; relatório no pacote). Público continua desligado até decisão de hospedagem.
- Mantém dados, recompensas e gameplay da v0.54.

# v0.54 — Objetos ilustrados nos minijogos (lote 1)
- Seis objetos principais que eram desenho em código viram arte ilustrada do reino: anel do Asas de Aurora, pista vulcânica da Trilha, campo/gols/orbe do Orbe do Eclipse (placar sem emoji), zona e explosão do Refúgio da Tempestade com escudo ilustrado no HUD, círculo rúnico do Domínio das Runas e portal vórtice da Dança dos Portais com coração de cristal nas vidas.
- Só desenho trocado: gameplay, hitbox, tempos e controles intactos. Mantém dados, recompensas e demais modos da v0.53.

# v0.53 — Controle rápido nas Arenas Míticas
- Velocidade do Draco nas três provas de 115 para 155 px/s (iguala a Copa), aceleração 950 e frenagem 1.100: cruzar o Pico das Escamas cai de 3,18 s para 2,36 s e a virada de direção de 0,38 s para 0,32 s. CPU usa a mesma velocidade.
- Joystick com velocidade cheia aos 26 px de arrasto (era 38), zona morta menor e curva de resposta: meio arrasto agora anda 92 px/s, não 57.
- Pico: pedra nasce mais longe mantendo o tempo de reação; atordoamento do acerto de 0,76 s para 0,55 s. Voo/Guardião: pulo 0,72 s e abaixar 0,65 s na mesma altura; toque durante a ação enfileira e executa no pouso, sem ser ignorado.
- Rodapé de versão lê a versão do projeto (estava preso em 0.50). Mantém dados, recompensas e duração das provas da v0.52. Sensação final pede playtest em aparelho real.

# v0.52 — Capas próprias em todos os minijogos
- Oito capas ilustradas próprias (sem texto, Draco em destaque, espécies variadas) completam os 17 minijogos ativos: Caça às Estrelas, Chuva de Estrelas, Pares Encantados, Melodia dos Dracos, Oficina Alquímica, Mosaico Celeste, Dança dos Portais e Disparada dos Cristais. Nenhum minijogo ativo usa mais fundo compartilhado como capa.
- Mantém dados, recompensas, controles e demais modos da v0.51. Playtest em aparelho real ainda necessário.

# v0.51 — Capas próprias e controles com folga
- Nove capas ilustradas próprias (sem texto, Draco em destaque) substituem o fundo compartilhado e o ícone desenhado em código: Ilhas do Céu, Asas de Aurora, Trilha Vulcânica, Rajadas Elementais, Festival das Lanternas, Cristais do Reino e as três provas da Copa (Domínio das Runas, Orbe do Eclipse, Refúgio da Tempestade), no card do Salão, no detalhe e na lista da Copa. Registro expansível em `scripts/game_covers.gd`.
- Controles com folga pra mão de criança em 10 jogos: Mosaico (peça acima do dedo, snap generoso, soltar fora não pune), Alquimia, Asas e Trilha (buffer de toque, hitbox generosa), Ilhas (pouso com margem), Chuva de Estrelas (hitbox assimétrica, arrasto relativo), Dança dos Portais (janela maior, quase-acerto sem perder vida), Lanternas (coleta/entrega com margem, chama derruba só 1 lanterna), Rajadas (mira acima do dedo com snap, cancelar tiro, buffer) e Cristais (margem de borda, resposta no press, buffer durante animação).
- Mantém dados, recompensas e demais modos da v0.50. Controle de verdade ainda pede playtest em aparelho real.

# v0.50 — Disparada dos Cristais reconstruída
- Câmera em perspectiva 2.5D, curvas suaves, pavimento contínuo com textura espelhada, acostamentos, neblina de distância e três ambientes originais: cascatas, bosque âmbar e cavernas.
- Oito novos sprites exclusivos: rocha mineral, fissura de fogo, raízes espinhosas, arco dos dragões, cristal, escudo, ímã e poste com lanterna.
- Uma única projeção alinha a pista, sombras, obstáculos, itens e a posição de colisão. Objetos não coletados seguem para trás do Draco em vez de desaparecer na linha de contato.
- Resposta direta ao toque, troca de faixa com aceleração/desaceleração suave, salto com buffer, mergulho progressivo para iniciar deslize, redução temporária da velocidade após colisão e alertas contextuais nas primeiras provas.
- Acostamentos com objetos em profundidade, passos e pousos associados ao movimento, ritmo de geração revisto, trajetórias de cristais para valorizar atalhos arriscados e painel em tela cheia. Materiais com mipmaps e níveis de detalhe da estrada.
- Testes de perspectiva, toque real sintetizado, retenção dos obstáculos, colisão, transições de salto/deslize e corridas automatizadas em três níveis e 30/60/120 Hz; quatro capturas de diagnóstico.
- Mantém dados, recompensas e demais modos da v0.49. Ainda é necessário playtest em Android/iOS real.

# v0.49 — Cuidados e jogabilidade tátil
- Aceleração, giroscópio e gravidade desligados; quedas cômicas acionadas por cutucadas consecutivas, com aviso, recuperação e cooldown.
- Banho interativo em quatro zonas, espuma persistente, enxágue explícito, jatos de água e higiene completa; sabão floral acrescenta alegria.
- Gravação de 30 segundos, drenagem do buffer de captura e limite de processamento ampliados. Privacidade local preservada.
- Salão com nove estações selecionadas e três Arenas Míticas destacadas; modos redundantes fora da vitrine e rotação diária, sem perda de recordes. Copa clássica preservada.
- Minijogos e Eco acessíveis independentemente das necessidades. Projeção sem desgaste; corrida não termina por fome/cansaço. Ações reais na casa continuam condicionadas aos cuidados.
- Controle da corrida com gestos encadeados, salto em buffer, direção imediata em arenas, comandos em metade da tela no voo e janela de ação compartilhada com o servidor.
- Ajustes de alcance dos saltos, voo, feedback sonoro contextual e interface. Testes de regressão atualizados e suíte dedicada de interação.

# v0.48 — Arenas Míticas
- Três provas originais: Pico das Escamas, O Guardião Acorrentado, Voo da Mamãe Draco.
- Artes próprias, animação localizada das asas da mamãe, pedras físicas, poses de salto/abaixar, quatro competidores, sinais antecipados e reações.
- CPU em três níveis sem alterar a física, relógio ou perigos dos jogadores; Voo termina apenas pela eliminação, não por tempo.
- Salas privadas WebSocket com simulação Godot autoritativa, máximo de quatro pessoas; endpoint público desativado até homologação.
- Tutoriais touch, comandos simultâneos para movimento e salto, pausa solo, classificação e recompensas solo sem modificar os registros da antiga Copa.
- Quatro efeitos sonoros específicos e biblioteca de Foley existente para demais impactos.
- Testes de regras, integração de interface, partida por dois clientes reais e dez capturas gráficas.

# v0.47 — Personalidade visual e oficinas encantadas

- Microposturas com ritmos não periódicos por espécie, olhares iniciados pelos olhos, inclinação localizada da cabeça, piscadas assimétricas suaves, respiração com inspiração/expiração e inércia de cauda, cristas, barbatanas e asas. Interrompem-se ao tocar, cuidar, caminhar ou dormir; adultos descansam entre gestos. Os 30 mapas anatômicos existentes preservam os pés e os pontos de cuidado.
- Seis cristais ilustrados de silhuetas diferentes e seis adereços originais (cartas, frascos com menisco, plataformas, altar, encaixes e medalhões), usados em diversas provas. Cartas em 4×3, frascos com quatro camadas internas e sinais, alvos e encaixes legíveis.
- Disparada e Trilha com novos quadros traseiros de salto e deslizamento para as seis espécies, escala comum e âncoras nos pés; eliminação de polígonos degenerados na perspectiva do horizonte.
- Dissolução do cenário durante a subida de nível das provas de ação, preservando tabuleiro, interação, pontuação e tempo; a Disparada mantém seus biomas por distância. Foley contextual: virar carta, trocar cristal, escolher frasco, girar/encaixar peça, recolher/depositar lanterna. Sem novas trilhas nesta etapa.
- Testes de geometria, 30 formas, seis personalidades, transição durante partida e captura gráfica. Multiplayer público continua desativado até o playtest em aparelhos reais. APK não gerado.

# v0.46 — Nascimento, descanso, níveis e corrida em profundidade

- Incubação de 60 segundos ativos, antecipação de 3 s por aquecimento a cada 5 s; migração proporcional de ovos antigos. Nascimento narrado com ruptura da casca superior, cabeça espiando, salto e pouso sobre o ninho.
- Sono alinhado ao colchão; minijogos com projeção mágica sem despertar ou esgotar o Draco, mantendo recompensas e recuperação.
- Tutoriais individuais antes e durante as 17 modalidades, níveis automáticos em 10 provas compatíveis, evolução na próxima partida em desafios de tabuleiro e competição. Corrida e obstáculos em perspectiva com sprites traseiros e adereços próprios.
- Inclinação moderada com reação de equilíbrio, quedas reservadas a agitação repetida; três efeitos sonoros originais.
- Teste HTTP local de dupla com dois clientes Godot, cadastro, amizade, convite, expedição e duelo completos, verificação de turnos e ações concorrentes. Serviços públicos continuam protegidos por flags de lançamento.
- APK manual; ainda é necessário teste físico em Android/iOS.

# v0.45 — Identidade sonora e transições contínuas

- Três trilhas instrumentais originais, loops Ogg com música do lar, arcade e descanso. Crossfade persistente, volume reduzido durante vocalizações e cuidados, silêncio no estúdio de eco e em segundo plano; mudo independente para música e geral para sons.
- 18 efeitos CC0 Kenney documentados + duas amostras de mordida autorais; 36 arquivos de efeitos no total, preservando os anteriores e as vozes procedurais. Escolha sem repetição consecutiva, com ações de interface, transição, confirmação e erro específicas.
- Dissolução de 340 ms preservando a cena anterior inteira, não só a arte do cômodo. Entrada/saída caminhando permanece; tela não reanima durante atualização interna. Escudo de toque só durante transição.
- Testes de áudio, preferências, continuidade e ciclo de vida; teste gráfico CI. Pesquisa e plano em [docs/QUALIDADE-ENCANTICS.md](docs/QUALIDADE-ENCANTICS.md). APK continua manual.

# v0.44 — Praça dos Dracos e Copa persistente

- Praça ilustrada com visitantes IA e residentes disponíveis, estágios reais, locomoção suave por toque, visitas à fonte, flores, sinos e banco, cumprimentos e troca física de passes. Sem chat, rede, moeda ou XP extra.
- Cada visita respeita saúde, fome, sono e cansaço. Caminhada consome energia e fome pela distância real; contato social positivo tem intervalo de 30 segundos. Novo efeito original de cumprimento; outros objetos usam efeitos físicos existentes.
- Copa salva por residente/geração, preservando a ordem e as provas concluídas; reconstrução da classificação sem novas recompensas, títulos e histórico pessoal. Arquivos v10 antigos permanecem compatíveis.
- Testes de integração, prévia da praça e da copa retomada. O APK continua manual.

# v0.43 — Copa dos Dracos

- Arena offline com quatro Dracos, locomoção física, adversários IA e três provas originais: Domínio das Runas (território), Orbe do Eclipse (duplas e gols com física), Refúgio da Tempestade (sobrevivência e áreas antecipadas).
- Controles touch, três níveis por prova, quatro novas ilustrações de arena, reações sonoras reaproveitando efeitos originais, regras claras de pontuação e empate.
- Copa de três provas com mesmos competidores, ordem variada e classificação acumulada. Sem taxa, apuração duplicada ou recompensa por abandonar. Provas concluídas mantêm recordes e recompensas normais; progresso intermediário da copa é de sessão.
- Balanceamento após simulações de partidas completas: IA alterna runas em disputas prolongadas, orbe recebe impulso de liberação apenas quando preso, chute tem breve proteção de contato com o próprio jogador e esquivas reais rendem bônus. Troféu próprio, metas com tempo exato e gols mais legíveis.
- Cinco categorias, 17 minijogos e 51 níveis. Testes de integração da arena e copa, arquivo compatível e prévia gráfica CI. APK continua manual.

# v0.42 — Casa viva e aventuras elementais

- Interação com móveis e objetos, profundidade, banheira com borda em primeiro plano, luz e água persistentes durante a sessão; saída de cômodo com despertar e caminhada antes da transição.
- Salto por deslize vertical ao soltar, sem arraste/arremesso corporal; irritação temporária por toques rápidos; redução de deformações globais.
- Sensores ativos por padrão com migração de preferência e indicação de sinal. Filtro independente de aceleração e rotação, queda após agitação repetida.
- Cinco novas provas com controles touch, colisões, três dificuldades reais, recordes e seis comportamentos de rajadas. Salão com 14 modalidades e 42 níveis; oito novos efeitos originais.
- Testes de integração para gestos, cenário, sono, banheira, sensores e todas as provas; APK permanece manual. Validação física em aparelho ainda necessária.

# v0.41 — O mundo em movimento

- Nove estações distintas: Bosque Saltitante, Jardim de Runas e Fusão de Cristais deixam o salão; atalhos antigos abrem Disparada ou Cristais do Reino. Recordes e saves históricos são mantidos; rotação diária e medalhas usam o catálogo ativo. Treino de arena exibe somente modalidades vigentes.
- Três níveis por modalidade, desbloqueados com marcas de bronze e prata por elemento. Mudam tempos, velocidade, janela de precisão, problemas alquímicos, peças de mosaico, sequências e meta/orçamento do puzzle. Cartões e seletor de nível ilustrados.
- Seis novos ambientes originais e mudança de bioma por dissolução. Gestos nativos de um dedo em todos os nove jogos, com proteção contra duplo evento, toque para pular, deslize para abaixar/desviar e arraste físico de frascos e peças. Teclado somente opcional.
- Sete efeitos Foley originais editados e normalizados para cristal, impacto, transferência, encaixe, rachadura, eclosão e asas. Sons de interface mais discretos; voz elemental e notas do jogo musical preservadas.
- Ovo apoiado no ninho, casca rachada com pedaços em textura original, salto e aterrissagem do bebê, nomeação no mesmo ambiente. Incubação e animação pausam fora do aplicativo, sem duplicar adoção.
- Transição entre cômodos preserva a cena anterior e dissolve para a próxima, com caminhada de chegada do Draco. Sem mudança da economia, ritmo de crescimento, formato de save ou compilação automática.

# v0.40 — Cuidados com contato e vida própria

- Banho manual calcula o deslocamento do sabonete sobre torso e patas, constrói espuma localizada, revela a limpeza visual por região e finaliza com breve enxágue antes de aplicar o cuidado. O automático segue uma sequência de passadas em regiões do corpo, sem órbita artificial. Sons de esfregar, enxaguar e pluma são Foley original, emitido durante o contato.
- A pena reage a passadas reais no flanco, com inclinação, boca e olhos que variam por elemento, idade e vínculo. Cansaço e indisposição continuam bloqueando recreação. O cristal segue uma aproximação e canaliza efeitos elementais próprios, sem recompensa antecipada.
- Objetos mantêm a posição relativa ao dedo ao serem pegos; retornam pelo ar em trajetória curta e suave, com rotação baseada no movimento, e arremessos parados perdem impulso. Toques rápidos e arrastes no chão atualizam uma única ordem, evitando reiniciar a hesitação adolescente. Ações incompatíveis são recusadas; ao trocar de cômodo ou pausar, cuidados em andamento são cancelados sem gastar item ou moeda.
- Biscoito em estágios de mordida, tigela e frasco em quatro níveis ilustrados, arte compartilhada na despensa. Líquidos usam goles próprios, inclinação em torno da borda real do recipiente e retirada antes do próximo gole; remédios e refeições são consumidos somente na conclusão aceita. A abertura da boca e o gesto permanecem sincronizados.
- Transição de descanso com postura preparatória, movimento na cama, luz gradual e despertar após voltar ao chão. Emoções cotidianas usam a malha viva em vez de quadros estáticos e ícones repetidos; as poses especiais de equilíbrio permanecem.
- Cristais do Reino aceita deslizes longos como uma única troca de peças vizinhas, sem repetir ação no fim do toque. Mosaico Celeste aceita arrastar a peça, destaca encaixe e cancela o gesto ao pausar. Medidores interrompem animações antigas para evitar concorrência de tweens.
- Botões compactos reorganizados em duas faixas (ícone e rótulo), com medição de fonte para evitar cortes. Instruções nomeiam o item em uso e não ficam atrás do aviso de necessidade durante o cuidado.
- Novos testes de seis espécies, cinco fases, economia, cancelamento e controles; sem mudanças de crescimento, rede ou formato de save. Nenhum APK solicitado nesta atualização.

# v0.39 — Cristais do Reino e refinamento do arcade

- Novo puzzle original de troca e combinação de cristais: tabuleiro 7×7, seis elementos com formatos próprios, 18 jogadas válidas, animação de troca, cascatas, poderes por quatro/cinco peças ou cruzamentos, renovação de tabuleiro sem saídas e medalhas por elemento. Sem penalidade por tentativas inválidas e sem cronômetro.
- Quatro ambientes ilustrados originais, movimento do Draco real na captura e corrida, saltos com preparação/aterrissagem, obstáculos variados e cristais aéreos, alvos animados, memória com cartas virando, ritmo e portal com elementos próprios. Runas caem, essências fluem, fusões têm transição, e o mosaico sinaliza encaixes possíveis.
- Antecipação suave ao aproximar uma fruta da boca (quando o Draco aceita comida), modulada por elemento e idade; mordidas, sons e custos continuam somente durante uma alimentação aceita.
- Abertura visual MARKYS / Encantics substitui a imagem padrão Godot. Permissão de microfone Android tratada como suspensão temporária; retorno sem reiniciar, novo toque explícito para gravar, tentativas limitadas de abrir captura, liberação imediata e descarte em pausa real.
- Testes de permissão, jogo completo e persistência. APK Android de desenvolvimento solicitado; nenhuma mudança de servidor, chave de publicação, crescimento ou regra de proteção infantil.

# v0.38 — Brincadeira de troca de passes

- No jardim e na sala de brincadeiras, arrastar e soltar a bola inicia um turno completo: observar o objeto, prever sua trajetória, aproximar-se pelo chão, apoiar as patas antes da devolução e acompanhar a bola física com os olhos. A direção do passe considera a posição em que o jogador pegou a bola.
- A preparação usa a malha original do corpo e do rosto; depois do contato real, o Draco faz uma curta expressão e convida para outro passe. Um som original de contato acompanha a patada e um aro discreto indica a bola quando chega a vez do jogador. Idade e elemento variam tempo de observação, velocidade, força e vocalização; adultos brincam de forma mais tranquila.
- Um único contato por arremesso concede a alegria e cobra os custos de cuidado existentes. A bola não é teletransportada, a rodada expira se escapar, e o Draco não corre indefinidamente para acumular recompensas. Sono, indisposição, fome, cansaço, toque, troca de objeto e pausa podem interromper a rodada.
- Sem migração de save, alteração de crescimento ou ativação de serviços online. Nenhum APK gerado.

# v0.37 — Emoções em movimento

- Pedidos contextualizados por fome, sujeira, companhia, tristeza, indisposição e cansaço: olhar antecede a vocalização, com boca, cabeça, postura e recuperação coordenadas.
- Cada resposta considera a intensidade da necessidade, os seis temperamentos, a idade e o vínculo; adultos têm vocalizações de companhia mais suaves.
- Recusas diferentes por saciedade, indisposição, sono ou fome; moedas e estoque não geram sofrimento. O toque, novos cuidados, pausa e recuperação cancelam performances obsoletas.
- Banho, alívio, descoberta mágica, despertar, comemoração e sabor desagradável têm sequências visuais próprias; hesitação adolescente preserva o caminho solicitado.
- Geração de APK somente sob solicitação, por execução manual ou marcador explícito `[build-apk]`.

# v0.36 — Caderno de convivência e personalidade individual

- Cada Draco aprende preferências próprias e reversíveis na convivência: sabores aceitos, minijogos concluídos, maneiras de brincar e cantinhos do lar.
- A preferência modifica a distribuição de intenções, a curiosidade pelo alimento e pela bola, a saudação e o ritmo de conforto; a confiança reduz ligeiramente a hesitação adolescente após carinho familiar.
- Diário → Meu Draco: quatro preferências descobertas naturalmente, sem metas, recompensas ou exigência de presença diária.
- Saves v10 anteriores continuam compatíveis (campo opcional), o backup local inclui hábitos, o esquema de backup online foi preparado em ambos os validadores e a rede permanece desativada. O próximo Draco começa sem memória emprestada.
- Preferências só aprendem com experiências reais e aceitas; visitas exigem 35 s acordado e saudável, interações têm intervalo de 12 s por residente. Nenhuma aprendizagem offline ou punição por ausência.

# v0.35 — Evolução 50% mais rápida e intenções naturais

- Marcos de crescimento reduzidos à metade: 1h30, 10h, 27h30 e 60h de convivência ativa. Jornada voluntária após 100h. Incubação permanece em três minutos.
- Idades antigas não são reduzidas; a nova escala apenas muda a fase alcançada. A migração v7–v9 de ritmo rápido preserva a fase e sua fração na escala atual. Contagem de horas reais mantém o limite histórico de 200h; atingir 100h não interrompe a convivência.
- Planejador autônomo ponderado por espécie, idade, vínculo, ambiente e objeto presente. Caminhar, assinatura elemental, investigar/farejar, se alongar, olhar ao redor e cumprimentar, sem repetição imediata.
- Aproximação do objeto pelo chão e olhar dirigidos ao objeto real. Expressões de farejo, alongamento, observação e saudação usam a malha facial/corporal e os sons existentes; interação, cansaço, sono e pausas as interrompem. Não consomem itens nem concedem recompensas.
- Sem mudança de permissões, servidor, progressão por XP ou segurança dos cuidados. Nenhum APK gerado.

# v0.34 — Convivência única e segura (29/12/2026)

- Removidas as opções de modo criança/clássico. Incubação única de três minutos e fases de crescimento em 3/20/55/120 horas ativas; sem crédito por ausência ou autosave.
- Fome, higiene, cansaço e indisposição continuam reais e recuperáveis. Saúde tem piso seguro, vínculo não cai por ausência e nenhum Draco é perdido por negligência. Guardião protege os demais residentes e o retorno após pausa.
- Celebração da jornada às 200 horas é voluntária; continuar com o companheiro é a escolha padrão. O ovo de legado e o álbum permanecem.
- Migração local v7–v9 para v10 preserva fase e progresso dos saves antigos de ritmo rápido quando a preferência anterior é conhecida, e duração de ovos. Perda pendente antiga permite reencontro seguro.
- Preferências sem alternância de modo. A autorização pontual só se aplica a microfone, rede e compartilhamento; revogada ao sair ou enviar o app ao fundo. Restauração local exige confirmação. Backup válido nunca é substituído por um primário corrompido durante recuperação.
- Schema de cofre aceita v9/v10 e duração opcional do ovo. Funcionalidades online futuras permanecem desligadas; nenhum APK gerado.

# Encantics — Histórico de versões


## v0.33 — Disparada dos Cristais

- Novo minijogo de corrida infinita em três pistas, com perspectiva 2.5D e arte original de Encantics. O Draco da espécie, idade e fase reais corre, troca de pista, salta e se abaixa usando quadros existentes e malhas de interpolação.
- Cristais no chão e no ar, rochas, fogo, espinhos, arcos baixos, escudo e ímã. Geração contínua com passagem segura a cada onda, três biomas cromáticos e velocidade crescente limitada. Três vidas por partida; os danos são apenas da corrida, não matam o Draco.
- Gestos de arrastar nos quatro sentidos, botões grandes e teclado. Contagem regressiva, pausa manual/automática e retomada da mesma tentativa quando o app permanece aberto.
- Pontuação bruta sem teto de 20, distância, combo, recordes individuais por elemento e medalhas integradas a todos os onze jogos. Recompensa de uma moeda por cristal até 100, XP limitado a 150 por tentativa; desgaste real durante o jogo e retorno para cuidar se cansado ou com fome.
- Migração dos saves antigos com campos opcionais; validadores de backup local/servidor compatíveis. Rede permanece desativada conforme as condições existentes.
- Sem geração automática de APK.

## v0.32 — Livro da jornada e Trilhas Encantadas

- Novo livro acessível no lar: quatro capítulos permanentes e recompensas únicas (moedas e frutas). Objetivos usam cuidados, refeições, medalhas, vínculo, colheitas, exploração e descoberta de elementos. Cada objetivo leva à atividade correspondente; não há prazo ou punição por ausência.
- Seis regiões originais desbloqueadas por conclusão, quatro orientações de mapa por região e caminhos alternativos. O jogador escolhe casas adjacentes, recolhe três runas, pode encontrar um baú opcional e deve chegar ao portal antes de gastar os passos. Talentos dos seis elementos economizam movimento em seus terrenos, uma magia opcional recupera quatro passos usando dez pontos de magia, e a pista mostra a rota mínima. Todos os mapas são solucionáveis com qualquer Draco, inclusive o baú, sem gastar magia.
- Cada etapa utiliza o Draco e sua fase reais. A exploração consome energia, fome e higiene, respeita recusa por saúde/sono/fome e concede alegria, vínculo, XP, moedas, itens e medalhas somente ao chegar ao portal. Primeira conclusão tem bônus; repetir não duplica a primeira recompensa. As relíquias ficam na coleção da jornada.
- Uma trilha é salva com a posição, passos, runas, baú e dono da tentativa. Pode interromper para cuidar ou fechar o jogo e retomar depois. Troca de Draco não transfere a tentativa; perda/partida encerra apenas a trilha daquele companheiro. Saves locais antigos migram sem apagar dados; campo opcional nos validadores de backup.
- Dez minijogos ganham pausa explícita e pausa automática ao ir para segundo plano. O tempo e o tabuleiro congelam até o jogador continuar, sem reiniciar a partida. Crescimento lento, modo criança/clássico, cuidados e animações anteriores preservados.
- Sem publicação de servidor ou APK automático.

## v0.31 — Carinho, bocejo e satisfação

- Os Dracos bocejam espontaneamente quando estão acordados, com energia abaixo de 30%, sem necessidade urgente de tratamento e sem outra ação em andamento. A boca original abre, os olhos se fecham, a mandíbula relaxa e a voz acompanha a expiração. O bocejo não altera necessidades, XP ou estado de sono.
- Depois de finalizar uma alimentação, a reação é um pequeno movimento dos lábios e uma expressão de satisfação, com suspiro vocal próprio; não há mastigação repetida ou partículas encobrindo o rosto.
- Carinho direto na cabeça reconhece movimentos laterais curtos e inclina o Draco na direção do dedo. O vínculo, a espécie e a idade modificam a intensidade da reação; a alegria é contabilizada uma única vez ao soltar, respeitando o intervalo existente. Arrastar para cima continua levantando o Draco; segurar a barriga mantém as cócegas.
- Risadas, recolhimento, bocejos e carícias usam o mesmo desenho original da boca e da face. Interações cancelam expressões quando necessário, sem interferir no salto, no equilíbrio, no descanso ou na alimentação.
- Novos testes das 30 formas, áudio, gestos contínuos, interrupções, pausa e economia. Sem APK automático.

## v0.30 — Bocão na hora do NHAC!

- Removidas as duas sobreposições de focinho que pareciam bigodes. Trinta medidas próprias de lábio superior, largura, inclinação e mandíbula transformam a ilustração original sem copiar o pelo ou substituir o nariz. A abertura é ampla e intencionalmente cômica no instante antes da mordida.
- Quatro espécies expandem a boca, língua e dentes que já existem nos próprios desenhos. Leafy e Shadow, que têm um sorriso fechado, exibem somente a cavidade interna, com língua e pequenos dentes, sem nenhum aplique de focinho.
- A comida aguarda a abertura e aproxima-se no instante da mordida; o pet mastiga com uma abertura menor e fecha a boca ao recusar. Sons, recompensas e necessidades da v0.29 preservados.
- Validação da geometria entre a boca fechada e aberta nas 30 formas, além das verificações existentes. Sem geração automática de APK.

## v0.29 — Refeições e cuidados naturais

- Uma sequência compartilhada de aproximação, três mordidas, mastigadas e deglutição (ou dois goles e deglutição). A boca tem arte aberta e fechada própria das seis espécies, ajustada aos pontos anatômicos das 30 formas. O alimento se afasta a cada mordida para deixar o focinho visível.
- Maçã e seis alimentos elementais ilustrados, com porções mordidas. A refeição comum alterna visualmente as opções na sessão; o prato favorito usa a ilustração do elemento. Caldos, néctares e poções são bebidos, sem partículas de comida sólida.
- Sons originais de mordida crocante ou macia, mastigação, gole e deglutição seguem exatamente o relógio da refeição. Arrastar comida ou tocar no botão usa a mesma sequência; moedas e estoque só são debitados na conclusão, sem recompensa em caso de interrupção.
- Saciedade a partir de 95%: recusa com boca fechada, olhar desviado, movimento de negativa e devolução do alimento. Doença, energia abaixo de 30% ou fome abaixo de 18% bloqueiam brincadeiras intensas; carinho e tratamentos continuam. Caminhada, respiração e gestos ficam mais contidos com sono, e a velocidade volta ao normal com a recuperação.
- Testes de sincronização, 6 espécies, recursos, arraste, interrupções, recusa, recuperação e variedade. Sem alterações de rede ou APK automático.

## v0.28 — Passadas e aterrissagens refinadas

- 330 pares de poses medidos nas 30 formas, em 660 campos direcionais de correspondência. Uma malha de 169 vértices interpola a geometria entre os desenhos originais, com uma única textura por vez, sem patas ou rostos duplicados. O contorno e o apoio no piso são limitados para evitar distorções.
- Entrada e saída da caminhada proporcionais à velocidade física; a fase das patas depende da distância realmente percorrida. A recuperação ao parar não cria passos ou recompensas.
- Reversão com desaceleração, apoio das patas e pivô antes de acelerar na direção oposta. Ordens contrárias durante uma virada revertem a mesma transição.
- Preparação do salto em 100–115 ms, extensão no ar, preparação para pousar e recuperação disparada pelo contato real com o chão; arraste também entra progressivamente na pose suspensa.
- Preserva as piscadas, olhar, respiração, alimentação, crescimento, modos criança/clássico e progresso. Sem APK automático e sem alteração de infraestrutura.

## v0.27 — Dracos mais vivos

- Malha contínua 2D com oito pontos anatômicos específicos para cada uma das 30 formas originais. Respiração do peito, piscadas de ritmo variável (inclusive duplas), olhar com atraso natural, flexão do focinho ao mastigar e movimento secundário independente de asas, orelhas, barbatanas ou cauda.
- Filhotes mais ativos, adultos mais contidos; expressões integradas à energia, ao carinho e aos cuidados.
- Comida acompanha o focinho desenhado, em vez de uma posição fixa e uma boca genérica sobreposta. Partículas de comida saem da boca real.
- Suavização de entrada e saída dos gestos corporais, mantendo as poses ilustradas de caminhada, salto, pouso, sono e equilíbrio.
- Testes anatômicos, transições, cuidado e amostras de renderização das 30 formas. Sem mudança de progresso, economia, rede ou exportação automática.

## v0.26 — Comer e banho acontecem ao tocar

- Tocar em **Fruta** (ou no prato favorito e na poção) faz a ação: o item
  voa até a boca, o Draco come em três mordidas com farelos e corações, e
  a comida encolhe a cada mordida.
- Tocar em **Sabonete** dá o banho: o sabonete esfrega em volta do corpo,
  a espuma cobre o Draco e o brilho de limpo fecha a cena.
- **Cócegas** e **Cristal mágico** também acontecem ao tocar, com a pena
  dançando na barriga e o cristal girando brilhos sobre a cabeça.
- Arrastar os itens com a mão continua funcionando como antes.

## v0.25 — Itens vivos, portal e ritual do sono

- **Itens gerados:** bola-orbe, fruta, sabonete, poção, pena e cristal
  ilustrados no padrão do reino, no lugar dos desenhos em código.
- **Bola com física de verdade:** maior, quica mais, rola com atrito baixo,
  amassa ao bater no chão, deixa rastro de brilhos e sombra que encolhe
  com a altura. O Draco corre de verdade atrás dela (ritmo de corrida,
  mirando onde ela vai estar), pula pra alcançar bola voando perto, chuta
  com força variada e fica olhando pra onde ela vai mesmo parado; a
  perseguição dura enquanto a bola se move.
- **Troca de cômodo pelo portal:** as portas do reino com arco dourado e
  escamas se fecham, o emblema e o nome do cômodo brilham no meio e as
  portas se abrem no cenário novo — sem transição genérica.
- **Dormir com ritual:** ele anda até a cama, a luz baixa aos poucos,
  vaga-lumes acendem, Zzz sobem flutuando e um balão de sonho mostra a
  bola, uma estrela ou a cor do elemento dele.

## v0.24 — Menus com emblemas e fluidez

- **Ícones gerados do reino:** conjunto próprio de 16 emblemas em esmalte
  roxo/verde-água com ouro e gemas (cama/lua, tigela, banheira, muda,
  controle, coração alado, ovo, livro, pincel, câmera, engrenagem-gema,
  troféu, moeda do dragão, escudo da clínica, cesta de poções e cristal
  do eco), substituindo os glifos de linha desenhados em código nos menus:
  navegação dos cômodos, ações de cada cômodo, Coleção/Diário/Foto,
  moedas, ajustes, necessidades, rotina, Troféus, Ateliê e Preferências.
- **Fluidez:** toda tela entra com subida e fade curtos em vez de corte
  seco; botões respondem ao toque com amasso e retorno elástico; cômodo
  selecionado na navegação fica levantado; barras de necessidades e de
  crescimento deslizam até o novo valor em vez de pular.

## v0.23 — Passos de verdade

- **180 quadros de movimento:** quatro passos e duas poses de salto/pouso para
  cada um dos seis Dracos em todas as cinco fases (30 formas). A arte do
  filhote não é mais reutilizada durante a caminhada do adulto. A pose
  selecionada depende do percurso real, não de um relógio que continua
  rodando quando o animal para.
- Caminhada com aceleração/frenagem específicas por elemento e idade,
  redução ao chegar ao objetivo, virada sem colapsar a silhueta e limites
  que respeitam a largura de cada idade. Salto com antecipação, impulso
  único, pose no ar, contato efetivo com o chão e recuperação.
- O arrasto conserva a posição original do dedo no corpo; a soltura usa
  impulso limitado e perde velocidade quando o dedo fica parado. O
  tombinho por toque ou sensor espera a aterrissagem antes de iniciar.
- Renderização de um quadro coerente, sem sobrepor patas semitransparentes
  ou recortar o corpo em faixas. Poeira leve fica no ponto de contato do
  chão; as texturas de movimento são carregadas sob demanda (cache de
  quatro atlas).
- Testes de todas as formas, distância, freada, virada, salto, arrasto,
  retomada e cache, mais capturas e vídeo do movimento real. O modo criança,
  o modo clássico, o progresso, a economia e a Rede Encantada permanecem
  com suas regras anteriores. Nenhum APK é gerado por push.


## Versão 0.22 — Reino encantado e movimento vivo

- **Menus no template do reino**: fundo ilustrado do portal encantado em todas as telas, painéis em roxo crepuscular com degradê, filigrana dourada nos cantos, padrão de escamas de dragão e gemas; botões com moldura dourada dupla e gemas laterais. Minijogos na mesma paleta.
- **Movimento real**: ciclo de andar ilustrado em todas as fases de vida (antes só o filhote tinha quadros e os demais deslizavam parados), transição suave entre quadros, corpo vivo com deformação ondulante (cabeça, asas e cauda balançam), virada sem corte, inclinação ao acelerar, esticar no pulo, amasso ao pousar e poeira brilhante nos passos.
- Locomoção com aceleração suave em vez de rampas lineares.

## Versão 0.21 — Modo criança seguro (padrão)

- **Modo criança ligado por padrão**: o Draco nunca morre nem parte; um guardião cuida dele na ausência (necessidades com piso gentil, saúde se recupera, sem doença ao voltar). Perda registrada antes desta versão vira resgate ao abrir o jogo.
- **Ritmo infantil**: ovo em 60 segundos, fases em 15 min / 4 h / 12 h / 30 h de convivência e crédito parcial de crescimento enquanto está fora (teto por ausência). O modo clássico (ovo de 3 min, fases em 3/20/55/120 h, doença, morte por negligência e partida às 200 h) continua disponível na Área dos pais.
- **Área dos pais** atrás de continha: alternar modo criança/clássico, exportar/importar cópia do progresso e abrir a Rede Encantada. O Eco da voz (microfone) também pede um adulto no modo criança.
- **Save protegido**: cópia automática `.bak` a cada salvamento, recuperação automática se o arquivo principal corromper e migração de saves das versões 7–9 sem apagar progresso.
- **Casa mais legível** no modo criança: textos maiores e botão Cuidar grande.
- Sem sistema novo: esta versão é polimento e segurança infantil sobre a v0.20.

## Versão 0.2 — identidade mágica e Android

- Seis artes originais de criaturas, seis ovos e seis cenários ilustrados exclusivos.
- Os atlases WebP têm tamanho reduzido e são recortados pelo próprio motor.
- Novas animações de respiração, saltos, transformação de escala, magia,
  efeitos de banho, alimentação, carinho e revelação ao nascer.
- Ícones próprios, atalhos tocáveis nos objetos e efeitos de luz no quarto.
- Ícone de aplicativo, pacote Android `com.markys.pet` e versão 0.2.0.
- O salvamento da versão 0.1 permanece compatível.

### APK de desenvolvimento

No GitHub, abra **Actions → Encantics - Validação e Android manual**.
A branch `main` executa apenas testes e capturas de tela. Quando for necessário
gerar um APK, use **Run workflow**; após a conclusão, baixe o artefato
`ENCANTICS-v0.20-ANDROID`. Extraia o ZIP para encontrar o APK.
Durante a fase de estruturação não é necessário executar a exportação manual.

A compilação utiliza Godot 4.8, JDK 17 e Android SDK. A cada execução é
criada uma chave de teste temporária, não destinada a publicação. Se uma
atualização falhar por assinatura diferente, evite desinstalar sem antes
preservar o progresso — a versão atual salva dados somente no dispositivo.
Para publicação estável, configure uma chave de lançamento própria e um
AAB. O build iOS continua dependendo de macOS, Xcode e assinatura Apple.


## Versão 0.3 — Encantics

O nome público do jogo mudou para **Encantics**; o repositório continua
MARKYS-PET e o pacote Android continua `com.markys.pet`. As criaturas são
**Dracos**, e cada jogador escolhe o nome individual.

A casa agora contém uma simulação com Godot Physics 2D: o Draco usa
CharacterBody2D para andar e saltar, e objetos usam RigidBody2D com gravidade,
colisões, impulso, rotação e rebote. O pet passeia autonomamente, segue toques
no chão, pode ser erguido e solto, perseguir a bola e se aninhar ao dormir.

Alimente arrastando a fruta até a boca; lave esfregando o sabonete até completar
a barra; lance a bola no jardim e toque o cristal mágico no Draco. O movimento
consome energia, o jardim e as brincadeiras sujam o corpo, e o sono ativo
recupera energia. Os Dracos têm quadros de caminhada e uma pose de sono própria.
As artes continuam 2.5D, não modelos 3D rigados; a simulação física é real.

O APK de desenvolvimento está em Actions → Encantics Android. A chave
temporária difere entre builds; não desinstale uma versão anterior sem antes
proteger o progresso local.


A incubação dura 180 segundos de aplicativo em primeiro plano. Aquecer o ovo
não pula o cronômetro. Ao sair ou fechar, o tempo pausa e o progresso
parcial é salvo; ao retornar, continua de onde parou.


Testes de física e interação:

```sh
godot --headless --path . --script res://tests/test_world.gd --fixed-fps 60
```

O workflow também tenta gravar uma demonstração real da jogabilidade, incluída
como MP4 no artefato quando a renderização gráfica está disponível.

## Versão 0.4 — personalidade e diversão

- Cada Draco ganhou três poses ilustradas específicas (risada, raiva e choro), além de expressão de sono, carinho, chamados de atenção e reações animadas.
- Sons sintetizados originais: risada, chorinho, resmungo, chamado, bocejo/ronco, carinho, alimentação e saltos. A altura da voz varia por espécie. Os sons podem ser desativados nas preferências.
- Cócegas ao manter o dedo no Draco ou passar a pluma pelo corpo; bola, cristal, comida, banho e física continuam disponíveis.
- Salão de jogos com cinco minijogos: Caça às Estrelas, Chuva de Estrelas (arrastar e capturar), Bosque Saltitante (pular obstáculos), Pares Encantados (memória) e Melodia dos Dracos (sequência sonora).
- Recordes, partidas e estado do Draco persistem no arquivo de save existente (compatibilidade de dados com 0.3). Partidas concedem moedas e XP e consomem energia, comida e um pouco de higiene.
- O build Android de desenvolvimento é disponibilizado em `ENCANTICS-v0.4-ANDROID`. A assinatura temporária pode impedir a instalação sobre APKs de builds anteriores; não desinstale se precisar manter seu save.

## Versão 0.5 — Santuário Encantics

- Coleção de seis Dracos elementais, cada um com nome, nível, necessidades, sono e aparência independentes. Moedas, recordes e acessórios são compartilhados. Novos ovos custam 60 moedas obtidas jogando; cada incubação exige três minutos no aplicativo aberto.
- Forma Guardião do nível 8 com seis novas ilustrações originais. As poses de sono ainda usam os sprites anteriores; a forma Guardião usa a nova silhueta com movimento e efeitos.
- Ateliê mágico com cinco cosméticos animados adquiridos exclusivamente com moedas do jogo e opção natural. Equipamento por Draco.
- Diário com três missões opcionais e desafio de minijogo rotativo conforme o dia local, resgate único de moedas por missão e renovação diária sem penalidades.
- Cartão de perfil com cinco poses, nome, elemento, nível e coleção; a legenda pode ser copiada ou aberta no WhatsApp. A imagem é compartilhada manualmente por captura de tela; integração nativa de imagem e link público de loja são futuras.
- Save local de protótipo 0.5 separado das versões anteriores. Durante o desenvolvimento o progresso pode ser reiniciado; não há conta online, sincronização, ranking público ou promessa de preservação.
- APK de desenvolvimento: `ENCANTICS-v0.5-ANDROID`.


## Versão 0.6 — Uma vida inteira, novas gerações

- Crescimento pelo tempo de convivência acumulado com o Draco ativo na casa ou
  em minijogos. A idade não avança com XP, tempo offline ou em menus.
- Recém-nascido (0 h), filhote (3 h), jovem (20 h), adolescente (55 h),
  adulto (120 h) e viagem ao Mundo Encantado (200 h). São valores iniciais
  de balanceamento; as etapas podem ser ajustadas antes do lançamento.
- Cinco silhuetas por elemento: 18 novas ilustrações para recém-nascido,
  jovem e adolescente, além das formas de filhote e adulto. Algumas poses
  de animação e sono ainda são reaproveitadas durante o protótipo.
- Adolescência: o Draco pode resmungar ou demorar a seguir um comando de
  passeio. Cuidados necessários continuam disponíveis. Adultos são mais
  tranquilos, passeiam menos e brincam por menos tempo.
- Após 200 horas, despedida com o portal encantado e um ovo gratuito de
  outro elemento (prioriza elementos ainda não descobertos). O sucessor
  incuba por três minutos, recebe novo nome e inicia sua própria idade e XP.
- Álbum de Memórias guarda as jornadas completas e a geração. O santuário
  mantém até seis indivíduos; um ovo de legado ocupa a vaga de seu
  antecessor, inclusive se todos os elementos já tiverem sido descobertos.
- Moedas, cosméticos, recordes, descobertas e memórias continuam na linhagem.
- Nova versão de arquivo de progresso do protótipo, sem migração da v0.5.
- Suíte `tests/test_growth.gd`: limites de idade simulados, pausa, personalidade,
  ciclo completo, persistência, continuidade em santuário cheio.
- APK de desenvolvimento: `ENCANTICS-v0.6-ANDROID`.


## Versão 0.7 — Cuidados, consequências e jogos elementais

- Cada Draco tem temperamento elemental, alimento favorito, cor, emblema,
  ritmo de fome e sujeira e minigame preferido. A alegria aumenta mais no
  jogo preferido. Vozes mudam com o elemento e com a idade.
- Os cinco minijogos mostram a criatura ativa e usam seus elementos.
  Reflexos e coleta usam emblemas elementais; os cristais da corrida
  recebem a cor do Draco, a memória usa os retratos dos seis Dracos e
  a melodia usa quatro emblemas distintos, com intervalo claro entre
  notas repetidas. Pontuação máxima de 20 nos cinco jogos.
- As necessidades caem também enquanto o jogo está fechado, de forma
  independente para todos os residentes do santuário. Fome e sujeira
  severas, ou exaustão extrema, começam a prejudicar a saúde depois de
  duas horas acumuladas em estado crítico. A saúde se recupera com
  as necessidades supridas e poção. Os valores são balanceamento inicial:
  um pet saudável não morre de uma ausência de poucas horas; dias de
  abandono podem causar morte.
- Avisos de cuidado levam ao cômodo apropriado. A sujeira aparece com
  manchas e moscas; doença altera o comportamento, aparência e som.
  Dracos criticamente doentes, famintos ou exaustos não podem jogar.
  Se faltarem moedas, a ração básica e a poção de emergência são gratuitas.
- Quando a saúde chega a zero, o Draco morre definitivamente, sem o ovo
  de legado da despedida natural às 200 horas. O álbum conserva a memória
  e distingue jornada concluída de perda por negligência. Pode-se cuidar
  dos sobreviventes ou iniciar uma amizade com um novo ovo.
- Testes adicionais: `tests/test_neglect.gd` e `tests/test_arcade_all.gd`.
  Simulam as consequências do tempo real e as 30 combinações de minigame
  e elemento; verificam pontuação, perigos, memória, notas repetidas,
  persistência e recuperação. O relógio de crescimento de 200 horas
  continua separado dos cuidados.
- Novo arquivo de progresso de protótipo, sem migração de versões anteriores.
- APK de desenvolvimento: `ENCANTICS-v0.7-ANDROID`.


## Versão 0.8 — Vida diária, saúde e vínculo

- Empório com 15 produtos (10 alimentos e 5 itens de cuidado), despensa
  compartilhada e ícones originais. Cada elemento possui um alimento favorito
  e outro de que gosta menos, com reação e efeitos específicos.
- Compra e uso separados: selecionar o produto coloca o objeto no ambiente,
  arrastar até a boca ou esfregar no Draco consome uma unidade do estoque.
  Não há cobrança dupla nem desperdício quando a necessidade está suprida.
  A ração e a poção de emergência continuam gratuitas quando faltam moedas.
- Ficha individual de saúde com diagnóstico de fraqueza por fome, febre da
  sujeira, exaustão mágica ou debilidade. Tratamentos específicos ajudam a
  recuperação; suprir as necessidades continua necessário. Morte por negligência
  e despedida natural permanecem distintas.
- Vínculo de amizade individual, fortalecido por cuidados e jogos e reduzido
  por negligência severa. Não acelera a idade. O álbum conserva o vínculo de
  cada jornada. Sucessores começam com a própria personalidade.
- Quatro estilos de decoração (clássico, vagalumes, luar e primavera),
  adquiridos com moedas virtuais e equipados por Draco, além de variação
  diurna, vespertina e noturna dos ambientes.
- Livro com seis conquistas de convivência e recompensas resgatáveis uma vez.
- Novo save de protótipo, separado da v0.7. Não há migração nesta etapa.
- Suíte adicional `tests/test_care_system.gd`: preferências de todos os
  elementos, estoque, recuperação, vínculo, persistência, decoração e
  interações na interface. O relógio de crescimento continua em 200 horas.
- Exportação de APK somente manual; testes automatizados e capturas no push.
  Nenhum APK novo é necessário para desenvolver a estrutura.


## Versão 0.9 — Salão de Jogos, Maestria Elemental e Jardim

- Dez minijogos, com cinco novos jogos originais:
  - **Jardim de Runas**: selecione grupos conectados de pelo menos três símbolos,
    com reposição por coluna, sequências e geração de uma jogada se necessário.
  - **Oficina Alquímica**: separe quatro essências em seis frascos; três receitas
    verificadas, permutação dos frascos, transferência em blocos e frasco selado.
    Sem relógio. Reiniciar descarta a pontuação da receita atual.
  - **Mosaico Celeste**: selecione e gire peças, encaixe no tabuleiro 6×6 e limpe
    nove santuários 2×2, em vez de linhas. Sem relógio.
  - **Fusão de Cristais**: toque em dois cristais iguais e vizinhos para combinar
    poderes até a relíquia de nível cinco. Não usa movimentos globais de peças.
  - **Dança dos Portais**: três portais, anéis em sincronia, janela de acerto
    perfeito, sequência e três chances.
- Salão paginado com ilustrações procedurais originais, recorde por elemento,
  instruções, favoritos e desafio diário rotativo entre os dez jogos. Tela de
  resultados mostra medalha, novo recorde, moedas, XP e energia; é possível
  rejogar ou copiar uma legenda compartilhável (sem conta ou ranking online).
- Atlas de Medalhas: dez estações por cada um dos seis elementos, bronze
  (5 pontos), prata (12) e ouro (20). Três prêmios por elemento são resgatáveis
  exatamente uma vez: 3 bronzes, 5 pratas, 10 ouros (ou medalhas superiores).
  São 60 recordes elementais possíveis, preservados na linhagem; os jogos
  seguem com pontuação máxima de 20, 2 moedas e 3 XP por ponto.
- Cada Draco tem também um favorito entre os novos desafios; a alegria é
  maior nos favoritos. Tempo de partida consome uma pequena quantidade de
  energia, fome e higiene, inclusive sem pontuação (custo adicional limitado
  a 75 segundos de jogo). Ao contrário dos pontos, o tempo de ausência não
  acelera a idade. Jogos em andamento pausam quando o aplicativo perde foco.
- Jardim de colheitas: três canteiros compartilhados, fruta do vale (12 min
  de cultivo total), semente do alimento favorito do elemento (35 min) e
  néctar de cristal (60 min). Compre uma semente com moedas, regue após um
  terço do tempo e espere amadurecer. Ao colher, dois itens entram
  na despensa sem nova cobrança. Plantas aguardam a rega sem morrer e
  amadurecem offline após regadas; estoque cheio preserva a colheita.
- A idade do Draco permanece 3, 20, 55, 120 e 200 horas de convivência ativa.
  Nenhuma moeda, medalha ou cultivo acelera estas etapas.
- Novo arquivo de save do protótipo, sem migração de versões anteriores.
  Os tempos de cultivo, custos e medalhas ainda são parâmetros iniciais.
- Testes novos: `tests/test_expanded_arcade.gd` e `tests/test_garden.gd`,
  com as 30 combinações novas, receitas solucionáveis, controles, limites,
  persistência, geração sem impasse, medalhas e ciclo de cultivo.
- APK continua exclusivamente manual; o push executa somente validação
  e capturas visuais. Teste em aparelho real será uma etapa posterior.

### Referências de design (pesquisa, sem reutilizar código, arte ou telas)

O Encantics utiliza convenções do gênero e padrões de jogabilidade de
quebra-cabeças casuais, mas mantém personagens, nomes, tabuleiros,
ilustrações, regras específicas e interface próprios.

- [Pou (Zakeh)](https://play.google.com/store/apps/details?id=me.pou.app):
  rotinas de cuidado, personalização e sala de jogos.
- [My Talking Tom 2 (Outfit7)](https://play.google.com/store/apps/details?id=com.outfit7.mytalkingtom2):
  reações expressivas, brinquedos e variedade de atividades.
- [Original Tamagotchi (Bandai)](https://www.bandai.com/original-tamagotchi-white-with-black):
  responsabilidade, saúde, evolução e consequências dos cuidados.
- [Block Blast (HungryStudio)](https://play.google.com/store/apps/details?id=com.block.juggle):
  clareza de posicionamento e satisfação ao limpar espaços; Mosaico Celeste
  usa santuários 2×2.
- [Royal Match (Dream Games)](https://play.google.com/store/apps/details?id=com.dreamgames.royalmatch):
  feedback de combinações; Jardim de Runas usa grupos conectados por toque.
- [Water Sort Puzzle](https://play.google.com/store/apps/details?id=com.gma.water.sort.puzzle):
  lógica de classificação; Oficina Alquímica tem frascos selados e meta.
- [2048](https://play.google.com/store/apps/details?id=com.gabrielecirulli.app2048):
  progressão por combinações; Fusão de Cristais combina pares adjacentes
  individualmente em vez de deslizar o tabuleiro.


## Versão 0.10 — Eco Encantado

Na sala de jogos (ou no salão), toque em **Eco da voz**. Ative os sons
se estiverem desativados, toque em **Gravar minha voz**, permita o acesso
ao microfone quando necessário, e fale por até seis segundos. O Draco
repete a fala modificada, com pose expressiva e visualizador de áudio.
É possível ouvir novamente, trocar de voz ou apagar a gravação.

- Voz do Draco: seis perfis elementais e variação de tom pelas cinco idades.
- Fadinha: voz aguda e cintilante; Robozinho: modulação eletrônica.
- DSP local: remoção de DC, filtragem, resampling com vibrato, modulação,
  eco curto e fades de entrada/saída, com limite de amplitude e de duração.
- O microfone é aberto somente após a ação explícita de gravação.
  Não há retorno direto de microfone nos alto-falantes. A permissão Android
  não inicia captura automaticamente; após concedê-la, toque novamente.
- A gravação e o efeito permanecem exclusivamente em memória durante a
  brincadeira. Ao cancelar, apagar, sair da tela ou perder foco, o áudio é
  descartado e o microfone encerrado. O save armazena apenas progresso de
  jogo, nunca voz. Não há transcrição, serviço de IA, upload ou internet.
- Uma gravação válida melhora um pouco alegria e vínculo, com intervalo
  mínimo de 25 segundos; ouvir novamente não concede moedas, XP ou bônus.
  O crescimento continua baseado no tempo de convivência.
- Android: `permissions/record_audio=true` no preset; `permissions/internet`
  continua desativada nesta versão. O projeto usa a API de captura direta
  de áudio do Godot 4.8 (`AudioServer.set_input_device_active`).
- iOS: categoria de áudio **Play and Record** configurada no projeto.
  Ao criar o preset iOS no macOS, preencher
  `privacy/microphone_usage_description` com "O Encantics usa o microfone
  somente para repetir sua fala com a voz engraçada do Draco, sem salvá-la
  nem enviá-la." A assinatura e a captura física exigem validação no iPhone.
- Teste `tests/test_echo.gd`: sinais PCM sintéticos locais, seis elementos,
  três efeitos, idade, silêncio, limite de tempo, estado de permissão,
  descarte, bônus e navegação. O teste automatizado não usa microfone real.
- A versão mantém o save de protótipo 09 porque não há mudança de esquema.
  Nenhum APK é gerado automaticamente; exportação manual como antes.


## Versão 0.11 — Rede Encantada (etapa 1)

- Preferências → Rede Encantada: diagnóstico da API, indisponibilidade,
  manutenção e compatibilidade do protocolo, sem login.
- API Cloudflare Workers em `online/`, sem banco ou uploads. Conexão
  HTTPS explícita, apenas ao tocar em Testar conexão, sem redirecionamento,
  com timeout e limite de resposta. Cuidar do Draco e salvar continuam locais.
- API publicada e validada em HTTPS: [status da Rede Encantada](https://encantics-api.danielmarkpsn.workers.dev/v1/status).
  A URL base já está definida em `encantics/network/api_base_url`; consulte [online/README.md](online/README.md).
- Permissão de internet habilitada no Android; nenhuma voz, dado do Draco
  ou save é enviado. O formato de save 09 permanece inalterado.
- Testes automatizados de protocolo, transporte local e navegação;
  não substituem validação TLS na hospedagem e em Android/iOS reais.
- APK continua manual. Deploy do Worker é uma operação separada.

## Versão 0.12 — Mural do Reino (Rede Encantada, etapa 2)

- **Diário → Eventos** ou Preferências → Rede Encantada → Mural de eventos e notícias.
- Mural público de notícias, eventos ativos e próximos eventos, com horários UTC do servidor.
  O primeiro calendário é Festival da Aurora (24/12/2026 até 07/01/2027, fim exclusivo)
  e Desafio das Estrelas (07/01 até 22/01/2027, fim exclusivo).
- Presentes locais: 25 moedas de boas-vindas e 40 moedas ao ter recorde de 10 pontos
  em qualquer minijogo. Os valores e requisitos são fixos no cliente; a API fornece
  somente o tipo de prêmio. Uma reivindicação por identificador de evento e save.
- Sem conta, dados de jogador, voz, banco de dados, compras, telemetria própria
  ou sincronização. O progresso local continua provisório.
- A última leitura fica apenas em memória; perda da conexão, saída do mural,
  pausa do app ou validade de cinco minutos bloqueiam novos resgates até atualizar.
  Não há polling ou execução de conteúdo remoto. O cuidado offline não depende do mural.
- Save de protótipo v09 recebe o campo opcional `world_claimed`; saves antigos continuam
  compatíveis. Não é carteira segura, recompensa persistente na nuvem ou anti-cheat.
- Testes de protocolo, relógio, transporte, resgates, persistência e navegação.
  APK segue exclusivamente manual.

## Versão 0.13 — Conta Encantada (Rede Encantada, etapa 3)

- Identidade opcional com código aleatório de recuperação (256 bits), sem nome real,
  e-mail, telefone ou senha escolhida pelo jogador. Se perder o código, não há
  recuperação alternativa. Copie e guarde em local privado; limpe a área de
  transferência após guardar.
- Cadastro, entrada, consulta, saída e exclusão. Sessão de até 30 minutos,
  apenas em memória, invalidada localmente ao fechar ou colocar o app em segundo
  plano. Nova entrada substitui a sessão anterior.
- O serviço guarda somente identificadores aleatórios e resumos criptográficos
  das credenciais; o piloto comporta até 500 contas. Não se envia progresso,
  Dracos, moedas, voz ou recordes.
- Piloto ativo na Cloudflare após criação do banco exclusivo, limite de
  requisições e desativação dos logs de requisição do Worker. O status público
  confirma disponibilidade; o modo offline continua independente.
  Cadastro completo em produção e em aparelho real ainda precisam de validação.
- Testes locais da API e cliente (incluindo transporte real em loopback).
  Nenhum APK foi exportado. Veja [online/README.md](online/README.md).

## Versão 0.14 — Cofre Encantado (Rede Encantada, etapa 4)

Estrutura de backup e recuperação preparada, **desativada durante o desenvolvimento**.

- Tela Rede Encantada → Cofre Encantado, com simulação de cópia apenas em memória.
- Arquivo versionado inclui Dracos ativos, idade, fome, higiene, energia, saúde,
  vínculo, ovos em incubação, jardim, coleção, itens, moedas virtuais, recordes
  e memórias de viagens e perdas. O áudio, código de recuperação e token de
  sessão não integram o backup.
- Um backup remoto por conta, com limite de 64 KiB e revisão compare-and-swap.
  Uma gravação concorrente gera conflito e exige nova leitura; não mistura nem
  duplica os recursos de dois aparelhos.
- Restauração validada em pasta isolada e troca atômica de perfil só após
  confirmação, com opção estrutural de voltar ao perfil anterior sem apagar
  seus arquivos. Ausência e necessidades seguem as regras locais existentes.
- A migração SQL, API, cliente e testes foram preparados no repositório.
  A flag do Worker e a constante de liberação do cliente permanecem falsas.
  Não houve deploy do Worker 0.14, migração na D1 de produção ou upload de
  progresso real. A Conta Encantada e o mural publicados na v0.13 não mudaram.
- Antes da liberação real: teste descartável em D1, testes Android/iOS,
  consentimento de envio e telas de escolha/confirmação de conflito e
  recuperação, revisão de privacidade, custos e retenção. A economia segue
  local de protótipo; backups não são prova de recordes ou moedas legítimos.

Consulte [online/README.md](online/README.md) para o protocolo e a migração.

### v0.15 — Arena Encantada (preparação competitiva)

O Salão de Jogos e a Rede Encantada têm uma nova Arena, com três variantes
competitivas treináveis localmente. Os dez minijogos originais, desafios diários e
álbum de troféus continuam independentes.

| Estação | Regras do treino/piloto |
| --- | --- |
| Caça às Estrelas | 10 alvos, 2 pontos por acerto em até 5 s, partida até 90 s |
| Pares Encantados | 6 pares ocultos, 24 escolhas, partida até 150 s; pares valem 3 pontos e o último 5 |
| Jardim de Runas | 10 escolhas de grupos ortogonais de 3+, partida até 180 s; queda e reposição de runas |

O treino é descartado ao sair; não concede moedas, experiência, troféus,
medalhas nem recordes de nenhum Draco e não faz requisições.
Os sete outros jogos não integram o piloto.

A classificação futura é opcional e separada do perfil do Draco. O servidor
gera alvos/tabuleiros, guarda o baralho privado, aceita apenas escolhas
sequenciais e calcula a pontuação (0–20). Não há endpoint de envio de placar.
A publicação do melhor resultado concluído exige consentimento ao iniciar
cada partida. Apenas o top 20 por jogo na temporada piloto, com pseudônimo
aleatório e pontos, fica público; empates têm posição igual. O servidor limita
requisições, duração e repetição de jogadas. Isso reduz fraudes de placar,
mas não prova que o jogador é humano e não elimina bots ou vantagens de rede.

**Não ativo:** o cliente e o Worker bloqueiam a competição; nenhuma migração
ou publicação da API foi feita nesta fase. A Arena usa somente treino local;
integração de classificação na interface, ensaios em D1 e celulares reais e
um piloto isolado precedem eventual liberação. Consulte `online/README.md`.

### v0.16 — Jardim de Amizades (prévia social)

A Rede Encantada agora inclui **Amizades**, um espaço dedicado a encontros
entre Dracos. A versão atual exibe uma demonstração **100% offline**:
- monte uma vitrine visual usando as seis espécies originais e quatro cenários;
- experimente visitas a santuários de exemplo e os gestos Saudar, Carinho e
  Centelha, com as reações visuais dos Dracos;
- nenhuma amizade, código, visita ou gesto real é criado durante a prévia;
  as escolhas são descartadas ao sair ou pausar o aplicativo.

A estrutura do futuro piloto usa contas opcionais e convites aleatórios de
uso único, válidos por 15 minutos. O convite é revogável e precisa ser
aceito expressamente por outro guardião com perfil voluntário. Cada conta
poderá ter até 20 amigos. Não haverá busca pública de jogadores, chat
aberto, voz, presença em tempo real, nomes digitados, localização ou
compartilhamento das necessidades/idade/progresso do pet.

A vitrine compartilhável contém somente pseudônimo aleatório, espécie e
cenário escolhidos deliberadamente. Visitas só consultam vitrines de
amigos, não o estado real do Draco; não concedem moedas, XP, recordes,
medalhas ou itens. Gestos fixos têm intervalo de 60 s por remetente e
amizade; é mantido somente o gesto mais recente de cada direção, sem
histórico nem notificações. Remover amizade revoga convites pendentes dos
dois lados; bloquear também impede novos convites entre o par, e
desbloquear não restaura amizades. Desativar a vitrine elimina as relações,
convites e gestos, preservando somente bloqueios privados até desbloqueio
ou exclusão da conta.

**Desativado para produção:** o módulo social, migração e cliente
existem para testes, mas não foram publicados no Worker. Nenhum progresso
ou dado social de jogadores foi enviado. O ranking e Cofre continuam
independentes e bloqueados. Antes do piloto serão necessários fluxo
real de consentimento/gerenciamento de amigos na interface, avaliação de
privacidade e segurança, testes do D1 de homologação e Android/iOS.
Veja `online/README.md`.

### v0.17 — Altar das Runas e Festival das Lanternas

No Jardim de Amizades, a opção **Altar das Runas** abre dois novos treinos
offline, que não alteram a economia nem o progresso de nenhum pet:
- **Expedição em dupla:** oito turnos alternados; encontre pelo menos seis
  runas em conjunto para iluminar o santuário.
- **Duelo amigável:** quatro enigmas por guardião; mais acertos vencem,
  podendo haver empate. O parceiro nesta versão é explicitamente simulado.
- Três enigmas: encontrar o elemento indicado, o único símbolo sem par
  ou qualquer símbolo que apareça exatamente três vezes. As seis runas
  utilizam os emblemas originais dos Dracos e nomes dos elementos.
- **Festival das Lanternas:** meta futura de 100 expedições completas
  com sucesso. A prévia não apresenta contagem fictícia ou prêmio.

A futura API permite desafios assíncronos apenas entre amigos previamente
confirmados no Jardim. É necessária aceitação do convidado; cada jogador
resolve seus próprios turnos. Prazo de 24 horas para aceitar e mais 24 horas
para jogar. O servidor cria os enigmas, valida o turno, contabiliza pontos,
evita repetição e permite desistência. Uma expedição bem-sucedida por
amizade contribui à contagem coletiva da temporada piloto; duelos, treinos,
derrotas, cancelamentos ou expiração não contribuem. Remover vínculo
elimina suas partidas e pode reduzir a contagem. Não há recompensas online
ou exposição de identidades no evento.

**Em preparação:** o cliente e a API permanecem desligados para produção.
Não se criou base remota, não se enviaram dados dos jogadores nem se ativou
backup/ranking/amizades. A interface atual é inteiramente de treino local;
consentimento e lista de desafios reais ainda precisam ser integrados à
interface depois dos testes de homologação. Consultar `online/README.md`.


### v0.18 — Rotina do Draco e cuidados por toque

A casa ganhou o atalho **Cuidados**, e os indicadores de necessidades também
são tocáveis (Saúde continua levando à ficha clínica). A nova Rotina oferece
seis ações sem arrastar objetos: fruta, banho, dormir/acordar, carinho, poção
e cristal. O retrato usa a forma da idade real, o elemento, os acessórios,
o sono, as emoções e a sujeira do Draco; o cartão exibe uma sugestão própria
de cada fase de vida e uma reação de carinho por elemento.

- A mesma lógica de cuidado atende os cômodos e a Rotina. Não há duplicação
  de inventário, moedas, experiência ou bônus exclusivos por tocar no botão.
  Alimento e poção emergenciais continuam gratuitos se o saldo não paga o
  item básico. Necessidades cheias não gastam moedas. Magia exige condições
  para brincar, e carinho mantém o intervalo de quatro segundos.
- Dormir na Rotina recupera energia ativa na mesma taxa do sono no quarto;
  o relógio de crescimento conta apenas a convivência em primeiro plano, sem
  acelerar fases ou mudar os limites de 3/20/55/120/200 horas.
- O alerta prioriza fome, sujeira e cansaço extremos, seguido da saúde e
  cuidados cotidianos. O jogo direciona tentativas bloqueadas de minijogo ao
  cômodo necessário. Quando dormindo e precisando de cuidados, o Draco pode
  ser acordado diretamente na Rotina.
- Cada cartão do santuário mostra a necessidade mais urgente do residente,
  ou seu sono/fase, e a coleção informa quantos precisam de cuidados.
- Doença e morte por negligência continuam possíveis. A ficha clínica e
  tratamentos específicos, a despensa, os dez minijogos e os modos de treino
  continuam preservados.

Sem migração de save, sem alteração de balanceamento dos relógios de vida,
sem envio de progresso ao servidor e sem ativação de funcionalidades online.
A v0.18 é uma atualização de código e testes; a geração de APK continua
manual e não foi solicitada para esta etapa.


### v0.19 — O jeito de ser de cada Draco

A casa passou a usar um perfil de personalidade por elemento, que influencia
a velocidade, aceleração, distância de passeio, cadência de passos,
intervalo de descanso, brincadeira com bola e um gesto espontâneo próprio:

| Elemento | Movimento | Ritual espontâneo |
| --- | --- | --- |
| Fogo | Passos rápidos e firmes | Brasinha que sobe em pequenos saltos |
| Água | Movimento suave e ondulante | Ondinha e bolhas |
| Natureza | Caminhada curta e delicada | Folhinhas ao se espreguiçar |
| Ar | Saltinhos leves e deslocamento longo | Plumas e rajada suave |
| Luz | Passo cintilante e animado | Estrelinhas douradas |
| Sombra | Passo calmo e reservado | Lua discreta |

O recinto preferido, a fase da vida e o vínculo modificam frequência e
duração dos gestos, passeios, chamados de atenção e hesitação adolescente.
O jogador sempre pode interromper gestos com um toque. A criatura não
inicia rituais se estiver com fome, muito suja, cansada, doente ou dormindo.
Ao apresentar um alimento ou sabonete, ela para de passear. A suspensão
do aplicativo interrompe arrastos, animação e movimento físico; ao voltar,
o jogo reaplica os cuidados e retoma o estado normalmente.

As reações de comida, banho, cócegas, magia, carinho, doença e sono possuem
mensagens e movimentos próprios, com efeitos visuais mais contidos.
A voz sintetizada tem timbre, ritmo, pausas e variação de sílabas por
elemento e idade; os sons do minijogo musical permanecem como antes.
As poses existentes do filhote não são mais usadas para substituir a
silhueta de outras fases. Nas idades sem quadros dedicados, a animação é
feita por inclinação, cadência, respiração, compressão, efeitos e
movimento sobre as ilustrações originais; não há rig 3D ou novas artes
de expressão para todas as fases.

A escolha de ovos, a história de vida, a Rotina e os recados do lar agora
revelam os traços e hábitos específicos do elemento. Não há moedas,
experiência, necessidades ou evolução extras por rituais espontâneos.
Foram testados ciclos representativos de 200 horas por elemento com
cuidados e partidas regulares, bem como a manutenção da saúde, partida
do adulto e ovo de outro elemento. Os limites de crescimento, a economia,
o salvamento local e as regras de negligência não foram alterados.
A API online permanece no estágio anterior e não foi publicada nesta
etapa. Nenhum APK foi exportado.

### v0.20 — Equilíbrio, tombinho e personalidade

- Inclinação suave do celular faz o Draco se equilibrar; movimentos alternados
  repetidos, filtrados pelo acelerômetro e giroscópio, iniciam a reação completa.
  Uma batida isolada ou inclinação lenta não deve iniciar o tombinho.
- Sequência animada de desequilíbrio, queda cômica, tontura, recuperação e
  irritação, com voz e frases de cada elemento. Não causa dano, não dá moedas,
  XP ou recompensas e não altera as regras de crescimento.
- Preferências: movimento opt-in, configuração exclusivamente local. Teste
  completo sem sensor, e gesto de arrastar o Draco alternadamente para os lados.
  Não é necessário agitar o aparelho com força. Toques normais continuam
  funcionando; a animação cancela ao suspender o aplicativo ou ao dormir.
- Novas poses ilustradas de sono, tontura e irritação preservam as seis espécies
  e as etapas de vida. As estrelas sinalizam tontura sem confundir com doença.
- Testes automatizados de sinais sintéticos, transições, toque, acessibilidade,
  economia, interrupção e seleção de poses. Sensibilidade em Android/iOS físico
  ainda requer validação no dispositivo. Nenhum APK novo é gerado no push.
