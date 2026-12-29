# Direção de Rasura

## Direção atual · Arena do cais de Sete Pontes

A [Bíblia de Rasura](referencias/HEROI_BIBLIA_DO_JOGO.md) e a [ficha da Fase 01](referencias/HEROI_FASE_01_ESTACAO.md) regem o recorte de aprovação. Rasura é o skatista de cabelo branco e boné para trás. Ele e Titi rasgaram uma página do livro em 2119. Ele acorda no cais em 1987.

A [entrada do projeto](../scenes/stage_01.tscn) mantém uma tela e um Borrador com retorno configurável. Sem loja, moeda, grind ou compras permanentes. O corredor aguarda aprovação. A HUD mostra o pulso, quatro marcas de vida e quatro segmentos de adrenalina. [Um comando de ataque](../RASURA_COMBO.md) encadeia dois socos e, com carga, o chute. O fôlego aparece só em submersão. A engrenagem controla o áudio local.

## Histórico de Sete Pontes

As seções abaixo registram versões e hipóteses anteriores. O [percurso completo](../scenes/levels/sete_pontes.tscn) fica reservado à regressão da campanha.

A [progressão da Fase 1](roguelite.md) separa cartas temporárias de fitas, fichas e compras permanentes. Vencer o último inimigo do Flamingo libera três opções. A bancada garante a escolha antes da arena caso ela ainda esteja faltando. Na derrota ou na vitória a loja permite melhorar vida, skate ou reparos em até três níveis. O treino fica fora dessa economia.

A campanha anterior adota as [folhas do Herói, Briguento e Cranial Beast](folhas_87.md). O Herói usa moletom verde-petróleo, boné vermelho e bermuda. Os golpes com a prancha dependem do embalo e de estar montado. A descrição de camisa aberta e joelheiras se aplica ao percurso clássico.

A prioridade do desenvolvimento é [andar, pular, lutar e usar os especiais](mecanicas_87.md). O treino dá acesso direto ao cais, ao Bigorna e ao Quebra-Mar e preserva o álbum. Confira o alcance e a recuperação de cada ação com e sem efeitos.

O Herói de 2119 lia um livro mágico para a irmã. Os dois rasgaram uma página. Ele acordou no cais de uma cidade inventada em 1987 com um fragmento e quer voltar para casa. Uma possível fenda e a revelação da irmã ficam como hipóteses para o final. O passeio curto admite humor sobre o tempo e a tecnologia local. Somente o Herói é jogável. O Herói começa com o skate na mão. A [roda](mecanicas_87.md#roda-de-equipamentos) tem três setores de combate para io-iô, taco de beisebol e soco inglês. Skate e scanner tech continuam nos atalhos e no ciclo de cinco equipamentos. O ataque comum do io-iô permite mirar em oito direções. O io-iô permite alcançar os aros dos três vãos. Apenas o skate se desgasta. As três armas têm uso ilimitado. A [fita rara](equipamentos_87.md) desbloqueia outra cor de rastro.

Bigorna e os Fagulhas seguem as [regras de guarda e furtividade](mecanicas_87.md#guarda-e-furtividade). O taco ou o skate arremessado rompem a guarda. Agachar dentro de uma sombra reduz à metade o alcance da visão frontal. No percurso clássico, dois golpes seguidos provocam defesa e o adversário recua após atacar. Na cisterna, os [Fagulhas da Fase 1](inimigo_comum.md) atacam ao chegar ao alcance e depois voltam a perseguir ou saltam para trás. A guarda de 0,45 s só pode surgir a partir do segundo golpe frontal consecutivo. A guarda frontal reduz o dano a um quarto e o flanco fica exposto.

Na [Fase 1](fase_01.md#câmera-e-profundidade), preserve três planos de paralaxe e muretas de até 48 px. A câmera mantém o Herói entre 15% e 20% da altura útil na caminhada e abre para mostrar Véspera e os limites da arena. Os treinos de Bigorna e Quebra-Mar conservam os enquadramentos próprios.

O [áudio da campanha](audio.md) acompanha a entrada no cais, a roda, a luta com Véspera e a vitória. A chuva permanece independente, e as rodas só soam com a prancha em movimento sobre o piso.

O [HUD da Fase 1](hud.md) usa quatro segmentos vermelhos de vida e uma linha ciano de durabilidade, laranja a partir de 25% restantes e cinza ao quebrar. O analógico de oito direções e os botões de toque aparecem no celular ou em prévia explícita no PC.

A [leitura de dano](dano_87.md) usa barras pequenas acima dos inimigos feridos e uma barra inferior compartilhada pelos dois chefes. O taco destaca o dano em laranja a partir de 25 pontos.

Na [Fase 1](fase_01.md), o caminho principal sai do cais, cruza duas chapas sobre a baía e passa pelo bar até a oficina. Uma queda tira um ponto de vida. Há um Fagulha antes da travessia e dois no trecho de risco. A bancada abre a porta para [Véspera](vespera.md), chefe desta fase. O treino por F9 ou pelo menu de pausa continua separado da campanha.

### Percurso clássico do Quebra-Mar

A travessia do metrô ao cais de embarque é lateral e contínua. Não há elevadores. A câmera abre ao chegar ao bar do Bigorna. Depois da vitória, dois Fagulhas ocupam a passarela, um de bote e outro de disparo. O Quebra-Mar fecha a última arena e ameaça o piso com pinças e ondas de fogo. A estação libera a saída quando ele afunda. O Herói tem cabelo comprido loiro, boné vermelho, camisa aberta, joelheiras e tênis. Bigorna é um lobo boxeador. O Bar Flamingo, o telefone, as lojas e o carro estacionado ficam atrás da plataforma de aço. A fachada acaba na soleira. A luta do Bigorna tem o mesmo eixo do percurso. O skate equipado a pé fica na mão, com os dedos no meio da borda e rodas visíveis. Os três vãos do cais custam meio segmento e devolvem o Herói ao último chão firme. Segurar para baixo durante a queda leva à galeria guardada por Fagulha. A [rota clássica](percurso_classico.md) tem uma chapa móvel opcional na loja de discos, espinhos no fliperama e uma bancada de reparo e retomada no metrô. Um vinil escondido, o Lado B, vale uma vida adicional. O histórico e o álbum aparecem sob demanda, sobre a cena. O diretor local aceita no máximo duas falas neste trecho. [Implementação, testes e limitações](sete_pontes.md).

### Movimento dos dois percursos

A [marcha](passada_87.md) traz o peso à frente e mantém a sola próxima do piso. Na interface compacta, use carvão e vinho com cereja, âmbar e tipografia marfim, como no letreiro do cais.

## Linha de trabalho anterior

As referências e os capítulos abaixo continuam disponíveis para consulta. Em caso de divergência vale a direção acima para o trecho em avaliação.

**Primeiro objetivo.** Atravessar uma estação alagada, manter a evacuação aberta e descobrir por que uma mensagem chegou cedo demais. O jogador controla um socorrista de 2119 que se apresenta como Herói. Ele caiu numa cidade brasileira em 1987 ao tentar proteger a irmã, Titi, de oito anos. Lembra da família e do ofício. Perdeu parte da lembrança daquela noite.

## Decisões para dirigir o jogo

- Plataforma lateral 2D linear. O destino aparece antes do salto. Ensinar em terreno seguro, acrescentar risco e combinar com combate. Dar uma razão para explorar algum desnível e fazer o desvio desembocar na rota.
- PC e Android horizontal compartilham as regras, as cenas essenciais e a conclusão. Adaptar a densidade de informação e os controles. Preservar ações simultâneas e a leitura de chão, inimigos e pistas no celular.
- Usar tiles reutilizáveis, quadros individuais por ação, silhuetas próprias e planos com profundidade. As [referências visuais](referencias/visuais/README.md) ficam fora da exportação. A chuva deve revelar superfícies e correntes de ar sem apagar contornos e avisos.
- O Herói se comunica por balões breves. O pulso guarda as conversas e abre espaço para responder em trechos seguros. O jogador pode ignorar o bate-papo. A pista necessária continua acessível. O jogo funciona offline.
- O Herói sente o que acontece quando o jogador erra e pode reconhecer o lugar de uma morte anterior. Fazer essa lembrança ajudar na próxima tentativa. A reação nunca humilha quem joga.
- O prólogo de 1987 mostra uma luva e a estrela rasgada. Reservar a imagem, a voz e o destino de Titi para a sequência final. O equipamento de 2119 projeta o sinal no ar. A irmã, a mãe e o tio aparecem em lembranças comuns ao longo da jornada. O pai ficava meses fora e era próximo nas temporadas em casa. A primeira lembrança dele depende do bilhete.
- A [seleção](skatistas/README.md) oferece dois protagonistas de 2119. O Herói usa skate e corrente. A Heroína usa bastão e corda com gancho. Ambos podem lutar de mãos livres e usam o relógio no pulso direito. O jogador escolhe quem atende. A proposta de família e o desfecho ficam em revisão, com a mesma campanha para as duas escolhas. O socorrista de lenço carmim fica como referência da versão anterior.
- A [câmera da Estação](amanhecer.md) avança só para a direita. Reserve à esquerda a conversa e mantenha o recuo do personagem dentro do quadro. O Herói usa sequências de sprites de corpo inteiro. A silhueta, a roupa e os membros são desenhados juntos em cada quadro. A arma segue o punho ilustrado. Com a área lógica completa, o quadro de jogo mostra 511 × 378 unidades no PC ou 630 × 378 no toque. A escala definitiva para outras telas depende da aprovação do criador após a revisão da arte e dos movimentos. Reservar a aproximação manual para o treino. Interface em Jersey 10 com base carbono, planos grafite e verde de sinal na proporção 60/30/10. Veja o [manual de produção](arte.md).
- Validar todo texto digitado conforme a [bíblia de proibições](proibicoes.md). Preservar a opção sem teclado na cabine. Acolher relatos de sofrimento sem aplicar avisos. Após o primeiro chefe, deixar a luta terminar antes de oferecer ao jogador duas respostas para o abraço.
- O Herói entra com o skate na mão em toda partida nova. Pode bater com a prancha, montar ou trocar para corrente e punhos. Só a Heroína empunha o bastão e usa corda e punhos. Três acertos confirmados com qualquer arma carregam um especial manual. L, R3 ou a estrela acionam Ruptura com bastão ou Fusão com corrente. No treino, a energia também se recompõe com o tempo e a morte por contato com os espinhos não consome vidas da fase. A corrente atinge adversários mais distantes e engata em argolas sinalizadas. Manter piso livre na aprendizagem e no combate inicial. Documentar uma decisão concreta para cada vão ou plataforma.
- O fio familiar é a busca por Titi. A enchente impõe uma urgência concreta. Ele precisa chegar em casa e sabe que há gente esperando socorro aqui. Na primeira fase, abrir a rota superior preserva a passagem de baixo.

## O que já existe e o que é proposta

A [cena principal](../scenes/inicio.tscn) abre o protótipo da Estação baixa. O percurso inclui o cais, a passarela, a inspeção, a cabine e a saída. A abertura, o histórico do pulso, a conversa opcional, a trava, o enigma do reflexo, as cargas e os dois tipos de plataforma especial já podem ser testados. Veja a [lista de ações](../README.md) e as [fontes de arte](arte.md). A duração com jogadores e o desempenho no aparelho real ainda precisam de medição.

O [roteiro de campanha](roteiro.md) propõe oito fases com chefes na segunda, quinta e oitava. A cena pós-créditos tem uma prévia interativa separada. O protótipo permite testar o Porteiro e a conversa depois da vitória a partir da tela de conclusão da Estação. A ligação com os créditos, o resto dos Telhados e as fases 3–8 continuam por implementar. Contém spoilers e cenas em desenvolvimento. As soluções do mistério, os nomes de apoio, a divisão exata das fases e os diálogos são escolhas de roteiro para avaliar na produção.

A versão anterior atribuía a viagem à vingança de um mentor. A nova proposta parte da ligação que Titi ouviu e da decisão de protegê-la. A falsificação de registros continua dando sentido ao nome **Rasura**.

## Fontes e colaboração

A [bíblia v0.1](referencias/historico/HEROI_BIBLIA_DO_JOGO.md) e a [ficha inicial](referencias/historico/HEROI_FASE_01_ESTACAO.md) preservam as primeiras ideias de controles, arte, som e progressão. Consulte o pedido atual para decidir o escopo.

O [agente roteirista](../.codex/agents/roteirista.toml) e a [skill de narrativa](../.agents/skills/rasura-narrativa/SKILL.md) orientam a escrita de novas cenas. Para revisar continuidade, peça ao agente que refaça a cena com uma condição concreta. “Revise o reencontro na ponte para quem perdeu o bilhete da inspeção e já morreu duas vezes na passarela.”
