# MARKYS PET — Mundo Mágico

Protótipo original de jogo de pet virtual para celular, em Godot 4.x / GDScript.
Idioma: português brasileiro. Orientação retrato. Sem servidor, publicidade, conta
ou dependências externas. Não contém artes ou código de Pou/Tamagotchi.

## Rodar no computador

1. Instale o Godot 4 (versão usada nos testes: 4.8).
2. Importe `project.godot` no Gerenciador de Projetos do Godot.
3. Abra o projeto e pressione F6 na cena principal ou F5 para iniciar.
4. Escolha um dos seis ovos, toque três vezes, dê um nome e cuide da criatura.

## O que já existe

- Seis criaturas elementais originais, ilustradas e animadas.
- Seleção, incubação interativa, nome e nascimento.
- Cinco ambientes: quarto, cozinha, banheiro, jardim, sala de jogos.
- Alimentação, banho, energia, alegria, saúde e magia.
- Ações, moedas, experiência, níveis, etapas com alteração de tamanho.
- Carinho ao tocar no personagem, sono, olhos piscando e reações.
- Minigame Caça às Estrelas, com recompensa em moedas e XP.
- Salvamento local automático e necessidades variando com o horário real.
- Sem morte permanente por falta de cuidados.
- Efeitos sonoros sintetizados, opção de desativar.

## Exportação Android e iPhone

O projeto possui preset Android para APK de desenvolvimento, sem credenciais
de publicação ou contas das lojas. Para Android, instale os templates de
exportação correspondentes à versão do Godot e configure o ambiente Android
SDK/JDK nas preferências do editor. Crie um preset Android e use um identificador
de aplicativo próprio (ex.: com.markys.pet); exporte APK para testes ou AAB
para publicação. Para iOS, trabalhe em macOS com Xcode, templates de exportação
e credenciais/perfil da sua conta Apple Developer; crie um preset iOS e exporte.
Verifique a documentação oficial de exportação da sua versão antes de publicar.
Os dois sistemas precisam de teste em aparelho real e, para distribuição,
assinatura e revisão da loja.

## Próximas fases

Animações e ambientação mais elaboradas, modelos/cenários exclusivos, evolução
visual própria para cada criatura, coleção de vários pets, loja cosmética,
inventário, aventuras, eventos, sincronização e publicação nas lojas.
O jogo atual adota um pet por arquivo de progresso e não tem conta online;
as moedas são exclusivamente virtuais.

## Fontes

Nunito e Fraunces, distribuídas sob SIL Open Font License. Licenças inclusas
na pasta fonts. As criaturas e cenários possuem arte original gerada para este projeto; o código
contém também desenho procedural de apoio, ícones, ovos de reserva e efeitos animados.

## Testes automatizados

Após a importação pelo editor, execute na pasta do projeto:

```sh
godot --headless --path . --script res://tests/test_pet.gd
```

A suíte verifica adoção, economia, cuidados, sono, evolução, ausência por longos
períodos, navegação entre ambientes, minigame e persistência. Este protótipo foi
verificado em execução sem interface gráfica; ainda é necessária uma revisão
visual e testes de toque em Android/iOS.

## Versão 0.2 — identidade mágica e Android

- Seis artes originais de criaturas, seis ovos e seis cenários ilustrados exclusivos.
- Os atlases WebP têm tamanho reduzido e são recortados pelo próprio motor.
- Novas animações de respiração, saltos, transformação de escala, magia,
  efeitos de banho, alimentação, carinho e revelação ao nascer.
- Ícones próprios, atalhos tocáveis nos objetos e efeitos de luz no quarto.
- Ícone de aplicativo, pacote Android `com.markys.pet` e versão 0.2.0.
- O salvamento da versão 0.1 permanece compatível.

### APK de desenvolvimento

No GitHub, abra **Actions → MARKYS PET Android**, selecione a execução da
branch `main` e baixe o artefato `MARKYS-PET-v0.2-ANDROID` após a conclusão.
Extraia o ZIP para encontrar o APK e instale-o em seu aparelho Android.
O workflow também pode ser executado manualmente em **Run workflow**.

A compilação utiliza Godot 4.8, JDK 17 e Android SDK. A cada execução é
criada uma chave de teste temporária, não destinada a publicação. Se uma
atualização falhar por assinatura diferente, evite desinstalar sem antes
preservar o progresso — a versão atual salva dados somente no dispositivo.
Para publicação estável, configure uma chave de lançamento própria e um
AAB. O build iOS continua dependendo de macOS, Xcode e assinatura Apple.
