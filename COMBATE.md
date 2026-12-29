# Rasura · Galpão de treino

[Iniciar o treino](Treinar%20Rasura.cmd) · [Abrir a cena](scenes/levels/combat_lab.tscn) · [Ver o teste](tests/combat_lab.gd) · [Folhas atuais, pivôs e clipes](FOLHAS.md)

## Como jogar

| Teclado | Controle | Ação |
| --- | --- | --- |
| A, D ou setas | Analógico esquerdo ou direcional | Deslocamento |
| Shift | RB / R1 | Sprint |
| Espaço | A / Cruz | Salto e salto duplo a pé. Pulo com o skate. Salto para a margem ao boiar |
| K ou X | B / Círculo | Dash a pé |
| J, L | X / Quadrado, Y / Triângulo | Soco e chute. Gastam 6 e 10 de estamina |
| F | L3 | Monte ou desça do skate com a prancha selecionada |
| L montado | Y / Triângulo | Chute aéreo com a prancha deslizando à frente. Custa 15 de estamina |
| 1, 2, 3 ou Q | R3 alterna | Skate, io-iô ou taco |
| C | LB / L1 | Especial da ferramenta equipada, a pé e no chão |
| S ou ↓ | Direcional para baixo | Agachar, atravessar o duto, descer a escada ou mergulhar |
| W ou ↑ | Direcional para cima | Entrar na escada ou subir na água. No chão livre, W e ↑ também pulam |

1. **Contato**. Pressione C na posição inicial. O alvo laranja deve receber a prancha, o soco, dois chutes e cair. Vire para a esquerda e tente de novo para ver a falha sem aproximação. O alvo amarelo faz esquiva.
2. **Prancha**. A 50 px do alvo, pressione F e L. A prancha segue em frente enquanto o pé termina o golpe. Em outra tentativa, vá de skate direto contra o alvo ou a lateral do duto para testar a queda sentada e a perda de vida.
3. **Duto e escada**. Passe por baixo do duto com S + D. Solte S ainda sob o teto. A cápsula só volta à altura normal em área livre. Na escada, suba segurando W, pare soltando e desça com S. Saia pelo topo e colete a jaqueta vermelha.
4. **Piscina**. Entre andando, mergulhe com S e solte para boiar. Para sair, aproxime-se da margem e use Espaço na superfície com a direção desejada. O alvo rosa na outra margem recua ao contato. Repita o mergulho por seis segundos para verificar o retorno ao último apoio seguro.

## Cena compartilhada

[Player](scenes/combat/player_sheets.tscn) contém o visual, o corpo, as partículas, os controles e as manobras. A [Fase 01](scenes/stage_01.tscn) instancia [a cena herdada](game/jogador_87.tscn). A fase converte o bônus de vida da jaqueta em um segmento. Os valores de HP abaixo são os do galpão.

## Integração em uma fase

- [PlayerCombat](scripts/player_combat.gd) herda [Player](scripts/player.gd). A raiz da instância continua sendo CharacterBody2D. O estado MOVE delega ao controlador original. Os demais estados executam um único move_and_slide por passo. O teleporte é exclusivo do respawn. O [controlador das folhas](scripts/player_sheet_controller.gd) herda a física do PlayerCombat e usa o banco pronto na cena. Ele preserva o pivô inferior e o filtro Nearest.
- [Máquina de estados](scripts/combat/state_machine.gd) mantém o estado, o tempo e o bloqueio. O canal aceita uma ação por vez. Ataques, arremesso, aproximação, combo, chute aéreo, tombo e afogamento impedem a troca de arma. O dano e o mergulho interrompem os projéteis. Novos comandos durante o bloqueio são descartados.
- [Projétil](scripts/combat/skate_projectile.gd) varre um retângulo entre posições consecutivas. O modo arremesso parte 12 px à frente, 21 px acima dos pés. A janela é de 400 ms após a liberação, velocidade de 440 px/s e curso de até 156 px a partir da origem. O sinal de contato inclui o alvo e a reação confirmada. Uma parede, expiração, resposta inválida ou distância inviável cancela a aproximação. Após confirmação, o dash persegue o alvo a 620 px/s por até 310 ms. Se o alvo desaparecer ou escapar depois de iniciado o avanço, o movimento é interrompido e o combo é cancelado.
- [Alvo de treino](scripts/combat/training_target.gd) usa CharacterBody2D, grupo `enemies`, camada 4 e máscara 1. A caixa de recepção mede 16 × 36, centrada em (0, −18). O contrato de integração é `is_targetable()`, `take_hit(damage, direction, knockdown)` e `board_reaction(direction)` retornando `contact`, `retreat` ou `dodge`. A previsão de recuo `retreat_destination()` é opcional. A última pancada derruba por 2,15 s. O treino usa bonecos reutilizáveis.
- [Escada](scripts/zones/ladder_zone.gd) tem origem na base, altura exportada de 96 px e patamar unidirecional na camada de valor 8. A máscara do Player passa de 9 para 1 somente durante a escalada. [Água](scripts/zones/water_zone.gd) tem origem na superfície à esquerda. A piscina mede 228 × 98 px. Abaixo de 29 px de profundidade há consumo de oxigênio. O último apoio requer piso firme nos dois lados, a 18 px dos pés. A animação de afogamento dura 800 ms.
- [Recursos](scripts/combat/loadout.gd) começam em 100. Cada especial exige 25 de energia e gasta 12, 8 ou 10 de durabilidade no skate, io-iô ou taco. O último uso pode chegar a zero. A ferramenta quebrada exibe uma barra vazia e um risco vermelho. Golpes comuns continuam disponíveis. O alvo derrubado solta reparo e um segundo item alternando especial, estamina e vida. Os itens soltos duram 14 s e os pontos fixos reaparecem em 3 a 5 s.
- [Coleta](scripts/combat/loot.gd) usa Area2D com máscara 2, assim como ambas as zonas. Vida restaura 30, estamina 45, especial 50 e reparo 40 em cada ferramenta. A jaqueta concede 30 HP atuais e máximos e reduz o dano em 25% durante o restante da sessão. O equipamento e os recursos ficam em memória.

## Sobrecarga de Impacto

A coleta da jaqueta prepara uma carga. A primeira pancada confirmada, incluindo projétil de skate, contato montado, io-iô ou taco, solta uma onda de 48 px centrada no impacto. A onda rompe guardas e empurra os alvos próximos, respeitando paredes. O skate segue montado durante esse contato. Errar ou sofrer uma esquiva preserva a carga. A segunda coleta não acumula bônus nem recarrega a jaqueta. Os benefícios de vida e mitigação continuam depois do disparo.

No Inspetor do Player de combate, **Has Red Jacket** inicia a cena com a jaqueta. **Jacket HP Bonus**, **Jacket Damage Reduction** e **Jacket Radius** ajustam o efeito. Para simular guarda e esquiva, consulte [o treino de skate](SKATE.md).

A [paleta da jaqueta](scripts/combat/jacket_palette.gd) aplica o [shader](art/red_jacket.gdshader) somente à silhueta. O gerador `node tools/rasura.mjs` escreve as máscaras em `art/masks/` na mesma grade de cada folha. Para refazer uma máscara, rode o gerador correspondente. Se substituir a arte à mão, mantenha as UVs e pinte no alfa da máscara apenas o tecido, do mais escuro ao mais claro, com os valores 40, 80, 120, 160, 200 e 240. Use alfa zero fora da jaqueta.

## Verificação

```powershell
powershell.exe -NoProfile -File .\tools\godot.ps1 testar
```

A suíte usa a física da sala real a 60 Hz. O teste de combate aceita também `-- --foto` ao ser executado com a Godot em modo gráfico pelo script `res://tests/combat_lab.gd`. As capturas substituem as anteriores em `build/qa/combate/`.
