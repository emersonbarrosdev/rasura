# Rasura · Sete Pontes

**F5** e [Jogar Rasura](Jogar%20Rasura.cmd) abrem a [Fase 01](scenes/stage_01.tscn) no projeto principal. O cais cabe em uma tela com um Borrador, a faixa de lama na direita e uma fenda opcional para o Submundo na marquise esquerda. O Windows e o APK usam essa mesma entrada. O teste ignora a economia e o perfil da campanha.

| Atalho | O que abre |
| --- | --- |
| [Testar Bancada](Testar%20Bancada.cmd) | [Combate e biomas](scenes/sandbox/playground_combate.tscn) com faixa de lodo à direita e um Borrador |
| [Testar Fase 01](Testar%20Fase%2001.cmd) | Mesmo ensaio de uma tela, sem progresso permanente |
| [Treinar Rasura](Treinar%20Rasura.cmd) | [Galpão](scenes/levels/combat_lab.tscn) com alvos, água, escada e jaqueta |
| [Testar Skate](Testar%20Skate.cmd) | [Sala do skate](scenes/combat_skate.tscn) com desgaste acelerado e alvo |
| [Abrir Rasura](Abrir%20Rasura.cmd) | Editor da Godot 4.8. Abra o [playground](scenes/playground.tscn) e use F6 para testar o vão |

## Ensaiar a mudança de piso

Abra **Testar Bancada** ou use **F6** em `scenes/sandbox/playground_combate.tscn`. Derrote o Borrador ou salte por cima dele. Aperte **F** no piso seco e cruze a faixa ocre diante da loja de discos. Durante a saída do skate, teste **J** e **Espaço** em passagens separadas. Tente **F** várias vezes sobre a faixa e volte ao trecho seco. A prancha deve ficar disponível para uma nova montagem manual. [Critérios de aprovação e arquivos](RELATORIO_SKATE.md#bancada-de-combate).

## Jogar

- **A/D** ou setas movem. **Shift** acelera, **Espaço** pula duas vezes e **K/X** dá dash.
- **J** ou o punho na tela faz o primeiro soco. Repita para o segundo e, com um segmento de adrenalina, para chutar. Continue tocando para alternar soco e chute. Segurar não repete. **F** monta e desmonta. No ar ou no skate, **J** usa uma carga para o chute aéreo. [Folhas, recorte e combo](RASURA_COMBO.md).
- **1, 2, 3** selecionam skate, io-iô e taco. **Q** alterna. **C** usa o especial a pé no chão.
- A engrenagem ou **Esc** pausa a luta e abre o áudio. Arraste para ajustar o volume geral ou use **←/→**. **M** liga ou desliga o som durante o jogo. O volume e o mute ficam em `user://rasura_audio.cfg`, separados do progresso.
- Fique parado por **20 s** com o skate inteiro para ver o kickflip ou o shove-it. Um comando interrompe a manobra.

No toque, arraste o direcional até a borda para correr. A fileira inferior reúne ataque, dash e pulo. A estrela acima do pulo ativa o especial. Prancha e elo no alto montam o skate e alternam a ferramenta. No PC, passe `-- --toque` ao jogo para simular o painel. Consulte o [mapa de comandos e o roteiro de aprovação no PC e Android](ENTRADA.md).

## Ensaio do cais

Consulte a [Bíblia](docs/referencias/HEROI_BIBLIA_DO_JOGO.md) e os [critérios de aprovação da Fase 01](docs/referencias/HEROI_FASE_01_ESTACAO.md). A HUD mostra quatro marcas de vida, o indicador de pulso e uma barra de adrenalina com quatro segmentos. O fôlego aparece apenas em submersão. A água da baía é decorativa.

- Salte da marquise à esquerda para testar a correção de canto e o pulo após a borda. A fenda fica na extremidade esquerda da marquise. A área aberta no meio é para ganhar velocidade e inverter o sentido.
- O risco laranja no chão avisa o alcance do golpe do Borrador. Um ataque ativo causa dano uma única vez. A criatura tem 48 HP. Os dois socos e o chute tiram 12, 18 e 18 HP quando acertam.
- O nó `Fighters/Borrador` reaparece no ponto original após `respawn_delay` (3 s por padrão). A volta reabastece especial, estamina e ferramentas para o próximo teste. Ao perder a vida, o jogador volta ao início da mesma sala.
- [Ajustes do jogador](scripts/player/player_tuning.tres) reúne velocidades, acelerações, margens de pulo, recuo, soco e impacto. [Controle do ensaio](scripts/player/player_controller.gd) usa o jogador compartilhado.
- O [percurso completo](scenes/levels/sete_pontes.tscn) ficou reservado às regressões da campanha. A cena de teste não abre loja, cartas ou seleção de melhorias.

### Arquivos deste passe

| Função | Arquivos |
| --- | --- |
| Entrada e campanha em reserva | `scenes/stage_01.tscn`, `scenes/levels/sete_pontes.tscn`, `scenes/inicio.gd`, `game/save_manager.gd` |
| Sala, enquadramento e toque | `scripts/single_screen.gd`, `scripts/camera/arena_camera_rig.gd`, `scripts/quay_backdrop.gd`, `scripts/quay_controls.gd`, `scripts/quay_settings.gd` |
| Tinta procedural | `scenes/fx/ink_burst.tscn`, `scripts/fx/ink_burst.gd`, `shaders/ink_metaball.gdshader` |
| Física e perfil | `scripts/player.gd`, `scripts/player/player_controller.gd`, `scripts/player/player_tuning.gd`, `scripts/player/player_tuning.tres` |
| Combate e criatura | `scripts/combat/strike_area.gd`, `scripts/enemies/single_enemy_respawn.gd` |
| Passada e máscara da jaqueta | `tools/rasura.mjs`, `art/sprites/player/sheet_movimento_combate.png`, `art/masks/sheet_movimento_combate.png` |
| Validação e guia | `tests/single_screen.gd`, `tests/quay_audio.gd`, `tests/arena_fx.gd`, `tools/godot.ps1`, `README.md` |
| Regressão do percurso reservado | `tests/skatista.gd`, `tests/ink_stage.gd`, `tests/stage_01.gd`, `tests/dynamic_camera.gd` |

A Godot gerou os arquivos `.gd.uid` para os scripts novos. O [perfil](scripts/player/player_tuning.tres) define caminhada de 134 px/s, corrida de 204 px/s, aceleração de 3000 px/s², freio de 3600 px/s² e inversão de 4650 px/s². No ar, aceleração e freio são de 1650 e 1300 px/s². O salto aceita até 100 ms após a borda e guarda até 120 ms antes do pouso. A correção de canto é limitada a 2 px. A câmera tem zona central de ±44 px, antecipação de até 3 px e deslocamento total de até 6 px por lado. O impacto suspende os lutadores por 45 ms, arredondados ao passo de física, e o tremor dura até 100 ms.

### Sinais de impacto

Em [single_screen.gd](scripts/single_screen.gd), a sala conecta `hero.hurt` a `_on_player_hurt` e `enemy.died` a `_on_enemy_died` uma vez em `_ready()`. Ambos recebem o ponto de contato no mundo e o sentido horizontal. A sala instancia [InkBurst](scenes/fx/ink_burst.tscn) fora de `Fighters`, posiciona a raiz no contato e chama `splash()` para dano ou `burst()` para a baixa com poça. O sinal `enemy.impact` só produz respingos se o golpe não foi fatal. O mesmo Borrador reaparece com as conexões originais.

A retenção suspende apenas o processamento de `Fighters`. Pausar ou perder foco restaura o modo anterior e limpa o tremor sem escrever em `Engine.time_scale`. O [teste de impacto](tests/arena_fx.gd) confere essas transições. Com `-Foto`, também mede o contorno de 1 px no shader e grava `build/qa/cais_hurt.png`.

## Viagem entre salas

Na [Fase 01](scenes/stage_01.tscn), pule a partir do ponto inicial, avance à esquerda e entre na fenda sobre a marquise. Se precisar, use o segundo salto. No [Submundo](scenes/levels/submundo.tscn) o skate fica bloqueado. O selo devolve Rasura ao cais em (152, 216) com a vida, ferramenta, desgaste e energia da tentativa. A fenda se fecha. Na direita do cais, a lama ocupa X 329 a 401 e o piso termina em X 432. Cair no poço comum desconta 1 HP e devolve ao último apoio. Se o Borrador cair, ele reaparece pelo ciclo normal.

A [Cidade Flutuante](scenes/levels/cidade_flutuante.tscn) continua acessível com F6 para testar a outra origem. O destino do retorno vem da cena que iniciou a viagem. O [teste da rota principal](tests/phase_route.gd) cobre a ida, a penalidade, a volta, a fenda resolvida, a desmontagem e as quedas.

Caminhe até a lâmpada e depois até o livro à direita. Repita os símbolos com **1, 3, 2**, com as setas e confirmar, ou por toque nos botões. **Esc** ou o **×** fecha o painel. Afaste-se e volte para reabrir. Para testar a punição, escolha o triângulo três vezes e espere a barra vermelha esvaziar entre tentativas. O selo desconta 25 HP e libera outra rodada em 1,5 s. Se a vida zerar, o jogador renasce junto à lâmpada.

No Inspetor, ajuste `puzzle_sequence` (0 círculo, 1 triângulo, 2 cruz), `max_attempts`, `lockout_duration` e `hp_penalty` em `Submundo/SecretCapsule`. O `seal_id` precisa coincidir com o de `Stage01/Rift` ou `CidadeFlutuante/Rift`, conforme a origem. A resolução fecha a fenda nessa tentativa e retorna ao `Marker2D` indicado por `upper_return_marker` (`post_capsule_exit`).

Na Cidade Flutuante e no cais, **F** monta e desmonta. No ar, a saída fica para o pouso. No Submundo, a prancha riscada sinaliza o bloqueio. **Q** alterna entre io-iô e taco. [Ver o relatório e o roteiro de teste](RELATORIO_SKATE.md).

```text
LevelRoot → TransitionRouter.request_transition(destino, estado, cortina)
TransitionRouter → transition_started → origem suspensa
wake_up ou ascend concluído → commit_packed_scene → roteador aguarda também o destino
LevelRoot._ready → consume_handoff_for_scene → vida, direção e marcador aplicados
SceneTree.scene_changed → scene_ready_for_handoff(estado)
```

- [RunHandoffState](scripts/core/run_handoff_state.gd) copia dados da tentativa, incluindo dicionários e listas aninhadas em `flags`. Use valores independentes da sala, sem referências a nós. A queda fatal registra zero e o personagem renasce com a vida máxima. A viagem de volta captura a vida atual.
- [TransitionRouter](scripts/core/transition_router.gd) aceita uma solicitação por vez. O retorno `OK` significa que o pedido foi aceito. `ERR_BUSY` indica viagem em curso. Um erro assíncrono dispara `transition_failed`. A origem continua disponível em caso de falha de carregamento.
- Cada destino deriva de [LevelRoot](scripts/core/level_root.gd) e tem o jogador em `Fighters/Player`. Chame `super()` se sobrescrever `_ready()`. Atribua ao campo `markers` o nó com os filhos `Marker2D`. Sem correspondência, vale a posição inicial do jogador.
- A [transição de queda](scripts/core/fall_loading_transition.gd) confirma o fim da animação. O roteador valida a raiz antes da troca com `change_scene_to_node`, disponível na Godot 4.8 deste projeto. O [teste de viagem](tests/transition_router.gd) integra a suíte da fase.

## Um personagem compartilhado

O cais, a bancada e o Submundo instanciam [o mesmo jogador de combate](scenes/combat/arena_player.tscn) e [os mesmos controles e configurações de áudio](scenes/combat/arena_hud.tscn). Durante a sequência de símbolos só o painel recebe comandos.

O [Player](scenes/combat/player_sheets.tscn) compartilha o [controlador](scripts/player_sheet_controller.gd), o [banco com 41 clipes](art/sprites/player/player_sheets.tres), o pivô, as partículas, o rastro e as [manobras](scripts/combat/idle_tricks.gd). Na campanha reservada, a [instância da fase](game/jogador_87.tscn) herda essa cena. O [adaptador da campanha](game/heroi.gd) sincroniza o mesmo passo de física com a pausa, os impactos, a vida em segmentos, as melhorias e os checkpoints.

Consulte [as folhas](FOLHAS.md), [o galpão](COMBATE.md) e [o ensaio de skate](SKATE.md).

## Verificar

```powershell
powershell.exe -NoProfile -File .\tools\godot.ps1 testar
powershell.exe -NoProfile -File .\tools\fase01.ps1 -Testar -Foto
```

Os testes usam o perfil de ensaio. Os logs e as capturas em `build/qa/` são substituídos a cada execução. [O teste do skatista](tests/skatista.gd) confere o mesmo controlador, banco, pivô e manobras nas quatro cenas e testa os comandos na campanha. O [teste de uma tela](tests/single_screen.gd) carrega a entrada real do projeto, valida o tempo de retorno, a colisão, a animação, o teclado e o toque. As capturas deste ensaio têm prefixo `nucleo_`.
