# Fagulhas do cais e do Flamingo

## Teste rápido

Abra **Testar desde o cais.cmd**. Vá para a direita até o primeiro Fagulha. Use **K** quando ele preparar a mordida e atravesse para o outro lado. Para testar a guarda, segure **Q**, pressione **4** e solte **Q**. Acerte dois socos de frente com **J**. Se aparecer o arco alaranjado, desfira outro golpe ou passe para o flanco. O arco dura 27 passos de física a 60 Hz.

| Equipamento | Golpe direto ou pelas costas | Frontal contra guarda |
| --- | ---: | ---: |
| Io-iô | 15 | 3 |
| Soco inglês | 12 | 3 |
| Taco | 30 | 30, rompe a guarda |
| Prancha na mão | 15 | 3 |
| Skate arremessado | 60 | 60, rompe a guarda |

O Fagulha tem 45 pontos de vida. Cada bloqueio frontal conserva 25% do dano, arredondado para baixo, com mínimo de um. Um bloqueio não carrega o especial. O disco usa a mão como origem, inclusive na volta. Pela retaguarda o contato interrompe a defesa. Os números destacam golpes de 25 ou mais que passaram pela guarda.

## Cena reutilizável

A [cena](../game/fase_01/common_enemy.tscn) usa o [controlador CommonEnemy](../game/fase_01/common_enemy.gd), derivado de [inimigo.gd](../game/inimigo.gd). O desenho reaproveita as oito poses do Fagulha. A caixa do corpo permanece do mesmo tamanho durante as deformações.

```text
CommonEnemy (CharacterBody2D, grupo enemies, camada 4, máscara 1)
├── GhostTrail (relógio da fase, cópias de 0,14 s)
├── Sprite2D (hit_flash.gdshader, material local)
├── CollisionShape2D
├── EnemyHealthBar
├── FloorCheck (RayCast2D a 18 px, 28 px para baixo)
├── AttackArea (Area2D, camada 0, máscara 2)
│   └── CollisionShape2D (desativada inicialmente)
└── HitParticles (GPUParticles2D, one_shot)
```

A base adiciona o raio de visão e o arco da guarda em execução. Para usar a cena isolada, posicione a raiz nos pés, em piso da camada 1. Mantenha `manual` desligado. O jogador deve integrar o grupo `player`, usar camada 2 com máscara 1 e receber `take_damage(damage, source_pos)`. Os corpos do Herói e do Fagulha atravessam um ao outro. A área da mordida detecta a camada 2 apenas durante o golpe. As cancelas continuam limitando a arena até a derrota. A [arma de contato](../game/melee_weapon.gd) e o [io-iô](../game/yoyo_weapon.gd) enviam a origem global do golpe.

Na [Fase 1](../scenes/stage_01.tscn), as três instâncias usam `manual`. O Distrito fornece o tempo de simulação. A campanha confirma contatos pela caixa da pose e pelo trecho varrido pelo io-iô. As armas registram o alvo uma vez por ataque. As posições originais fixam as cancelas e as retomadas. O último Fagulha usa `atira` para disparar a distância e morde de perto.

| Estado | Regra |
| --- | --- |
| PATROL | 115 px/s. Vira nas paredes, nos limites e nas bordas. Visão frontal de 280 px, reduzida à metade se o Herói se agachar na sombra. |
| CHASE | Persegue a 175 px/s, verifica as bordas e inicia o ataque assim que alcança o alvo. |
| ATTACK | A até 48 px, prepara a mordida por 0,20 s, atinge uma vez na janela de 0,12 s e recupera por 0,20 s. Há 45% de chance de recuar e 55% de voltar à perseguição. Iniciar o ataque zera o combo recebido. |
| DEFEND | A partir do segundo golpe frontal consecutivo, cada acerto integral dá 35% de chance de erguer guarda por 0,45 s (`block_chance`). O golpe que ativa a defesa entra inteiro. Bloqueios posteriores não estendem o prazo. Um flanco ou uma pausa superior a 0,8 s interrompe o combo. |
| RETREAT | Salta para trás com impulso de 260 px/s na horizontal e 210 px/s para cima. Mantém o lado escolhido na saída, freia na borda e volta a perseguir após 0,35 s e o pouso. O modo de efeitos reduzidos desliga o rastro. |
| HURT | Reage por 0,275 s na frente, o tempo de um soco inglês, e 0,22 s no flanco. Interrompe o ataque. O branco desaparece em 0,10 s. |

O Inspetor expõe `health_drop_chance` por inimigo, com padrão de 25%. A derrota faz um único sorteio para o [curativo de +1](../game/fase_01/small_health_pickup.tscn). O [número flutuante](../game/combate/damage_popup.tscn) e a barra usam o dano efetivo. A opção de efeitos reduzidos preserva o aviso de ataque e o arco.

## Verificações

O [teste do inimigo](../tests/common_enemy.gd) usa entradas de jogo nos dois sentidos e isola as chances para testar ambos os resultados. Confere a cancela, a morte, a reinicialização e a cena autônoma na borda real do cais. O [teste do percurso](../tests/stage_01.gd) enfrenta os três inimigos e segue até Véspera. Os dois integram `tools/godot.ps1 testar`.
