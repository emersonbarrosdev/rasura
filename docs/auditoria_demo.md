# Auditoria da demo de Rasura

Na raiz do projeto, execute `powershell -NoProfile -File .\tools\godot.ps1 auditar` para importar os recursos, carregar as cenas e verificar a campanha em uma sessão sem gravação. Os modos `testar` e `exportar` também executam a auditoria. O modo `exportar` gera versões de depuração para Windows e Android.

## Execução direta na Godot 4.8

- No primeiro uso, rode `godot --headless --import`. Em seguida, use `godot --headless --script res://demo_validator.gd`.
- No editor, salve os arquivos e execute `demo_validator_editor.gd` em **Arquivo → Executar** no editor de scripts. O adaptador chama o mesmo validador em um processo separado e imprime a saída no painel. A cena aberta permanece intacta.
- O validador retorna 0 em caso de sucesso, 1 quando encontra falhas e 2 se atingir o limite de tempo. Consulte as linhas `FALHA |` e eventuais mensagens da Godot. O comando do PowerShell interrompe a sequência em caso de erro.
- Para repetir no pacote Windows, use o executável da Godot com `--headless --main-pack` apontando para o PCK e `--script` apontando para o caminho absoluto de `demo_validator.gd` no disco. Os testes e os dois scripts de auditoria ficam fora do jogo exportado.

## O que conferir ao alterar uma cena

| Cena | Caminho | Verificação |
|---|---|---|
| Fase 1 | `scenes/stage_01.tscn` | Cena inicial, campanha, câmera, passagem pela porta e zoom da cisterna |
| Player | `game/jogador_87.tscn` | Grupo `player`, animações do Herói, vida e equipamentos |
| CommonEnemy | `game/fase_01/common_enemy.tscn` | Grupo `enemies`, três encontros, efeitos e coleta |
| AgileBoss | `game/vespera/agile_boss.tscn` | Grupo `boss`, animações e barra de vida após dano |
| GameHUD | `game/hud/game_hud.tscn` | Sinais de vida, reparo, troca, coleta, toque e `screen_booger_splat` |

O teste aguarda a montagem real dos personagens. As tabelas `REQUIRED_ANIMS`, `FPS` e `LOOP` descrevem as tiras esperadas. Cada região deve caber no atlas, ter duração positiva e usar filtro Nearest no sprite. Ao incluir uma animação, atualize essas expectativas e confira sua reprodução no jogo.

Os nomes `move_*` e os cinco botões de toque são verificados no InputMap e na interface móvel simulada. As ações de teclado continuam mapeadas pelo jogo. A câmera é medida pelo chão projetado, com margem inferior de 15 a 20% antes e depois da porta.

O carregador de WAV tolera amostras ausentes. A auditoria exige o catálogo completo, inclusive a chuva, e verifica se chamadas com áudio nulo preservam a música atual. Faça testes de falha em uma cópia descartável do projeto.

As verificações automáticas cobrem o funcionamento dos recursos. Para avaliar animação, latência e desempenho, abra o executável e teste o APK no aparelho de destino.
