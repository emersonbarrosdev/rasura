---
name: rasura-fases
description: Planejar ou revisar fases de Rasura, incluindo ritmo de travessia, encontros, desvios, checkpoints e critérios de aceite do percurso em PC e Android.
---

# Desenhar uma travessia

Na campanha, confira [câmera e profundidade](../../../docs/fase_01.md#câmera-e-profundidade) com `tests/dynamic_camera.gd` a 60 Hz. Mantenha a proporção do Herói sem redimensionar o sprite. Verifique as três camadas em movimento e o vão das chapas sem grade atrás. Ao entrar na arena, valide os dois limites na área segura e o retorno à bancada.

Na [Fase 1 da cisterna](../../../docs/fase_01.md), teste com `tests/stage_01.gd` o primeiro salto sem corrida, a transferência das chapas, a rota alta, o custo de um segmento por queda, a bancada e a derrota na arena. Use `--fixed-fps 60` e `-- --ensaio --demo`. Verifique que as grades abrem ao vencer e que o retorno exclui as chapas, os espinhos e a borda.

No [percurso clássico](../../../docs/sete_pontes.md), ligue metrô, bar, ponte e plataforma 07 com piso contínuo em y = 118. Deixe o jogador atravessar a pé ou de skate. Valide a mudança de lente em movimento e a possibilidade de parar e saltar. Reprove transporte automático, elevadores, recuo da borda ou perda de controle.

Dê espaço para recuar de frente após cada ataque. Para furtividade, use `Area2D` no grupo `shadow` sobre o piso coberto e marque a borda com pouca luz. Teste a aproximação em pé, agachado fora da área e agachado dentro dela. Confira a linha de visão contra uma parede sólida. Reserve `piso_vazado` para grades que deixam ver o outro lado. Veja [guarda e furtividade](../../../docs/mecanicas_87.md#guarda-e-furtividade).

O bar tem a mesma borda metálica da travessia. Corte a fachada na linha 487 antes do asfalto e teste o apoio em y = 118. Antecipe a câmera pelo avanço no percurso, suavize o último trecho até o centro da arena e preserve o comando durante a transição. Veja `tests/ponte_87.gd` e `tests/ritmo_87.gd`.

W e ↑ pulam. S e ↓ abaixam. Mantenha as grades do bar fechadas até Bigorna cair. Ensine um padrão por vez na ponte, primeiro o bote e depois o disparo. Mantenha os dois adversários ao alcance dos punhos até o fim de cada encontro. Trave a arena do Quebra-Mar apenas ao entrar. Marque antes de golpear, fixe o alvo no aviso e permita contra-ataque na pinça e na fornalha. Confira onde a derrota devolve o jogador e se os encontros já vencidos continuam concluídos.

No desvio, não anuncie as recompensas. Na [rota clássica](../../../docs/percurso_classico.md), a queda comum repõe o último apoio estável. Reserve a galeria para quem mantiver para baixo na queda. A saída do desvio alcança a margem seguinte. Exclua móveis, bordas e perigos da gravação de apoio. Valide com `tests/fase_01.gd` o transporte na ida e volta, a pausa, a câmera lenta, a troca de direção, a saída por salto, o reinício durante a viagem, a recuperação com dano e a gravação isolada na bancada. Rode com `--foto` a 1152 × 648 para comparar a borda desenhada com o topo físico. Uma queda custa meio segmento. Reprove dano duplicado, entrada que salte seções seguintes, vida infinita ao revisitar o mesmo disco ou saída acessível com o guardião vivo. Teste os três saltos simples até a escada e a pausa durante a transição. Para cada fase nova, registre por trecho o motivo da plataforma, a primeira leitura possível da aterrissagem, a resposta ao erro, o segredo, o encontro e o gatilho de saída. Oculte os detalhes de localização dos segredos nos materiais do jogador.

Parta da raiz de Rasura e leia `docs/direcao.md`. Para a Estação, consulte “Mapa e sequência” e “Salvamento, retomada e aceite” em `docs/referencias/HEROI_FASE_01_ESTACAO.md`.

## Do percurso ao teste

1. Resuma o trecho em uma ação do jogador e uma descoberta que mude o significado da próxima sala. Desenhe a rota principal da esquerda para a direita. Assinale onde a câmera revela a aterrissagem antes do compromisso com o salto.
2. Introduza uma habilidade em terreno seguro, repita com risco e só então misture outro desafio. Use o alcance medido com o controle atual. No primeiro salto, confira a travessia andando. Para o duplo, dê espaço para errar o segundo impulso sem morrer na primeira tentativa.
3. Na primeira luta, isole o padrão do inimigo e marque antecipação, ameaça e recuperação. Verifique se o jogador consegue responder de duas formas. Ao combinar padrões, simule a pior sobreposição na entrada e na saída.
4. Posicione retornos em chão livre de ameaças. Ao testar a morte, confira o estado do encontro, os itens únicos e as decisões persistidas. Um desvio deve reencontrar a rota sem refazer combate obrigatório.
5. Registre onde alguém hesitou sem explicação, qual pista enxergou e quanto tempo levou. Ajuste a causa do travamento antes de mexer na duração.

## Critérios para plataformas e buracos

- Antes de colocar cada peça, escreva em uma linha o que muda na decisão, no caminho ou na habilidade praticada. Retire a peça temporariamente. Se o percurso e o desafio funcionam da mesma maneira, elimine-a. No galpão, o bilhete pode ser recolhido em salto. Uma laje suspensa sobre a primeira luta só disputava espaço com a linha de tiro.
- Inicie com chão contínuo. Ofereça um salto opcional pelo relógio sem interromper a corrida. Mostre a subida em piso seguro antes de abrir o primeiro vão. Evite um obstáculo novo no espaço necessário para aprender uma defesa.
- Faça um teste em física real de 60 Hz. Registre velocidade de entrada, diferença de altura, distância entre bordas e folga de pouso. Tente saltar alguns quadros antes e depois da marca. O jogador precisa ver a decolagem, o perigo e a aterrissagem antes de sair do chão. Repita com o direcional móvel e os balões visíveis.
- Para um primeiro vão na mesma altura, use como alvo até 70% do alcance medido com o comando ensinado e deixe espaço no pouso para o corpo frear. Se o espaço exigir corrida ou salto duplo, ensine antes e sinalize a ação. Nunca conte com a tolerância de borda para chegar. Corrija o desenho se a travessia só funcionar num quadro exato.
- Em Rasura, o primeiro vão vai de x=624 até 672, com bordas em y=144. O Herói caminha a 100 unidades/s e corre a 172. A [câmera do percurso](../../../docs/amanhecer.md) só avança no eixo X. Na marca, recue, salte e reabra o pulso sem perder o piso. Reprove se o limite de retorno esconder um gatilho obrigatório ou impedir nova tentativa. Meça bordas em relação à área à direita do pulso. Confira a beirada e a aterrissagem em movimento. Na física de 60 Hz, `tests/percurso.gd` mediu 106,1 unidades de deslocamento com corrida e 15 quadros de pulo pressionado. Saídas em x=599, 604, 610 e 615 pousaram em x=705,1, 710,1, 716,1 e 721,1. A margem do primeiro pouso é de 33,1 unidades até a borda e o semieixo do corpo ocupa 7. Meça de novo se a física mudar. A subida de 48 unidades fica antes dele e admite nova tentativa sobre chão firme.
- No piso fixo, alinhe o topo da colisão à borda de luz. No móvel, indique o trilho e teste espera, subida, descida, extremos e saída. Na placa frágil, desenhe rachaduras e conte após o pouso. Confirme a queda em 0,45 s e a reposição em 3 s. Para travessias com corrente, garanta uma faixa visível que dê tempo de trocar e engatar. Teste a partir das duas extremidades válidas e garanta saída por salto quando a argola for opcional.
- Para cada risco, registre o último apoio seguro e confira o retorno. Evite salvar em cima de uma placa que vai ceder. Teste a retomada com e sem bônus e verifique se a morte deixa uma lembrança útil. Revise [exemplos de movimento](../../../docs/referencias/visuais/reels.md).

## Encontro de inspeção

Use [o ensaio de C1](../../../docs/ensaio_estacao.md). O [TileMapLayer](https://docs.godotengine.org/en/stable/classes/class_tilemaplayer.html) conserva a colisão lateral e [Parallax2D](https://docs.godotengine.org/en/stable/classes/class_parallax2d.html) o enquadramento. Na chapa de inspeção confira o afunilamento dos dois extremos, posição do pé e sombra, aviso do Vigia, resposta pela faixa de fundo e de frente, retorno ao soltar e alcance dos dois golpes. A bobina deve dar uma carga uma vez por retorno. Verifique o disparo seguinte ao sair e o retorno a C1. Reprove se a interface cobrir a borda, se houver dano entre faixas ou se um dedo de profundidade consumir o salto. Repetir com som desligado e nos dois perfis antes de criar outro encontro.

## Modelo de entrega por trecho

| Trecho | Ação e destino visível | Aprendizado e risco | Falha e retorno | Pista e teste |
| --- | --- | --- | --- | --- |
| Passarela | Subir até a plataforma clara | Duplo sobre piso contínuo, depois vão sobre água | Queda volta ao último piso seguro | Ler a borda nos dois formatos de tela |

Na proposta anterior da Estação, a sequência era cais → passarela → C1 → inspeção e desvio opcional → C2 → cabine segura → saída. Use 7–9 minutos como hipótese para a primeira tentativa. Corte repetição quando ela não acrescentar decisão.
