# Rasura · Três folhas do skatista

[Iniciar o galpão](Treinar%20Rasura.cmd) · [Abrir a cena](scenes/levels/combat_lab.tscn) · [Ver o controlador](scripts/player_sheet_controller.gd) · [Banco de clipes](art/sprites/player/player_sheets.tres)

Use **F5** para a Fase 01. Abra `scenes/levels/combat_lab.tscn` e use **F6** para o galpão. A tabela descreve as fontes do treino. A bancada, a Fase 01 e o Submundo usam [o banco derivado por ação](RASURA_COMBO.md), com a mesma origem nos pés.

## Ensaiar

1. Use **D** e **K** ou **X** para conferir o rastro. Teste a volta com **A**.
2. Aproxime-se do primeiro boneco e toque em **3**, depois **C**, para testar o taco. Tente trocar de arma no meio do golpe. O jogo conserva a arma e o gasto de energia. O alvo fica caído por 2,15 s.
3. A meia distância, toque em **2**, depois **C**, para lançar o io-iô. O fio sai da mão. A ida e a volta compartilham o limite de um acerto por alvo. Use **1**, depois **C**, para testar o arremesso de skate e o combo após contato.
4. Passe sob o duto com **S + D**. Use **W** na escada e siga pela passarela até a jaqueta. Ela ativa `powerup_burst`. Em uma coleta comum válida, solte a direção por um instante para ver `pickup_item`. Um novo comando interrompe o gesto.
5. Entre na piscina, espere boiar e nade com **A/D**. Segure **S** por cerca de sete segundos. O oxigênio dura seis segundos debaixo d’água, a partir de 29 px de profundidade. A sequência `drown` termina com o retorno seguro.

## Recorte e pivô

O [gerador de pixel art](tools/rasura.mjs) desenha todos os quadros sobre células vazias. Os três atlas, o skate avulso, o carretel e as máscaras são gravados no projeto. As poses extras e os rostos intermediários ficam em [tools/folhas](tools/folhas/), fora da importação. Para reconstruir tudo, instale as dependências com `npm ci --prefix tools` e rode `powershell.exe -NoProfile -File .\tools\recortar_rasura.ps1` na raiz.

1. [Movimento e combate](art/sprites/player/sheet_movimento_combate.png)
2. [Especiais e travessia](art/sprites/player/sheet_especiais_travessia.png)
3. [Estados e coleta](art/sprites/player/sheet_estados_loot.png)

A célula é de **192 × 104**, com pivô em **(96, 100)**. O centro da célula é (96, 52). O `offset` de **(0, −48)** deixa a base da linha de pixels 99 no contato com o piso. Os 4 px inferiores acomodam a aura. O `AnimatedSprite2D` usa escala 0,5, Nearest e atlas sem mipmaps. O pé em repouso coincide com (0, 0) do corpo. A prancha solta tem pivô central próprio. Ao nadar o ponto de referência flutua 12 px abaixo da superfície. A cápsula fica fora do nó animado, em escala unitária.

## Clipes

As células são numeradas a partir de 1 em cada PNG gerado, da esquerda para a direita, em oito colunas. A tabela traz o FPS nominal. O gerador define durações relativas para o taco e o combo. A marcha e a corrida usam exposições uniformes, com o arco das mãos e a transferência de peso desenhados em cada pose. A reprodução nativa acompanha a velocidade no chão, a duração do salto e o tempo do dash.

| Folha | Clipe | Quadros | FPS | Repete | Células |
| --- | --- | ---: | ---: | --- | --- |
| 1 | `idle` | 8 | 4 | Sim | 16 · 1 a 5 · 11 · 33 |
| 1 | `walk` | 24 | 69,402985 | Sim | 34 a 57 |
| 1 | `run` | 18 | 64,705882 | Sim | 58 a 75 |
| 1 | `turn` | 2 | 30 | Não | 111 · 112 |
| 1 | `climb_exit` | 2 | 24 | Não | 76 · 77 |
| 1 | `jump` | 2 | 8 | Não | 6 · 7 |
| 1 | `apex` | 1 | 9 | Não | 8 |
| 1 | `fall` | 4 | 20 | Não | 78 a 81 |
| 1 | `land` | 1 | 13,33 | Não | 10 |
| 1 | `land_step` | 1 | 24 | Não | 9 |
| 1 | `dash` | 3 | 21,43 | Não | 12 · 13 · 14 |
| 1 | `punch` | 5 | 20 | Não | 17 · 18 · 19 · 20 · 17 |
| 1 | `kick` | 10 | 30 | Não | 113 a 122 |
| 1 | `skate_throw` | 4 | 13,33 | Não | 25 · 26 · 21 · 16 |
| 1 | `skate_ride` | 24 | 30 | Sim | 82 a 105 |
| 1 | `skate_brake` | 5 | 30 | Não | 106 a 110 |
| 3 | `skate_mount` | 7 | 30 | Não | 27 a 33 |
| 3 | `skate_dismount` | 7 | 35 | Não | 33 a 27 |
| 1 | `skate_flip` | 3 | 5,5 | Não | 30 · 29 · 28 |
| 1 | `bail` | 3 | 5 | Não | 15 · 31 · 32 |
| 1 | `air_kick` | 12 | 30 | Não | 123 a 134 |
| 2 | `special_bat` | 6 | 12 | Não | 1 · 2 · 3 · 4 · 5 · 6 |
| 2 | `special_yoyo` | 6 | 12 | Não | 7 · 8 · 9 · 10 · 11 · 12 |
| 2 | `special_combo` | 6 | 12 | Não | 13 · 14 · 15 · 16 · 17 · 18 |
| 2 | `climb` | 16 | 60 | Sim | 37 a 52 |
| 2 | `climb_top` | 8 | 60 | Não | 53 a 60 |
| 2 | `swim` | 12 | 16 | Sim | 25 a 36 |
| 3 | `death` | 6 | 8 | Não | 1 · 2 · 3 · 4 · 5 · 6 |
| 3 | `drown` | 6 | 8 | Não | 7 · 8 · 9 · 10 · 11 · 12 |
| 3 | `pickup_item` | 6 | 12 | Não | 13 · 14 · 15 · 16 · 17 · 18 |
| 3 | `powerup_burst` | 6 | 12 | Não | 19 · 20 · 21 · 22 · 23 · 24 |
| 3 | `crouch` | 1 | 6 | Sim | 25 |
| 3 | `crawl` | 2 | 7 | Sim | 25 · 26 |
| 3 | `idle_kickflip` | 38 | 16 | Não | 27 a 33 · 34 a 57 · 33 a 27 |
| 3 | `idle_shove_it` | 38 | 16 | Não | 27 a 33 · 58 a 81 · 33 a 27 |
| 3 | `ride_kickflip` | 24 | 16 | Não | 34 a 57 |
| 3 | `ride_shove_it` | 24 | 16 | Não | 58 a 81 |
| 3 | `idle_look_around` | 12 | 8 | Não | 82 a 93 |
| 3 | `idle_nose_pick` | 12 | 8 | Não | 94 a 105 |
| 3 | `ride_look_around` | 12 | 8 | Não | 106 a 117 |
| 3 | `ride_nose_pick` | 12 | 8 | Não | 118 a 129 |

O [controlador de espera](scripts/combat/idle_tricks.gd) sorteia quatro ações após 20 s no chão, com 2 s entre elas. Com o skate íntegro e permitido pelo bioma, a primeira sempre é uma manobra. A pé, o skatista coloca a prancha no chão, faz a manobra e recolhe o skate. Montado, entra direto na manobra. O [gerador das poses](tools/rasura.mjs) compartilha os quadros de giro entre as duas versões. O teste [idle_tricks.gd](tests/idle_tricks.gd) mede as esperas e as interrupções na cena do treino.

O repouso tem oito poses de respiração e piscada. A passada baixa tem 24 desenhos próprios. A Folha 2 inclui a sequência de socos e chutes do especial.

## Apoios e direção

O [ensaio do skate](RELATORIO_SKATE.md) cobre montagem, remada, frenagem e saída. `Visual/WheelContact` marca a origem física. O apoio das duas rodas coincide com a base dos pés. No Submundo, o controlador de espera conserva o olhar e o peteleco e exclui as duas manobras de prancha.

O [gerador de ciclos](tools/rasura.mjs) desenha boné, cabelo, rosto, punhos, jaqueta e tênis diretamente na grade de pixels. A Godot recebe cada pose pronta. Os ombros giram em oposição ao quadril. As poses 9 e 18 da corrida estão em suspensão.

Dois passos percorrem 53,6 px na marcha e 61,2 px na corrida. O [controle de locomoção](scripts/player/locomotion_fluidity.gd) calcula a cadência pela velocidade horizontal real após a colisão. As referências de reprodução a 1× são 155 e 220 px/s. Na Fase 01, as velocidades físicas continuam em 134 e 204 px/s. A troca de ritmo preserva o pé de apoio. A inversão usa duas poses próprias a 30 FPS, cerca de 67 ms.

O quadril oscila duas vezes por ciclo, com amplitude de 1 e 3 pixels de desenho, respectivamente na marcha e na corrida. O movimento está desenhado nos quadros para manter a sola no chão. A inclinação adicional tem limite de 6,5°. A poeira sai junto ao pé na terceira pose de cada passo, com intervalo mínimo de 95 ms. A transição entre ritmos não gera um segundo impacto.

O [teste da Fase 01](tests/locomotion_fluidity.gd) verifica os dois sentidos, a virada e a parada. No PC, compare o apoio com as juntas do piso em tela cheia a 1×. No Galaxy S20, confira o primeiro passo por toque, a inversão curta e a nitidez do tênis a 60 e 120 Hz.

A escada tem travessas a cada 12 px. O corpo sobe a 90 px/s. O avanço de 1,5 px troca uma pose, com oito poses por travessa. O jogo lê a altura após a colisão. Parar conserva a mão de apoio, descer inverte a sequência e a prancha permanece diagonal. No último degrau o pé livre se junta ao pé apoiado. O giro no patamar dura cerca de 83 ms e aceita interrupção imediata.

[Fase 01 com a nova arte a 60 FPS](build/qa/Rasura_passo_60.mp4) · [Andar](build/qa/ciclo_fase.png) · [Correr](build/qa/corrida_fase.png) · [Folhas e travessia](build/qa/folhas/treino.png)

A [cena herdada](scenes/combat/player_sheets.tscn) conserva o corpo, o canal exclusivo de ações, a câmera e os sinais das duas zonas. As propriedades `on_ladder`, `in_water` e `locked` leem essas referências e o bloqueio da máquina de estados. O emissor de contato herdado `Dust` recebe o nome `DustParticles` no treino. Ele, `WaterSplash` e `FxParticles` usam partículas aditivas em espaço global. As máscaras da jaqueta seguem cada atlas. O sprite do io-iô viaja com o fio e o recorte da prancha voando fica no projétil.

## Repetir a validação

```powershell
powershell.exe -NoProfile -File .\tools\godot.ps1 testar
```

Para gerar a [montagem do treino](build/qa/folhas/treino.png), execute a Godot com `--path . --fixed-fps 60 --script res://tests/player_sheets.gd -- --ensaio --demo --foto`. As linhas mostram dash, taco e io-iô, depois combo, escada e nado, e por fim afogamento, jaqueta e coleta.
