# Animação da Fase 1 · Sete Pontes

Na [campanha](../scenes/stage_01.tscn), o Herói usa boné vermelho, moletom verde-petróleo, bermuda e tênis claros. A prancha faz parte da pose. O Briguento veste a IA dos encontros no cais e no Flamingo. A criatura Cranial Beast ocupa o papel de Véspera na cisterna. O nome da chefe na HUD e o progresso salvo continuam iguais.

## Jogar

| Comando com skate | Resultado |
| --- | --- |
| J parado ou ao iniciar o passo | Pancada de cima para baixo. A janela de contato usa o quarto desenho. |
| G a pé ou botão de arremesso no toque | As duas mãos elevam o skate acima do boné. A prancha solta sobe, faz a curva para a frente e volta às mãos. O débito de 25 pontos ocorre na soltura. |
| J com embalo no piso | Arremesso com retorno automático. Requer 25 pontos de prancha e 70% da velocidade de caminhada. Sem saldo para lançar, a pancada continua disponível enquanto houver prancha. |
| F | Monta ou desmonta. O impulso, a remada, o voo e a freada leem o estado da prancha. |
| L a pé | Com energia cheia e 25 pontos na prancha, solta a onda de impacto ao atingir o chão. |
| L montado | Com os mesmos recursos, executa o furacão com avanço lateral. |
| F9 durante o ensaio | Abre o encontro de Véspera para testar o novo chefe. |

A onda tem raio inicial configurado em 56 unidades e causa 75 de dano. O teste de círculo contra retângulo evita acertos nos cantos da caixa externa. A cobrança usa o identificador do golpe. A mesma ação pode atingir vários alvos. Cada alvo só pode receber seu dano uma vez. H reduz efeitos. Para testar a pausa de impacto, use o golpe dentro e fora do alcance.

## Gerar os recursos

Na raiz do projeto, use Python 3 com Pillow e NumPy. Execute `python tools/folhas_87.py` e importe o projeto no Godot 4.8. O jogo instalado usa os recursos recortados e dispensa Python. O [recortador](../tools/folhas_87.py) conserva os arquivos originais. Ao trocar uma folha, confira a contagem de cada linha, o limite dos rótulos, a escala por folha e os pivôs horizontais.

| Folha original | Conteúdo |
| --- | --- |
| [idle_tricks](../sheet_idle_tricks.png) e [combat_move](../sheet_combat_move.png) | Referências enviadas. Respiração, olhar, manobras, peteleco, corrida, deslocamento sobre a prancha, io-iô, taco, punhos e impacto. |
| [hand_toss](../sheet_hand_toss.png) | Quatro poses com a prancha nas mãos e quatro com as palmas livres, ancoradas pelas solas. |
| [skate_combat](../sheet_skate_combat.png) | Pancada de eixo, arremesso e furacão. |
| [boss_cranial](../sheet_boss_cranial.png) | Folha enviada com quatro sequências de 4 quadros. A imagem original tem 1344 × 756 px. O recorte usa a cor de cada linha e separa as faixas do piso, a sombra e os projéteis. O jogo desenha a sombra no piso e sincroniza o tentáculo com as salvas reais. |
| [enemy_thug](../sheet_enemy_thug.png) | Patrulha, ataque, bloqueio e recuo, dano e queda. |
| [extra](../sheet_extra.png) e [support](../sheet_support.png) | Shove-it, equilíbrio, varial, remada, caminhada, salto e poses sem prancha, dano, esquiva, scanner e argola. |

O recorte estima o cinza pela margem e remove o fundo com tolerância. Os espaços verticais separam linhas. As lacunas horizontais separam as figuras. Duas linhas com efeitos sobrepostos usam divisórias medidas em `CUTS`. O alinhamento considera o corpo e a sola, inclusive quando a arma muda a largura do desenho. Cada execução valida margens e a linha de apoio. As células têm espaço transparente para os golpes.

| Destino em assets/sprites | Célula | Pivô | Tiras e quadros |
| --- | --- | --- | --- |
| player | 352 × 192 | (176, 176) | 28 e 115 |
| enemies | 256 × 192 | (128, 176) | 4 e 14 |
| boss | 416 × 192 | (208, 176) | 4 e 16 |

Cada diretório traz `animations.tres` com regiões de atlas. O filtro é Nearest e a importação desativa mipmaps. Verifique o efeito em escala real antes de aprovar.

## Sincronização

- [Folhas do Herói](../game/folhas_87.gd) usa uma cópia local do SpriteFrames para separar os projéteis em voo. A textura `skate_projectile.png` reúne a prancha e os arcos magenta separados do chute. A prancha completa duas voltas no ar. A colisão só fica ativa entre a soltura e a recepção. G a pé usa `skate_hand_toss` e o pivô das mãos acima da cabeça. J com embalo ou G montado usa `skate_board_toss` e recebe a prancha nos pés. Durante o voo, o deslocamento usa poses de mãos livres. As tiras originais de skate permanecem disponíveis. Os clips de corrida e skate têm 10 FPS de referência. Ao jogar, a distância real dita o apoio. Na corrida, a pose intermediária também liga o terceiro quadro ao primeiro, que têm pernas quase iguais.
- A respiração deriva de uma pose fixa em quatro tempos a 4 FPS. O tronco desce um pixel nos dois tempos centrais para conservar a posição do skate e das solas. O [controle de repouso](../game/player_idle_controller.gd) usa 20 s de espera e 2 s entre ações. O olhar e o peteleco têm exposições ponderadas a 4 FPS. Os seis quadros das manobras duram 2,4 s a 2,5 FPS.
- O combate usa 14 FPS de referência, com seleção de pose pela janela física real de preparação, contato e recuperação. A [onda](../game/onda_skate.gd) combina Area2D, PointLight2D, dois emissores aditivos, sinal de impacto e anéis. A fase aplica CanvasModulate e WorldEnvironment no mundo jogável.
- [Briguento](../game/fase_01/common_enemy.gd) e [Véspera](../game/vespera/agile_boss.gd) escolhem a pose pela máquina de estados. A IA, o ataque e o quadro visual avançam no mesmo relógio.

## Verificar

Execute `powershell -File tools/godot.ps1 testar`. Os [testes da folha](../tests/folhas_87.gd) conferem pivôs, cadências, estados, ataques, dano traseiro, recursos, pausa e transição à cisterna. As [personas](../tests/personas_87.gd) percorrem a campanha nos dois sentidos. O teste de [24 poses](../tests/passada_87.gd) continua verificando a arte do percurso clássico.

Para capturas atuais, rode o Godot com `--resolution 1152x648 --fixed-fps 60 --script res://tests/folhas_87.gd -- --ensaio --demo --foto`. A pasta de saída é `build/qa`.
