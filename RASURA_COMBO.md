# Rasura · Recorte por ação e combo

## Como testar

Abra **Testar Bancada.cmd** ou execute [playground_combate.tscn](scenes/sandbox/playground_combate.tscn) com F6. A bancada mantém uma tela e um Borrador com retorno em 3 s. F5 inicia a [Fase 01](scenes/stage_01.tscn). As duas e o Submundo usam [arena_player.tscn](scenes/combat/arena_player.tscn).

- No chão, pressione **J**, X no Xbox, quadrado no PlayStation ou o botão de punho. O primeiro soco tira 12 HP. Outra batida emenda o segundo, que tira 18 HP. A terceira aciona o chute de 18 HP se houver uma carga completa. A partir daí, cada toque alterna soco e chute enquanto houver recursos. Segurar não repete.
- A barra abaixo da vida começa com 50/100. Cada soco que acerta sem bloqueio soma 10, no máximo uma vez por golpe. Cada chute custa 25 ao iniciar, mesmo se errar. A estamina continua independente e custa 6 por soco, 10 por chute e 15 no skate. O especial continua em C.
- O jogo guarda o primeiro ataque por até 100 ms. Durante um golpe, até duas batidas ficam na fila por até 500 ms cada. A pausa de impacto suspende a contagem da fila. Também é possível emendar em até 140 ms após a recuperação. Água, dano, especiais e perda de foco desfazem a sequência.
- Em salto livre, J com carga executa o chute aéreo. Sem carga sai um soco. No skate, J com carga inicia o chute e solta a prancha. A lama desmonta o skatista. Os ensaios antigos do galpão continuam com comandos individuais.

## Recorte em lote

Na raiz do projeto, com Godot 4.8 instalado pelo WinGet ou a variável GODOT apontando para o executável, rode o comando abaixo.

```powershell
powershell.exe -NoProfile -File .\tools\recortar_rasura.ps1
```

O [script](tools/recortar_rasura.ps1) chama primeiro [rasura.mjs](tools/rasura.mjs) para desenhar o personagem, as poses, o skate, o io-iô e as máscaras em grades vazias. O gerador requer Node.js com `npm ci --prefix tools` na primeira instalação. O [recorte Godot](tools/slice_rasura_sheets.gd) usa as regiões do [banco do treino](art/sprites/player/player_sheets.tres) e os desenhos extras de [tools/folhas](tools/folhas/), importa os PNGs e empacota os dois bancos de animação. O [card](docs/referencias/visuais/ref_rasura_sheet.png) serve de referência visual e fica fora da importação.

O utilitário remove o fundo uniforme conectado às bordas sem apagar pixels fechados dentro da figura. Detecta a faixa azul extensa de borda a borda no nado e conserva a parte acima dela. O nado de produção já tem alfa e o corpo inteiro, então mantém as 12 braçadas. Água e espuma seguem no cenário e nos emissores. O recorte automático não reconstrói pixels que estavam ocultos pela água.

## Contrato dos atlas

O [banco do jogador](assets/rasura/player_frames.tres) usa células de **192 × 104 px**, até 8 colunas, `feet_anchor` em **(96, 100)**, `offset` em **(0, −48)** e escala visual **0,5**. A linha y=99 é o último pixel de apoio. A translação do quadro é aplicada ao recorte e à máscara antes de gerar o atlas. Os quadros de voo preservam a distância original ao chão. A cápsula não herda escala. O [banco de retratos](assets/rasura/portrait_frames.tres) usa **56 × 56 px**, pivô central e offset zero.

| Clipe | Quadros | FPS nominais | Reprodução |
| --- | ---: | ---: | --- |
| idle | 8 | 4 | ciclo |
| walk | 24 | 69,402985 | ciclo |
| run | 18 | 64,705882 | ciclo |
| jump | 2 | 8 | única |
| fall | 4 | 20 | única |
| land | 1 | 13,333333 | única |
| crouch_walk | 24 | 60 | ciclo |
| combo_1 / combo_2 | 5 cada | 20 | única |
| kick | 10 | 30 | única |
| skate_mount | 7 | 30 | única |
| skate_ride | 24 | 30 | ciclo |
| skate_dismount | 7 | 35 | única |
| bat / yoyo / powerup | 6 cada | 12 | única |
| swim | 12 | 16 | ciclo |
| hurt | 3 | 10 | única |
| death | 6 | 8 | única |
| portrait_idle | 1 | 1 | parado |
| portrait_talk | 4 | 9 | ciclo durante a fala |

O Godot ajusta a reprodução à velocidade real. Com 134 e 204 px/s, os dois ciclos avançam a 60 poses/s, em 400 ms e 300 ms. Os FPS da tabela são os nominais, a 155 e 220 px/s. A passada baixa percorre 30,4 px por ciclo a 76 px/s. O banco mantém os nomes antigos dos especiais como referências às mesmas texturas para preservar os efeitos. O [retrato](scenes/combat/rasura_portrait.tscn) aceita um balão em `bubble` no Inspetor. Fora da fala ele fica parado. Não há painel de diálogo novo na arena.

## Checklist

- [ ] A/D e S + A/D nos dois sentidos. Confira o apoio do tênis e a folga do boné. Solte S e inverta o sentido.
- [ ] Pressione J uma vez e depois segure. Teste três toques próximos do Borrador e observe os dois socos, a perna e a baixa única. Gaste a carga errando os golpes e confira o limite de dois socos.
- [ ] No toque, mantenha o direcional com um dedo e repita o punho com o outro. Verifique os seis alvos dentro da área segura e a engrenagem separada. Saia para a tela inicial durante o combo e retorne sem ataque pendente.
- [ ] Monte com F, cruze a faixa de lama e confira o retorno a pé. Tente montar e atacar na lama. No PC, alterne com Alt+Tab durante o segundo soco.
- [ ] Para repetir o teste automatizado da bancada, use `godot --headless --path . --fixed-fps 60 --script res://tests/rasura_combo.gd -- --ensaio --demo`. O teste requer o projeto-fonte.

## Redesenho e validação

- [Gerador de desenhos](tools/rasura.mjs), [fontes de produção e mapa de regiões](art/sprites/player/), [máscaras de tecido](art/masks/) e [folhas por ação](assets/rasura/sheets/). Os retratos ficam em [portraits](assets/rasura/portraits/). O [atalho antigo](tools/folhas.mjs) chama o novo gerador.
- [Controle de cadência](scripts/player/locomotion_fluidity.gd) e [cena compartilhada](scenes/combat/arena_player.tscn). O redesenho preservou o corpo físico, os comandos e as janelas de dano.
- [Comparação de pixels](build/qa/arte_comparacao.log) com a versão anterior em [ferramenta de comparação](tools/comparar_celulas.mjs). Nenhum dos 178 quadros das 19 folhas de ação ou dos 5 quadros de retrato aparece na amostra antiga. Esse resultado mede identidade de pixels. Algumas poses novas são compartilhadas entre ações, por exemplo a desmontagem reverte a montagem.
- [Fase 01 a 60 Hz](build/qa/Rasura_passo_60.mp4), [24 poses consecutivas de marcha](build/qa/ciclo_fase.png), [18 de corrida](build/qa/corrida_fase.png) e [amostra de ações](build/qa/rasura_acoes.png). A gravação é um recorte da partida no PC com a IA suspensa para isolar a atuação. A câmera do jogo continua inalterada.
- [Cadência](build/qa/arte_locomotion_fluidity.log), [folhas](build/qa/arte_player_sheets.log) e [combo](build/qa/arte_rasura_combo.log) somaram 134 verificações sem falhas. No trecho plano de apoio, a deriva calculada pelo desenho e pelo deslocamento foi de até 0,333 px na marcha e 0,400 px na corrida. A ponta do tênis agachado desviou até 0,233 px. O [registro de 444 quadros](build/qa/marcha.csv) inclui o índice do clipe, posição e velocidade.
- Também foram verificados o playground, o skate e o bioma, a janela do chute, as manobras de espera e a máscara da jaqueta. Os testes antigos de Android, áudio e toque não comprovam o desempenho da nova arte no aparelho.
- [Pacote de teste para Windows](build/Rasura-Fase01-Windows.zip) e [APK](build/android/Rasura.apk). O executável foi aberto em modo headless. A sessão gráfica foi verificada no Godot 4.8 em Windows. O APK foi exportado e assinado, sem ensaio físico no S20.
