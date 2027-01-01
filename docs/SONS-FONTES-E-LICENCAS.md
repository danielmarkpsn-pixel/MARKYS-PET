# Encantics — fontes e licenças dos sons (pacote som, 2027-01-01)

Pedido do dan: "Os efeitos sonoros estão horríveis, o barulho dele parece
apenas alguns apitos, use repositórios pra melhorar isso."

Resultado: **nenhum som do jogo é mais apito/senoide nem estoque Kenney.**
Tudo é gravação real de biblioteca CC0, processada (corte, pitch, EQ,
camadas, normalização de volume, limitador suave sem clipping) por
`tools/build_sounds.py`. A voz do Draco sequencia takes gravados como
sílabas e muda pitch/timbre por espécie, fase e emoção em
`scripts/draco_voice.gd`; comida/banho idem em `scripts/draco_meal_sound.gd`.
As notas do minijogo de ritmo são um sino/gema gravado com pitch na nota.

## Licença de tudo: CC0 1.0 (domínio público)

CC0 1.0 Universal — https://creativecommons.org/publicdomain/zero/1.0/
Uso comercial permitido, modificação e redistribuição permitidas, crédito
não obrigatório (dado aqui por proveniência). Nada não-comercial, nada
CC-BY-NC, nada VoiceStudio/OmniVoice, nenhuma licença inventada: a licença
abaixo é a que consta na página de cada pack/som, conferida em 2027-01-01.

## Fontes

### OpenGameArt (packs CC0 do rubberduck e outros)

| Pack | Autor | Página | Arquivo baixado |
|---|---|---|---|
| 80 CC0 creature SFX | rubberduck | https://opengameart.org/content/80-cc0-creature-sfx | `80-CC0-creature-SFX_0.zip` |
| 80 CC0 creture SFX #2 | rubberduck | https://opengameart.org/content/80-cc0-creture-sfx-2 | `80-CC0-creature-sfx-2.zip` |
| 40 CC0 water / splash / slime SFX | rubberduck | https://opengameart.org/content/40-cc0-water-splash-slime-sfx | `water-splash-slime-sfx.zip` |
| 100 CC0 SFX | rubberduck | https://opengameart.org/content/100-cc0-sfx | `100-CC0-SFX_0.zip` |
| 100 CC0 SFX #2 | rubberduck | https://opengameart.org/content/100-cc0-sfx-2 | `sfx_100_v2.zip` |
| 80 CC0 RPG SFX | rubberduck | https://opengameart.org/content/80-cc0-rpg-sfx | `80-CC0-RPG-SFX_0.zip` |
| 75 CC0 breaking / falling / hit sfx | rubberduck | https://opengameart.org/content/75-cc0-breaking-falling-hit-sfx | `sfx_breaking_and_falling.zip` |
| 100 CC0 metal and wood SFX | rubberduck | https://opengameart.org/content/100-cc0-metal-and-wood-sfx | `100-CC0-wood-metal-SFX.zip` |
| 30 CC0 SFX loops | rubberduck | https://opengameart.org/content/30-cc0-sfx-loops | `sfx_loops.zip` |
| 7 Eating Crunches | StarNinjas (Tito) | https://opengameart.org/content/7-eating-crunches | `crunch_-_tito.zip` |
| 12 Coin Sound Effects | StarNinjas | https://opengameart.org/content/12-coin-sound-effects | `coins_-_starninjas.zip` |
| Swishes Sound Pack | artisticdude | https://opengameart.org/content/swishes-sound-pack | `swishes.zip` |
| Large Wings Flap | AntumDeluge | https://opengameart.org/content/large-wings-flap | `wings_flap_large.zip` |

Downloads diretos em `https://opengameart.org/sites/default/files/<arquivo>`.

### Freesound (sons CC0 individuais; preview HQ do CDN, original atrás de login)

| Som | Autor | Página | Uso |
|---|---|---|---|
| cat purring loop.wav | soundofsong | https://freesound.org/people/soundofsong/sounds/650575/ | ronrono real (`voice/purr.wav`, trecho 15,8–18,6 s) |
| cat-meow-annoyed (chirp + meow da gata Millie) | steprock | https://freesound.org/people/steprock/sounds/845517/ | chilro (`voice/chirp.wav`, 0,10–0,62 s) e miado (`voice/meow.wav`, 1,12–1,92 s) |
| Yawn 1 | OwlStorm (Ashe Kirk/Owlish Media) | https://freesound.org/people/OwlStorm/sounds/151240/ | bocejo (`voice/yawn.wav`, 0,24–1,02 s, pitch +28%) |
| egg - shell crunch - wide - dried 04.wav | Anthousai | https://freesound.org/people/Anthousai/sounds/336615/ | casca de ovo (`foley/crack`, `cap_crack`, `hatch`) |

## O que virou o quê

### Voz do Draco — `assets/voice/*.wav` (takes-base, 22,05 kHz mono)

- `cute1..cute6` ← creature `cute_01/02/05/08/10/03` (vocalizações fofas
  gravadas com a boca + filtros pelo autor)
- `grunt1/grunt2` ← creature `grunt_02` / creature#2 `grunt_08` (grunhido)
- `huff` ← creature `nose` (bufada) · `ooh` ← creature `ooh`
- `burble` ← creature `burble_01` (borbulho) · `breath` ← creature `breath`
- `snore` ← creature `snore` · `cough` ← creature `cough_02`
- `hurt` ← creature `hurt_05` · `eat` ← creature `eat_01`
- `misc` ← creature `misc_08` · `weird` ← creature `weird_03`
- `chirp/meow/purr/yawn` ← Freesound acima
- `note` ← RPG `item_gem_04` + 100 SFX `bell_02` (sino/gema das notas)

Emoções (`draco_voice.gd`): feliz = chilro + cute; risada = 3 cute curtos
subindo + chilro; ronrono/carinho/sono = ronrono real (+ ronco no sono);
bocejo/cansaço/acordar = bocejo real; fome/choro/doente = miado real;
raiva = grunhidos + bufada; curioso = misc + chilro; banho = borbulho +
chilro; vitória/pulo/atenção = chilros/cute com pitch. Espécie muda pitch
(personalidade) + EQ de formante (brasa quente, onda suave, flor gentil,
pluma brilhante, luz brilhante, lua escura); fase abaixa o pitch e alonga
as pausas (bebê agudo → adulto grave); variante troca o take cute e o pitch.

### Comida, banho e bola — `assets/meal/*.wav`

- `bite_crunch/bite_crunch2` ← Eating Crunches `crunch.4/crunch.3`
- `bite_soft` ← creature `eat_02` (comida mole, EQ escuro em runtime)
- `chew` ← creature `eat_03` + water `slime_16` · `chew_wet` ← `slime_15`
- `sip` ← water `bubble_02` + `splash_10` · `swallow` ← `slime_09` + `burble_02`
- `scrub` (esfregar sabonete) ← `splash_08` + `slime_06`
- `rinse` (enxágue/chuveiro) ← loops `water_flowing` + `splash_04`
- `rustle` ← 100 SFX `paper_01` · `ball_thud` ← breaking `bfh1_hit_02` + `wooden_01`

### Foley/UI — `assets/foley/*.ogg` (32 kHz mono, RMS ≈ −16,5 dB, pico ≤ −3 dBFS)

- UI (`ui_1..4`): tok de madeira gravado — wood/metal `wood_hit_05/09`,
  RPG `item_wood_02`, 100 SFX `wooden_03` (sem clique Kenney)
- `select_1/2`: water `bubble_02` / RPG `item_gem_02` + tok
- `door_1/2`: 100 SFX `door_open` + switch / wood `wood_squeak_01` + `door_close_03`
- `toggle_1`: SFX#2 `sfx100v2_switch_02` + tok · `tile_1/2`: RPG `item_stone_04` / wood `wood_hit_03`
- `confirm_1..3` e `coin_1..3` (moeda): StarNinjas `coin.2/9/5/10/3`,
  RPG `item_coins_01/02`, sino 100 SFX `bell_02`, gema RPG `item_gem_01`
- `level_up` (vitória/subir de nível): sinos `bell_02/bell_01` em sequência
  + moeda + gema · `achievement` (conquista): moedas + sino + chilro real
- `error_1`: dois toks graves de madeira `wooden_01` (sem apito de erro)
- `open_1/2`, `close_1`: página de livro RPG `book_01/02/03`
- `drop_1/2`: 100 SFX `plop_02` / water `splash_09`
- `bite_1..3`: Eating Crunches `crunch.4/6/7`
- `crystal`: RPG `item_gem_04` + sino · `object`: RPG `item_wood_01` + tok
- `bump`: breaking `bfh1_hit_07` + madeira · `landing/nest_land`: `bfh1_hit_02`
  (+ passo de madeira / papel + cute) · `footstep_1..3`: SFX#2 footsteps
- `crack/cap_crack/hatch` (ovo rachando/nascimento): casca real Anthousai +
  wood `wood_cracking_01/03/04` + crunch; nascimento termina no chilro real
- `pour` (água): loops `water_flowing` + water `splash_02`
- `splash_1..3` (banho): water `splash_04/08/06` (+ `bubble_03`)
- `shake` (balançada pós-banho): water `splash_10/15` + `bubble_01`
- `flutter/wing` (asa/pulo): AntumDeluge `wings_flap_large` com pitch +
  artisticdude `swish-9` · `bolt`: RPG `spell_02` + `swish-7`
- `burst`: breaking `bfh1_breaking_02` + RPG `spell_01` + bolha
- `annoyed`: creature `grunt_02` + `nose` · `waking`: bocejo real + cute
- `plaza_greet`: chilro real + cute + sino
- Trials: `trial_rock_roll` RPG `stones_01` + breaking `bfh1_rock_falling_02`;
  `trial_wake` RPG `creature_roar_02` + `spell_01`;
  `trial_sky_chain` RPG `chain_01/02`; `trial_armor` wood/metal `metal_hit_02` + `chain_03`

## Processamento e peso

- Corte de silêncio, pitch por reamostragem, EQ (passa-altas/baixas),
  camadas com atraso, fades anti-clique, normalização RMS e limitador
  suave (pico máximo −3 dBFS antes do OGG, sem clipping) — `tools/build_sounds.py`.
- Voz/refeição em WAV 22,05 kHz mono **sem compressão no import**
  (`compress/mode=0` nos `.import`) porque o runtime lê o PCM pra
  sequenciar/pitch; Foley em OGG Vorbis 32 kHz mono.
- Peso: voz ≈ 523 KB, refeição ≈ 191 KB, Foley ≈ 424 KB — menor que o
  pacote antigo (Foley+Kenney ≈ 1,7 MB). Trilha musical não foi mexida.

## Ressalvas honestas

- Os takes do rubberduck foram gravados num Android e alguns chegam com
  pico acima de 0 dBFS na origem; o bake normaliza/limita, mas o timbre
  continua "gravado em casa" — é o preço de CC0 limpo sem Sonniss
  (licença Sonniss não permite redistribuir os arquivos crus no repo).
- Freesound: usado o preview HQ do CDN (o original exige login); a licença
  CC0 é a da página de cada som.
- Só o ouvido do dan no aparelho prova se a voz ficou fofa ou estranha
  (principalmente miado/bocejo com pitch e a risada de takes cute).
