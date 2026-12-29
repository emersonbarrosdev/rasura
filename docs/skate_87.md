# O skate em Sete Pontes

No cais, pressione F ou L3 com o skate equipado. No toque, use a prancha com rodas. Segure a direção para tomar impulso, deixe a prancha embalar e pule com Espaço. Soltar a direção desacelera no piso. Segure S ou o sentido contrário para frear mais curto. J usa o skate para o ataque e desmonta.

[Vídeo da travessia](../build/Rasura.mp4) · [Sequência de remada](../build/qa/prancha_sequencia.png) · [Salto e pouso](../build/qa/prancha_pouso.png) · [Detalhe das rodas](../build/qa/giro_rodas.png) · [Atlas](../assets/passos/87_prancha.png)

## O que observar

| Momento | Corpo, prancha e som |
| --- | --- |
| Saída | O peso vai para o pé dianteiro. O traseiro sobe, apoia no chão, empurra para trás e volta à lixa. Cada apoio produz um único som. |
| Velocidade | Com o direcional inteiro, a primeira remada leva a aproximadamente 204 unidades/s. A segunda chega a cerca de 298. O teto de 328 vem da marcha de 168 e do bônus de 160. Os dois pés voltam à prancha e o tronco baixa. Só há nova remada quando o embalo cai abaixo de 89% da velocidade pedida. |
| Rodas | A distância no chão, descontando o suporte móvel, dividida pelo raio de 1,95 dá o avanço em radianos. A porca fica no centro e a marca clara roda. No ar, a rotação perde velocidade aos poucos e o ruído de contato cessa. |
| Vão | O tail bate no chão. A frente sobe, os joelhos dobram e a prancha nivela perto do ápice. Soltar a direção no ar preserva o alcance. Cair de um degrau conserva a postura de embalo até a descida. |
| Pouso | Os joelhos absorvem o impacto proporcionalmente à velocidade de queda. Os eixos produzem duas batidas próximas e a água salta perto das rodas no piso molhado. |
| Corrimão | Ao passar dos 90 no [trilho da ponte](../build/qa/kit_trilho.png), o Herói baixa o tronco e solta faíscas. Solte a direção para deslizar. Pule para sair. |
| Freio | O peso recua antes de inverter o sentido. Ao parar, som e giro param juntos. |

## Produção e manutenção

Os 32 desenhos de corpo inteiro ficam em [flamingo](skatistas/flamingo/). A prancha segue os eixos marcados em cada desenho. Os quadros 0 a 11 cobrem repouso, preparo e impulso, 12 a 23 cobrem embalo, compressão e freio, 24 a 31 fazem o salto e o pouso. A ordem da remada acompanha o apoio do tênis. O quadro 4 precede o 3. Preserve o pivô (128, 176), a escala 0,30 e a orientação do relógio.

[Prancha](../game/prancha_87.gd) escolhe a fase pelo chão, pela distância, pelo tempo e pela velocidade vertical. [Atuação](../game/atuacao_87.gd) registra as poses no AnimatedSprite2D. O [shader](../game/pulso_lateral.gdshader) recebe a posição dos eixos do SpriteFrames e o giro calculado pela física. As poses a pé seguem suas trilhas no AnimationPlayer.

Para refazer a folha após mudar uma das matrizes, atualize os centros dos eixos em [rodas_87.gd](../tools/rodas_87.gd) e execute na raiz com o console do Godot 4.8 em `GODOT_BIN`.

```powershell
& $env:GODOT_BIN --headless --path . --script res://tools/rodas_87.gd
& $env:GODOT_BIN --headless --path . --import
& $env:GODOT_BIN --headless --path . --script res://tools/rodas_87.gd -- --recurso
```

Os seis sons podem ser refeitos com `node tools/som_prancha.mjs`. A suíte em `tools/godot.ps1 testar` importa os recursos e inclui [o ensaio da prancha](../tests/prancha_87.gd). Para conferir também o controle do áudio, rode com renderização.

```powershell
& $env:GODOT_BIN --path . --fixed-fps 60 --script res://tests/prancha_87.gd -- --ensaio --demo --detalhar
```

No [teste com renderização](../build/qa/prancha_87.log), 19 verificações passaram. Em 16,26 voltas no solo o maior erro angular ficou abaixo de 0,001 radiano por passo. Esse teste mede o giro calculado. A [ampliação das rodas](../build/qa/giro_rodas.png) mostra a marca na imagem final a 60 quadros/s. Em telas pequenas o detalhe ocupa poucos pixels. Confira também com o áudio desligado.

## Referências de movimento

- [Naoto Ōshima sobre as animações de Sonic](https://shmuplations.com/sonic/) descreve dois padrões de corrida. Em Rasura, compare a silhueta de quem ganha velocidade com a de quem já está embalado.
- [Shigeru Miyamoto sobre os primeiros desenhos de Mario](https://iwataasks.nintendo.com/interviews/wii/nsmb/0/1/) explica como o contraste da roupa deixava o balanço dos braços visível em três quadros. Aqui o tênis claro, a calça escura e a camisa clara separam o pé e o braço do tronco.
- [Aula de impulso da Sikana](https://www.sikana.tv/en/sport/skateboard/how-to-push-with-your-skate) mostra o apoio no pé da frente e o retorno do pé livre depois de uma ou duas remadas.
