# Rasura · Estudos de câmera, movimento e combate

Revisão de 19/12/2026. Consultei o áudio dos 17 vídeos e amostras visuais ao longo de cada um. Os tempos são aproximados. Os apontamentos resumem as ideias dos autores. Os números usados no jogo são ajustes de Rasura. As referências locais ficam em `build/qa/revisao/<ID>.mp4` fora da exportação.

## Câmera em detalhe

[Reel de câmera · 1 min 28 s](https://www.instagram.com/reel/DgiuvyPK4qV/) e [Camera2D na documentação do Godot](https://docs.godotengine.org/en/stable/classes/class_camera2d.html).

| Tempo | Conteúdo |
| --- | --- |
| 00–10 s | A câmera bem ajustada passa despercebida. Uma câmera instável pode causar desconforto. O autor propõe reconstruir a técnica antes de dar o nome. |
| 10–18 s | Primeiro experimento com a câmera solidária ao personagem, copiando cada deslocamento. Funciona no avanço contínuo. |
| 18–27 s | Um pulo curto desloca o quadro todo. Um pequeno recuo provoca outro solavanco. O efeito se acumula durante a partida. |
| 27–36 s | Segunda tentativa com interpolação. A cada quadro percorre-se uma fração da distância restante. Os picos viram curvas. |
| 36–43 s | A suavização ainda reage a passos mínimos. É possível reduzir a frequência com que a tela precisa se mover. |
| 43–51 s | Imaginar um retângulo central. Enquanto o personagem estiver dentro dos limites, o cenário mantém a posição. |
| 51–58 s | Ao atingir uma borda, o personagem empurra a câmera pelo excesso. Pular no lugar deixa o horizonte estável. |
| 58–66 s | O autor apresenta o nome zona morta e a opção Dead Zone do Cinemachine da Unity. |
| 66–71 s | A Camera2D do Godot já oferece as margens necessárias. Habilitar arrasto e acertar os limites por eixo. |
| 71–88 s | Encerramento com convite para o curso, revisão de projetos, suporte, acompanhamento e link do perfil. |

Em [ajustes.gd](../../../game/ajustes.gd) a janela de mundo continua em 672 × 378. O alvo de seguimento tem 36 unidades de antecipação para a direita. Cada margem horizontal mede 52 unidades. A superior admite 62 de elevação a partir do piso inicial. A inferior encosta no piso de referência e a subida da câmera fica limitada a 32. A lupa e o chefe têm enquadramento próprio. Chuva, fundo, relógio e balões consultam o centro efetivo da tela. Conferir a troca de câmera no treino e nos retornos.

Em [nova.gd](../../../tests/nova.gd) o centro permaneceu em (1286, 111) durante pequenos passos e saltos simples. Andando até ultrapassar a zona, passou para x = 1337,945 e y = 111 e ficou ali ao recuar brevemente. O alcance depende da posição inicial dentro da janela.

## Mecânicas e direção de arte

| Referência | Observações e aplicação |
| --- | --- |
| [Luz e sombra](https://www.instagram.com/reel/DhFz4pCAwKI/) | Um volume pequeno ganha profundidade com valores escuros embaixo à direita e poucos pontos claros no alto à esquerda. Em Rasura, usar a luz da esquerda nas superfícies projetadas, na bobina e no isolante. |
| [Cenografia](https://www.instagram.com/reel/DhBoL2BJwPs/) | Céu distante, cenário alcançável, distância de desenho, objetos surgindo tarde, borda invisível, exterior do mapa e cenas em tempo real ou pré-gravadas. Conferir as camadas da Estação nos extremos da câmera, principalmente ao fechar a lupa. |
| [Pose a pose](https://www.instagram.com/reel/DhBTfvtqjkL/) | Validar repouso, antecipação, extensão e recuperação antes de investir no acabamento. No ataque com prancha, verificar primeiro as poses 44, 45 e 46 e o contato. |
| [Pulo variável](https://www.instagram.com/reel/DhA4EelMmfl/) | Uma altura fixa resolve mal degraus e plataformas altas. Por volta de 30–41 s, o autor mostra o corte de metade da velocidade vertical ao soltar durante a subida. O mesmo botão permite várias alturas. Na pista plana medimos 19,56 unidades com dois passos de física pressionados e 47,07 com 36. O teto e o segundo impulso continuam independentes. |
| [Traço duro](https://www.instagram.com/reel/DhAqTcJukDI/) | Evitar linhas que acabam antes do destino, desvios, rabiscos de ida e volta e traços lentos que tremem. Rever contornos, oposição entre ombros e quadril e a silhueta no tamanho real. |
| [Poderes](https://www.instagram.com/reel/Dg7ucgVKtqf/) | O vídeo compara proteção, velocidade, salto, ataques, vida extra, cópia, caixas aleatórias e poderes guardados. Escolhemos um isolante de quatro segundos antes do Vigia e uma bobina que recupera o especial e esfria a arma depois do primeiro disparo. Representam peças da rede de emergência da estação alagada. Os relógios raros continuam dando vidas. |
| [Filtro de textura](https://www.instagram.com/reel/Dg0ADgbBZ23/) | A filtragem linear mistura pixels ao ampliar. O projeto já usa Nearest e o corpo usa Nearest com mipmaps na redução. O filtro não explica as poses vizinhas quase idênticas da sequência antiga. |
| [Tutorial](https://www.instagram.com/reel/DgkjSaIoFDF/) | Preferir o aprendizado pelo caminho. Manter o treino opcional, usar o relógio sobre piso seguro, pontos indicando a trajetória, tempo extra na primeira investida e dicas de recuperação quando o jogador hesita. Evitar parar a ação para explicar cada comando. |
| [Chefes](https://www.instagram.com/reel/DgbAR0kq_yB/) | Priorizar padrões que recompensam o aprendizado. O vídeo também compara gigantes, derrota planejada, puzzles, segunda fase surpresa e vida excessiva. O Porteiro sinaliza a onda por sete luzes, expõe o núcleo, depois fecha. A onda acelera ao perder metade da vida. |
| [Inimigos e A*](https://www.instagram.com/reel/DgV2lQOT0Px/) | A perseguição direta pode travar em paredes. A busca por custo acumulado e estimativa restante reduz a exploração. [AStar2D](https://docs.godotengine.org/en/stable/classes/class_astar2d.html) liga pisos fixos contíguos com até um tile de desnível. Os Vigias consultam o grafo na aproximação e conferem espaço por raios. Água, elevadores e saltos ficam fora da rede. |
| [Tolerância de borda](https://www.instagram.com/reel/DgD1BjsHFON/) | O autor descreve uma pequena janela depois de sair do piso. Manter 120 ms para saltar após a borda e 140 ms para antecipar o salto antes do pouso. A tolerância vem antes do gasto do duplo. |
| [Comandos de ataque](https://www.instagram.com/reel/DhEM5Txh_D_/) | Interromper o golpe atual quebra a pose. Descartar toda entrada antecipada dá sensação de atraso. Um próximo comando pode esperar até 160 ms de simulação. Comandos antigos expiram e a pausa no impacto preserva a janela. |
| [Avalonia · personagem](https://www.instagram.com/reel/Dg3HXPmhpa4/) | Definir anatomia e referências, corrigir partes específicas e gerar poses a partir do mesmo volume 3D. [marcha.mjs](../../../tools/marcha.mjs) projeta volumes com profundidade, sombra e contorno. O jogo recebe sprites de corpo inteiro. Repouso, pulo e golpes ainda vêm das ilustrações individuais. |
| [Avalonia · itens](https://www.instagram.com/reel/Dg8epFpB1ap/) e [armaduras](https://www.instagram.com/reel/DhGyJo8iSpC/) | A mesma legenda associa caracteres a cores. [pixel.gd](../../../game/pixel.gd) desenha o skate e os dois módulos. Manter sua leitura mesmo quando as cores mudam. O menu reduz os retratos a uma grade de 96 × 128 por pessoa com 25 cores. |
| [Avalonia · impacto](https://www.instagram.com/reel/Dg_DZb9NgFV/) | O exemplo combina projétil, faísca, alvo branco, pausa, recuo, vibração opcional e som. Em Rasura, tiro com rastro, estilhaços no ponto de colisão, clarão, recuo, pausa de dois ou quatro quadros e áudio. A câmera fica estável. Nenhum pacote externo de efeitos foi usado. |

## Conferência

Use a [gravação atual](../../../build/Rasura.mp4) e o [relatório](../../../build/qa/verificacao.log). O ensaio reposiciona os atores entre situações para comparar golpes. A travessia sem teleporte está em [travessia.gd](../../../tests/travessia.gd). O teste a 60 Hz verifica a simulação, sem medir o desempenho de um celular real.
