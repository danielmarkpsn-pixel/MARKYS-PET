# Revisão experimental de identidade e arenas (base 0.50)
- Novas ilustrações originais dos seis elementos: jovens, maduros, repouso e costas.
- Malha 2D com flexão localizada da cabeça, região oral, asas, patas e cauda; não é rig 3D completo.
- Nascimento de 6,8 s, em vez de 4,65 s, com antecipação, ruptura e salto. Incubação continua 60 s.
- Balões de conversa de curta duração, ligados a pedidos reais e à reação aos toques.
- Seis efeitos vocais originais (Foley), recortados do clipe gerado pelo Sound. Variações de idade/elemento por taxa de reprodução. Sem fala gravada.
- Guardião: contato com corrente durante todas as fases, proteção temporária, itens únicos e temporizador visual. Rivais com nomes elementais.
- Montanha: controle direcional visível e câmera seguindo o movimento real.
- Voo: colisão por intervalos de altura, corrente vermelha baixa e amarela alta, instrução antes da partida, cenário aéreo original e oscilação da montaria.
- Fases nomeadas por minijogo, objetivos de pontos e trechos de corrida. Mantém três níveis de dificuldade e regras existentes de recompensas.
- Testes locais: 47 grupos Godot (três testes com duração fixa foram atualizados para usar a duração da nova coreografia), 41 testes Node e verificação visual com renderização OpenGL.
- Não validado em aparelho físico. Versão experimental isolada; preservar a linha principal mais recente e portar as mudanças por integração seletiva.

## Ferramenta de animação
A fonte `tools/bake_draco_motion.py` cria um armature articulado no Blender 4.3.2, grava quatro ações e exporta 49 amostras de cada ação para `assets/draco_motion_library.json`. O Godot usa as curvas de caminhada, repouso, voo e salto para deslocar a malha ilustrada; a mamãe Draco usa a curva de asas. É uma primeira biblioteca de movimentos, não um modelo 3D final.
