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

- Seis criaturas elementais originais, ilustradas proceduralmente e animadas.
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

O projeto está organizado para exportar pelo Godot; não inclui builds assinadas
ou configurações de conta das lojas. Para Android, instale os templates de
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
na pasta fonts. As demais artes foram desenhadas em GDScript para este projeto.

## Testes automatizados

Após a importação pelo editor, execute na pasta do projeto:

```sh
godot --headless --path . --script res://tests/test_pet.gd
```

A suíte verifica adoção, economia, cuidados, sono, evolução, ausência por longos
períodos, navegação entre ambientes, minigame e persistência. Este protótipo foi
verificado em execução sem interface gráfica; ainda é necessária uma revisão
visual e testes de toque em Android/iOS.
