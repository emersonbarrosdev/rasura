# Rasura · Especial do skate

[Abrir a sala no Windows](Testar%20Skate.cmd) · [Cena](scenes/combat_skate.tscn) · [Folha PNG](art/sprites/player/sheet_movimento_combate.png) · [SpriteFrames](art/sprites/player/player_sheets.tres) · [Teste](tests/combat_skate.gd)

A sala tem um piso reto, um alvo e dois itens. No editor, abra a cena e use F6. F5 abre a Fase 01. O galpão de ferramentas continua em [Treinar Rasura](Treinar%20Rasura.cmd).

## Jaqueta vermelha

Pressione **B** para simular a coleta, **G** para ligar o escudo de treino e **C** para arremessar. A barra sob o ícone da jaqueta mostra a carga. A onda afasta o boneco e quebra a guarda no primeiro acerto. O combo continua. Com V, o alvo desvia e a carga fica intacta. G e V são modos exclusivos. R restaura o ensaio.

Para testar montado, reinicie com R, equipe com B, suba no skate com F e acelere para a direita. A primeira colisão com um alvo dispara a onda e mantém o equilíbrio. Uma parede ainda pode provocar o tombo. Para usar a coleta real, suba pela escada no [galpão de combate](COMBATE.md).

## Experimentos rápidos

- **Acerto** — Pressione C na posição inicial. O skate acerta o boneco. O skatista encurta a distância, gira e finaliza com um chute. Durante o especial, toque repetidamente em C ou tente mudar de arma. A ação termina uma única vez.
- **Esquiva** — Pressione R para reiniciar, V para deixar o alvo rosa com duas setas e C para lançar. A esquiva impede a aproximação automática. Pressione V novamente para restaurar o contato normal.
- **Quebra** — Depois de dois lançamentos, o contador da chave fica vermelho e marca zero. Ao tentar lançar novamente, a moldura pisca. A prancha quebrada bloqueia tanto C quanto F. Vá à esquerda até a chave, volte à primeira marca de lançamento e teste C novamente.
- **Remada, flip e chute** — Pressione F para montar, use A/D ou as setas para dar impulso, Espaço para saltar e L para chutar. A prancha sai dos pés, cai e segue em frente. F também desmonta. O especial C começa a pé e no chão.
- **Queda e cura** — Acelere de skate contra o boneco ou a parede. O impacto acima de 90 px/s tira 16 de vida e impede comandos por 0,60 s. Pegue o coração à esquerda para recuperar até 30. A pé, J e L continuam disponíveis para soco e chute.

## Parâmetros desta sala

| Contador | Regra |
| --- | --- |
| Vida | Começa em 100. O coração restaura 30. |
| Estamina | Começa em 100. Soco usa 6, chute usa 10 e chute montado usa 15. |
| Especial | Começa em 100. Cada arremesso custa 35. Recupera 18 por segundo no estado de movimento e 4 por golpe do combo. |
| Durabilidade | Começa em 30 de 100. Cada arremesso custa 15, mesmo se errar. A chave restaura até 40. |

Os dois itens fixos reaparecem em 2,5 s. O alvo não gera drops. O teste força o modo skate e exige contato confirmado. O treino geral preserva suas regras próprias de aproximação e custos.

## Arte e contato

A sala usa [as mesmas folhas](FOLHAS.md) e o mesmo pivô do galpão e da Fase 01. Somente os limites de recursos e a seleção de equipamento são específicos do ensaio.


O [Player do teste](scripts/combat/skate_player.gd) especializa o [controlador de combate](scripts/player_combat.gd). O [projétil](scripts/combat/skate_projectile.gd) varre o percurso de cada passo. O corpo físico do boneco só colide com o chão. A [hurtbox](scripts/combat/hurtbox.gd) é uma Area2D de 18 × 38, na camada de valor 4. A sequência de dano é 6, 9, 12 e 25 com queda no último contato. A prancha do chute viaja independentemente e causa 10.

Para repetir a regressão completa, use `powershell.exe -NoProfile -File .\tools\godot.ps1 testar`. A validação gráfica pode ser repetida na Godot com `--path . --fixed-fps 60 --script res://tests/combat_skate.gd -- --ensaio --demo --foto`.
