# Manhã na Estação baixa

**Relatório histórico.** O executável e os dois MP4 da pasta build passaram a apresentar [Sete Pontes](sete_pontes.md). As medidas e os quadros desta página pertencem à rodada anterior.

[Apoios no mesmo instante](../build/qa/manha_apoios.png) · [Comparação](../build/qa/manha_comparacao.png) · [Registro técnico original](../build/qa/manha_filme.log)

A revisão abrange o cais, o pátio de inspeção e a leitura da cabine. A apreciação da passada continua aberta. As personas abaixo são roteiros simulados. A verificação técnica e a inspeção de quadros não representam uma partida ou aprovação de Emerson.

## Jogar e rever

1. Abra **Testar desde o cais.cmd** e escolha 1 ou 2. Espere dois segundos. Ande com A ou D, segure Shift, solte e inverta. Compare o apoio com uma emenda do piso. No **Treinar Heroi.cmd**, F2 permite repetir com o outro retrato.
2. Use C, Select, clique ou toque na esquerda para rever o histórico. Rode a roda do mouse ou use as setas. H ou o botão de chuva no histórico reduz efeitos. M ou SOM alterna o áudio. A leitura pausa o jogo. A cabine aceita respostas sem digitação.
3. Pule com Espaço, colete o relógio, avance pela trava com E, atravesse o vão e recue em C1. Volte ao pátio, pegue a bobina, desvie com R/V ou as setas verticais. Use J e depois L, R3 ou a estrela. O Herói usa Q uma vez para equipar a corrente. A Heroína usa o bastão. A coleta carrega o especial e aguarda comando.
4. O filme abre com 3,7 s de comparação em quatro recortes de escala idêntica. Em seguida há o percurso de PC, a conversa e a apresentação de toque. A última parte usa o PCK de Windows com `--toque`. As imagens do APK em paisagem estão abaixo. O filme é uma montagem de entradas programadas, sem acelerar os gestos.

## Por que a passada dava trancos

Os desenhos anteriores de marcha deslocavam o apoio em blocos. A cada tick de 60 Hz a 100 unidades/s, o corpo avançava 1,667 unidade, equivalente a 5 px da arte a 1/3. Uma sola mantida no desenho se movia junto com o corpo e compensava no próximo quadro. O ciclo de 52 unidades e 12 exposições pedia 13 px de recuo por troca. A altura isolada não mede isso.

| Deslocamento máximo do centro da sola plana entre ticks | Herói | Heroína |
| --- | ---: | ---: |
| [PCK anterior, Herói](../build/qa/manha_antes.log) e [Heroína](../build/qa/manha_antes_ela.log) | 2,833 | 3,000 |
| [PCK atual, Herói](../build/qa/tomada_pc.log) e [Heroína](../build/qa/tomada_toque.log) | < 0,001 | < 0,001 |

Amostra em unidades do mundo, marcha à direita a 100, linha 175 da textura em apoio plano. A leitura exclui voos, ponta e troca de pé. Essa medida não avalia sozinha a naturalidade da virada ou do braço. Um [ensaio intermediário](../build/qa/manha_pista.log) ainda dava 1,667. Na prancha as colunas comparam os mesmos instantes a cada cinco ticks. A linha verde marca o chão.

- Mantive 60 Hz e as velocidades de 100 e 172. Em [pisada.gd](../tools/pisada.gd), reaproveitei as chaves ilustradas de tronco e braços, com nova distribuição de peso e retoques de panturrilha, dobra, tornozelo, sola e impulso. São 36 exposições em 60 unidades de caminhada e 30 em 86 de corrida por personagem. Os 132 PNGs completos em `assets/passos/poses/pisada` são editáveis. Os desenhos de cima ainda compartilham chaves. Verificar especialmente o balanço do skate e do bastão a 1×.
- A [ficha da dupla](skatistas/README.md) explica a reimportação. Cada célula mede 256 × 192 e mantém o pivô em (128, 176). [Herói](../game/heroi.gd), [poses](../game/rua.gd) e [corpo](../game/corpo_heroi.gd) separam a distância efetiva, os apoios e a apresentação. A partida sai debaixo do tronco. A frenagem usa 49 e 48. O repouso varia em quatro níveis, e o diálogo pede a leitura do pulso. O salto responde de imediato com compressão visual de dois ticks e pouso em etapas. Foram preservados 120 ms de tolerância, 140 ms de antecipação e a gravidade base de 950.
- [Achados](../game/achados.gd) sinalizam o item ocioso. O anel de coleta dura 0,48 s. A antecipação do especial converge na mão, o impacto nasce no ponto de contato e a recuperação segue o tempo do golpe. A gravidade dos efeitos vale 260. O som e o combate do pátio já existiam.

## Chuva, HUD e câmera

- O [shader do horizonte](../game/amanhecer.gdshader) ilumina nuvens e neblina. [Fundo](../game/fundo.gd) e [atmosfera](../game/atmosfera.gd) sobrepõem vento, folhas, chuva, brilho e respingos. Os limites antes dos recortes são 620 traços no PC, 360 no toque e 92 com efeitos reduzidos. A chuva evita a silhueta e os trechos cobertos. Não há ciclo de relâmpagos.
- O [painel](../game/interface.gd) e os [ícones próprios](../game/controles.gd) ficam no viewport raiz. [Janela](../game/janela.gd) reserva 92 das 384 unidades à esquerda no PC. No toque, a aba usa 24 e abre em 92 somente durante a pausa, recortando a imagem para manter o personagem à vista. O mundo continua com o mesmo zoom de 4/7.
- A câmera do percurso usa a metade da largura jogável dividida pelo zoom e mantém o maior avanço em X, com Y em 111. A 29 unidades da borda esquerda o corpo para e pode sair para a direita. Início, nova tentativa e retorno explícito para fora do quadro podem repor a câmera. O treino e a luta com o Porteiro mantêm seus enquadramentos próprios. O [controle da cena](../scenes/inicio.gd) coordena esses eventos.

## Testes e pontos em aberto

| Roteiro | Reprovação e reteste |
| --- | --- |
| Bia, novata | O histórico aparecia sob as opções. A [cabine](../build/qa/manha_cabine.png) agora separa a pergunta. Clique e teclado avançaram até 1987 e o pedido de ajuda. |
| Ivo, veterano | Corrigi o pé que saltava no apoio e uma regressão na reposição da placa. A câmera permaneceu em x = 792,067 enquanto o personagem voltou de x = 808,067 a 775,003. Passaram a saída da borda, o salto, o reinício, o desvio e o retorno à plataforma. Reprovar volume que muda sem flexão, desequilíbrio, perna esticada, mão solta ou apoio que escorrega. |
| Lia, toque | Rebaixei os alvos que disputavam o piso. Três eventos simultâneos de direção, salto e ataque chegaram à HUD. Soltar dois preservou a direção. Reprovar se um alvo ocultar um aviso ou interromper o outro dedo. |

- **Sem janela.** `powershell -NoProfile -File .\tools\godot.ps1 testar` concluiu [300 verificações](../build/qa/manha_suite.log). O modo `exportar` também passou e gerou [Windows e Android ARM64](../build/qa/manha_final.log). Os testes de travessia usam salto e corrente. O executável precisa do PCK ao lado. O ZIP antigo ficou intacto.
- **Windows.** Os [dois atalhos](../build/qa/manha_atalhos.log) abriram e responderam. O Godot 4.8.stable.official.6b1d9928d, OpenGL 3.3 Compatibility, carregou o PCK com os roteiros do [Herói](../build/qa/manha_realtime_ele.log) e da [Heroína](../build/qa/manha_realtime_ela.log) sem relógio fixo. Os [testes de janela](../build/qa/manha_win_final.log) cobriram [4:3](../build/qa/manha_tela_1024.png), [16:9](../build/qa/manha_tela_1280.png), [20:9](../build/qa/manha_tela_1440.png) e [área segura simulada](../build/qa/manha_segura.png). Teclado, controle, mouse e múltiplos dedos foram testados por ações ou eventos sintéticos. Sem controle físico.
- **Android.** AVD API 36 descartável, GPU do host e [OpenGL ES 3.1 Compatibility](../build/qa/manha_avd.log). O sistema exibiu [aviso de demora](../build/qa/manha_avd_aviso.png). Após aguardar, toques ADB permitiram [selecionar a Heroína](../build/qa/manha_avd_cais.png), [abrir o histórico](../build/qa/manha_avd_depois.png) e [voltar ao cais](../build/qa/manha_avd_retomada.png). Houve atraso. Não se validaram FPS, latência ou multitoque em hardware.
- **Vídeo.** Captura de simulação com Movie Maker a 60 Hz. A gravação levou mais tempo que a reprodução. [Validação por decodificação integral](../build/qa/manha_filme.log) em H.264 yuv420p, AAC 48 kHz e faststart. Principal de 37,18 s, 1152 × 648, 60 fps e 30.783.667 bytes. Anexo de 37,20 s, 960 × 540, 30 fps e 4.083.965 bytes. O PCK usado tem SHA-256 `D8EA4F9D1100731C1FB940DC483F1C366BA5FF0C2C02645E699B246711B67229`.

## Decisões de implementação

O projeto já usava [AnimatedSprite2D e SpriteFrames](https://docs.godotengine.org/en/stable/tutorials/2d/2d_sprite_animation.html) e o Sprite Sheet Builder Importer 1.0.0 [MIT](../addons/sprite_sheet_builder_importer/LICENSE). Mantive a importação em grade. O ritmo vem do deslocamento e das janelas de contato da simulação, sem outra linha do tempo em [AnimationPlayer](https://docs.godotengine.org/en/stable/tutorials/animation/introduction.html). A separação nova usa [SubViewport](https://docs.godotengine.org/en/stable/classes/class_subviewport.html) e o centro efetivo de [Camera2D](https://docs.godotengine.org/en/stable/classes/class_camera2d.html).

Revisei [partículas 2D](https://docs.godotengine.org/en/stable/tutorials/2d/particle_systems_2d.html) e [iluminação 2D](https://docs.godotengine.org/en/stable/tutorials/2d/2d_lights_and_shadows.html). O código de desenho atual permite excluir o corpo, reduzir o orçamento e alinhar respingos às bordas. Não adicionei GPUParticles2D, CPUParticles2D, luzes dinâmicas ou plugins. [Dotemu](https://www.dotemu.com/games/streets-of-rage-4/) e [Lizardcube](https://www.lizardcube.com/presskit/StreetsofRage4/) orientaram a hierarquia de vida, recurso e ação. Arte e sons permanecem locais.
