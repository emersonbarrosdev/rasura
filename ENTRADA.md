# Entrada da Fase 01 e da bancada de combate

Abra **Testar Bancada.cmd** ou use **F6** na [cena da bancada](scenes/sandbox/playground_combate.tscn). F5, o executável Windows e o APK do projeto iniciam na [Fase 01](scenes/stage_01.tscn), com a faixa de lama ativa e a fenda sobre a marquise à esquerda. Entre nela para acessar o Submundo e resolva o selo à direita para voltar ao cais. A bancada tem uma tela, um Borrador com retorno após 3 s e nenhuma loja ou progressão permanente.

## Comandos

As ações vêm de [project.godot](project.godot) e do [mapa de combate](scripts/combat/actions.gd) registrado quando o personagem entra em cena. Os nomes de controle seguem Xbox e PlayStation.

| Ação | Teclado | Controle | Toque |
| --- | --- | --- | --- |
| `move_left`, `move_right` | A, D ou ←, → | Direcional ou analógico esquerdo | Direcional fixo, zona neutra de 22% |
| `run` | Shift | RB / R1 | Passar de 82% do raio na horizontal |
| `down` | S ou ↓ | Direcional ↓ | Mover para baixo além de 68% do raio |
| `up` | W ou ↑ | Direcional ↑ | Sem botão dedicado na bancada |
| `jump` | Espaço, W ou ↑ | A / cruz | Seta para cima |
| `dash` | K ou X | B / círculo | Setas duplas |
| `punch` | J | X / quadrado | Punho para toda a sequência |
| `special` | C | LB / L1 | Estrela |
| `ride` | F | L3 | Prancha |
| `cycle` | Q | R3 | Elo |
| `equip_skate`, `equip_yoyo`, `equip_bat` | 1, 2, 3 | Alternar com R3 | Alternar com o elo |

A engrenagem ou Esc abre o áudio. M silencia. Esses atalhos pertencem ao menu. Na lama, o botão de prancha riscado ainda aceita a tentativa para emitir o aviso do SkateGate. O intervalo mínimo entre avisos é de 450 ms.

## Contrato de entrada

- O comando entra ao pressionar. O roteador guarda o salto por até 120 ms e o primeiro ataque por 100 ms. Durante o combo, retém até dois toques por 500 ms cada. Há mais 140 ms após cada golpe para continuar. [Regras e teste](RASURA_COMBO.md). O personagem recebe o tempo que sobrou do salto. Segurar um botão não enfileira repetições.
- Teclado, controle e toque usam o mesmo perfil de movimento, com 134 px/s a pé, 204 px/s em corrida e 100 ms de tolerância após sair da borda. O impacto pausa os lutadores por 45 ms. A física fica a 60 Hz.
- A HUD converte o recorte físico para 384 × 216 pelo transform do Viewport, incluindo as barras laterais. O painel de toque aparece em dispositivo móvel, tela sensível ao toque ou quando se passa `-- --toque` para o ensaio. Mudar o tamanho libera os dedos.
- A perda de foco limpa os comandos e pausa a luta. A volta espera os eventos de foco e retomada correspondentes e respeita uma pausa do menu.

## Histórico do ensaio anterior à unificação do ataque

| Verificação | Resultado |
| --- | --- |
| Combate no PC em janela de 1152 × 648 | Em 600 intervalos após 90 quadros de aquecimento, média de 60,00 FPS, mediana de 16,67 ms, p95 de 16,89 ms, p99 de 26,40 ms e máximo de 29,66 ms. Foram 9 impactos e 2 retornos do inimigo. |
| Toques simulados na Godot | Acertos nas 28 bordas internas, soltura fora do botão, dois dedos na mesma ação, teclado junto com toque e troca de tamanho. |
| Salto mantido | Cerca de 64,35 px por teclado, controle e toque simulados. Diferença máxima abaixo de 0,004 px na mesma execução. |
| Borrador | Oito ciclos no mesmo nó. O primeiro usou os 3 s normais, os sete seguintes usaram 0,48 s no teste. |
| Android 16 emulado, 2400 × 1080 | No APK final, 10 de 10 retornos com imagem e direcional centralizado depois de ir à tela inicial durante o movimento. A engrenagem respondeu ao toque no fim. |
| S20 físico | Pendente. A leitura em tela pequena, temperatura, resposta do polegar e estabilidade prolongada precisam de teste no aparelho. |

PC usa `canvas_items`. No Android, a configuração `window/stretch/mode.android="viewport"` desenha o jogo em 384 × 216 antes de ampliar, com menor detalhe de fundo. A mudança vale para toda a exportação Android. O tamanho lógico e a física seguem iguais.

Antes dessa mudança, houve tela preta intermitente ao reabrir a bancada no emulador. A renderização final ainda registrou `EGL_BAD_SURFACE` ao deixar o aplicativo, mesmo quando a imagem voltou. Um único retorno com tela preta ou comando preso reprova o ensaio no aparelho.

O pacote de depuração [RasuraBancada.apk](build/qa/RasuraBancada.apk) abre a bancada com a faixa de lodo. Confira as [dez retomadas](build/qa/retornos.png), o [tempo entre quadros](build/qa/entrada_pacing.log) e a [regressão](build/qa/parecer/entrada_regressao.log).

## Aprovação

### PC

- [ ] Abrir a bancada sem botões virtuais num monitor comum. Comparar andar, corrida, virada e salto no teclado e controle. O salto mantido deve variar menos de 0,2 px no ensaio automático.
- [ ] Alternar com Alt+Tab durante movimento, golpe e menu aberto. Soltar os botões fora do jogo. Nenhuma ação deve reaparecer ao voltar. O menu deve continuar aberto se já estava pausado.
- [ ] Derrotar o Borrador três vezes. Conferir um único retorno a cada ciclo, HP cheio, sem segundo inimigo, ficha ou compra.
- [ ] Medir o intervalo dos quadros em combate. A meta proposta é 60 FPS, 95% dos intervalos até 20 ms e nenhum acima de 33,34 ms em 600 intervalos após o aquecimento.

### Android físico

- [ ] Conferir os cantos, o recorte da câmera e a barra de gestos em paisagem. Tocar as quatro bordas internas de cada um dos sete botões, soltando fora. Esperar 28 acertos sem comando vizinho.
- [ ] Manter a direção ao pular e atacar com o outro polegar. Testar dois dedos no mesmo botão. Só o último a sair deve soltar a ação.
- [ ] Atravessar a faixa ocre montado. Confirmar saída limpa, prancha riscada, alerta sem repetição contínua e liberdade para saltar e bater. Remontar manualmente em piso seco.
- [ ] Voltar à tela inicial com o dedo no direcional e retomar dez vezes, inclusive durante golpe e pausa. Exigir imagem de volta e nenhum comando preso. Repetir após alteração da área útil.
- [ ] Repetir os três retornos do Borrador e verificar estabilidade dos quadros com o aparelho aquecido. A captura do emulador não mede a ergonomia dos polegares ou o desempenho do S20.

## Reproduzir

Use `powershell.exe -NoProfile -File .\tools\godot.ps1 testar` para a regressão. Para medir o tempo real em janela, com a Godot 4.8 no PATH, execute `godot --path . --disable-vsync --max-fps 60 --script res://tests/frame_pacing.gd -- --ensaio --demo`. Não use `--fixed-fps` nessa medição.

## Arquivos

- Criados em `scripts/` — `core/input_router.gd`, `ui/touch_hud_safe_area.gd` e respectivos arquivos `.uid`.
- Integração — `project.godot`, `scripts/player.gd`, `scripts/player_combat.gd`, `scripts/player_sheet_controller.gd`, `scripts/core/transition_router.gd`, `scripts/quay_controls.gd` e `scripts/quay_settings.gd`.
- Cenas — `scenes/levels/cidade_flutuante.tscn` e `scenes/levels/submundo.tscn` recebem o controle compartilhado. A bancada já tinha o nó Controls.
- Testes novos — `tests/input_router.gd`, `tests/frame_pacing.gd` e respectivos arquivos `.uid`.
- Testes e instruções atualizados — `tests/single_screen.gd`, `tests/quay_audio.gd`, `tests/biome_gate.gd`, `tools/godot.ps1` e `README.md`. Mapa e roteiro criados em `ENTRADA.md`.
