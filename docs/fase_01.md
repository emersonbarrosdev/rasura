# Rasura · Fase 1 · A cisterna de Sete Pontes

Abra [stage_01.tscn](../scenes/stage_01.tscn) no Godot 4.8 ou use **F5**. No Windows, **Jogar Rasura.cmd** abre a partida com retomada. **Testar desde o cais.cmd** começa uma tentativa isolada. O [percurso clássico](percurso_classico.md) continua disponível em **Jogar percurso classico.cmd**.

A [folha de controles, arte e testes](folhas_87.md) detalha J com e sem embalo e L a pé ou montado. O Briguento e Véspera usam as novas sequências da campanha.

Use **A/D** ou setas, **F** para montar e desmontar, **Shift** para correr, **Espaço** para saltar e **J** para atacar. Na roda, segure **Q**, aperte **3** e solte Q para usar o taco. No Android, use o [analógico de oito direções e os botões de toque](hud.md). A bancada funciona ao passar a pé ou de skate.

O [guia de cartas e progressão](roguelite.md) detalha o fliperama, a escolha de bônus e a variação dos encontros. Pressione **E** perto da máquina no cais para abrir a loja.

## Câmera e profundidade

A [DynamicCamera](../game/dynamic_camera.gd) acompanha o Herói dentro do SubViewport de 384 × 216 da campanha. A HUD é independente. O zoom de 0,76 mantém o corpo em torno de 15% da altura no formato 16:9. O jogador conserva a escala de 0,30. A suavização é nativa, com velocidade 7. O alvo horizontal considera o sentido de progressão da fase. O salto simples preserva o horizonte e a rota alta abre espaço para o boné.

O piso principal deixa 18,5% da altura útil para as vigas e a água no PC e 20% no toque. No cais, a câmera usa a referência de solo de 132 unidades e chega a 118 depois do vão. A plataforma elevada e as chapas preservam suas alturas. O arrasto vertical fica desligado. A câmera só acompanha o salto quando falta espaço acima do Herói.

A altura visível no mundo é a altura útil dividida pelo zoom vertical. O deslocamento vertical vale `(margem - 0.5) * altura_visível`, cerca de −89,5 no PC. Como a Camera2D aplica o deslocamento após o limite, o valor efetivo da borda inferior é `limit_bottom + offset.y`. A conversão para o limite inteiro tolera menos de uma unidade de diferença. O tremor é temporário e independe dessa conta.

A porta do setor 4 muda o centro durante o escurecimento. A câmera abre ao longo de 0,4 s. A lente parte de 0,76 e procura 85% desse zoom, com limite pelo menor encaixe de 662 × 339 unidades da arena. Na tela inteira de 384 × 216, o limite é 0,580. Durante a abertura, a câmera recalcula o deslocamento a cada passo para manter a altura do piso na tela. O treino de Véspera já abre com o enquadramento final. Voltar à bancada ou reiniciar restaura o acompanhamento.

Os três planos de [Sete Pontes](../game/fase_01/paisagem.gd) são nós `Parallax2D` da cena. Os desenhos ficam em cache. A chuva e as variações de luz continuam no relógio da cidade.

| Plano | Deslocamento X e Y | Composição |
| --- | --- | --- |
| Horizonte | 0,15 e 0,05 | Céu, baía e reflexos distantes |
| Predios | 0,45 e 0,25 | Silhuetas e luzes da orla |
| Rua | 0,75 e 0,85 | Postes, cabos, vegetação, grade e muretas de 32 a 48 px |

A camada de muretas é decorativa. O piso físico tem uma fileira de tiles de 16 px com a mesma altura dos apoios anteriores. A cobertura das lojas termina no telhado e a grade abre no vão entre as chapas. O [teste de enquadramento](../tests/dynamic_camera.gd) mede deslocamento real, altura das poses, salto, entrada do chefe, saída e área segura. Para gravar capturas, use `--fixed-fps 60 --script res://tests/dynamic_camera.gd -- --ensaio --demo --foto` na Godot com janela.

## Rota e decisões de projeto

Os números abaixo são coordenadas do mundo, com Y positivo para baixo. As posições do encontro são as origens da patrulha.

| Setor | Ação e terreno | Resposta a uma falha |
| --- | --- | --- |
| 1 · Cais | Reta de 710 px em y=132. O Herói começa em x=64. Um Fagulha de bote em 475 ensina a recuar ou interromper o ataque. Após a cancela há um reparo de 25 pontos entre 584 e 662. | A passagem abre quando o Fagulha cai. Com a prancha íntegra, a chave fica reservada. |
| 2 · Trilhos | Vão entre 710 e 1040. A primeira chapa aguarda o peso do jogador e percorre 76 px. A segunda percorre 32 px e sobe 9. O jogador pode esperar a aproximação, correr e saltar ou usar os aros. Uma prateleira alta recompensa o salto duplo. | A queda congela o movimento, custa um ponto de vida e repõe o Herói com velocidade zero 8 px acima do último apoio firme. Pausar suspende a espera de 0,25 s. |
| 3 · Flamingo | Energético entre 1060 e 1130, pontas em 1178, degrau de 30 px, Fagulha de bote em 1540, segunda fileira em 1770 e atirador em 2160. Há uma rota alta para antecipar o último salto. | Um espinho tira 1 de vida e empurra para fora. O desgaste base do skate montado é de 15 pontos. Cada inimigo comum tem 25% de chance de deixar um curativo de 1. |
| 4 · Cisterna | A oficina em 2385 recupera vida e skate. O indicador passa de âmbar para verde, as faíscas saem na primeira ativação e a porta se abre em 2624. O confronto com Véspera começa após a transição. | Quem saltar a oficina encontra a porta fechada com espaço para voltar. Após morrer na arena, escolha **Retomar do marco** na loja para retornar à bancada com os três encontros preservados. **Reiniciar fase** volta ao cais. |

## Estrutura das cenas

```text
scenes/stage_01.tscn
├── GameHUD      · status, barra do chefe, roda e toque
└── Setores  (movido para o Distrito no SubViewport)
    ├── 01_Cais      · Fagulha, Reparo
    ├── 02_Trilhos   · Partida, Retorno, Queda, Fita
    ├── 03_Flamingo  · Lata, Espinhos, Bote, Pontas, Reparo, Disparo
    ├── 04_Cisterna  · Bancada, Entrada, Cisterna instanciada na passagem
    ├── Pisos        · TileMapLayer
    ├── UpgradeManager · cartas, fichas, bônus e eventos de fim de tentativa
    └── Pecas        · curativos criados na derrota
```

O [controlador da fase](../game/fase_01/stage_01.gd) compartilha o [relógio do Distrito](../game/linha.gd) e o [código de retomada](../game/fase_01/percurso.gd). As três instâncias de [CommonEnemy](inimigo_comum.md) entram em ação conforme o Herói se aproxima. Cada uma preserva a origem para a cancela e a retomada. A arena carrega [AgileBoss](../game/vespera/agile_boss.gd) na passagem, liga os sinais ao [HUD](../game/combate/boss_health_bar.gd) e limita o Herói à área de combate. O modo F9 continua independente.

| Cena reutilizável | Configuração no Inspetor |
| --- | --- |
| [CommonEnemy](../game/fase_01/common_enemy.tscn) | [max_hp, block_chance, health_drop_chance, atira](../game/fase_01/common_enemy.gd). O último Fagulha também dispara à distância. |
| [HazardSpikes](../game/fase_01/hazard_spikes.tscn) | [damage, knockback_force, skate_wear_damage](../game/fase_01/hazard_spikes.gd). O Herói cobra desgaste apenas quando aceita o golpe. |
| [PitfallZone](../game/fase_01/pitfall_zone.tscn) | [fall_damage, respawn_delay](../game/fase_01/pitfall_zone.gd). O sensor cobre o vão todo. A última vida segue o fluxo de morte. |
| [MovingPlatform](../game/fase_01/moving_platform.tscn) | [move_offset, move_duration, wait_time, wait_for_player](../game/fase_01/moving_platform.gd). A origem é o centro da superfície. Tween de física e transporte pelo motor, com contato confirmado pelos pés. |
| [RepairBench](../game/fase_01/repair_bench.tscn) | [full_heal, full_skate_repair, automatica](../game/fase_01/repair_bench.gd). Luz e partículas ficam no filho Efeitos. A bancada emite ativada para gravar o progresso. |

Deixe **manual** desligado ao usar as cenas isoladamente com o Herói. Aqui o Distrito fornece o passo de física para que pausa, impactos e roda de armas respeitem o mesmo relógio. As chapas e a bancada usam desenho procedural em pixel art. As pontas compartilham uma textura no Sprite2D.

O cenário fica na camada 1. O Herói usa camada 2 e máscara 1. Inimigos da fase usam camada 4 e máscara 1. Os tiros de Véspera consultam a máscara 3 e varrem o movimento até o primeiro sólido. Os disparos do Fagulha consultam a camada 1 antes de avaliar o alvo. Sensores usam camada 0, máscara 2 e confirmam o grupo `player`.

O [Herói](../game/heroi.gd) verifica o apoio após `move_and_slide()`. Ele exclui parede, chapa em movimento, 18 px junto às bordas e a margem de cada fileira de pontas. O último piso firme fica em `last_safe_position`. A bancada grava em `user://rasura_cisterna_01.cfg`, separado do checkpoint clássico. Sair do treino por F6 preserva o arquivo da bancada. O registro de fitas sobrevive ao reinício.

## Verificação

```powershell
godot --headless --path . --import
godot --headless --path . --fixed-fps 60 --script res://tests/stage_01.gd -- --ensaio --demo
New-Item -ItemType Directory -Force -Path build/qa
godot --path . --resolution 1152x648 --fixed-fps 60 --script res://tests/stage_01.gd -- --ensaio --demo --foto
```

O [roteiro](../tests/stage_01.gd) usa comandos de movimento, salto e ataque no percurso. Força a chance de cura para testar o item e injeta dano na arena para verificar a barra, a morte, a retomada e o fim. A luta tem roteiros próprios em [vespera.gd](../tests/vespera.gd) e [agile_boss.gd](../tests/agile_boss.gd). A chance normal é testada em [dano_87.gd](../tests/dano_87.gd). A primeira chapa foi alcançada sem corrida de x=680, 688 e 696. Na ida medida a 60 Hz, o desvio horizontal relativo entre o Herói e o apoio ficou em 0,000 px.
