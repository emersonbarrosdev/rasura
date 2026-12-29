# HUD da Fase 1

A [cena principal](../scenes/stage_01.tscn) instancia [GameHUD](../game/hud/game_hud.tscn) na janela, fora da câmera do mundo. O [script](../game/hud/game_hud.gd) acompanha o retângulo seguro e as mudanças de resolução. O painel usa a fonte Jersey 10 e o [atlas original de ícones](../game/simbolos_87.gd).

## Leitura durante a partida

- A vida ocupa quatro segmentos vermelhos. O risco ciano indica a integridade da prancha, mesmo com outra arma equipada. Em 25% ou menos passa para laranja. Cinza indica quebra.
- As três marcas ao lado da durabilidade mostram a carga do especial. O ícone e o nome curto acompanham a arma de fato equipada, inclusive quando uma troca precisa esperar o fim de um golpe.
- **FITAS 0/1** conta apenas a fita desta fase. O álbum e a fita da rota clássica permanecem independentes. Reiniciar preserva o achado.
- A barra de Véspera entra no início da luta, centralizada na parte inferior. O vermelho muda no acerto e o branco acompanha com atraso de 0,35 s. A pausa e a roda ocultam a barra.

## Controles

| Ação | Teclado | Controle | Android |
| --- | --- | --- | --- |
| Mover e mirar | A/D ou setas, W/S na vertical | Direcional ou analógico, mira no direito | Analógico esquerdo, com oito direções. Incline mais para correr. |
| Pular | Espaço | A | Seta para cima |
| Atacar | J ou Z | X | Ícone da arma |
| Esquivar | K | B | Duas setas |
| Montar ou desmontar | F | L3 | Prancha |
| Escolher arma | Segure Q, aperte 1 a 5 e solte | Segure LB e escolha com o analógico | Arraste a partir do círculo ou toque nele e em um setor |

A roda mantém os três setores de combate. Os atalhos de 1 a 5 seguem a ordem skate, io-iô, taco, soco inglês e scanner. O botão com setas opostas alterna entre os cinco. O botão acima da prancha arremessa o skate ou aciona o gancho do io-iô. Com a carga completa, a estrela ativa o especial.

## Estrutura

```text
GameHUD (CanvasLayer)
├── TopLeftStatus (VBoxContainer)
│   ├── HealthBar
│   ├── SkateBar
│   └── WeaponAndLootRow
│       ├── WeaponIcon
│       ├── WeaponLabel
│       └── LootCounter
├── BossHealthBar
├── WeaponWheel
│   └── WheelRoot
└── TouchControls
    ├── VirtualStickArea
    │   ├── StickBase
    │   └── StickKnob
    └── ActionButtons
        ├── BtnJump    → jump
        ├── BtnAttack  → attack
        ├── BtnDash    → dash
        ├── BtnSkate   → toggle_skate
        └── BtnWheel   → weapon_wheel
```

O [Herói](../game/heroi.gd) publica `health_changed`, `loot_collected` e `equipment_changed`. O [SkateboardSystem](../game/skateboard_system.gd) publica `durability_changed`. Ao carregar a partida, o painel lê a coleção salva. A [roda](../game/weapon_wheel.tscn) comunica a escolha ao Herói, que valida se o equipamento está disponível. O [controle do combate](../game/combate/feedback.gd) liga a [barra inferior](../game/combate/boss_health_bar.tscn) ao chefe quando a arena é criada. [Véspera](../game/vespera/agile_boss.tscn) pertence ao grupo `boss`.

Com o chão a 20% da borda inferior no toque, o analógico reduz a opacidade perto dos pés do Herói. Ao sair da região do controle, ele recupera a opacidade original. Os atalhos superiores usam fundo translúcido para preservar a leitura de inimigos, disparos e plataformas. As posições e áreas de entrada permanecem iguais.

No Godot 4.8, o nome VirtualJoystick já pertence ao motor. O script [virtual_joystick.gd](../game/hud/virtual_joystick.gd) usa a classe RasuraJoystick. A janela encaminha cada toque pelo seu índice. O dedo do analógico pode sair da base sem perder a direção. A pausa libera as ações.

## Teste no PC

Marque **Force Show Touch Controls** no nó GameHUD ou inicie com `-- --ensaio --toque`. Para simular um toque com o mouse no editor, habilite a emulação de toque a partir do mouse nas configurações de entrada do projeto durante o teste. O teste automatizado envia toques diretamente à janela e aceita vários dedos.

```powershell
godot --headless --path . --fixed-fps 60 --script res://tests/game_hud.gd -- --ensaio --demo
New-Item -ItemType Directory -Force -Path build/qa
godot --path . --resolution 1152x648 --fixed-fps 60 --script res://tests/game_hud.gd -- --ensaio --demo --foto
```

O [roteiro de HUD](../tests/game_hud.gd) verifica também o recorte de tela, a mira com ataque simultâneo, a guarda da coleção, a conexão do chefe e o retorno ao PC. O [teste de gestos](../tests/gestos_toque.gd) combina três dedos em movimento, pulo e ataque.
