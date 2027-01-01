# Compartilhar conquistas, resultados, foto e Eco

Pedido do dan (2027-01-01): botão de compartilhar conquistas, áudios
gravados engraçados e afins.

## Onde tem botão Compartilhar

- Resultado de minijogo (inclui Disparada dos Cristais) e resultado de
  prova da Copa / Copa finalizada: cartão com Draco, medalha ilustrada,
  jogo/conquista, placar e marca Encantics.
- Atlas de Medalhas: cartão da maestria elemental (desabilitado sem
  nenhuma medalha).
- Livro de Conquistas: conquista já resgatada troca "Recebido" por
  "Compartilhar".
- Momento Encantado (foto): cartão do Draco na pose escolhida, ao lado
  de Legenda e WhatsApp (WhatsApp de texto segue com a continha).
- Eco Encantado: o áudio com a voz de fantasia vira arquivo WAV
  compartilhável (Ouvir de novo / Compartilhar / Apagar voz).

## Segurança infantil

- Só ação explícita: toque em Compartilhar abre uma confirmação com
  prévia do cartão/áudio, legenda e aviso; nada é automático e não há
  rede nem servidor novo.
- Cartão e legenda **não levam nome do Draco nem dado da criança** — só
  espécie/elemento, conquista ou jogo, medalha e placar. O nome dado ao
  Draco pode ser o nome real da criança, por isso fica fora.
- O Eco já exige a continha do responsável para abrir; o aviso da
  confirmação lembra que quem receber vai ouvir a voz gravada. O áudio
  só vira arquivo quando a pessoa toca em Compartilhar/Salvar áudio;
  antes disso continua só na memória, como antes.
- Abrir a folha do sistema pausa o app: durante esse retorno a gravação
  do Eco e a autorização pontual são preservadas (handoff de 10 min em
  `share_handoff_until`), para cancelar a folha não apagar o áudio.

## Como funciona

- `scripts/share_card.gd`: cartão 1080×1350 desenhado pelo próprio jogo
  (arte do Draco + medalha do lote 2), renderizado em SubViewport.
- `scripts/share_bridge.gd`: salva PNG/WAV em `user://compartilhar/` e
  chama o singleton `EncanticsShare` (`shareFile(path, mime, text,
  title)`) quando o plugin Android está no APK.
- Sem plugin, o fallback é honesto e avisado na tela: arquivo salvo no
  aparelho + legenda copiada para colar junto. "Salvar imagem/áudio" na
  confirmação faz o mesmo sem abrir folha nenhuma.

## O que falta para a folha nativa no aparelho

O Godot não tem API de compartilhamento; a folha Android
(`ACTION_SEND` + FileProvider) exige plugin compilado. A fonte está
pronta em `android_plugin/EncanticsShare/` (Java, manifest com
FileProvider restrito à pasta `compartilhar/`, `build.gradle`) e o
export plugin em `addons/encantics_share/`. Falta, nesta ordem:

1. Compilar o `.aar` (Android Studio/Gradle + `godot-lib` 4.8; ver
   `android_plugin/EncanticsShare/build.gradle`) e colocar em
   `addons/encantics_share/bin/debug/EncanticsShare-debug.aar` e
   `bin/release/EncanticsShare-release.aar`.
2. Ativar o plugin EncanticsShare em Project Settings → Plugins.
3. Ligar o build Gradle no preset Android
   (`gradle_build/use_gradle_build=true`, com o Android build template
   instalado) — hoje o preset usa o export sem Gradle, então o plugin
   não entraria no APK. Não foi ligado aqui para não quebrar o export
   atual sem o template/.aar.
4. Testar no aparelho: folha abre com imagem/áudio, WhatsApp e outros
   apps recebem o arquivo, cancelar a folha volta ao Eco com a
   gravação intacta, e o arquivo salvo aparece nos arquivos do app.

Até lá, no APK atual o botão salva o arquivo e copia a legenda, com o
aviso na tela — não finge que compartilhou.
