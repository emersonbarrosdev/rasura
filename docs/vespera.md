# Rasura · Véspera na cisterna

Véspera fecha a [Fase 1](fase_01.md). O treino opcional do menu e de F9 usa a mesma arena. Entrar no treino reinicia a tentativa da fase e preserva o álbum. O Quebra-Mar continua no [percurso clássico](percurso_classico.md).

## Como jogar

- **No editor** abra [scenes/vespera.tscn](../scenes/vespera.tscn) e pressione F6 para executar a cena atual. Use F5 na cópia de teste distribuída com Véspera como cena principal.
- **No executável da demo** use F9 ou abra `Testar Vespera.cmd`. Na janela do jogo, F7 repete o duelo e F6 retorna ao começo do cais. F8 abre o Quebra-Mar no modo de ensaio.
- **No Android** pause e toque em **Treino Véspera**. Para sair, pause e escolha **Voltar ao início do cais**.
- Mova com A/D. Use Shift para correr, Espaço para pular e K para esquivar. J ou Z ataca, L gasta três cargas no especial, G arremessa a prancha equipada. Segure Q, Tab ou R e selecione uma das [três armas](ioio.md) ou um dos atalhos de 1 a 5. Solte para equipar. H reduz os efeitos.

## Árvore de nós

A cena jogável reutiliza a inicialização, os controles, o áudio e o Herói da demo. O ramo Cisterna nasce em [game/linha.gd](../game/linha.gd) e é liberado ao sair do treino. Os filhos de Tiros, Rupturas e Bando são instâncias temporárias.

```text
TreinoVespera (Node2D, scenes/inicio.gd)
├── Janela (SubViewport)
│   ├── Heroi (CharacterBody2D, grupo player)
│   │   ├── Visual → AnimatedSprite2D
│   │   └── GhostTrail (Node2D, ghost_trail.gd)
│   ├── Camera2D
│   └── Distrito (Node2D, game/linha.gd)
│       └── Cisterna (Node2D, arena.tscn)
│           ├── Ruinas (Sprite2D, agua.gdshader)
│           ├── Piso (TileMapLayer)
│           ├── Suporte (StaticBody2D)
│           │   └── CollisionShape2D
│           ├── Vespera (CharacterBody2D, agile_boss.tscn)
│           │   ├── GhostTrail (Node2D, ghost_trail.gd)
│           │   ├── Muzzle (Marker2D)
│           │   ├── StateTimer (Timer, física, one shot)
│           │   ├── Corpo (CollisionShape2D)
│           │   └── Voo (Node2D)
│           │       ├── Pose (Node2D)
│           │       │   ├── Arte (Sprite2D)
│           │       │   └── Olhos (Sprite2D)
│           │       └── Luz (PointLight2D)
│           ├── Tiros → BossProjectile (Area2D)
│           │   ├── Sprite2D (material aditivo)
│           │   ├── CollisionShape2D
│           │   └── VisibleOnScreenNotifier2D
│           ├── Rupturas → TelegraphedAoE (Area2D)
│           │   ├── Sprite2D (aviso)
│           │   ├── CollisionShape2D (inicialmente desativado)
│           │   └── GPUParticles2D (one shot)
│           ├── Bando → Mariposa (CharacterBody2D)
│           └── Efeitos (Node2D) → 6 × GPUParticles2D
├── CanvasLayer → HUD
└── Roda (CanvasLayer)
```

O piso tem y local igual a zero. A arena converte posições dos ataques para coordenadas do mundo antes de cruzar as caixas do Herói. A colisão de plataforma usa o suporte contínuo. O combate usa a caixa reduzida de `Heroi.zona_dano()` e o identificador de cada golpe. A sombra e os efeitos de luz ficam fora da área de dano.

## Cenas e balanceamento

Os valores a seguir são os padrões da demo. Edite a cena indicada no Inspetor. Preserve a pasta `game/vespera` ao mover os componentes para outro projeto.

| Cena | Sinal visual e resposta do jogador | Ajuste |
| --- | --- | --- |
| [Chefe](../game/vespera/agile_boss.tscn) · [FSM](../game/vespera/agile_boss.gd) | Ciano anuncia salto, laranja anuncia investida baixa. Pule sobre o traço ou esquive. Ataque na recuperação. | 630 de vida, salto de 114 unidades, preparação da investida de 0,46 s e travessia de 0,22 a 0,56 s conforme o destino |
| [Projétil](../game/vespera/boss_projectile.tscn) · [script](../game/vespera/boss_projectile.gd) | O leque alterna magenta e ciano. A segunda onda ocupa os espaços entre os tiros anteriores. | Raio letal 4, vida útil 3,6 s. A velocidade inicial no chefe é 157, 171 ou 185 unidades/s e se mantém durante o voo. |
| [Ruptura](../game/vespera/telegraphed_aoe.tscn) · [script](../game/vespera/telegraphed_aoe.gd) | O círculo vermelho marca a posição ao começar. Saia pelos lados ou pule quando o anel fechar. | Três centros espaçados por 90 px. Carga de 0,85 s. Cada pulso atinge uma vez, com 72 px de largura e 43 px acima do piso. |
| [Mariposa](../game/vespera/filhote.tscn) · [script](../game/vespera/filhote.gd) | Olhos verdes na perseguição, laranja antes do bote. A linha pontilhada fixa a direção. Um golpe a elimina. | Duas por onda, três no último terço, até três vivas. Velocidade 151, aviso 0,37 s. |
| [Arena](../game/vespera/arena.tscn) · [script](../game/vespera/arena.gd) | Liga os sinais dos ataques, o laço, o bumerangue e as confirmações de combo. Ao derrotar Véspera, remove todos os perigos. | Limites de mariposas e marcas. O [piso](../game/vespera/piso.gd) compartilha um atlas de 32 px. O [shader da água](../game/vespera/agua.gdshader) recebe o tempo de simulação. |

Véspera chega em `ENTRY`. A primeira sequência apresenta leque, salto com impacto, ruptura, investida e invocação. Abaixo de dois terços e de um terço de vida, a janela de recuperação cai de 0,84 para 0,74 e 0,64 s. O `StateTimer` mede essa janela em `IDLE`. A partir de `golpes_guiados` (10 por padrão), o chefe sorteia uma série com os cinco ataques, sem vizinhos iguais entre séries. Ajuste para zero para sortear desde o início. A derrota encerra os perigos antes de terminar a animação.

O salto usa `jump_force = -830` e `gravity = 3020`. A parábola desloca arte e corpo sobre a sombra fixa. O centro da aterrissagem fica marcado desde a preparação e a área de impacto mede 72 × 22 px. A investida usa `dash_speed = 850` como referência para a duração, com aceleração e desaceleração. O Inspector permite trocar as cenas dos ataques. `health_changed(current_hp, max_hp)` e `boss_defeated` são emitidos pelo chefe. A arena escuta os sinais, controla o encontro e preserva a câmera da fase.

## Danos e camadas

O método `Heroi.take_damage(damage: int, source_pos: Vector2) -> bool` usa `ferir` para validar proteção, esquiva, golpe e derrota. O retorno indica se houve perda de vida. A direção do empurrão considera a origem global. O golpe no chefe entra por `AgileBoss.take_damage(amount)`. A cena da campanha mantém a detecção por `zona_dano()`, com tolerância de dois pixels nas laterais.

| Elemento | Camada | Máscara em bits |
| --- | --- | --- |
| Geometria, incluindo TileMapLayer | 1 · cenário | 1 |
| Herói de Sete Pontes | 2 · Herói | 1 |
| Véspera | 3 · chefe, valor 4 | 0 |
| Projétil | Nenhuma | 3, cenário e Herói |
| Ruptura, objetos de coleta e sensores da fase | Nenhuma | 2, Herói |
| Visão dos inimigos | RayCast2D | 3, cenário e Herói |

Os projéteis usam `cast_motion` contra o cenário. O trecho até o primeiro contato é testado contra a caixa reduzida do jogador. Um tiro rápido é barrado antes do alvo atrás da parede. A ruptura usa o retângulo do sensor no instante da detonação. Isso evita consultar uma lista de sobreposições desatualizada logo após habilitar a forma. As duas cenas podem avançar por física própria quando soltas na cena do Herói. A arena desliga esse processamento depois de adicionar cada ataque e chama `avancar` uma vez por passo.

## Componente de efeitos

- [Efeitos](../game/vespera/efeitos.tscn) e [script](../game/vespera/efeitos.gd) recebem a câmera por `iniciar(camera)`. Conecte `congelar` ao contador de passos da simulação. Chame `avancar(delta)` inclusive no hitstop. O método `choque(1.0, true)` pede 0,03 s arredondado para dois passos a 60 Hz e usa o deslocamento da câmera para o tremor. Ao terminar, a câmera recupera a posição original.
- [Flash](../game/vespera/hit_flash.gdshader) conserva o alfa. [O componente](../game/vespera/hit_flash.gd) usa um material por ator. `piscar` restaura o material após 0,10 s de branco nos inimigos ou 0,15 s de vermelho no Herói. A [barra inferior](dano_87.md) acompanha a vida do chefe. A duração em quadros apresentados depende da taxa de atualização do monitor.
- [Rastro](../game/vespera/ghost_trail.gd) aceita Sprite2D e AnimatedSprite2D. Use uma instância por ator. Aponte `target_sprite` para a arte e ligue `is_emitting`. No modo manual, chame `avancar(delta)` mesmo depois de terminar a emissão. A Véspera amostra a pose a cada 0,036 s por 0,16 s. O Herói emite na esquiva ou montado a partir de 230 px/s, a cada 0,04 s por 0,15 s. A cópia conserva o quadro do sprite, a orientação, a escala e, quando visível, a prancha na mão.
- Cada emissor usa 22 partículas de uma só emissão por 0,38 s, gravidade 420, velocidade entre 55 e 182 e material aditivo. O piso mantém até 54 resíduos temporários. O PointLight2D afeta a máscara 2 do piso. Projéteis compartilham uma textura radial aditiva. A opção H mantém avisos, posição e tempos.
- A simulação respeita a pausa, o hitstop local e a câmera lenta da roda. O controlador do chefe expõe sinais tipados para disparo, marca, invocação, impulso, mudança de estado e derrota. No Rasura, a arena é o adaptador para a API do Herói. Ao transportar apenas os componentes, forneça suas próprias caixas de ataque e dano e conecte esses sinais ao seu controlador.

## Relógios e custo de física

- A roda é a única dona de `Engine.time_scale` durante a luta. Com a opção de tempo real, um temporizador de 0,03 × 0,05 duraria apenas 1,5 ms. Restaurar a escala global para 1 também interromperia a câmera lenta da roda. Os impactos usam o contador local do Distrito e retomam a escala que já estava em uso. O material de dano é restaurado mesmo quando a pose está congelada.
- A raiz do jogo contém uma SubViewport. As cópias ficam no mesmo mundo 2D com `top_level`, evitando deslocá-las para a janela da interface. O conjunto de cópias é limitado e reutilizado. Os Tweens avançam junto da luta.
- O custo de colisão cresce com os projéteis ativos. Há uma varredura do cenário por projétil e por passo. A textura radial é compartilhada e o tiro expira ao sair do quadro ou pelo limite de vida. Na amostra de estresse com 13 pontos de vida do chefe na escala anterior (195 na atual), sem permitir a morte do jogador, houve até 19 tiros simultâneos. No PC com renderização Compatibility a maior leitura de `Performance.TIME_PHYSICS_PROCESS` foi 2,475 ms. Essa medida é da simulação do jogo nessa execução. O custo de GPU e o desempenho em aparelho Android exigem medições próprias.

## Teste

Na raiz do projeto com o executável do Godot 4.8 no PATH, rode o [ensaio](../tests/vespera.gd).

```powershell
godot --headless --path . --import
godot --headless --path . --fixed-fps 60 --script res://tests/vespera.gd -- --ensaio --demo
godot --headless --path . --fixed-fps 60 --script res://tests/agile_boss.gd -- --ensaio --demo
New-Item -ItemType Directory -Force -Path build/qa
godot --path . --fixed-fps 60 --script res://tests/agile_boss.gd -- --ensaio --demo --foto
```

A suíte separa os casos isolados, que configuram posição ou proteção do jogador, da vitória por comandos desde a vida cheia. A duração dessa última mede uma sequência automatizada. O tempo de um jogador real pode variar. O teste de toque simula eventos no PC.
