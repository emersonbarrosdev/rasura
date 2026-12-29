# Rasura · Bíblia do jogo

**Revisão 0.2 · Recorte de aprovação no cais de Sete Pontes**

A primeira entrega é uma tela de plataforma e combate. A [ficha da Fase 01](HEROI_FASE_01_ESTACAO.md) descreve o que já dá para jogar e o que precisa de aprovação no PC e no Android.

## Os dois irmãos e a página rasgada

Em 2119, **Rasura** lia um livro para a irmã, Titi. Os dois quiseram virar a página ao mesmo tempo. A folha rasgou bem no meio do desenho de um trem.

Quando Rasura abriu os olhos, estava chovendo. Na mão dele, metade do trem. No pulso, um aparelho de 2119. Na fachada da estação, **Sete Pontes · Cais · 1987**. Ele precisa descobrir como voltar para casa e o que aconteceu com a irmã. A outra metade da página fica como pista para a história.

A partida começa com o jogador no controle. A placa, a chuva e a criatura de tinta contam onde ele caiu. A leitura do livro e o destino de Titi ficam fora deste ensaio.

## Identidade do protagonista

Rasura é o nome do jogo e do único personagem jogável. É um skatista de cabelo branco bagunçado sob um boné vermelho virado para trás. Jaqueta turquesa, camiseta amarela, bermuda escura e tênis vermelhos com sola clara mantêm a silhueta legível nas áreas escuras.

- O skate é preto. A face inferior leva um emblema próprio, visível quando a prancha vira numa manobra ou no arremesso.
- O dispositivo de pulso fica no braço direito. O desenho respeita o lado do corpo e a oclusão pela roupa ao virar.
- Ombros, quadril e braços acompanham a troca de apoio. A corrida muda inclinação e cadência. O pouso absorve o peso nos pés. Após 20 segundos em repouso, Rasura improvisa uma manobra que o jogador pode interromper.
- A ameaça vem da tinta do livro. O Borrador é uma mancha viva. Sem robôs ou inimigos humanos neste recorte.

A cor do skate, o emblema e a leitura do dispositivo são critérios de revisão dos sprites, inclusive no espelhamento. O desenho final depende de inspeção nas duas orientações.

## O que a primeira tela precisa provar

O jogador deve conseguir sair do repouso, frear, virar, saltar e entender por que acertou ou levou um golpe. A marquise da esquerda permite repetir saltos de borda. O centro da tela deixa espaço para atacar, recuar ou atravessar a criatura com dash.

Há **um único Borrador**. A postura e a marca no chão anunciam o ataque. Ao cair, ele se desfaz em tinta e retorna no ponto inicial após um intervalo configurável. Rasura pode tentar de novo imediatamente depois de uma derrota. O corredor completo fica reservado até a aprovação desse ciclo.

**Não há loja de fichas, moedas, grind, cartas, compras ou melhorias permanentes no protótipo.** O retorno do Borrador repõe especial, estamina e durabilidade das ferramentas. O jogador testa a próxima tentativa com o mesmo conjunto de ações. A preferência de som é local e independente do progresso.

## Leitura da tela e som

| Elemento | Regra |
| --- | --- |
| Vida | Quatro marcas no alto à esquerda. Um ataque completo do Borrador remove uma marca. |
| Pulso e chat | Um balão discreto com traço de pulso. A troca de ferramenta mostra o ícone por um instante e devolve o espaço ao pulso. Nenhuma mensagem automática ou janela de conversa durante o ensaio. |
| Fôlego | Só aparece com Rasura submerso. Some ao voltar à superfície, mesmo durante a recarga de oxigênio. A água ao fundo do cais é decorativa. |
| Configuração | Engrenagem no alto à direita. Pausa a luta e mantém a trilha audível para ajustar o volume geral ou silenciar. |
| Toque | Direcional e ações móveis aparecem no Android horizontal. A versão de PC usa teclado e mouse. |

É possível reconhecer a preparação do ataque, o contato, o recuo e a derrota com o som desligado. Manter o pulso discreto durante a ação e reservar a conversa para momentos seguros da campanha.

## Regras de arte e implementação

- Tela lógica de **384 × 216**. O cais mantém as fachadas iluminadas e a baía escura, com a chuva atrás das silhuetas. A tinta se dissipa após cada derrota.
- **`TileMapLayer` com tiles de 16 × 16 px é exclusivo do cenário.** Serve para pisos, beiradas e módulos de arquitetura. Um fundo ilustrado ou um bloco de colisão simples pode existir sem tiles.
- **Rasura usa `AnimatedSprite2D` e `SpriteFrames`** com filtro Nearest, poses de corpo inteiro e pivô nos pés. O [mesmo personagem do treino](../../scenes/combat/player_sheets.tscn) entra na arena. O `AnimationPlayer` deforma apenas o visual.
- `CharacterBody2D` e `move_and_slide()` respondem pelo deslocamento. A cápsula física conserva escala unitária. Áreas de ataque e recepção de dano ficam separadas da colisão do piso.
- Aprovar a leitura em movimento, com e sem som, antes de aumentar o percurso ou o número de criaturas.

A [proposta 0.1](historico/HEROI_BIBLIA_DO_JOGO.md) preserva as ideias anteriores para consulta histórica.
