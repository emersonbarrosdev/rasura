# Passada no cais · Sete Pontes

[Vídeo de jogo a 60 fps](../build/Rasura.mp4) · [24 imagens consecutivas](../build/qa/flamingo_passos.png) · [Freada e virada](../build/qa/personas_virada.png) · [HUD](../build/qa/hud_fala.png) · [Chefe](../build/qa/hud_chefe.png) · [Pausa](../build/qa/hud_pausa.png) · [Toque](../build/qa/hud_toque.png)

## Leitura do movimento

Na gravação recebida em 20/12/2026, entre 24 e 27 segundos, observe a inclinação do personagem antes do salto e a rapidez da passagem para o ataque. [Amostras da referência](../build/qa/apoio_ref.png). O personagem ocupa aproximadamente um oitavo da altura jogável. A estimativa varia com a pose, a ocultação pelo efeito de ataque e o corte da imagem. O [índice de 47 Reels](../build/qa/indice_reels.txt) registra a revisão por amostragem dos vídeos anteriores.

Na [gravação das 16h25](../build/qa/galeria_1625.png), entre 13,8 e 15 segundos, o tronco quase para enquanto as pernas se afastam. O Herói também escurecia a parede ao passar na frente dela. O [teste de luz](../tests/luzes_87.gd) isola esse segundo defeito. Com o ator oculto, câmera e relógio fixos, mudar a posição do personagem alterou [7.448 pixels antes](../build/qa/luzes_antes_87.log) e [zero depois](../build/qa/luzes_87.log). A sombra de contato sob o tênis foi mantida.

A marcha agora distribui o peso entre os quadris, mantém o tronco à frente e alterna o braço livre com a passada. O pé de trás sai pela ponta e passa baixo pelo tornozelo de apoio. O ciclo tem 12 poses por pé, percorre 67,2 unidades em 24 passos de física a 60 Hz e atinge 168 unidades/s. A corrida percorre 80 unidades em 20 passos a 240 unidades/s. A [mesma configuração](../game/ritmo_heroi.gd) define o deslocamento no jogo e a distância entre os apoios na arte.

O [exemplo de controle em GDScript](https://github.com/CodingQuests/godot-platformer-controller/blob/main/scripts/player.gd) mostra aceleração e freada separadas e uma janela de salto. No cais o Herói avança no primeiro passo e chega à velocidade de marcha no segundo. O golpe aéreo permite corrigir o rumo. A queda acelera 1,64 vez mais que a subida.

- O [exemplo oficial de plataforma em GDScript](https://github.com/godotengine/godot-demo-projects/blob/master/2d/platformer/player/player.gd) orienta a separação entre física, estado e animação. Veja também o [ciclo de marcha de Saultoons](https://www.youtube.com/watch?v=7T6yOk5n-zk) sobre contato, descida, passagem e subida.
- Em Rasura, o [AnimationPlayer](../game/atuacao_87.gd) avança de acordo com a distância percorrida no chão. A trilha lê a chave mais próxima, com a amostra dentro do intervalo de cada pose. Isso conserva a primeira pose na volta do ciclo. O [AnimatedSprite2D](https://docs.godotengine.org/en/stable/classes/class_animatedsprite2d.html) exibe uma única pose por vez. O reflexo sob a sola fica em uma faixa curta e de baixa opacidade.
- No pouso, o próximo ataque ou esquiva pode interromper a recuperação depois da janela ativa do golpe aéreo. Uma corrente já presa preserva o vínculo. [Regras de combate](../game/gesto_87.gd) e [teste de pouso](../tests/gestos_87.gd).

## Skate na mão

A [referência de transporte](https://skatezoned.com/blog/how-to-hold-a-skateboard-for-every-situation) orienta a pegada no centro, com lixa para o corpo e rodas para fora. O [desenho do skate](../game/shape_87.gd) usa uma grade própria, com friso de madeira, eixos, rodas e o raio. A luva cobre parte da borda. Ao agachar ou tocar o piso, a mão sustenta a prancha por baixo.

O atlas de 104 poses agrupa 24 poses de caminhada, 20 de corrida e oito de freada em cada perfil, com a mão livre ou carregando a prancha. A luva próxima descreve um arco menor ao carregar o skate. O braço oposto acompanha o passo. O [teste do transporte](../tests/ponte_87.gd) verifica as 44 posições de marcha e corrida e compõe [a sequência vista na tela](../build/qa/ponte_pegada.png). Confira em separado as poses de repouso, leitura da página, salto e aterrissagem. Montagem, golpes e especiais continuam usando o skate desenhado nas poses dessas ações.

## Tamanho e reutilização

A imagem é 2D. A célula tem 256 × 192 pixels com transparência, pivô em (128, 176) e corpo com 144 a 146 pixels de altura na caminhada. A escala é 0,30. Na janela de 1152 × 648, a altura esperada em marcha é de 99 a 101 pixels no cais da Fase 1. O [teste da câmera](../tests/dynamic_camera.gd) mede a região opaca nas 24 poses de marcha. No percurso clássico, são 80 a 81 pixels no cais, 71 a 72 no Bigorna e 75 a 76 no Quebra-Mar. Esses números usam o zoom estabilizado e uma janela 16:9. A área lógica da interface é de 384 × 216.

| Recurso | Método | Ao criar novas fases |
| --- | --- | --- |
| Herói, inimigos e chefe | Sprites completos agrupados por ação, referências de atlas compartilhadas. | Reutilizar animações e pontos de contato. Reservar novos desenhos para silhuetas ou gestos próprios. |
| Piso, vigas e encaixes | Regiões repetíveis do atlas de ferro em [Sete Pontes](../game/sete_pontes.gd). | Compartilhar módulos e separar colisões do desenho. |
| Fachadas | Imagens de fundo independentes com [luz](../game/luzes_87.gdshader) e água animadas por código. | Reusar materiais e trocar as fachadas que identificam o lugar. Conservar os PNGs originais. |
| Ícones | [Matrizes de 14 × 14](../game/simbolos_87.gd) com legenda comum e cache. | A [grade do Reel](https://www.instagram.com/reel/Dg8epFpB1ap/) é adequada para ícones e motivos de ladrilho. Verificar silhueta e contraste a 1×. |

A HUD do Herói usa 53 × 14 unidades lógicas, a do chefe 74 × 14. Carvão e vinho formam a base. A saúde usa cereja, a carga usa âmbar e o texto usa marfim. A carta abre pequena na coleta e pode ser consultada em tamanho maior pelo álbum. Os botões de toque mantêm áreas maiores que os ícones.

A importação dos fundos usa qualidade 0,95. A [documentação de importação do Godot](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_images.html) distingue o tamanho do arquivo da memória de textura. Os personagens e ícones mantêm contornos sem compressão com perdas. O pacote de dados do Windows ocupa 54,4 MB em disco. Para decidir sobre a memória em Android, medir o pico em um aparelho físico.

## Fagulhas e reutilização

No [Reel enviado](https://www.instagram.com/reel/Dgz8QH2xiJ4/), por volta de 2,4 a 4,9 s, o mesmo corpo ganha uma identidade diferente pelo efeito. Os [Fagulhas](../game/fagulha.gd) compartilham a animação do peixe. As [iscas](../game/iscas_87.gd) usam um único atlas de três motivos de 8 × 8 pixels gerado em memória. A galeria usa uma gota verde, o bote um raio rosa e o disparo uma brasa laranja. Os sinais de ataque persistem com H. As partículas decorativas não causam dano.

## Personas de produção

[Os três perfis simulados](../tests/personas_87.gd) entram em Sete Pontes com o herói jogável. [Resultados do pacote](../build/qa/personas_pck.log). Os antigos testes da dupla ficam restritos ao laboratório.

- Bia inicia, solta a direção e repete quatro toques curtos. Deve haver avanço já no primeiro passo. O avanço residual medido na freada foi 0,05 unidade.
- Lia combina direção, salto e ataque pelo toque. Avançou 24 unidades em seis passos de física no ataque aéreo. Soltar os dedos em outra ordem e pausar deve liberar os comandos.
- Ivo alterna os dois sentidos e as duas velocidades. Foram 180 transições contínuas e 88 poses distintas. Confira separadamente a virada e a parada na gravação em velocidade normal.

## Conferência em tempo real

No Windows o [teste de cadência](../tests/ritmo_87.gd) lê a pose em cada sinal `frame_post_draw` e compara com o avanço do relógio da física. Rode sem gravação e sem frequência forçada. Compare os [resultados no monitor de 60 Hz](sete_pontes.md#enquadramento-e-controle). Os três casos abaixo cobrem sincronização normal, janela com limite de quadros e tela cheia.

```powershell
godot --path . --script res://tests/ritmo_87.gd -- --ensaio --demo
godot --path . --max-fps 60 --disable-vsync --script res://tests/ritmo_87.gd -- --ensaio --demo
godot --path . --fullscreen --max-fps 60 --disable-vsync --script res://tests/ritmo_87.gd -- --ensaio --demo
```

## Como reproduzir a marcha

Execute na raiz com o Godot 4.8. A [ferramenta de desenho](../tools/pisada_87.gd) produz o atlas e as coordenadas da luva antes da exportação. O jogo carrega esses recursos prontos.

```powershell
godot --headless --path . --script res://tools/pisada_87.gd
godot --headless --path . --import
godot --headless --path . --script res://tools/marcha_87.gd
godot --path . --script res://tests/passada_87.gd -- --ensaio --demo --foto
godot --headless --path . --fixed-fps 60 --script res://tests/linha.gd -- --ensaio --demo
godot --headless --path . --fixed-fps 60 --script res://tests/gestos_87.gd -- --ensaio --demo
godot --path . --fixed-fps 60 --script res://tests/personas_87.gd -- --ensaio --demo --foto
godot --path . --script res://tests/luzes_87.gd -- --ensaio
```

Verifique a volta da última para a primeira pose e os dois sentidos. Na [medição do atlas](../build/qa/passada_87.log), o boné variou 2 pixels no ciclo inteiro e até 1 entre vizinhos. A ponta livre subiu até 9 pixels nas 16 amostras de pés separados. A sola de apoio tocou o chão nos 24 desenhos. O [teste das texturas exportadas](../build/qa/passada_pck.log) distingue cada pose pelos pixels da célula para identificar duplicatas. No [teste de percurso](../build/qa/flamingo_pck.log), compare a posição do boné e a deriva da sola apenas durante o apoio plano. Reveja também o deslocamento em tempo real. Essas medições não detectam o tempo de resposta de um monitor ou a persistência da imagem na tela física.
