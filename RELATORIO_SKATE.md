# Rasura · Skate e regras de superfície

## O que mudou em jogo

O banco compartilhado passou de 39 para **41 clipes**. Os 20 recortes de `walk` e os 16 de `run` já estavam sem prancha. A leitura de corrida vinha da pose usada na remada e de gestos de espera em pé sobre o skate. Também faltava uma transição ao apertar **F**.

| Ação | Quadros | Reprodução |
| --- | ---: | --- |
| `skate_mount` | 7 | 30 FPS, até 1,55× em movimento. A mão puxa a prancha, apoia as rodas e o pé dianteiro entra primeiro. |
| `skate_ride` | 24 | 30 FPS a 235 px/s. O pé dianteiro sustenta o peso. O traseiro toca o piso, empurra, volta pelo ar e apoia na lixa. |
| `skate_brake` | 5 | 30 FPS. Recolhe o pé quando a remada é interrompida. |
| `skate_dismount` | 7 | 35 FPS, cerca de 200 ms. Reaproveita os sete desenhos de entrada em ordem inversa. |

Um segundo toque em **F** durante a transição inverte o progresso. Um pedido de saída no ar espera o apoio das rodas. Outro toque cancela o pedido. Um novo comando de salto, dash ou ataque pode interromper a saída de imediato. O pulo duplo continua sujeito à configuração do Player.

O `AnimatedSprite2D` usa Nearest. A célula de 192 × 104 tem pivô em (96, 100), offset (0, −48) e escala visual 0,5. A última linha ocupada pelas rodas é 99. O marcador `Visual/WheelContact` fica na origem física e orienta a emissão de poeira. O `CharacterBody2D` continua se deslocando com `move_and_slide()`. A cápsula mantém escala unitária. O personagem não usa TileMapLayer.

## Bancada de combate

[Testar Bancada](Testar%20Bancada.cmd) abre [playground_combate.tscn](scenes/sandbox/playground_combate.tscn) em ensaio. A cena inicia com um Rasura, um Borrador e recursos locais. Ela ignora vida, destino e bônus de outras partidas. Nenhuma loja ou escrita de progressão participa da luta. Volume e mute seguem sendo preferências de áudio. A [Fase 01](scenes/stage_01.tscn) herda a mesma arena para manter o F5 e os marcadores do roteador, com a faixa de lama ativa, a fenda na marquise e o poço à direita.

### Decisão de superfície

| Recurso | Área | Skate |
| --- | --- | --- |
| [urban_dock](scripts/world/urban_dock.tres) | Piso seco da bancada e do cais, padrão do personagem | Permitido |
| [underworld_mud](scripts/world/underworld_mud.tres) | Faixa ocre entre X 356 e 428 na bancada, X 329 e 401 na Fase 01 e todo o Submundo | Bloqueado |

O [SkateGate](scripts/player/skate_gate.gd) pertence ao jogador. A sala fornece a política inicial pelo `LevelRoot`, aplicável antes do primeiro passo físico. Cada [BiomeZone](scripts/world/biome_zone.gd) usa `body_entered` e `body_exited` de uma Area2D de camada 0 e máscara 2. A maior prioridade vence. A faixa de contato tem prioridade 10 e o cais tem prioridade 0. Ao sair ou remover a zona, volta a valer a próxima área ativa ou a regra da sala. O Submundo já inicia bloqueado mesmo antes do primeiro contato. A política fica fora do estado de viagem.

Se o jogador entrar montado, `availability_changed(false)` encerra a ação de skate e libera `MOVE` no contato. A pose `skate_dismount` usa o mesmo apoio das rodas por até 200 ms. Um golpe ou salto pode interrompê-la. A saída conserva o embalo e a altura do corpo. A cápsula permanece no mesmo lugar em relação aos pés, com escala unitária. O deslocamento continua em `move_and_slide()`. Um arremesso em curso perde o projétil e o alvo. Durante a aproximação especial, o excesso de velocidade é limitado ao ritmo de corrida. No ar, a velocidade vertical permanece intacta.

A prancha riscada acompanha o bloqueio. A desmontagem forçada ou uma tentativa de **F**, **1** ou **C** com skate emite `skate_blocked(&"biome_locked")`. O ícone pulsa por 320 ms e o AudioManager toca o som de bloqueio de 260 ms. O intervalo mínimo entre avisos é de 450 ms por personagem. A recusa conserva durabilidade e energia. **Q** alterna entre o taco e o io-iô. A espera mantém os gestos sem skate. Ao sair da faixa, o jogador escolhe quando remontar.

### Critério para avançar às ilhas

- [ ] Na bancada, atravessar nos dois sentidos a pé e montado. Conferir o contato dos tênis e rodas, sem salto de posição, pé atravessando o piso ou montagem automática no retorno.
- [ ] Repetir **F** e, em outra passagem, tentar **1** e **C**. Conferir aviso único dentro de 450 ms, som respeitando o mute e carga inalterada.
- [ ] Interromper a desmontagem com soco e salto. Testar o nado, o taco e o io-iô no ensaio de bioma. Conferir retorno do Borrador após 3 s sem duplicação ou alteração do perfil.
- [ ] Confirmar regressão sem falhas, leitura em tela cheia no PC e toque simultâneo no S20 físico. Antes de expandir, aprovar visualmente o contato das rodas e a clareza do ícone nos dois formatos.

O [ensaio de zonas](tests/biome_gate.gd) mede travessia, ações, áudio e isolamento. O [ensaio de skate](tests/skate_biome.gd) cobre a Fase 01, o Submundo e o nado em uma zona de água temporária. O toque do teste automático é simulado.

### Arquivos desta integração

| Área | Arquivos |
| --- | --- |
| Novos | `scenes/sandbox/playground_combate.tscn`, `scripts/world/biome_policy.gd`, `scripts/world/biome_zone.gd`, `scripts/world/urban_dock.tres`, `scripts/world/underworld_mud.tres`, `scripts/player/skate_gate.gd`, `tests/biome_gate.gd` e `Testar Bancada.cmd`. A Godot gerou um `.uid` para cada script novo. |
| Cenas alteradas | `scenes/stage_01.tscn`, `scenes/combat/player_sheets.tscn` e `scenes/levels/submundo.tscn` |
| Scripts alterados | `scripts/core/level_root.gd`, `scripts/core/skate_lock_icon.gd`, `scripts/single_screen.gd`, `scripts/player_combat.gd`, `scripts/combat/idle_tricks.gd` e `scripts/visual.gd` |
| Testes e guias | `tests/skate_biome.gd`, `tests/transition_router.gd`, `tools/godot.ps1`, `README.md` e `RELATORIO_SKATE.md` |

## Direção de arte pendente

| Área | Substituição proposta | Leitura que deve permanecer |
| --- | --- | --- |
| Acima, Cidade Flutuante | Trocar “Sete Pontes · Cais · 1987”, “Records”, o comércio e o horizonte portuário por arcos de lombadas, fachadas sobre folhas suspensas e pontes de papel rasgado. As fibras expostas e as letras interrompidas devem convergir para a fenda da página dos irmãos. | Usar o papel mais claro na borda caminhável, céu frio e dessaturado ao fundo, tinta escura atrás da silhueta e luz de cor concentrada na fenda. |
| Abaixo, Submundo | Integrar a galeria existente ao livro com restos de páginas, lodo nas margens e lama escorrendo dos canos. Trocar a faixa reta ciano por uma borda úmida com reflexos curtos e poças. | Separar piso sólido, lama e água nadável pela forma da borda e movimento do reflexo. Reservar as cores mais vivas para a saída e os sinais de interação. |

O cenário da arena de aprovação permanece no cais. As duas salas da viagem ainda são ensaios separados. A troca de cenários acima é proposta de arte.

## Verificação reproduzível

- [ ] **F5** abre o cais. Alterne A/D com e sem Shift. Observe os tênis nos dois sentidos e a ausência de prancha sob a caminhada.
- [ ] Aperte **F** parado, avance, solte a direção e aperte **F** de novo. Confira a mão, as duas rodas no piso, os joelhos flexionados e o retorno do pé à lixa. Repita com dois toques rápidos em **F**.
- [ ] Pule montado, peça a saída no ar e deixe pousar. Repita apertando pulo novamente antes do pouso. O duplo deve responder quando habilitado.
- [ ] **F6** em `scenes/levels/cidade_flutuante.tscn`. Caia pela direita ou atravesse a fenda esquerda. No Submundo teste **F**, **1** e **C** antes de trocar de equipamento. Confira a prancha riscada e o pulso de cor. Teste **J** repetido, **2 + C**, **3 + C** e **Q**.
- [ ] Volte pelo selo à direita. A Cidade deve permitir montar novamente. Repita com F5 saltando na marquise à esquerda. Confira o retorno ao cais com a fenda fechada.

### Evidências no PC

- A regressão de 16 suítes e o teste específico do bioma estão em [regressao.log](build/qa/parecer/regressao.log) e [idle_skate_biome.log](build/qa/idle_skate_biome.log).
- [Revisão em 30, 60 e 120 FPS](build/qa/parecer/skate_review.log). A captura gráfica a 60 FPS registrou 750 exposições, correspondentes às 375 posições dos 41 clipes nos dois sentidos. O teste mede cobertura. O julgamento da fluidez continua visual.
- [Montagem](build/qa/skate_mount_review.png) · [Remada à direita](build/qa/remada_24.png) · [Remada à esquerda](build/qa/remada_24_esq.png) · [Bloqueio](build/qa/skate_bloqueado.png).
- Na gravação local `teste completo.mp4` em torno de 60,8 s, a seleção pontilhada acompanha o cursor e escurece o exterior. Não encontrei desenho equivalente na arena. [A captura do viewport aos 60,8 s](build/qa/skate_minuto.png) saiu limpa. A origem exata da sobreposição externa não foi confirmada. Nenhuma ferramenta de captura do sistema foi desativada.
- Os ensaios usaram Godot 4.8 no Windows. Falta conferir o toque e a legibilidade do ícone em aparelho Android.

```powershell
powershell.exe -NoProfile -File .\tools\godot.ps1 testar
powershell.exe -NoProfile -File .\tools\revisao.ps1 -Capturas
```

### Histórico de arquivos do passe de poses

| Área | Arquivos |
| --- | --- |
| Personagem | `scenes/combat/player_sheets.tscn`, `scripts/player_combat.gd`, `scripts/player_sheet_controller.gd`, `scripts/combat/idle_tricks.gd` |
| Regra e indicador | `scripts/core/level_root.gd`, `scenes/levels/submundo.tscn`, `scripts/core/skate_lock_icon.gd` e seu `.uid` |
| Geradores | `tools/rasura.mjs` e `tools/recortar_rasura.ps1` |
| Banco, atlas e máscaras | `art/sprites/player/player_sheets.tres`, `sheet_movimento_combate.png` e `sheet_estados_loot.png` em `art/sprites/player/` e `art/masks/`, com reimportação pela Godot |
| Testes | `tests/skate_biome.gd` e seu `.uid`, `tests/combat_lab.gd`, `tests/combat_skate.gd`, `tests/idle_tricks.gd`, `tests/player_sheets.gd`, `tests/transition_router.gd`, `tests/revisao/coverage.gd`, `tests/revisao/montar.gd`, `tools/godot.ps1`, `tools/revisao.ps1` |
| Documentação | `FOLHAS.md`, `README.md`, `RELATORIO_SKATE.md` |
