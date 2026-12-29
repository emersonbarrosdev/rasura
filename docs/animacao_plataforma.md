# Aulas abertas de Godot e aplicação em Rasura

Os links levam às aulas no YouTube. Os capítulos indicados vêm das descrições públicas. São uma trilha de estudo para revisar a animação de Sete Pontes.

| Ordem | Aula ou série | O que experimentar no jogo |
| --- | --- | --- |
| 1 | [Começando na Godot 4, Desenvolvendo Jogos](https://www.youtube.com/watch?v=VHDbUqXcSpU) | Curso em português que reúne 19 aulas. Comece aqui para entender cenas, nós e GDScript. |
| 2 | [Plataforma 2D, INOVAGames UFJF](https://www.youtube.com/watch?v=P5vftpeAsI4&t=47s) | Em português. Animações aos 0min47, [movimento aos 6min07](https://www.youtube.com/watch?v=P5vftpeAsI4&t=367s), [script de animação aos 10min08](https://www.youtube.com/watch?v=P5vftpeAsI4&t=608s) e inversão aos 13min21. Teste parar, inverter e acelerar no cais. |
| 3 | [RPG de plataforma, aula 7, Go Walder Go](https://www.youtube.com/watch?v=7KnXvpd8uuo) | Em português. Chamar animações com AnimationPlayer. Útil para sequenciar uma grade, um letreiro ou uma entrada de chefe. |
| 4 | [Movimento e animação para plataforma 2D, Indierama](https://www.youtube.com/watch?v=zO0NC8Gdv0s&t=1173s) | Pulo e gravidade a partir de 19min33. [Animações aos 24min11](https://www.youtube.com/watch?v=zO0NC8Gdv0s&t=1451s). Compare a duração do contato na subida, no ápice e na queda. |
| 5 | [Partículas de movimento, Clecio Espindola](https://www.youtube.com/watch?v=rqkNGciE13o) | Ativar partículas em movimento sobre chão firme. Em Rasura, cada contato alterna o pé que emite o respingo. |
| 6 | [Efeitos no salto e pouso, Godot 4](https://www.youtube.com/watch?v=TpCec4P9M_M) | Separar um efeito curto de impulso do efeito do impacto na volta. Veja em velocidade normal e repita com H. |

## Exercícios de revisão

1. Veja a [animação de sprites da documentação da Godot](https://docs.godotengine.org/en/stable/tutorials/2d/2d_sprite_animation.html). O projeto usa AnimatedSprite2D. Em marcha, escolha o quadro pela distância percorrida. Quando o jogador soltar o direcional, avalie a volta ao repouso e o peso da prancha.
2. No [Reel da arena](https://www.instagram.com/reel/DhJhUyTA7Ux/), confira a passagem aos 23–26 s, a delimitação da sala e a apresentação do chefe. Em Sete Pontes, observe se as grades e a barra deixam claro que o encontro começou. O carro permanece estacionado, e a luz das vitrines e da rua molhada vem do estudo da [referência de neon](https://www.instagram.com/reel/DhH5F5EBJHT/).
3. O [Reel de impacto](https://www.instagram.com/reel/DejijtPzhYJ/) decompõe as respostas ao golpe. Pause nos quadros de contato da manopla e da prancha. Confira a reação do corpo, o recuo, as faíscas e a marca do dano na barra. Depois desligue as faíscas. O golpe ainda deve ser legível.
4. O [PixelFX](https://github.com/patch-gg/pixelfx) traz um [catálogo de exemplos](https://patch-gg.github.io/pixelfx/) em JavaScript. Use as seções de água e impacto para estudar preparação e dissipação. Em Rasura a implementação é local em GDScript. O [guia do CursoGame](https://app.cursogame.dev/tools/materiais/material-efeitos-pixel-art) requer uma conta para baixar o PDF. A consulta ficou na página pública.

[Percurso, fases e evidências](sete_pontes.md)
