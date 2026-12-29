# Herói | Bíblia de design do jogo
**Versão 0.1 · Proposta para revisão · Nome do jogo em aberto**  
**Leia junto com:** `HEROI_FASE_01_ESTACAO.md`. Este documento define o jogo; o outro define o primeiro trecho jogável. Parâmetros numéricos são pontos de partida para testes, não metas de marketing.

## 1. A promessa
Um plataforma de ação 2D lateral e linear em pixel art. Você guia um homem que se apresenta apenas como **Herói**. Ele sabe que alguém o orienta e fala com você por um aparelho no pulso. Em certos momentos, você nota algo que ele não consegue ver. O prazer é chegar à próxima paisagem, descobrir o que aconteceu na cidade e ouvir o que ele vai dizer, não colecionar estatísticas.

**Ciclo:** atravessar um trecho → ler o terreno e os inimigos → lutar ou passar → descobrir algo da cidade → seguir. O caminho principal avança sempre. Pode haver um nicho com recompensa e retorno à rota na mesma tela; nada de mundo aberto, voltar fases por obrigação ou árvore de habilidades. Não fazer grind.

## 2. Mundo, personagem e história
A cidade é antiga e construída sobre canais, trilhos e aterros. No relevo mais baixo, o chão vibra sob as oficinas; acima, casas ocupam os arcos das pontes. A tecnologia destoante é rara: nas caixas de sinal aparecem mensagens futuras, fora de ordem. Não escolher uma década histórica real. Usar cobre manchado, papel térmico, fiação por porcelana e ferramentas pesadas. Assim o aparelho de pulso parece fora do lugar, não mais uma tela futurista genérica.

**Herói:** antigo vigia das comportas, mais à vontade com gente do que com máquinas. Carismático pelo jeito de tirar sarro de si, defensor por colocar os outros antes da missão, honrado por cumprir promessas mesmo quando ninguém está olhando. Seu defeito é achar que precisa carregar tudo sozinho. Começa tratando o jogador como despachante; termina consultando, mas tomando as próprias decisões. Não é um personagem sem vontade própria. Nunca usar falha do jogador para humilhá-lo.

**Roupa e silhueta:** casaco curto de lona com costura reparada, gola dobrada, botas de sola quadrada e tira de verniz escuro segurando o aparelho num antebraço. A ferramenta de combate vai na lateral, para distinguir o corpo no contraluz. Paleta de referência: lona quente, carvão e um detalhe ocre; frio no ambiente, calor no rosto e na mão. Sem armadura brilhante, capacete, capa enorme ou interface holográfica. A tira e o visor aparecem de perto apenas quando ele digita.

**Personagens de apoio:** a encarregada da estação, que ensina o custo humano das decisões com um pedido simples; a antiga supervisora das comportas, que conhece os desvios do canal; o responsável pela evacuação no Mercado, que discorda do Herói sem ser vilão. Cada um deve ter uma tarefa na cena, não só despejar lore. O Controlador, responsável pelo fechamento, pode ser uma máquina que insiste em cumprir uma ordem errada, não um inimigo secretamente maligno.

**Arco completo:** a cidade começa a executar instruções vindas de um horário que ainda não chegou. Um fechamento simultâneo inundaria o bairro baixo para proteger a parte alta. O Herói vence a travessia e abre a rota de alívio, salvando a cidade da crise desta noite. A última mensagem não desfaz essa vitória: revela que uma cópia da instrução já foi programada para voltar ao passado. No PC, a trilha dessa cópia leva ao ponto de retransmissão. A versão futura do Herói escreveu a ordem achando que só poderia salvar um dos bairros. O Herói atual encontra uma terceira saída: mantém uma linha aberta para a evacuação enquanto corta a retransmissão. O jogador ajuda a ler os dois sinais contraditórios; o Herói executa a manobra. Fica claro por que o aparelho recebeu mensagens fora de ordem, sem precisar revelar quem é o jogador no mundo real.

## 3. Controles e regras de combate
| Ação | Regra comum | PC | Android horizontal |
|---|---|---|---|
| Andar / correr | Aceleração curta, freio previsível e controle no ar. Corrida não é dash e não dá imunidade. | A/D ou setas; Shift para correr; controle analógico distingue inclinação. | Controle direcional à esquerda; toque ou inclinação mais curta anda, deslocar para a borda corre. Opção de direcional simples com corrida automática depois de segurar. |
| Pulo / pulo duplo | Pulo de altura variável (soltar reduz a subida); um segundo impulso por salto, rearmado apenas no chão seguro. | Espaço / botão sul do controle | Botão grande de pular, alcançável compartilhando toque com movimento |
| Ataque | Uma **barra de manobra** que o vigia já usa nas comportas. Golpe curto no chão e no ar, com alcance visível e recuperação. Sem inventário de armas. | J / botão oeste | Botão de ataque |
| Esquiva | Passo curto no chão por baixo ou para trás de um ataque; janela breve de proteção só contra dano de inimigo. Não atravessa paredes ou espinhos. | K / botão leste | Botão de esquiva separado |
| Interagir / conversar | Só em zonas marcadas; o chat recolhe sozinho ao voltar para ação e guarda as mensagens. | E / botão contextual | Botão contextual e ícone do chat |

**O “rush” na ponta não é uma ação:** são três ajudas diferentes. *Coyote time* deixa iniciar o pulo até cerca de **100 ms** depois de sair da borda; sem pular, ainda cai. *Jump buffer* guarda um comando dado até **120 ms** antes da aterrissagem; atirar o botão cedo não vira pulo duplo acidental. Correção de canto de até **2 px lógicos**, só no alto do pulo e com espaço livre, evita prender a cabeça na quina. Plataforma móvel deve carregar o personagem corretamente. Não adicionar agarrar em toda parede no primeiro recorte. O salto no ar na janela de tolerância tem prioridade como primeiro pulo; só um novo pressionamento pode gastar o duplo.

**Dano:** começar com 4 marcas de vida. Contato com ataque anunciado remove 1; intervalo breve depois do dano impede perder várias marcas no mesmo cruzamento. Queda devolve ao último ponto seguro, tira 1 marca e volta ao checkpoint se zerar. Derrota restaura a vida no checkpoint e reinicia o encontro, não a fase inteira. Checkpoints antes de chefes, sem vidas limitadas. Nenhum obstáculo obrigatório deve depender de pulo no último quadro.

**Dificuldade:** curva única na primeira versão. O inimigo aparece sozinho em terreno fácil, depois na presença de um risco, só depois combinado com outro. O jogo não ganha “níveis” de personagem e não escala o inimigo escondido. Assistências opcionais candidatas: janela de salto maior e pistas mais cedo; não mudam o final. Nunca depender só de cor, som ou rapidez de digitação.

## 4. Progressão, habilidades, loot e elenco
- **Fase 1:** pulo, pulo duplo, golpe e esquiva. Tudo que é necessário para o primeiro encontro fica disponível antes dele. Não travar ações atrás de uma conversa.
- **Fase 3:** a barra passa a encaixar em anéis de manobra marcados. Você consegue puxar pontes e comportas à distância curta. É interação contextual, não um novo botão em combate.
- **Fase 6:** placas de contrapeso podem ficar presas na posição por alguns segundos graças a uma trava adquirida na história. Usar o mesmo comando Interagir. Em seguida, combinar os dois usos sem voltar fases.
- **Loot comum:** curativo em nichos definidos e antes de certos confrontos, não drop aleatório obrigatório. Recupera 1 marca, sem acúmulo. Itens de história são entregues em pontos fixos e não somem ao perder.
- **Achados opcionais:** bilhetes ilustrados e selos de rota, no máximo 1 ou 2 por fase. Contribuem com contexto e pequenas respostas do Herói, sem bônus obrigatório, moeda, loja, inventário por raridade ou XP.
- **Inimigos:** Vigia sinaliza uma investida curta; Operador anuncia a trajetória de um arremesso lento; Sentinela baixa o escudo depois de errar um avanço; Inspeção aérea desce após um aviso no chão e deixa janela de ataque. Reutilizar padrões de movimento com combinações diferentes, não só trocar a cor e dobrar a vida.
- **Chefes:** cada um tem um motivo visual e muda o terreno. Introduzir dois padrões legíveis, depois combiná-los; testar janela de punição com toque antes de ajustar vida. Não obrigar o chat durante uma luta.
- **O que puxa o jogador:** um vislumbre da próxima paisagem ao fim do trecho, um inimigo cuja resposta é aprendida logo e um detalhe de história que altera o que o próximo cenário significa. Sem tarefas diárias ou contadores para simular interesse.

## 5. Campanha e diferenças de plataforma
| Fase | O que a pessoa joga | Avanço de história / chefes |
|---|---|---|
| 1 · Estação baixa | Movimento, troca de nível, vigias e um enigma de sinais | O aparelho funciona; o Herói evita fechar a passagem de quem ficou para trás. Sem chefe grande. |
| 2 · Telhados | Corrida, pulo duplo, plataformas leves e primeiras ameaças por cima | Chefe Porteiro: a cobertura altera onde é seguro ficar. A ordem chega com horário impossível. |
| 3 · Canal | Água, rotas curtas e primeiro uso da barra em anéis | A supervisora mostra para onde a água realmente irá; salva-se uma rota de fuga. |
| 4 · Fundição | Fornos alternados e janelas para avançar; ritmo mais lento | A mesma instrução se repete em um registro anterior à sua emissão. |
| 5 · Mercado fechado | Persianas e travessias, inimigos combinados | Chefe Fiscal: portas forçam rotas de ataque. O Herói escolhe escoltar a saída, não perseguir quem fugiu. |
| 6 · Ponte | Vento sinalizado, contrapeso e travessia | Proteger a evacuação e aprender a usar a trava de contrapeso. |
| 7 · Torre | Subida com pausas seguras; combinar ferramentas; pista visual | O jogador vê que há duas ordens para o mesmo minuto e ajuda a identificar a correta. |
| 8 · Sala de transmissão | Chefe Controlador: sinais alternam o piso; abrir a rota de alívio | Crise resolvida. Android termina com créditos e mensagem opcional; no PC o Herói reconhece a própria letra. |
| 9 · A via que não consta | Trecho ferroviário lateral em altura | Seguir uma cópia física da ordem. QR experimental pode apontar um mirante, nunca a saída. |
| 10 · Reservatório vazio | Inverter a rota pelo interior sem encher a arena de combate | Descobrir a terceira saída em um mapa de manutenção. |
| 11 · Linha antiga | Domínio de plataformas, ritmo de chefe intermediário curto se o teste justificar | Confirmar por que o Herói futuro autorizou o fechamento. |
| 12 · Casa das chaves | Travessia final e confronto de controle da retransmissão | Isolar a ordem antiga e preservar a evacuação. O Herói toma a decisão final. |

**Android:** fases 1–8, 6–10 min cada, aproximadamente 50–80 min sem contar repetição. Final completo. Android não usa QR, navegador, câmera, notificação real nem cadastro.  
**PC:** até 12, com o mesmo núcleo de controles, mais sequências de travessia e salas próprias, sem alongar tudo artificialmente. Alvo provisório: cerca de 2h30–4h conforme desenvolvimento dos trechos extras. Só escalar após aprovação da Fase 1 nos dois alvos.

## 6. Conversa e quebra da quarta parede
O aparelho faz um ruído breve, o Herói vira o antebraço, o jogador vê uma mensagem no chat do próprio jogo. Nome ou apelido opcional (inclusive “pular”), guardado só no save. Uma resposta curta pode mudar uma reação posterior; não multiplica a campanha. Seleções durante caminhada; texto digitado só em área segura, com alternativa por botões quando fizer sentido. Se houver resposta de texto obrigatória, validar espaços, caixa e acentos de modo tolerante; oferecer pista contextual e alternativa após algumas tentativas; sem tempo.

No celular, o chat é recolhido e usa uma indicação visual de mensagem. No PC pode ficar fixado, mas começa discreto e não cobre o percurso. Pausa curta com som abaixando só para cenas dirigidas em área segura; opção de pular, reler e desligar pistas automáticas. Nunca pausa por supor que a pessoa “não está bem”. Um momento cômico opcional: jogador manda “Você é meu herói”, ele se atrapalha escrevendo e a mensagem “ANDA LOGO. VAMOS CONTINUAR.” aparece dentro do jogo, não como SMS.

**Experimento QR só no PC:** o jogador vê um QR opcional em uma placa. O celular que lê abre uma página estática mínima com um mapa e um ponto de interesse. Sem conta, dados enviados pelo jogo, pixels de rastreamento, cookies adicionados, permissão de câmera pelo jogo ou dado pessoal no link. Quem não tem celular pode ler uma cópia física dentro da fase ou ignorar o segredo. O QR é a forma de descobrir o endereço, **não é controle de acesso**: quem tiver o link pode abrir. Não publicar nada agora; testar só depois do recorte principal.

## 7. Direção de arte, áudio e produção
- **Visual:** pixel art em grade coerente; começar com tiles de 16×16 px lógicos e testar personagem de aproximadamente 28–32 px de altura. Não é especificação “32-bit” ou “72-bit”. Tiles reutilizáveis para pisos, blocos, pilares, molduras e variações; folhas de sprites para ações; peças únicas só nos pontos fortes.
- **Profundidade:** 3 planos de parallax, além do terreno que colide. Cidade muito distante (tons dessaturados, movimento lento), estruturas intermediárias (silhuetas), primeiro plano (peças grandes sem cobrir o caminho). Priorizar a leitura da colisão, do inimigo e das bordas no celular. Fundo não deve se confundir com plataforma.
- **Referências:** [The Messenger](https://www.instagram.com/reel/DhFyl04gEoS/) e [O Genoma Perdido](https://www.instagram.com/reel/DhGQnCas-O0/) são referências **de composição, profundidade e contraste**, não de personagem, enredo ou cenários para copiar. [Parallax2D](https://docs.godotengine.org/en/stable/tutorials/2d/2d_parallax.html) e [TileSets](https://docs.godotengine.org/en/stable/tutorials/2d/using_tilesets.html) são ferramentas, não direção de arte.
- **Som:** ruído distante da cidade por ambiente, efeitos de pouso e impacto com identidade própria, ataque sinalizado visualmente mesmo no mudo. Testar letra legível, movimento reduzido, controles reposicionáveis e pausa ao perder foco.
- **Tecnologia:** Godot 4 estável + GDScript, um projeto compartilhado com ajustes por exportação. Usar `CharacterBody2D`, `TileMapLayer`, `Parallax2D` e `InputMap`. Escolher resolução lógica de teste (384×216) sem esticar sprites; interface usa áreas seguras e escala independente. Medir variação de frame e legibilidade no S20 antes de promover parâmetros.
- **Por que não as outras:** [Phaser](https://phaser.io/oss/docs/phaser/getting-started/what-is-phaser) já encaixa na experiência do Emerson com TypeScript, principalmente se o jogo nascer para a web; aqui a vantagem do Godot está no editor de fases e nos alvos [Android](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html) e [Windows](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_windows.html). [GameMaker](https://gamemaker.io/en/help/articles/gamemaker-faq) é alternativa 2D válida, mas, se for vender, verificar a licença comercial. [Godot usa MIT](https://godotengine.org/license/); preservar os avisos de licença aplicáveis.
- **Codex:** pode escrever scripts, cenas e testes, integrar arte, rodar build quando o ambiente estiver configurado e documentar a evidência. Não prova que o controle ficou bom nem transforma assets temporários em arte final. Emoção, direção de arte e aprovação em Android real dependem de revisão humana. [Como a OpenAI descreve a execução de código, testes e builds pelo Codex](https://developers.openai.com/blog/run-long-horizon-tasks-with-codex).

**Ordem de execução sugerida, sem iniciar agora:** controle e câmera em blocos → Fase 1 completa e feia → revisão no PC e no S20 → passe de arte e áudio na Fase 1 → decidir se produz a Fase 2. Não criar as demais fases, o site QR, loja ou backend enquanto o primeiro recorte não passar.

