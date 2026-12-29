# Rasura · Câmera em avaliação

[A revisão atual usa as margens de arrasto da Camera2D](estacao_em_movimento.md). Os valores abaixo documentam a etapa anterior.

[Treino atual](../../../build/Rasura.mp4) · [Teste de travessia](../../../tests/travessia.gd)

## Distância pedida

No [Reel de Inari](https://www.instagram.com/reel/Df14hfVBEO4/), compare 00:00, 00:02,27, 00:04,53 e 00:08,90. A câmera se desloca pela cidade enquanto a figura se mantém aproximadamente do mesmo tamanho. A medição visual, do ponto mais alto da cabeça à sola, fica perto de 186 a 190 px numa imagem de 1920 × 1080. Isso corresponde a cerca de 17% da altura. O piso passa de aproximadamente 67% a 58% da altura. A queda após o corte de texto tem outro movimento de câmera.

No [ajuste atual](../../../game/ajustes.gd), a câmera cobre 672 × 378 unidades. A área anterior era 496 × 279. A nova mostra 35,5% mais largura. Os desenhos em repouso têm cerca de 153 e 144 pixels com escala de 1/3, ou 13,5% e 12,7% do campo visível. Com o centro em y = 111 e o piso em y = 160, a linha de apoio fica a 63% da imagem. Medição da calibração anterior em tela cheia com janela de 1920 × 1200 e gravação interna 1152 × 648 a 60 fps. Esta distância ainda depende de aprovação.

Durante o deslocamento livre, o alvo da câmera fica 36 unidades à frente no sentido da fase. A câmera acompanha gradualmente a aceleração e a freada e acompanha a altura só nos saltos mais altos. A arena protege a leitura do aviso da onda. O treino abre na distância da fase. A lupa manual aproxima para inspecionar os desenhos e é desativada ao sair. O campo e as colisões do Herói permanecem iguais. A proporção visível é medida dentro da imagem de jogo, excluindo as barras laterais em telas largas.

### Estado da revisão

Aguardando avaliação do criador sobre movimentos, aparência e distância. A decisão de fixar a escala do Herói para telas futuras ficou para depois da aprovação. Os testes atuais conferem a visibilidade da figura durante o percurso, a coerência entre treino e fase e o retorno da lupa. O valor visual proposto ainda pode mudar.

## Demais vídeos recebidos com a câmera

| Referência | Observação nos trechos vistos |
| --- | --- |
| [Moonwell Games](https://www.instagram.com/reel/DgTdJoYIS0W/) | A sequência abre com uma postura baixa e encadeia arcos de ataque. Observar o tempo do tronco e o atraso do tecido. |
| [Biblioteca de efeitos](https://www.instagram.com/reel/DfSZuNNoIpN/) | O painel inicial organiza efeitos separados. Mais adiante, apresenta ações com preparação e recuperação. |
| [Partículas verdes](https://www.instagram.com/reel/DgsrSFXhecB/) | A massa se abre em pontas e fragmentos que perdem área em poucos quadros. |
| [Rio e floresta](https://www.instagram.com/reel/DglbRQJv0If/) | A água guia o olhar enquanto a paisagem desliza. Pedras, copas e margens separam planos. |
| [Variações do viajante](https://www.instagram.com/reel/DfhjC00yMGp/) | A roupa muda de volume e comprimento. As poses lado a lado permitem comparar a leitura da figura na mesma escala. |
| [Combate e cenário](https://www.instagram.com/reel/DhGgxa4RYTm/) | Árvores e solo reagem aos golpes e preservam sinais de destruição. |
| [Margens de controle](https://www.instagram.com/reel/Dg5rpPlx7GA/) | A comparação mostra tolerância na borda, salto antecipado, áreas de dano e correção de quina. |
| [Estudos de estilo](https://www.instagram.com/reel/DebJQAzAf2e/) | Um mesmo combatente com escudo aparece em diferentes níveis de detalhe. O contorno continua reconhecível. |
| [Arcos de fogo](https://www.instagram.com/reel/DhDwtyvBf3J/) | Um arco laranja afina, solta fagulhas e se recompõe em movimentos circulares. |

As outras referências orientam revisões futuras de arte e movimento. Nenhuma imagem de terceiros integra os recursos jogáveis.
