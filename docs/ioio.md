# Io-iô e roda de combate de Sete Pontes

O Herói entra com o skate na mão. Para experimentar o disco no cais, segure Q, aponte para cima, solte Q e use J. Em seguida, experimente W + D + J e compare o [ataque horizontal](../build/qa/ioio_cais.png) com a [diagonal no toque](../build/qa/ioio_diagonal.png). Para testar com um adversário, abra `Treinar Heroi.cmd`. F7 repete a tentativa e F6 volta ao cais.

## Controles

| Comando | Teclado e mouse | Xbox ou PlayStation | Android |
| --- | --- | --- | --- |
| Abrir a roda | Segurar Q, Tab ou R | Segurar LB ou L1 | Tocar no círculo acima do salto |
| Escolher | WASD, setas, mouse ou rolagem | Analógico direito, esquerdo ou direcional | Tocar no setor ou arrastar a partir do botão |
| Equipar | Soltar a tecla de abertura | Soltar LB ou L1 | Soltar o arraste ou tocar no setor |
| Cancelar | Esc | Menu ou Options | Tocar no centro ou fora do círculo |
| Atacar | J ou Z | X ou quadrado | Botão da arma |
| Mirar o disco | WASD ou setas | Analógico direito, depois direcional ou analógico esquerdo | Arrastar uma direção da esquerda e atacar com outro dedo |
| Pular com o io-iô | Espaço | A ou cruz | Seta de salto |
| Puxar pela argola | G | RT ou R2 | Botão acima do skate |
| Especial com três cargas | L | R3 com a roda fechada | Estrela |
| Álbum | B, E ou Enter | Y ou triângulo | Tocar na carta |

O botão de interação também atende a bancada. B abre o álbum diretamente. Enquanto o io-iô está equipado, W e a seta para cima servem para mirar. Espaço mantém o salto. Sem direção, o disco segue o último lado do Herói.

| Índice emitido por `weapon_selected` | Posição | Equipamento | Atalho com a roda aberta |
| --- | --- | --- | --- |
| 0 | Acima | Io-iô | 2 |
| 1 | Inferior direita | Taco de beisebol | 3 |
| 2 | Inferior esquerda | Soco inglês | 4 |
| Fora da roda | Atalho | Skate | 1 ou L3 |
| Fora da roda | Atalho | Scanner tech | 5 ou R3 |

V e o botão de duas setas percorrem os cinco equipamentos disponíveis. O skate quebrado fica indisponível até o reparo. As [três armas](equipamentos_87.md) têm uso ilimitado. A [roda](../build/qa/roda_87.png) reduz a simulação a 25% e restaura o tempo anterior ao sair. Um pedido feito durante o voo aguarda o recolhimento.

## Estrutura no editor

```text
Linha
├── Janela (SubViewport)
│   └── Heroi (CharacterBody2D)
│       ├── Visual
│       │   ├── AnimatedSprite2D
│       │   └── Ferramenta
│       └── YoyoWeapon (Node2D)
│           ├── Line2D
│           └── Head (Area2D)
│               ├── Sprite2D
│               └── CollisionShape2D (CircleShape2D)
└── RodaDeArmas (CanvasLayer)
    └── WheelRoot (Control)
        ├── Slot0 (Control)
        ├── Slot1 (Control)
        └── Slot2 (Control)
```

- [Entrada universal](../project.godot) define `attack`, `weapon_wheel` e os quatro sentidos `aim_*`. [Início](../scenes/inicio.gd) registra o movimento e as ações da fase. O HUD de toque continua usando a ação interna `atacar`. Ambas as entradas passam pela mesma fila.
- [Cena da roda](../game/weapon_wheel.tscn), [seleção](../game/weapon_wheel.gd), [área de cada setor](../game/wheel_slot.gd) e [adaptador do jogo](../game/roda_87.gd) separam a interface do mapeamento do inventário. Os três controles usam `gui_input` na janela principal. A seleção respeita a área segura. A direção de mira tem zona morta de 0,3. O [Herói](../game/heroi.gd) converte o índice emitido no identificador do [arsenal](../game/arsenal_87.gd), preservando os dados salvos.
- [Cena do io-iô](../game/yoyo_weapon.tscn) e [script](../game/yoyo_weapon.gd) usam 175 unidades desde a luva, 850 unidades/s na ida, 1.050 na volta e giro de 25 rad/s. A linha tem largura 2. A direção é memorizada no comando e arredondada para múltiplos de 45°. O impacto ou limite de alcance inicia a volta. A corda é visual. A área de dano acompanha apenas o deslocamento do disco naquele passo.
- No modo manual, a fase controla o relógio. A mão acompanha a pose com inclinação, escala e espelhamento. O disco consulta o cenário na camada 1 e os retângulos de combate existentes usam a varredura da ponta. O identificador de ataque e a lista de alvos evitam dano repetido. O golpe comum vale 15 na escala da demo, em que o Bigorna tem 150 de vida. A guarda continua válida. O laço do especial e o gancho têm controles e tempos próprios.
- Para usar a cena do disco separadamente, mantenha `manual` desligado, instancie na mão e chame `throw(direcao)`. Os sinais de corpo e área aceitam alvos com `take_damage(damage)` na máscara da ponta. O padrão da cena isolada é 15. Use `attack_finished` para a volta natural e `cancelar()` para interromper.

## Testes

O [teste do io-iô](../tests/yoyo_weapon.gd) envia teclado e controle pelo InputMap e eventos de toque pelo Viewport. O [teste do arsenal](../tests/roda_87.gd) cobre também o desgaste, a fila, as argolas e os atalhos. Os dois fazem parte de [testar e exportar](../tools/godot.ps1).

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\godot.ps1 testar
godot --path . --fixed-fps 60 --script res://tests/yoyo_weapon.gd -- --ensaio --demo --foto
```

Na execução de 20 de dezembro de 2026, a [suíte completa](../build/qa/io_exportar.log) aprovou 804 verificações. O [ensaio com renderização](../build/qa/io_final_yoyo_weapon.log) aprovou 40, incluindo as capturas. O pacote Windows passou por 16 roteiros em modo de efeitos reduzidos, incluindo o [io-iô](../build/qa/io_yoyo_weapon_pck.log).

No emulador Android 36 x86_64 a 1200 × 540, a [roda](../build/qa/io_android_roda.png) equipou o [taco por toque direto](../build/qa/io_android_taco.png), o [soco inglês por arraste](../build/qa/io_android_soco.png) e o [io-iô para ataque](../build/qa/io_android_ataque.png). O driver do emulador registrou um aviso de recompilação de shader nas [duas](../build/qa/io_android.log) [aberturas](../build/qa/io_android_reabertura.log). A partida carregou e os comandos responderam.

Os eventos de controle e multitoque no PC são simulados. Uma validação física ainda deve conferir deriva do analógico, alcance dos polegares e conforto da segunda mão.
