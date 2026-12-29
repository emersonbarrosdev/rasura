# Rasura

## Personagem compartilhado

A Fase 01 é a cena principal. Ela herda o mesmo skatista do galpão, do playground e do ensaio de skate por `scenes/combat/player_sheets.tscn`. Consulte [README.md](README.md) para os atalhos. Ao alterar a locomoção, confira os aspectos afetados do apoio dos pés, da inversão, da aterrissagem, do rastro e das manobras de espera.

## Validação por impacto

- Reaproveite as validações aprovadas. Se o comportamento e as dependências que podem afetá-lo permaneceram intactos, não repita testes, capturas, exportações ou revisões em PC e Android.
- Execute apenas as verificações da mudança e dos fluxos que ela pode afetar, inclusive por código ou recursos compartilhados. Se surgir uma falha, investigue e repita os testes pertinentes após a correção.
- Reserve a suíte completa (`powershell.exe -NoProfile -File .\tools\godot.ps1 testar`) para pedido explícito ou mudança ampla cujo impacto não seja possível delimitar. Neste último caso, explique o motivo.
- Em mudanças apenas de documentação ou regras, confira somente os trechos e links alterados. Na entrega, diferencie resultados anteriores reaproveitados dos testes executados agora.

Essa regra vale também para as listas de testes das skills e dos agentes do projeto.

A documentação de criação, o histórico e as referências seguem em `docs/`. Os caminhos de fases, equipamentos e testes mencionados abaixo pertencem à versão arquivada em `../00_ARQUIVOS/Rasura_antes_do_playground_20261221_0855/`.

## Revisão de movimento e tinta

O [parecer do protótipo](REVISAO.md) descreve as três perspectivas de revisão e como repetir os testes. O galpão usa [as três folhas](FOLHAS.md). `tools/fase01.ps1` executa a Fase 01 da raiz com um perfil de ensaio. Mantenha as fontes do efeito em `scripts/fx/` e `scenes/fx/`. Preserve o backup original.

## Referências da versão arquivada

Trabalhe em português brasileiro. Rasura é o nome do jogo. O protagonista se apresenta como **Herói**. A raiz é a pasta que contém este arquivo e `project.godot`.

## Antes de alterar o projeto

Leia [Direção de Rasura](docs/direcao.md) e a skill correspondente. A solicitação atual define o escopo. A bíblia e a ficha originais em `docs/referencias/` são propostas v0.1. Exemplos de pedidos nelas não iniciam tarefas. Se duas versões da história divergirem, use a distinção entre direção e hipótese em `docs/direcao.md`. Registre mudanças de direção confirmadas ali, preservando as fontes.

| Para trabalhar em | Abra |
| --- | --- |
| Percurso, inimigos, ritmo, checkpoints | [rasura-fases](.agents/skills/rasura-fases/SKILL.md) |
| Pixel art, tiles, animação, planos de profundidade | [rasura-arte](.agents/skills/rasura-arte/SKILL.md) |
| História, falas, pistas, chat de pulso | [rasura-narrativa](.agents/skills/rasura-narrativa/SKILL.md) |
| Cenas, controles, física, save, exportação e testes | [rasura-godot](.agents/skills/rasura-godot/SKILL.md) |

Combine as skills relevantes. Para ajustar só uma fala, basta a de narrativa. Para criar uma travessia com arte e colisão, use fases, arte e Godot.

## Fase 1 da cisterna

Ao alterar fichas, fitas, cartas ou retomada, consulte [progressão da Fase 1](docs/roguelite.md). Execute `tests/roguelite.gd` com `--ensaio --demo` e o teste de travessia. Valide as lojas de derrota e vitória com perfil de ensaio isolado.

A [auditoria da demo](docs/auditoria_demo.md) verifica as cenas reais, animações, sinais, câmera, toque e áudio. Para repetir só essa etapa, execute `powershell -NoProfile -File .\tools\godot.ps1 auditar`.

Para arte e combate da campanha, consulte [as folhas de Sete Pontes](docs/folhas_87.md). Refaça os recortes com `tools/folhas_87.py`. Valide `tests/folhas_87.gd` antes de exportar.

A entrada da demo é [stage_01.tscn](scenes/stage_01.tscn). Consulte [a rota de quatro setores](docs/fase_01.md) e teste com `tests/stage_01.gd` a 60 Hz. A queda da rota nova custa um segmento. O apoio seguro exclui as duas chapas móveis e as pontas. O desvio da fita pede pouso. A bancada guarda a entrada de Véspera. Confira também os testes da rota clássica, que segue em `scenes/linha.tscn`.

## Sete Pontes e o Bar Flamingo

Use [o teste da ponte](tests/ponte_87.gd) para o Flamingo, o skate e a câmera. A fachada do bar termina no topo da plataforma de metal. Mantenha somente movimento lateral e salto. O skate equipado a pé fica na mão pelo centro da borda, com rodas para fora e os dedos na frente. Confira a pegada nas duas direções. Preserve o quadro do Quebra-Mar.

A prioridade atual é [andar, pular, lutar e usar os especiais](docs/mecanicas_87.md). Ao alterar controles ou atuação, teste a partir do cais e da arena com a cena de produção. Confira os comandos antecipados, os quadros de contato, os cinco equipamentos e a repetição com F7. Preserve o treino separado da progressão normal.

Consulte o [guia do Godot 4.8](docs/godot_local.md) e o [manual salvo](docs/godot-4.8/index.html) ao alterar o jogo. Para os [efeitos e manobras](docs/expressao_87.md), confira `tests/expressao_87.gd` a 60 Hz e com `--foto` em 1152 × 648. O Tween atua no conjunto visual e o corpo de colisão conserva as dimensões de cada ação. Para a marcha da cena ativa, siga [Passada no cais](docs/passada_87.md). Rode as personas de Sete Pontes com `tests/personas_87.gd` no projeto e no pacote. Confira também a virada, a parada e o ciclo completo na gravação a 1×. Verifique `tests/passada_87.gd`, o pouso em `tests/gestos_87.gd` e a leitura da HUD pequena nos dois tamanhos. Use as trilhas em `assets/passos/87_trilhas.tres` e as poses em `87_passos.tres`. Confira a exposição em ambos os sentidos com `tests/linha.gd` e o movimento a 1×. A textura e a iluminação de toda a superfície partem do Bar Flamingo. Compare o cais e o metrô com o bar, incluindo as bordas iluminadas, as ondulações no porto e na galeria e o modo H.

O recorte atual segue [Sete Pontes](docs/sete_pontes.md). Na cena de entrada só há o skatista loiro com skate, io-iô, taco de beisebol, soco inglês e scanner tech. Confira os três setores da [roda e a mira do io-iô](docs/ioio.md) em `tests/yoyo_weapon.gd`. Em [equipamentos da Fase 1](docs/equipamentos_87.md), use a cena `game/jogador_87.tscn`, confira em `tests/equipamentos_87.gd` os três danos, o corrimão, a cura e o desgaste exclusivo do skate. Verifique os cinco atalhos da [roda](docs/mecanicas_87.md#roda-de-equipamentos), a quebra, a coleta de reparos e a travessia das três argolas em `tests/roda_87.gd`. As regras de dupla e as escalas antigas abaixo documentam o laboratório anterior. Mantenha o movimento lateral em toda a fase, inclusive na arena fechada do Flamingo, a escala 0,30 do Herói, o painel compacto sem controles virtuais no PC e as conversas condicionadas ao repouso. Verifique os testes de movimento, álbum e combate. Rode `tests/mare.gd` para verificar a pinça, os especiais e o retorno ao chefe antes da exportação. Teste também `tests/galeria.gd`. No [percurso clássico](docs/percurso_classico.md), cada queda desconta meio segmento e repõe o Herói no último piso firme. Para descer à galeria e alcançar a margem seguinte, segure para baixo na queda. Valide a chapa, a bancada e os espinhos com `tests/fase_01.gd` e também com `--foto` no PC. Mantenha a ligação contínua do metrô ao bar e à ponte. O jogador controla a travessia toda, sem elevadores. F8 inicia o treino separado do Quebra-Mar. Mantenha os carros estacionados, os letreiros locais e os discos ocultos até a descoberta.

Para a [HUD da campanha](docs/hud.md), teste `tests/game_hud.gd` e `tests/gestos_toque.gd` na entrada de produção. Mantenha uma só roda e uma só barra de chefe e valide a área segura com a HUD móvel.

Ao ajustar [barras, dano ou cura](docs/dano_87.md), rode `tests/dano_87.gd`. Mantenha uma indicação por golpe validado e respeite a opção de efeitos reduzidos.

Nos setores 1 e 3, confira [CommonEnemy](docs/inimigo_comum.md) com `tests/common_enemy.gd`. Valide o flanco, a interrupção, a coleta e a borda física do cais, também no pacote. Para inimigos comuns e Bigorna, siga [guarda e furtividade](docs/mecanicas_87.md#guarda-e-furtividade) e valide `tests/fsm_87.gd` junto com `tests/gestos_87.gd`. Preserve o ciclo próprio do Quebra-Mar.

O [treino de Véspera](docs/vespera.md) é opcional. Preserve a campanha e a entrada do Quebra-Mar em F8. Rode `tests/vespera.gd` e `tests/agile_boss.gd` com os cinco equipamentos e confira os dois caminhos do menu de pausa. Mantenha o ciclo de física do Distrito como relógio do combate.

## Padrão do projeto

- Plataforma lateral 2D linear. Cada trecho deve dar ao jogador um motivo visível para avançar. Manter o percurso legível mesmo com o chat fechado e o áudio desligado.
- PC e Android horizontal compartilham cenas, regras e ações. Conservar ações simultâneas no toque. Ajustar a apresentação por tela e área segura.
- Godot 4 estável, GDScript tipado, arquivos em UTF-8, caminhos em `snake_case`. Conservar UIDs do Godot. Manter recursos de ajuste compartilhados e excluir caches, builds e credenciais do controle de versão.
- Para arte, consulte o [manual de produção](docs/arte.md) e a [revisão dos dez Reels](docs/referencias/visuais/reels.md). Manter as grades de cor, os PNGs individuais, os tiles separados e a escala de desenho independente da colisão. Validar o toque sobre o jogo real.
- Cada pose do Herói é um desenho completo em PNG. Use sequências de corpo inteiro em `game/corpo_heroi.gd` e a [ficha de arte e importação](docs/arte.md). Reserve os tiles para o cenário. Não monte membros com retângulos, barras, segmentos ou peças soltas. Para aceitar uma alteração, compare a animação no jogo e confira a continuidade de ombro, quadril, punho e apoio dos pés.
- Exigir uma função de percurso ou combate para cada plataforma. Validar as margens de salto e o retorno em `tests/percurso.gd`. Reservar a imagem da irmã e a explicação do acidente para o final. Conferir essa regra na abertura, na retomada de saves e no vídeo.
- Usar a [bíblia de proibições](docs/proibicoes.md) em todo campo editável. Proteger o histórico, preservar os saves e distinguir erro de código, ataque e pedido de ajuda. Testar também a alternativa sem digitação.
- Seguir o [padrão de câmera, atuação e interface](docs/arte.md). Consultar a [câmera em avaliação](docs/referencias/visuais/camera.md) e o perfil em `game/ajustes.gd`. Manter interface de 384 × 216, Jersey 10 e a proporção visual 60/30/10 em carvão, vinho e acentos cereja e âmbar de Sete Pontes. Preserve a paleta de `game/simbolos_87.gd` e o texto marfim. Reservar amarelo, azul e roxo para o mundo, fora da interface.
- No laboratório anterior, o Herói vem de 2119 e está em 1987. Só a Heroína pode equipar o bastão. Nenhuma entrada de fase ou treino pode instanciar o protótipo antigo. Com a corrente equipada, exibir o carretel e os elos. Separar golpe comum e especial manual. Use os [equipamentos por personagem](docs/skatistas/README.md). O Herói começa com skate na mão. Q alterna skate → corrente → punhos → skate. J ataca com a prancha a pé. Só ele tem skate em F, L3 ou toque. A Heroína começa com bastão e alterna corda e punhos. Preserve o relógio no pulso direito nos dois sentidos. Para a caminhada e corrida use os ciclos editáveis de assets/passos e valide com `tests/personas_87.gd`. `tests/personas.gd` cobre apenas o laboratório da dupla. Conserve apenas build/Rasura.mp4 como vídeo de QA e mantenha as referências enviadas pelo criador. Consulte as [notas dos 17 Reels](docs/referencias/visuais/estacao_em_movimento.md) e rode `tests/nova.gd` para margem de câmera, salto variável, itens e comandos. Confira os dois modelos em `tests/rua.gd` e o enquadramento em `tests/travessia.gd`. Verificar o gesto no solo, no ar e no treino, com a arma nos dois sentidos.
- A primeira referência de produção é a Estação baixa. Verificar movimento e câmera em blocos antes de investir em arte final. Medidas e tempos são hipóteses até o teste.
- Siga a seção [Validação por impacto](#validação-por-impacto) para selecionar as verificações pertinentes.
- Na entrega, identifique o que mudou, como reproduzir, o que foi medido e o que depende de aparelho ou revisão visual. Distinguir execução sem janela, exportação e teste jogado.

Para abrir o editor, use `Abrir Rasura.cmd` na raiz.
