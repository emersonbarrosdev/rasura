# Rasura · Fase 01 · Estação de Sete Pontes

**Ficha 0.2 · Arena de aprovação · PC e Android horizontal**

[Voltar à Bíblia](HEROI_BIBLIA_DO_JOGO.md) · [Abrir a cena](../../scenes/stage_01.tscn) · [Consultar os controles](../../README.md)

## Uma tela antes do corredor

Rasura acaba de perder de vista a irmã depois que os dois rasgaram uma página do livro. A estação marca 1987. O jogador já pode se mover ao entrar no cais.

A cena principal é `res://scenes/stage_01.tscn`. F5 e o atalho **Testar Fase 01** abrem a mesma arena. Há **uma tela lógica de 384 × 216**, um skatista e **um único Borrador**. O zoom de 0,8 mostra 480 × 270 unidades de mundo. A câmera acompanha alguns pixels na horizontal sem revelar outra sala.

| Lugar | Função no ensaio |
| --- | --- |
| Marquise à esquerda | Repetir o salto da borda e conferir a folga sob a quina. Topo em Y 156, 60 px acima do piso. A fenda na ponta esquerda leva ao Submundo. |
| Cais | Chão em Y 216 até X 432. Rasura parte de (128, 216). Usar o centro livre para comparar passada, corrida, virada, salto e dash. |
| Lado direito | O Borrador parte de (316, 216). A lama de X 329 a 401 força a desmontagem. O poço depois de X 432 tira 1 HP e devolve ao último apoio. |
| Baía | Reflexos e chuva dão profundidade. Não existe zona de mergulho nesta tela. |

A fenda é opcional. No Submundo, passe pela lâmpada e repita os símbolos do livro. Depois de três erros o selo retira 25 HP. Ao concluir, Rasura reaparece no cais em (152, 216) com o equipamento e a vida da tentativa. A fenda se fecha até uma nova partida.

O corredor completo permanece [reservado](../../scenes/levels/sete_pontes.tscn). Repetir a luta não abre passagem nem gera recursos. A liberação do corredor depende de aprovação visual e de controle. Não há chefe, enigma, loja, moedas, fichas, grind ou melhorias permanentes nesta rodada.

## Ritmo e contatos

O [perfil de movimento](../../scripts/player/player_tuning.tres) define caminhada de 134 px/s e corrida de 204 px/s. A física roda a 60 Hz. Há 100 ms para saltar após sair da borda e 120 ms de memória do comando antes de tocar o chão. A correção de canto admite até 2 px de folga. O pulo duplo está ativo.

O [Borrador](../../scripts/enemies/single_enemy_respawn.gd) tem 48 HP. Dois socos de 12 e 18 e um chute de 18 encerram uma rodada se os três atingirem o alvo. O chute usa um dos quatro segmentos de adrenalina.

| Estado | Sinal visível e resposta |
| --- | --- |
| `PATROL` | Patrulha e se aproxima quando percebe Rasura. O contato dos corpos a pé não tira vida. |
| `WINDUP` | Prepara a garra por 0,29 s. O traço laranja no chão indica o lado e o alcance do golpe. |
| `STRIKE` | Avança durante 0,115 s e acerta uma única vez. O golpe tira 25 dos 100 HP de Rasura. Depois a criatura recua. |
| `HURT` | Pisca, recebe impulso e solta tinta. O impacto pausa os lutadores por cerca de 45 ms e a câmera se estabiliza em 100 ms. |
| `DEAD` | Desliga a recepção de dano, explode em tinta e deixa uma poça breve. O tempo de retorno começa nessa transição. |
| `RESPAWN_WAIT` | Fica invisível até completar `respawn_delay`, por padrão 3 s de simulação. O mesmo nó reaparece na origem, com 48 HP e velocidade zerada. |

A volta da criatura repõe ferramentas, especial e estamina. Se Rasura perder as quatro marcas, volta ao início da tela com vida cheia. Não há tela de compra ou recompensa.

## Arte, HUD e controles

`TileMapLayer` usa módulos de **16 × 16 px apenas no cenário**. A arena atual usa fundo ilustrado e colisões simples. Rasura usa `AnimatedSprite2D`, `SpriteFrames` e Nearest, com o pivô nos pés. O pouso altera só a silhueta. Conferir o cabelo branco, boné para trás, skate preto com emblema embaixo e aparelho no pulso direito nas duas orientações.

- Quatro marcas indicam a vida. O pulso/chat ocupa um único ícone. Ao trocar a ferramenta, aparece um aviso visual breve no mesmo espaço.
- Mostrar fôlego apenas sob a água, usando o mesmo limite de profundidade do consumo de oxigênio. Nem a chuva nem o reflexo da baía ativam o indicador.
- A engrenagem pausa o encontro. Arrastar o volume ajusta música e efeitos. **Silenciar** preserva a regulagem. No PC, **Esc** abre ou fecha, **←/→** ajustam em 5 pontos e **M** alterna o som mesmo fora do painel.
- No Android, manter os botões de ação livres da engrenagem. Soltar o direcional ao abrir o painel e impedir ataques acidentais ao fechá-lo.

## Critérios para liberar o corredor

- [ ] **PC** · Em janela e tela cheia, alternar A/D, Shift, Espaço e K. Conferir apoio dos pés, aterrissagem, rastro e visibilidade do aviso no chão.
- [ ] **PC** · Repetir J, observar o recuo e repetir a luta. Confirmar um único retorno por derrota e a mesma leitura com o som desligado.
- [ ] **PC** · Testar o volume com mouse e teclado, fechar o jogo e conferir a preferência ao reabrir. Ouvir a transição entre música e impactos.
- [ ] **Android físico** · Em paisagem, conferir recortes de tela, legibilidade da vida e do pulso, alcance da engrenagem e arraste com um segundo dedo no direcional.
- [ ] **Android físico** · Alternar aplicativos com o painel aberto e durante o retorno do Borrador. Confirmar que os controles soltam e o áudio respeita a escolha.
- [ ] **Travessia aquática** · Em uma cena com água jogável, confirmar o indicador durante o mergulho e o desaparecimento na superfície. Manter a arena seca.

Os [testes do encontro](../../tests/single_screen.gd) e os [testes de áudio e HUD](../../tests/quay_audio.gd) cobrem a lógica. O aceite em aparelho real continua separado da automação.

A [ficha 0.1](historico/HEROI_FASE_01_ESTACAO.md) conserva o percurso e o enigma propostos anteriormente.
