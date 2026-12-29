# Movimento e repouso do Herói

[Testar desde o cais](../Testar%20desde%20o%20cais.cmd) · [Salto, corrida e esquiva](../build/qa/impulso_87.png) · [Quatro ações](../build/qa/manobras_87.png) · [Peteleco na tela](../build/qa/peteleco_87.png) · [Respiração e olhar](../build/qa/idle_87.png)

Solte os controles no cais. O Herói respira durante 20 segundos e executa quatro ações em ordem aleatória. Ele respira por 2 segundos entre elas. Ao concluir a quarta ação, começa a próxima espera de 20 segundos. Experimente Espaço ou J durante um gesto. O comando inicia a ação pedida e descarta a fila.

## Regras de atuação

- O [CharacterBody2D](../game/heroi.gd) mantém a colisão separada do nó [Visual](../game/visual_87.gd). O pivô do AnimatedSprite2D fica nos pés, em (176, 176) da célula 352 × 192 na Fase 1, com escala base 0,30. A prancha acompanha o mesmo Tween e a mesma rotação. O próximo impulso substitui o anterior.
- No salto, o pico em Y é 109,5%. A aterrissagem usa a velocidade de chegada e pode reduzir Y até 87% e expandir X até 111,5%. A esquiva alcança 114,5% em X. A inclinação horizontal chega a 1,8° ao correr. O giro diminui ao montar na prancha.
- Os [emissores de contato](../game/pegadas_87.gd) alternam dois pares de GPUParticles2D para manter as gotas anteriores no ponto de origem. Na chuva, o contato dos pés e das rodas com o chão produz gotas frias e curtas. A freada e o pouso abrem respingos. As faíscas de movimento vêm do atrito dos eixos com o trilho. A chuva só desenha gotas em queda. O [GhostTrail](../game/vespera/ghost_trail.gd) guarda as poses da esquiva e do skate acima de 230 px/s. As cópias desaparecem em 0,15 s e são reaproveitadas. H desliga os novos emissores e o rastro.
- O [PlayerIdleController](../game/player_idle_controller.gd) fica em [Heroi/PlayerIdleController](../game/jogador_87.tscn). O Inspetor expõe `initial_wait_time`, `between_tricks_delay` e `idle_actions`. A física conta as esperas de 1.200 e 120 passos a 60 Hz. A pausa e o congelamento de impacto suspendem o ciclo.
- Em repouso, o pivô Visual permanece em `Vector2.ONE`. Os [quadros de repouso](../assets/sprites/player/animations.tres) usam pixels inteiros. As solas e a mão que segura o skate ficam fixas ao respirar. Os impulsos de pulo, pouso e esquiva ficam restritos às ações.
- [As folhas da campanha](folhas_87.md) usam manobras a 2,5 FPS e expressões a 4 FPS com tempos de exposição próprios. O percurso clássico usa [Descanso](../game/descanso_87.gd) a 12 FPS. O sinal `animation_finished` do `AnimatedSprite2D` encerra cada ação. Cada fila inclui uma ocorrência de cada clipe disponível. O skate quebrado suspende as duas manobras de prancha até o reparo. Um clipe ausente é ignorado.
- O equipamento de combate permanece selecionado durante a exibição da prancha. As manobras não movem o corpo físico, não ativam dano e não descontam energia.

| Sequência no SpriteFrames | Leitura na tela |
| --- | --- |
| `idle_breath` | Respiração a 4 FPS com poses sustentadas. O tronco varia um pixel. |
| `idle_look_around` | 2,5 s. Olha para a tela, mexe a cabeça e pisca. |
| `idle_kickflip` | 2,4 s. Agacha, salta, revela a lixa ao girar a prancha e pousa. |
| `idle_shove_it` | 2,4 s. Faz as pontas da prancha trocarem de lugar sob os pés. |
| `idle_nose_pick` | 2,5 s. Leva o dedo ao nariz e dá um peteleco em direção à tela. |

Somente o peteleco concluído emite `screen_booger_splat`. O [GameHUD](../game/hud/game_hud.gd) desenha uma gota verde de 6 × 6 pixels na região central da área segura. Ela escorre 8 pixels, estica até 10 de altura e desaparece no último segundo dos 3,5 segundos de efeito. A gota não intercepta o toque.

O jogo monta os quadros de repouso uma vez, em células de 256 × 192. A arte vem dos atlas de salto, skate e remada. Não há folhas pendentes. A tabela `SEQUENCIAS` agrupa pares de pose e duração em passos de física. A textura da lixa e os desenhos do shape completam o giro. A [trilha do andar](passada_87.md) continua vinculada à distância percorrida.

## Como verificar

Na raiz, com Godot 4.8, execute os dois modos do [teste de expressão](../tests/expressao_87.gd).

```powershell
godot --headless --path . --fixed-fps 60 --script res://tests/expressao_87.gd -- --ensaio --demo
godot --path . --resolution 1152x648 --fixed-fps 60 --disable-vsync --script res://tests/expressao_87.gd -- --ensaio --demo --foto
```

O teste acompanha duas rodadas completas e mede cada intervalo, a troca de ordem, a estabilidade dos pés e o retorno ao jogo. Também testa um pulo em cada ação, ataque, toque, interrupção do peteleco, pausa, reparo e falta de quadros. O [teste da HUD](../tests/game_hud.gd) mede a posição e a duração da gota. Veja o [registro gráfico](../build/qa/folhas_expressao_87_pck.log).
