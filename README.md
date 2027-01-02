# Encantics — O mundo dos Felidracos

Jogo infantil de pet virtual para celular, em Godot 4.8 / GDScript, em português
brasileiro e orientação retrato. A criança escolhe um ovo, o Felidraco nasce e ela
cuida dele: alimenta, dá banho, faz carinho, coloca para dormir, brinca e vê a
criatura crescer. Arte e código originais, sem publicidade e sem compras.

Histórico completo de versões: [CHANGELOG.md](CHANGELOG.md).
Privacidade e público infantil: [PRIVACY.md](PRIVACY.md).

## Estado atual (v0.61)

- Bola e perspectiva: 72 poses originais (seis elementos × três faixas etárias × quatro movimentos), interpolação de malha medida, cinco bolas ilustradas e um efeito de grama. O Felidraco observa, corre até a mesma profundidade, prepara a pata, devolve a bola em contato e acompanha a trajetória. Colisões reais e materiais diferentes no centro e bordas dos cinco cômodos, sombras e oclusão pela profundidade.
- Jardim vivo: 24 quadros exclusivos de oito plantas, quatro objetos de cultivo, canteiros tocáveis no cenário, rega e colheita animadas e estágios baseados no tempo real.
- Banho: aproximação da borda, antecipação, salto com poses pintadas, contato com a água, enxágue, saída com pouso e sacudida antes de mudar de cômodo.
- Expedições solo nas três Arenas Míticas: 5 etapas por arena, 45 estrelas, metas de distância/cristais/esquiva, restrições de impacto e tempo, desbloqueio e recompensa por novas estrelas. Partidas livres e online mantêm suas regras. Progresso da expedição é salvo localmente junto ao perfil do dispositivo; sincronização em nuvem ainda não incluída.
- Assets pintados para rochas, amuletos, armaduras, portal e troféus; 18 novas poses traseiras de repouso, passada e ápice do salto; 6 ambientes adicionais, com cenário próprio para cada etapa.
- Cadastro do nome na metade superior da tela, reflow quando o teclado ocupa mais espaço, sem perder o texto. Primeira visita opcional, feedback de cuidados e preferência de movimento reduzido.
- Seis cenários novos nas fases 2 e 3 das Arenas Míticas; perspectiva das correntes no voo, aceleração de pedras, guardião com giro progressivo, power-ups alternados e poses interpoladas da biblioteca original nas arenas. A Copa usa nomes das espécies.
- Felidracos: identidade oficial das seis criaturas, com as ilustrações e movimentos completos da v0.55 restaurados na casa, praça, arenas e jogos. Nascimento encenado, balões contextuais, Foley original e curvas Blender do guardião e da mamãe permanecem.
- Arenas com três fases, joystick no Pico, corrente sempre perigosa no Guardião, voo com altura física e cores de obstáculo fixas.
- Capas ilustradas próprias nos 17 minijogos ativos (as 8 restantes entraram nesta versão; as 9 da v0.51 permanecem) e passada de controles com folga de toque, buffer e sem punição desproporcional em 10 jogos. As melhorias seguintes da v0.50 permanecem:
- Disparada dos Cristais reconstruída com três cenários e materiais exclusivos, câmera em perspectiva 2.5D, curvas, obstáculos e adereços originais, sombras e transição em profundidade.
- Toque mais preciso, deslize após mergulho (sem teletransporte), recuperação no impacto, alertas de desafio e trilha de cristais com rotas alternativas; estrada e itens seguem a mesma projeção.
- As melhorias seguintes da v0.49 permanecem:
- Salão com 9 estações selecionadas, 3 Arenas Míticas e Copa clássica opcional. Os demais modos saíram da vitrine e da rotação diária; seus recordes e medalhas antigas permanecem.
- Arcade e eco independentes do sono, fome, cansaço e doença. Uma projeção permite brincar enquanto o Felidraco real recebe cuidados; a corrida não encerra por necessidades do pet.
- Sensores físicos desligados. Toques breves sucessivos causam protesto e uma reação de perda de equilíbrio, queda, recuperação e reclamação; carícias não contam.
- Banho em quatro regiões com espuma localizada, enxágue separado, jatos, água e limpeza completa. Sabão floral também aumenta a alegria. Inventário debitado somente após a conclusão.
- Eco da voz: até 30 segundos, processamento e reprodução local sem guardar nem enviar a gravação.
- Melhor resposta dos controles, tolerância de salto, ajuste de plataformas e voo, gestos sequenciais e áudio contextual com a biblioteca existente.
- APK de teste: artefato `ENCANTICS-v0.61-ANDROID`. Multiplayer das Arenas necessita de endpoint WSS público antes de ficar disponível pela internet.

## Histórico anterior (até v0.48)

- Seis personalidades com pausas, movimentos localizados de olhos, cabeça, asas, cauda, barbatanas e cristas; respiração mais orgânica. Novos quadros traseiros de salto e deslizamento, sem encolher o Felidraco inteiro.
- Cristais elementais próprios, frascos de vidro, cartas, ilhas, altar e alvos ilustrados. Mudança de cenário gradual por nível em provas de ação, mantendo os objetos e o relógio; correção da pista no horizonte. Efeitos contextuais aproveitam a biblioteca sonora já existente.

- Ovo: 60 s ativos, aquecimento reduz 3 s com intervalo de 5 s; ruptura da parte superior da casca, Felidraco espiando, salto e pouso no ninho, narração textual e efeitos próprios.
- Sono no colchão; projeção mágica permite jogar durante o descanso, sem desgaste adicional. 17 tutoriais por toque, três níveis automáticos (durante 10 provas de ação, na próxima partida em desafios de lógica e competição). Corridas com câmera traseira, novas ilustrações e profundidade; inclinação leve mais sensível.
- Expedição e duelo: integração HTTP com dois clientes reais e servidor local isolado. Teste executável no CI; rede de produção ainda não habilitada para essas funções.

- Trilha musical original para casa, arcade e descanso, loops em Ogg com transição contínua e volume adaptativo. 39 arquivos de efeitos, vozes e cuidados procedurais; 20 novos efeitos (incluindo 18 CC0 Kenney com licença e duas mordidas inéditas). Mudo geral e controle independente de música; silêncio na gravação de voz e em segundo plano.
- Transições entre locais agora preservam a tela anterior inteira durante dissolução de 340 ms, com caminhada de saída/chegada; atualizações internas não reanimam a tela. [Pesquisa e plano de qualidade](docs/QUALIDADE-ENCANTICS.md).

- Praça dos Felidracos: ambiente ilustrado original acessível pelo jardim, até quatro criaturas (residentes disponíveis e visitantes locais), caminhada por toque, relações tranquilas, fonte animada, flores, sinos, banco e troca física de passes. A espécie, idade e energia influenciam a locomoção; amigos indispostos ou dormindo não aparecem. Sem moeda ou XP por interação.
- Copa persistente por residente e geração: ordem das provas, resultados intermediários, colocação final e histórico de títulos são salvos com os cuidados; reiniciar ou trocar de residente não descarta a Copa.

- Arena competitiva offline: três novas provas com quatro Felidracos animados, física de movimento, IA com objetivos e reação distintos, três dificuldades, controles nativos de toque e quatro arenas ilustradas originais. Domínio das Runas (conquista/território contestado), Orbe do Eclipse (duplas, dribles, chutes e gols físicos) e Refúgio da Tempestade (desvio de áreas sinalizadas e escudos recuperáveis).
- Copa dos Felidracos: três provas em ordem variada, mesmo grupo de competidores e classificação acumulada (5/3/2/1 por posição; empates compartilham a posição). Sem aposta, cobrança ou prêmio extra. A copa em andamento fica no salvamento entre provas; deixar o aplicativo em segundo plano pausa a partida. Medidas de desempenho, moedas e recordes das provas concluídas são salvos normalmente.
- O salão agora tem 17 minijogos, 51 níveis e cinco categorias. O ranking online anterior continua separado: adversários da copa são locais, não pessoas conectadas. Arte original; exemplos de jogos de festa servem apenas como inspiração de gênero.

- Casa viva: objetos acionáveis, luz, água, lareira, cesta de frutas, cama, banheira, fonte e brinquedos. O Felidraco caminha até os objetos, entra e sai da banheira e passa por camadas de profundidade. Dormindo, desperta antes de sair do quarto; há caminhada de saída e chegada.
- Gestos naturais: deslize para cima e solte para saltar, toque no chão para andar, carinho suave e irritação temporária após toques repetidos. Não é possível levantar ou arremessar o Felidraco pelo toque. Escala corporal preservada nas viradas.
- Movimento do aparelho ativado por padrão (migração da configuração antiga), com aceleração e giroscópio filtrados separadamente e indicador de sinal em Preferências. Inclinação leve causa equilíbrio; agitação repetida pode causar queda e recuperação irritada.
- Cinco aventuras originais: ilhas flutuantes, voo por anéis, obstáculos terrestres, rajadas com seis perfis elementais e festival de lanternas. Ao todo 17 jogos e 51 níveis, organizados em cinco categorias. Oito novos efeitos sonoros para reações, passos, pouso, asas, projéteis, impactos e objetos.

- Salão reorganizado em cartões ilustrados e dezessete modalidades distintas. Três jogos redundantes retirados da seleção, com recordes antigos preservados. Cada modalidade tem três níveis reais liberados por medalhas (5/12 pontos), cenário diferente e toque nativo; a corrida aceita deslizes e toque para saltar.
- Seis cenários originais adicionais e transição gradual de bioma. Novos sons físicos de cristal, impacto, frasco, peça, casca e asas; a voz elemental continua independente.
- Ovo apoiado no ninho: rachaduras, abertura da casca e salto do filhote precedem a escolha de nome, com pausa em segundo plano. A troca de cômodo dissolve o cenário anterior enquanto o Felidraco chega no próximo.

- Cuidados táteis: sabonete segue o pelo e as patas, sujeira diminui visualmente onde há contato; espuma e enxágue precedem a recompensa. A pena responde ao movimento real, itens retornam com trajetória suave, líquidos se esvaziam em dois goles com a borda junto à boca. Biscoito, tigela e frasco têm arte própria, compartilhada com o inventário. Sono e despertar passam por preparação de postura e subida/descida da cama; cuidado interrompido não consome estoque.
- Cristais do Reino: combinação de três ou mais cristais em tabuleiro 7×7, 18, 17 ou 16 jogadas válidas por nível, cascatas, runas de linha/coluna/nova e recordes por elemento. Sem relógio ou compras.
- Nova abertura MARKYS / Encantics; minijogos com cenários ilustrados, interação e feedback refinados. Microfone com retorno da permissão Android e recuperação limitada da captura.
- Seis Felidracos elementais ilustrados, até seis residentes no santuário.
- Casa com cinco ambientes, 180 novos quadros exclusivos de movimentação (30 formas), passo por distância, virada, preparação de salto e aterrissagem.
- Movimento local dos olhos, focinho, peito e extremidades das 30 formas, com piscadas, acompanhamento do toque e mastigação; a malha 2D preserva o desenho original.
- Passada contínua baseada na distância, geometria interpolada de 330 pares de poses (660 campos direcionais), frenagem e pivô antes da reversão, antecipação e recuperação de aterrissagem. A malha mantém uma única ilustração por vez; a animação do rosto segue ativa em repouso.
- Refeições em etapas, com abertura cômica do próprio focinho (sem sobreposição de pelos), três mordidas reais, sons sincronizados e alimentos variados; o Felidraco cheio recusa comida, doente ou cansado recusa brincadeiras intensas e caminha mais devagar.
- Bocejos espontâneos com sono, suspiros após comer e carinho na cabeça que segue o dedo, com personalidade, idade e vínculo.
- Expressões emocionais contextualizadas: fome, banho, companhia, indisposição e sono têm sequências próprias de olhar, postura, boca e voz; recusa por saciedade deixa a boca fechada, enquanto falta de moedas/estoque gera apenas uma breve reação neutra. Alívio, banho, magia, sabor desagradável e despertar têm performances próprias, sem interromper cuidados reais.
- Intenções espontâneas ponderadas por espécie, fase, vínculo e ambiente: andar, assinatura elemental, investigar um objeto sem consumi-lo, farejar, se espreguiçar, observar o ambiente ou cumprimentar. O jogador pode interromper a qualquer momento.
- Memória individual: refeições aceitas, partidas realmente jogadas, carinho, cócegas, bola/cristal e visitas a cômodos formam preferências graduais e reversíveis. O Diário → Meu Felidraco mostra o que já foi descoberto; os hábitos alteram a curiosidade, o cumprimento, a serenidade e a resposta adolescente, sem bônus econômicos ou punições. O novo ovo começa sem hábitos; os anteriores ficam no álbum e os residentes mantêm seus próprios gostos.
- O Felidraco anda, pula, segue o toque e reage a carinho, cócegas, comida, banho e sono.
- Bola de troca de passes: a criatura acompanha o arremesso com os olhos, aproxima-se, apoia as patas, devolve a bola física e convida o jogador a jogar novamente. Cada arremesso rende no máximo um contato; comida, saúde, energia, sono, troca de atividade e pausa interrompem a brincadeira. Os adultos observam e jogam com mais calma.
- Livro da jornada: 4 capítulos permanentes, objetivos reais de cuidados, medalhas, colheitas, exploração e coleção, com acesso direto a cada atividade.
- Trilhas encantadas: seis regiões e quatro orientações de cada mapa, três runas, baú opcional, portal, relíquias, medalhas, pistas de rota e um impulso mágico. Cada elemento atravessa um terreno por menos passos. A jornada fica salva durante a pausa, inclusive após fechar o jogo; custos de energia, fome e higiene vêm de passos reais.
- Pausa manual nos dezessete minijogos e automática quando o aplicativo vai ao fundo; retomada explícita preserva o estado da partida enquanto o processo estiver vivo.
- Disparada dos Cristais: corrida infinita original em três pistas, tempo de reação progressivo, pedras, chamas, espinhos e arcos baixos, cristais no chão e no ar, escudo e ímã, três vidas, recordes por espécie e fase ilustrada. Gestos diretos na tela (teclado opcional); consumo real de energia, fome e higiene; prêmio de 1 moeda por cristal (até 100 por corrida). Medalhas em 15/36/60 cristais.
- Dezessete minijogos, jardim, despensa/farmácia, clínica, acessórios, decoração,
  missões diárias sem punição, medalhas e álbum de memórias.
- Personalidade por elemento, voz sintetizada e reação ao inclinar o celular
  (ativada por padrão; pode ser desligada em Preferências).
- Salvamento local automático com cópia de segurança e recuperação.
- Rede Encantada opcional (mural e conta piloto). Backup na nuvem, ranking,
  social e coop estão preparados no servidor, mas **desligados**.

## Uma única experiência de cuidado

- Todos jogam com as mesmas regras; não há escolha de modo por idade.
- Ovo em **1 minuto**, com o jogo aberto; fases em **1h30/10h/27h30/60h de convivência ativa**. A idade não avança enquanto fechado nem pelo salvamento periódico. Saves existentes preservam as horas registradas, podendo alcançar a fase seguinte mais cedo pelos novos marcos.
- O Felidraco sente fome, sujeira, cansaço e indisposição e pode recusar comida ou brincadeiras. Nunca morre nem perde vínculo por falta de cuidado. Banho, alimento básico, repouso e tratamento de emergência permitem recuperação mesmo sem moedas.
- O guardião cuida dos demais residentes e do Felidraco ativo após uma pausa real de pelo menos cinco minutos; no retorno as necessidades ficam em níveis recuperáveis e a saúde em pelo menos 80%.
- Às **100 horas** a celebração da jornada fica disponível na tela de crescimento. Somente uma escolha explícita inicia a viagem ao Mundo Encantado e reserva um novo ovo. É possível continuar com o mesmo companheiro indefinidamente.
- O microfone, a rede e o compartilhamento externo pedem autorização pontual, sem alterar a jogabilidade. Sair da atividade ou colocar o app em segundo plano revoga a autorização.
- Preferências → Progresso e privacidade: backup local, restauração com confirmação e rede opcional. Os saves v7–v9 locais são migrados para v10; quando a configuração antiga indica o ritmo rápido, a fase e sua fração são preservadas na nova escala. O ovo mantém a fração de incubação. Arquivos antigos sem a preferência correspondente podem ter origem ambígua. Perdas pendentes antigas são convertidas em reencontro seguro quando há vaga disponível.

## Rodar no computador

1. Instale o Godot 4.8.
2. Importe `project.godot` no Gerenciador de Projetos.
3. Pressione F5, escolha um ovo e cuide do Felidraco.

## Testes

```sh
godot --headless --editor --import --path .
for t in tests/test_*.gd; do
  godot --headless --path . --script "res://$t" --fixed-fps 60
done
node --test online/*.test.mjs
```

O GitHub Actions roda a mesma suíte a cada push na `main`. O APK de
desenvolvimento é manual (ou um push explicitamente marcado com `[build-apk]`): Actions → *Encantics - Validação e Android manual* →
Run workflow → artefato `ENCANTICS-v0.61-ANDROID`.

> A chave do APK de desenvolvimento é temporária e muda entre builds.
> Antes de distribuir para crianças, gere uma chave de lançamento própria,
> guarde-a com segurança e exporte um AAB assinado com ela; sem isso,
> atualizar o jogo pode exigir desinstalar e perder o progresso local.

## Estrutura

- `scripts/pet_state.gd` — regras do Felidraco, necessidades, crescimento e save.
- `scripts/main.gd` — telas e navegação (interface desenhada em código).
- `scripts/art.gd` / `scripts/pet_world.gd` — arte animada e física da casa.
- `scripts/*_catalog.gd` — itens, jogos, jardim e guia de cuidados.
- `online/` — API Cloudflare da Rede Encantada (ver `online/README.md`).
- `tests/` — suítes automatizadas de cada sistema.

## Regras para quem for mexer

- Nada de publicidade, compras ou chat livre: é jogo infantil.
- Uma única experiência: sem morte, sem partida obrigatória, sem perder vínculo ou progresso por ausência.
- Save é sagrado: mudança de formato precisa migrar o save antigo e manter a
  cópia `.bak`. Nunca apagar progresso de uma criança numa atualização.
- Funcionalidade online nova nasce desligada e com autorização pontual.
- Rode a suíte inteira antes de publicar e confira no aparelho real: teste
  automatizado não prova sensação de toque.

## v0.48 — Arenas Míticas

No salão de jogos, abra **Arena → Arenas Míticas**. Três provas originais,
solo contra três CPUs ou sessões privadas de 2–4 humanos, com a mesma
simulação de 60 passos/s. A seleção Fácil/Normal/Difícil afeta apenas decisões
e reação da CPU: não altera velocidade, duração, colisão nem perigos.

* **Pico das Escamas:** corrida livre em duas direções (sem salto), altitude
  real, rochas rolantes, colisões, impulso para baixo e recuperação.
* **O Guardião Acorrentado:** cristais em quantidade, dragão adormecido,
  aviso de despertar, uma volta completa da corrente, saltos balísticos,
  perda de 30% ao sofrer impacto, armadura por 7 s e multiplicador ×2 por 8 s.
* **Voo da Mamãe Felidraco:** quatro selas, correntes altas e baixas, três vidas,
  eliminação progressiva sem cronômetro de encerramento; velocidade e cadência crescem com tempo de jogo, até o limite de legibilidade.

A pontuação e recompensas solo usam a ordem de chegada/classificação. As
arenas não alteram o diário da Copa nem os esquemas de ranking/nuvem.
Sessões online de homologação não concedem prêmios persistentes.

### Servidor de arenas (homologação)
O novo servidor é independente do Worker existente. O APK funciona offline.
A configuração `encantics/trials_url` permanece vazia até existir um servidor
WSS publicado e validado; o botão online explica a indisponibilidade.

Executar localmente, na raiz do projeto, com Godot 4.8:

```bash
godot --headless --path . --script res://online/trials_server.gd -- --port=8791
godot --headless --path . --script res://tests/trials_network_playtest.gd
```

O servidor escuta por padrão somente em 127.0.0.1. Para hospedagem, execute
como serviço persistente com proxy reverso TLS, encaminhando WebSocket para
essa porta; configure a URL WSS do próprio servidor em `project.godot`.
Não exponha a porta TCP sem TLS. As salas são efêmeras, por código aleatório,
sem chat, contas, dados pessoais ou apostas. O servidor é autoritativo sobre
tempo, comandos, colisões, pontos e vencedores; todos jogam com regras iguais.
O cliente rejeita URLs sem WSS fora do teste explícito de loopback. Ausência
de conexão interrompe a partida; não há retomada automática nem matchmaking
público nesta versão. Faça testes em dois celulares e testes de carga antes
de publicar um endpoint.

Para uma prova mais longa com doze clientes de teste (três salas simultâneas de
quatro, até o resultado natural de cada modo), inicie uma segunda instância
local na porta 8793 e execute:

```bash
godot --headless --path . --script res://online/trials_server.gd -- --port=8793
godot --headless --path . --script res://tests/trials_full_network_matches.gd
```
