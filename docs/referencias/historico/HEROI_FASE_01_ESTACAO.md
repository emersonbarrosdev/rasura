# Herói | Fase 01: Estação baixa
**Ficha jogável v0.1 · Alvos: Android horizontal e PC · Fase candidata a protótipo**  
Este documento usa a `HEROI_BIBLIA_DO_JOGO.md` como regra geral. A campanha inteira não faz parte desta entrega.

## O que esta fase precisa provar
Em 7–9 minutos na primeira tentativa, a pessoa corre, executa um pulo duplo, vence um encontro curto e ajuda o Herói a abrir uma saída pelo chat. A estação precisa ter profundidade mesmo antes de receber arte final. O final deve despertar curiosidade sem depender de uma cutscene longa. Sem chefe grande, sem QR e sem internet neste recorte. PC e Android jogam o mesmo percurso nesta fase.

## Mapa e sequência
**Cais de carga → passarela → sala de inspeção → desvio de serviço (opcional) → cabine de sinais → plataforma de saída.** O eixo principal vai da esquerda à direita. O desvio tem poucas plataformas, um bilhete e volta na mesma sala. Sem retorno obrigatório a salas antigas.

| Beat | Estimativa | Brincadeira e direção |
|---|---:|---|
| 1 · Cais | 0:00–1:00 | Começar jogando. Passar por uma reentrância que ensina pulo sem queda. Uma passarela longa permite sentir andar e correr. A encarregada pede ao Herói que não feche o portão baixo: “Ainda falta gente.” Ela atravessa depois, por conta própria. |
| 2 · Passarela | 1:00–2:30 | Um degrau alto pede dois saltos. O chão sob a primeira tentativa ainda é seguro. Depois, uma falha estreita sobre água introduz pulo com risco. Nenhum inimigo na primeira sequência de pulo duplo. Checkpoint C1 antes da área de combate. |
| 3 · Inspeção | 2:30–4:30 | Primeiro Vigia sozinho em piso reto: bate o pé, avança curto, fica exposto. Mostrar que se pode atacar antes, esquivar ou sair pulando. Em seguida, um Operador dispara de uma plataforma baixa com aviso visual. Só então combinar dois inimigos, sem empilhar ataques na saída. O pequeno desvio opcional contém um bilhete, sem alterar a luta. |
| 4 · Sinais | 4:30–6:30 | C2 antes da cabine. Sem inimigos aqui. Um cabo oscila, a música baixa e o Herói percebe que o visor do pulso está recebendo texto. Prompt curto para responder ou pular. O jogador ajuda a identificar três marcas no painel; isso abre a saída superior. |
| 5 · Saída | 6:30–8:30 | Duas travessias que combinam corrida e pulo duplo com piso seguro no retorno. Um vigia perto do elevador é opcional: dá para passar por cima. O Herói puxa a saída superior, volta o olhar para a encarregada e deixa espaço para ela passar. Ao fundo surgem os telhados. Uma mensagem com horário impossível encerra a fase. |

A duração é uma hipótese; não adicionar salas só para atingir o cronômetro. As duas plataformas iniciais devem caber numa mesma tela lógica para leitura imediata.

## Enigma da cabine, estado e falas
A ordem vem de **um fio físico desenhado no painel**, do contato numerado 1 ao 3. Marcas originais: meia-lua vazada, cruz com base larga e duas linhas empilhadas. Identificar por forma, contorno e rótulo acessível, nunca só por cor. A terceira marca fica visível no reflexo de uma poça ao lado da parede. O jogador pode andar livremente enquanto os símbolos são observados; um modal de seleção abre em local seguro.

1. **Primeiro contato:** Herói: “Tem alguém aí ou essa coisa tá escrevendo sozinha?” Respostas por botões: “Tô aqui”, “Depende de quem pergunta” e “Pular”. Apelido é opcional, no mesmo momento, nunca no boot; Ctrl/voltar cancela a edição e o fluxo segue.
2. **Pedido:** “Daqui eu só leio dois. O que você tá vendo?” A seleção de três marcas ocorre por ícones na ordem. No PC também por teclas 1–3 quando o painel tem foco, sem digitação livre obrigatória.
3. **Erro 1:** destacar a ordem no próprio fio: “Segue o fio começando pelo número um.” **Erro 2:** “O último tá embaixo. Olha a água.” **Erro 3 ou assistência:** realçar onde olhar; oferecer botão “Mostrar pista no painel”. Não fechar a cena, não tirar vida e não repetir o tutorial a cada erro.
4. **Acerto:** “De cima é fácil, né? ... Valeu.” Portão superior abre e deve permanecer aberto se reentrar depois de salvar. A animação não precisa bloquear o jogador.
5. **Gancho:** papel na cabine marca 06:20; a mensagem visível mas não interativa foi registrada às 06:42. O relógio atual estará claramente em 06:20. “Essa mensagem veio de daqui a vinte e dois minutos.” Encerrar com o caminho perceptível, não com tela de texto.

**Se não houver conversa:** “Pular” dispensa apresentação e apelido, não a ação de identificar as marcas. A ajuda já é suficiente sem falar nome nenhum. Um marcador discreto só aparece após a tentativa; não transformar a sala em tutorial cheio de setas.

## Física e combate: valores candidatos
Configurar valores num recurso de ajuste, sem espalhar constantes. Física a 60 Hz. Em tela lógica 384×216: caminhada ~95 px/s, corrida ~150 px/s, aceleração até cruzeiro em ~0,14 s; velocidade inicial do salto ~−290 px/s, gravidade ~950 px/s², segundo impulso ~−245 px/s. Ajustar após medir o alcance real, não desenhar abismos no limite da conta. Um toque curto reduz a altura sem afetar o pouso. Janela pós-borda de 100 ms, buffer de 120 ms, correção de canto de 2 px. Medir atraso na resposta do toque e teclado. Primeiro salto obrigatório deve funcionar sem correr.

| Encontro | Comportamento inicial | Como registrar aprovação |
|---|---|---|
| Vigia | 2 golpes de vida; aviso de ~0,45 s e recuperação de ~0,55 s | Dá para reconhecer o ataque sem áudio e escapar tanto no toque quanto no teclado. |
| Operador | 2 golpes; aviso visível seguido de projétil lento e baixo | O primeiro tiro nunca nasce colado à entrada nem acerta fora do campo legível. |
| Herói | 4 marcas; recuperação breve depois do golpe e proteção pós-dano | Não perde duas marcas pelo mesmo golpe; pode atacar no ar e pousar sem travar controle. |

Personagem piloto com estados básicos: parado, andando/correndo, subindo, segundo impulso, caindo, aterrissando, atacando, esquivando, recebendo dano, digitando. A animação não decide colisão através do retângulo da textura. Hitbox, hurtbox e indicadores devem ser separados e verificáveis no protótipo.

## Luz, cenário e som
- **Fundo distante (0,2×):** nascentes de luz em telhados e uma ponte atravessando o horizonte. Não tem detalhe de contraste alto atrás de inimigos.
- **Plano intermédio (0,5×):** arcos, cabo pendente, guindaste e janelas repetidas com variação.
- **Terreno jogável (1,0×) e acentos próximos (~1,15×):** piso de tijolo claro nas bordas; grade ou tubulação em primeiro plano só nas margens, sem ocultar salto ou aviso. Uma peça exclusiva: roda de válvula que aparece refletida embaixo da passarela.
- **Assets mínimos:** 1 tileset (pisos, beiradas, pilares, fundos, cantos e 3 variações), 1 folha do Herói, 2 folhas simples para inimigos, 1 folha de efeitos, 3 planos de fundo, ícones de vida/sinais e aparelho. Caixas coloridas aceitas até aprovar o controle; depois produzir apenas o acabamento desta fase. Não usar imagem única gigante.
- **Áudio:** metal oco no cais, água sob a passarela, ambiente abafado na cabine. Ao chegar a primeira mensagem, abaixar a música por instantes e retornar no fechamento; pistas visuais continuam legíveis no mudo.

## Salvamento, retomada e aceite
- C1 antes da luta; C2 fora da cabine, em chão seguro. Salvar progresso e opções localmente por escrita atômica com versão, sem gravar a cada quadro. Morrer reinicia inimigos do encontro, preserva escolhas de diálogo confirmadas e não duplica o bilhete. A abertura da saída é persistida após o acerto confirmado.
- No Android, alternar app, apagar tela ou perder foco pausa o jogo. Teclas/toques mantidos são limpos; ao retornar, não atacar ou andar sozinho. Fechar o processo e reabrir restaura último checkpoint válido. Pausa e input desconectado no PC seguem o mesmo princípio.
- Testar: pulo ligeiramente depois da borda; pulo ligeiramente antes do pouso; borda bem fora da janela; um único pulo duplo; teto e quina; pulo de altura variável; controle simultâneo de movimento e ataque no Android; plataforma móvel; reinício de dano/queda; duas formas de acertar o enigma; erro e assistência; retorno após morte e encerramento; ausência total de rede e sem cadastro.
- Registrar APK de teste e build Windows, versão e modo de teste. No S20 e no PC, medir estabilidade em trecho de parallax e em combate com dois inimigos. Alvo 60 FPS como ponto de partida, sem alegar validação física sem medição. Sem regressão de leitura em proporção de tela diferente; sinais não podem depender de cor ou som.
- Fazer uma rodada curta com pessoas que não leram a bíblia: medir onde pararam, se entenderam a pista sem explicação e se quiseram saber da próxima mensagem. Se o chat atrapalhar, cortar ou reescrever. Se o pulo falhar sob toque, corrigir antes de produzir arte definitiva.

## Primeiro pedido ao Codex
“Leia esta ficha e a bíblia. Proponha tarefas pequenas para construir **só a Fase 01** em Godot/GDScript, com builds de teste para Android e Windows. Primeiro entregue o controle e a câmera numa fase em blocos. Não crie outras fases, site de QR, backend, login, compras ou arte final sem aprovação. Pare depois de relatar o que rodou, o que foi medido e o que falta verificar em aparelho real.”

