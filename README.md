# Encantics — O mundo dos Dracos

Jogo infantil de pet virtual para celular, em Godot 4.8 / GDScript, em português
brasileiro e orientação retrato. A criança escolhe um ovo, o Draco nasce e ela
cuida dele: alimenta, dá banho, faz carinho, coloca para dormir, brinca e vê a
criatura crescer. Arte e código originais, sem publicidade e sem compras.

Histórico completo de versões: [CHANGELOG.md](CHANGELOG.md).
Privacidade e público infantil: [PRIVACY.md](PRIVACY.md).

## Estado atual (v0.33)

- Seis Dracos elementais ilustrados, até seis residentes no santuário.
- Casa com cinco ambientes, 180 novos quadros exclusivos de movimentação (30 formas), passo por distância, virada, preparação de salto e aterrissagem.
- Movimento local dos olhos, focinho, peito e extremidades das 30 formas, com piscadas, acompanhamento do toque e mastigação; a malha 2D preserva o desenho original.
- Passada contínua baseada na distância, geometria interpolada de 330 pares de poses (660 campos direcionais), frenagem e pivô antes da reversão, antecipação e recuperação de aterrissagem. A malha mantém uma única ilustração por vez; a animação do rosto segue ativa em repouso.
- Refeições em etapas, com abertura cômica do próprio focinho (sem sobreposição de pelos), três mordidas reais, sons sincronizados e alimentos variados; o Draco cheio recusa comida, doente ou cansado recusa brincadeiras intensas e caminha mais devagar.
- Bocejos espontâneos com sono, suspiros após comer e carinho na cabeça que segue o dedo, com personalidade, idade e vínculo.
- O Draco anda, pula, segue o toque,
  persegue a bola e reage a carinho, cócegas, comida, banho e sono.
- Livro da jornada: 4 capítulos permanentes, objetivos reais de cuidados, medalhas, colheitas, exploração e coleção, com acesso direto a cada atividade.
- Trilhas encantadas: seis regiões e quatro orientações de cada mapa, três runas, baú opcional, portal, relíquias, medalhas, pistas de rota e um impulso mágico. Cada elemento atravessa um terreno por menos passos. A jornada fica salva durante a pausa, inclusive após fechar o jogo; custos de energia, fome e higiene vêm de passos reais.
- Pausa manual nos onze minijogos e automática quando o aplicativo vai ao fundo; retomada explícita preserva o estado da partida enquanto o processo estiver vivo.
- Disparada dos Cristais: corrida infinita original em três pistas, tempo de reação progressivo, pedras, chamas, espinhos e arcos baixos, cristais no chão e no ar, escudo e ímã, três vidas, recordes por espécie e fase ilustrada. Gestos, controles por toque e setas no teclado; consumo real de energia, fome e higiene; prêmio de 1 moeda por cristal (até 100 por corrida). Medalhas em 15/36/60 cristais.
- Onze minijogos, jardim, despensa/farmácia, clínica, acessórios, decoração,
  missões diárias sem punição, medalhas e álbum de memórias.
- Personalidade por elemento, voz sintetizada e reação ao inclinar o celular
  (opcional, desligada por padrão).
- Salvamento local automático com cópia de segurança e recuperação.
- Rede Encantada opcional (mural e conta piloto). Backup na nuvem, ranking,
  social e coop estão preparados no servidor, mas **desligados**.

## Modo criança (padrão) e modo clássico

O jogo abre em **modo criança**, pensado para crianças pequenas:

- O Draco **nunca morre nem parte**. Enquanto a criança está fora, um guardião
  cuida dele: as necessidades param num piso gentil e a saúde se recupera.
- Ovo em **60 segundos**; fases em 15 min, 4 h, 12 h e 30 h de convivência,
  com um pouco de crescimento também durante a ausência.
- Microfone (Eco da voz) e rede só abrem com um adulto, pela Área dos pais.

Na **Área dos pais** (Preferências → Área dos pais, atrás de uma continha) um
adulto pode desligar o modo criança e voltar ao **modo clássico**: ovo de
3 minutos, fases em 3/20/55/120 h, doença, morte por negligência prolongada e
partida às 200 h deixando um ovo da próxima geração. Lá também ficam exportar
e importar a cópia do progresso.

## Rodar no computador

1. Instale o Godot 4.8.
2. Importe `project.godot` no Gerenciador de Projetos.
3. Pressione F5, escolha um ovo e cuide do Draco.

## Testes

```sh
godot --headless --editor --import --path .
for t in tests/test_*.gd; do
  godot --headless --path . --script "res://$t" --fixed-fps 60
done
node --test online/*.test.mjs
```

O GitHub Actions roda a mesma suíte a cada push na `main`. O APK de
desenvolvimento é manual: Actions → *Encantics - Validação e Android manual* →
Run workflow → artefato `ENCANTICS-v0.33-ANDROID`.

> A chave do APK de desenvolvimento é temporária e muda entre builds.
> Antes de distribuir para crianças, gere uma chave de lançamento própria,
> guarde-a com segurança e exporte um AAB assinado com ela; sem isso,
> atualizar o jogo pode exigir desinstalar e perder o progresso local.

## Estrutura

- `scripts/pet_state.gd` — regras do Draco, necessidades, crescimento e save.
- `scripts/main.gd` — telas e navegação (interface desenhada em código).
- `scripts/art.gd` / `scripts/pet_world.gd` — arte animada e física da casa.
- `scripts/*_catalog.gd` — itens, jogos, jardim e guia de cuidados.
- `online/` — API Cloudflare da Rede Encantada (ver `online/README.md`).
- `tests/` — suítes automatizadas de cada sistema.

## Regras para quem for mexer

- Nada de publicidade, compras ou chat livre: é jogo infantil.
- No modo criança, nenhuma punição por ausência: sem morte, sem doença ao
  voltar, sem perder progresso.
- Save é sagrado: mudança de formato precisa migrar o save antigo e manter a
  cópia `.bak`. Nunca apagar progresso de uma criança numa atualização.
- Funcionalidade online nova nasce desligada e atrás da Área dos pais.
- Rode a suíte inteira antes de publicar e confira no aparelho real: teste
  automatizado não prova sensação de toque.
