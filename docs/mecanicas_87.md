# Rasura · Andar, pular, lutar e usar especiais

Essas quatro ações são a prioridade do trecho jogável. Revise primeiro a resposta do controle, a leitura da pose e o que acontece com o adversário. O Herói mantém a escala 0,30. A direção, os ataques e as regras de contato são os mesmos no PC e no Android.

[Reações ao movimento e quatro ações em repouso](expressao_87.md)

## Prova rápida

Abra [Treinar Heroi.cmd](../Treinar%20Heroi.cmd). No Windows, F6 alterna entre cais e treino de luta, F7 repete o trecho. Na arena F7 restaura os dois lutadores, conserva a arma do Herói e repõe três cargas. Também é possível entrar no treino pelo [ensaio do cais](../Testar%20desde%20o%20cais.cmd). F8 ou [Testar Quebra-Mar.cmd](../Testar%20Quebra-Mar.cmd) abre o confronto final. Saia da marca vermelha no chão, vire para a pinça e experimente L assim que ela atingir o piso. Salte as ondas antes de atingir o centro da fornalha. F6 retorna ao cais. Os atalhos F6, F7 e F8 funcionam apenas com `--ensaio`. A partida normal mantém os custos e os pontos de retorno.

| Teste | Comandos | O que conferir |
| --- | --- | --- |
| Marcha | Toque A ou D, inverta e segure Shift | A sola transfere o apoio para o outro tênis. O braço acompanha a perna oposta. A passada acompanha o chão, inclusive na troca de sentido. |
| Salto | Toque Espaço, depois segure. Repita no ar | O toque sobe menos. A segunda impulsão exige novo comando. Na prancha o primeiro salto conserva o embalo e a segunda impulsão fica indisponível. |
| Combate | V percorre os cinco equipamentos disponíveis. J ou Z ataca. K esquiva. | Com skate na mão, dê três toques rápidos. Com soco inglês, emende dois socos e chute. O quarto toque reinicia a série. No ar o chute e a prancha têm alcances próprios. |
| Especial | L com as três marcas cheias. No toque use a estrela. | Cada acerto comum acrescenta uma carga até três. Se faltar energia, as marcas vazias reagem brevemente. O modo com efeitos reduzidos preserva o indicador estático. |

## Roda de equipamentos

Segure **Q**, **Tab**, **R** ou **LB/L1** para reduzir o tempo a 25%. Aponte com WASD, setas, mouse, direcional ou analógico direito. Solte para equipar. Esc cancela. A troca aguarda a recuperação se um ataque ou engate estiver em curso. O relógio volta à escala anterior ao fechar, inclusive durante uma pausa de impacto.

Os setores são io-iô em cima, taco embaixo à direita e soco inglês embaixo à esquerda. As teclas de 1 a 5 conservam a ordem abaixo. Com a roda aberta no controle, pressione L3 para selecionar o skate ou R3 para o scanner e solte LB/L1. O álbum usa B no teclado e Y ou triângulo no controle.

No Android, toque no círculo acima do salto e toque em um setor. Também vale segurar, arrastar e soltar. Para percorrer os cinco equipamentos use o botão com duas setas. Para mirar com o io-iô, arraste a partir de uma direção do lado esquerdo e use o ataque com outro dedo. O indicador mostra o rumo do disco. [Guia de integração](ioio.md).

| Número com a roda aberta | Equipamento | Ataque com J, Z, X ou quadrado | Alcance inicial em unidades da fase |
| --- | --- | --- | --- |
| 1 | Skate | Sequência de pranchadas, ataque aéreo e saída da montaria | 33 |
| 2 | Io-iô | Disco com retorno automático e mira em oito direções. W e seta para cima miram. Use Espaço para pular | 175 a partir da mão |
| 3 | Taco de beisebol | Golpe pesado de 30 pontos | 46 |
| 4 | Soco inglês | Dois socos e chute, 12 por contato | 28 |
| 5 | Scanner Tech | Feixe horizontal fino de 15 pontos | 134 |

A habilidade usa **G**, **RT** ou o botão acima do skate no toque. Com o skate, o bumerangue causa 60 pontos por alvo na ida ou na volta, uma vez por lançamento. Mova-se após soltar a prancha para ver o retorno acompanhar o Herói. Com o io-iô, olhe para uma argola acesa e acione a habilidade. Pule durante a puxada para sair mais cedo. J continua disponível para atacar perto de um aro.

O [skate](equipamentos_87.md) começa com 100 pontos. Um acerto comum de skate gasta 5. O bumerangue, a abertura do especial de skate e os golpes de inimigos recebidos em cima da prancha gastam 25 cada. As pontas tiram 15 da prancha montada. Com menos de 25 pontos, use a prancha de perto ou procure uma chave. A zero, o Herói troca o skate por soco inglês. O skate quebrado impede montar e reduz a velocidade a pé em 25%. As chaves recuperam até 25 pontos. Na rota clássica elas voltam após 22 segundos de simulação. As três armas da roda são ilimitadas.

Veja [a roda](../build/qa/roda_87.png), [os contatos](../build/qa/ataques_roda_87.png), [a argola](../build/qa/gancho_87.png) e [o reparo](../build/qa/reparo_87.png). Execute [o teste da roda](../tests/roda_87.gd) na cena real com `--fixed-fps 60 --script res://tests/roda_87.gd -- --ensaio --demo`. Acrescente `--foto` ao final com renderização em 1152 × 648 para atualizar essas imagens.

### Verificação dos pacotes

No Windows, a [suíte de exportação](../build/qa/flamingo_exportar.log) incluiu a roda. O [teste de teclado](../build/qa/entrada_roda.log) injeta R, números e G pelo viewport, sai de foco e fecha a cena durante a seleção. O [teste no pacote](../build/qa/roda_pck.log) cobre também o controle e o toque por eventos simulados.

Em uma versão anterior, o APK de depuração foi aberto em emulador Android 36 x86_64 com área de 1200 × 540. O material do Herói em [pulso_movel.gdshader](../game/pulso_movel.gdshader) conserva o alfa do sprite, o relógio por perfil e o giro das rodas. A versão de desktop ocultava o personagem no SwiftShader. Veja [arremesso](../build/qa/skate_roda_android.png), [seleção por arrasto](../build/qa/roda_emulador.png) e [ataque com o io-iô](../build/qa/ioio_emulador.png). O [log do emulador](../build/qa/roda_android.log) registra falha de ligação de SceneShaderGLES3 por limite de uniformes. As capturas validam a interface 2D e os comandos mostrados. Faltam medir fluidez e multitoque em celular físico.

## O que diferencia os especiais

- **Skate.** A prancha sai da mão. Um acerto libera a aproximação e até quatro golpes. Se passar longe, a sequência termina no lançamento. Na arena, o teste cobre 95 unidades de distância antes da aproximação e também um erro a 174.
- **Soco inglês.** Uma entrada curta abre uma sequência de dois socos e dois chutes, que pode terminar antes se o alvo bloquear. Cada contato tem um identificador. Segurar a tecla não duplica o dano.
- **Taco de beisebol.** O alcance sobe a 52 e o golpe tira 45 pontos.
- **Scanner Tech.** O feixe alarga e atinge 172 unidades, com 30 pontos de dano.
- **Io-iô.** Após conectar, o fio segura Bigorna por 0,46 s de simulação. O calor sobe, a descarga tira 45 pontos, o alvo recua e cai de joelho se sobreviver. A pausa congela o relógio. Reiniciar no meio do laço cancela a descarga.
- Contra Bigorna com vida cheia, a abertura da série de skate ou de punhos aproxima o Herói. Os dois impactos seguintes tiram 15 pontos cada. A guarda interrompe o restante da sequência.

[Quadros de contato](../build/qa/gestos.png) · [Captura e descarga no vídeo](../build/qa/descarga_87.png) · [Passada](../build/qa/flamingo_passos.png) · [Skate](skate_87.md) · [Partida gravada antes da guarda](../build/Rasura.mp4)

## Guarda e furtividade

Para o cais e o Flamingo da campanha, veja [Fagulhas da Fase 1](inimigo_comum.md). Ali o bloqueio é frontal e recebe 25% do dano leve. Os tempos da tabela a seguir valem para o treino e o percurso clássico.

No **F6**, segure R, aperte 4 e solte R para escolher soco inglês. Chegue perto de Bigorna e aperte J três vezes. Dois socos tiram 24 pontos. O chute encontra o [arco da guarda](../build/qa/guarda_87.png). Mude para o taco com R e 3, solte R e use J. Repita com F7 e tente lançar o skate com G após escolher R e 1.

Bigorna, os Fagulhas e os adversários do laboratório herdam [a máquina de estados](../game/inimigo.gd). A fase avança o relógio uma vez por passo de física. O menu pausa os contadores, o impacto segura as poses e a roda desacelera a simulação. O Quebra-Mar conserva as janelas das pinças e da fornalha.

| Estado | Resposta |
| --- | --- |
| PATROL | Patrulha a faixa de piso ou vigia a plataforma curta. |
| ALERT | Confirma a linha de visão por 0,12 s em Sete Pontes. |
| CHASE | Persegue até o alcance próprio do golpe. Se perder o alvo, volta a patrulhar. |
| ATTACK | Mantém a direção do aviso e abre a janela de contato da luva, da mordida ou do disparo. |
| RETREAT | Recua de frente para o jogador por 0,4 s. Ao terminar, verifica a visão outra vez. |
| HITSTUN | Sofre [recuo e dois pulsos de branco](../build/qa/impacto_87.png) durante 0,25 s. O modo de efeitos reduzidos conserva a pose e o recuo. |
| DEFEND | Após a segunda reação, bloqueia por 1,2 s. Só o taco e a prancha arremessada rompem a guarda. |

Dois acertos que causam dano contam como consecutivos se ocorrerem em até 0,8 s de simulação. Esse valor fica em `INTERVALO`. Um golpe leve extra durante a reação do segundo acerto já é bloqueado. Cada contato tem um identificador. Uma pranchada bloqueada preserva a durabilidade do skate. Golpes bloqueados não dão carga. O bumerangue de G e a abertura arremessada do especial L gastam a prancha ao lançar. Os Fagulhas têm 30 de vida. Dois socos ainda deixam 6 de vida e ativam a guarda.

Agache com **S ou ↓** na [faixa escura](../build/qa/sombra_87.png) na entrada do Flamingo, antes de cada encontro das docas ou na chegada à galeria. O alcance do raio frontal cai de 312 para 156 unidades no Bigorna, de 296 para 148 nas docas e de 414 para 207 na galeria. Ficar de pé ou sair da sombra restaura a distância. Paredes sólidas bloqueiam o raio. Grades vazadas deixam a visão passar. Uma mordida ou um disparo já iniciado continua.

O [teste da FSM](../tests/fsm_87.gd) usa os comandos da cena real. Execute com `--fixed-fps 60 --script res://tests/fsm_87.gd -- --ensaio --demo`. Com renderização, acrescente `--foto` para renovar as três imagens. Confira 15, 72 e 24 passos de simulação para reação, guarda e retirada.

Veja [o ensaio gráfico](../build/qa/fsm_87.log), [a sequência de teclas simuladas no treino](../build/qa/teclas_fsm.log) e [a verificação no pacote Windows](../build/qa/fsm_pck.log). A [execução em 1200 × 540](../build/qa/fsm_toque.log) usa a interface de toque do PC com efeitos reduzidos. O desempenho em celular físico ainda precisa de medição.

## Regras para manutenção

- A [trilha de marcha](../tools/marcha_87.gd) e a [atuação](../game/atuacao_87.gd) trabalham em conjunto. Confira [as medições de sola e boné](passada_87.md), a ordem e a exposição nos dois sentidos. Pouse depois de um chute e aperte J de novo. Ao sair da janela de contato, o novo golpe pode começar no primeiro apoio. O io-iô preso conserva o vínculo. O [ritmo](../game/ritmo_heroi.gd) usa 168 unidades/s na marcha, 240 na corrida e teto de 328 no skate. O salto começa com 343 unidades/s para cima. A gravidade da descida é 1,64 vez a da subida. É possível inverter o movimento horizontal no golpe aéreo com skate. Verifique o controle com [as três personas](../tests/personas_87.gd).
- O [controle dos gestos](../game/gesto_87.gd) preserva uma soltura antecipada do pulo até a aterrissagem. Há 120 ms de tolerância na borda e 140 ms de antecipação. O teste distingue um impulso curto, um longo, um curto pedido antes de pousar e uma segunda impulsão manual.
- Mantenha a mesma janela de contato para a [animação](../game/atuacao_87.gd), o [alcance](../game/rua.gd) e o rastro. Leia os toques na pausa de impacto. Confirme o acerto antes de encurtar a recuperação e dê o passo de aproximação somente com piso à frente. Na [arena](../game/bigorna.gd), confira o recuo após cada golpe intermediário.
- A suíte em `tools/godot.ps1 testar` inclui os [32 casos da cena](../tests/gestos_87.gd) e a [prova de treino e toque](../tests/gestos_toque.gd). Rode também com renderização e veja o [registro de gestos](../build/qa/gestos_87.log) e o [registro no pacote Windows](../build/qa/controle_treino_pck.log). O toque simulado usa eventos da interface, sem simular o desempenho do aparelho.

```powershell
& $env:GODOT_BIN --path . --fixed-fps 60 --script res://tests/gestos_87.gd -- --ensaio --demo --foto
powershell -NoProfile -File .\tools\contatos_87.ps1
& $env:GODOT_BIN --path . --fixed-fps 60 --script res://tests/gestos_toque.gd -- --ensaio --treino
```
