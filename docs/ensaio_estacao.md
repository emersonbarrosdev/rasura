# Estação baixa · o primeiro passo e a inspeção

Registro da rodada anterior. As gravações atuais e o procedimento de edição estão em [Manhã na Estação](amanhecer.md). As contagens e as folhas descritas abaixo são históricas.

[Filme local](../build/Rasura.mp4) · [Comparação com pivô](../build/qa/continuidade.png) · [Suíte](../build/qa/linha_suite.log) · [Jogo de Windows](../build/windows/Rasura.exe) · [Android ARM64 de depuração](../build/android/Rasura.apk)

## Jogar a revisão

Use os atalhos da raiz, com o executável e o PCK juntos em `build/windows`. O ZIP anterior ficou intacto. Os atalhos abrem uma sessão de ensaio.

1. Abra **Treinar Heroi.cmd**. Tecle 1 ou 2. Ande, segure Shift para correr, solte tudo, inverta durante o deslocamento, salte com Espaço e golpeie com J. Repita com F2 e o outro retrato. Observe a arma, o relógio direito e o pé no chão a 1×. Use o zoom normal.
2. Abra **Testar desde o cais.cmd** e alcance C1. A chapa de inspeção abre após a marca e se fecha antes do degrau. Pegue a bobina à entrada. Ela carrega o especial sem dispará-lo. Com o Herói, Q uma vez equipa a corrente. A Heroína entra de bastão.
3. Use R ou V, o eixo vertical esquerdo ou as duas setas acima das direções no HUD. Escape da investida, tente J da faixa distante e solte a direção de profundidade para voltar ao meio. Perto do Vigia, faça Fusão ou Ruptura com L, R3 ou estrela. Passe pela borda direita. Repita com M ou SOM em mudo.

O encontro usa a área entre x 806 e 1088. A sombra e os pés acompanham a faixa de até 12 unidades para cada lado. O Vigia e o jogador podem se acertar até 6 unidades de diferença. O deslocamento de faixa é visual e entra no cálculo de alcance dos dois lados. O salto, as plataformas e o restante da fase continuam laterais. Não há troca de câmera.

## O que provocava o crescimento

Na mesma pista, com a mesma direção e partida, a mudança já aparece na textura isolada que o ator recebeu. O repouso e o golpe usavam o desenho ilustrado. A marcha projetada em `tools/marcha.mjs` tinha outro contorno, eixo de tronco, pelve e pernas. A primeira troca colocava essa figura mais alta no mesmo chão. O problema ficou mensurável antes de qualquer composição da câmera. A inversão imediata durante a desaceleração também podia mostrar um passo contra a velocidade ainda positiva.

| Modelo | Repouso equipado | Primeiro passo antigo | Terceiro instante antigo | Primeiro e terceiro agora | Marcha agora |
| --- | ---: | ---: | ---: | ---: | ---: |
| Herói | 149 | 159 | 161 | 149 | 145–149 |
| Heroína | 143 | 158 | 160 | 142 | 141–144 |

Valores em pixels da arte, da guia de chão 176 ao primeiro pixel ocupado. O cabelo e o boné contam na medida. [Antes](../build/qa/lente_antes.csv) e [depois](../build/qa/lente_depois.csv) registram a pose, sentido, velocidade, fase, topo, base, escala acumulada, origem, centro de câmera, zoom e mão a cada passo da física. A [prancha](../build/qa/continuidade.png) compara os índices locais 18 e 22. O verde marca o pivô e o piso. Os pontos amarelos são estimativas anatômicas da saída, sem rastreamento automático de articulações. [Texturas anteriores](../build/qa/corpo_antes.png) e [atuais](../build/qa/corpo_depois.png) usam a direção normalizada. Verifique o espelhamento e a arma no filme.

- **Arte**. Células 256 × 192, margem zero, pivô (128, 176), escala global em módulo de 1/3 já com os pais. O importador conservou a região. A posição de repouso usa os quadros equipados 44 e 48. A guia de piso não é deslocada para compensar a altura.
- **Física**. Forma de 14 × 38. O corpo se assenta de y 160 para cerca de 159,925. Na inversão, o visual conserva a orientação durante a frenagem até inverter a velocidade. A flexão e a guarda ligam a corrida ao repouso equipado.
- **Câmera**. Zoom de 0,571429 nas duas passagens e enquadramento inicial idêntico. O centro pode seguir o ator no limite da zona neutra. Sobrepor no pivô das texturas separa esse deslocamento do desenho. Nenhuma correção por zoom ou desfoque.

## Fluxo da arte e critérios de revisão

O [caderno](../tools/caderno.gd) reaproveita as pranchas ilustradas do próprio projeto, com o figurino e as cores do conjunto em repouso. A primeira extração usou densidade fixa por prancha e registro por pose. A edição diária parte de 44 PNGs completos em tamanho de produção e quatro tabelas de luva e pulso distante. A [ficha de importação](skatistas/README.md) explica como regenerar os atlas sem refazer essa extração. Houve seleção, montagem e ajustes por pose dos desenhos existentes. Não houve redesenho integral à mão dos 44 desenhos. O ator usa os quatro recursos `*_arte.tres`. A ferramenta lê o mesmo ponto da luva do corpo.

O andamento nasce da distância. Marcha de 52 unidades a 100 por segundo em 12 desenhos, ou 0,52 s por volta. Corrida de 86 a 172 em 10 desenhos, ou 0,50 s, com dois voos. Em apoio a sola deve recuar, em pixels de arte, 52 × 3 / 12 = 13 ou 86 × 3 / 10 = 25,8 por desenho. Na linha 175, o ensaio mede o centro da sola de apoio e separa a dianteira na troca. Diferença máxima encontrada nas duas figuras de 0,50 e 0,40 pixel, respectivamente. O erro em poses discretas não mede o arrasto entre desenhos mantidos por vários instantes.

As três personas são roteiros simulados. [Continuidade](../tests/continuidade.gd) mede o resultado no ator fora da rotina de produção. [Pátio](../tests/patio.gd) percorre o encontro a partir de C1. Não houve avaliação independente por pessoas.

| Perfil | O que reprova | Ajuste e repetição |
| --- | --- | --- |
| Bia, novata | Crescimento aparente, perna alongada, troca de silhueta na saída, freada que parece um salto ou perda da direção | A troca pela projeção falhou na comparação. Repeti a saída, a inversão e a parada nos dois sentidos com as ilustrações e a flexão de freada. O pico de marcha ficou em 149 e 144. |
| Ivo, veterano | Patinação visível, apoio acima de 1 pixel de erro nas poses, peso para trás, joelho incoerente, ombros e quadris travados, punho sem arma | Ajustei apoios que excediam a tolerância, a inversão antes da hora e a prancha que sumia atrás da coxa. Repeti as capturas e a medição com o atlas importado. Rever também a fluidez a 1×. |
| Lia, casual no toque | Seta encoberta, comando perdido ao soltar outro dedo, golpe ilegível ou dano de faixa distante | Separei os botões sobrepostos e corrigi a exposição ao próximo disparo na saída. Repeti direção, salto, ataque, soltura, pouso e especial no HUD por código. As duas saídas de C1 ocorreram com 4 de vida. Multitoque físico segue pendente. |

Qualquer falha visual durante a reprodução a 1× reabre a revisão, mesmo com a suíte verde. Marque a direção e o tempo no filme, compare o quadro vizinho com o ator fixo, corrija a origem e repita os dois sentidos antes de ampliar o trecho.

## Evidência e limites

O [filme](../build/Rasura.mp4) começa com 3,73 s de comparação na mesma pista. Seguem-se a passagem nos dois sentidos, inversão, salto e ataque. A inspeção dos dois personagens começa perto de 16 s. A gravação de 30,52 s em 1152 × 648 usa H.264 e AAC. O arquivo foi decodificado até o fim para verificar a reprodução. A montagem usa recortes do mesmo tamanho no comparativo e depois a tela completa do PCK final, com comandos roteirizados. A amostra antiga é anterior às mudanças. Os 60 quadros/s do arquivo são da captura com passo fixo.

- **Windows**. [Treino e cais](../build/qa/atalhos.log) abriram o executável local com a janela respondendo. Houve execução sem passo fixo do roteiro de movimento e inspeção de sequências e quadros do filme. A autorização de captura da janela pelo controle de desktop expirou. Não houve revisão humana contínua a 1× pelos atalhos. A tentativa de filmar diretamente pelo executável exportado com script externo falhou. Os registros válidos da [pista](../build/qa/pack_lente.log) e do [encontro](../build/qa/pack_patio.log) usam o Godot 4.8 e o pacote exportado da mesma pasta.
- **Suíte**. O [registro](../build/qa/linha_suite.log) tem 256 verificações positivas, inclusive salto, pouso, inversão, alcance, carga, disparo manual dos dois especiais, áudio desligado e travessia. A contagem não aprova o desenho. O ensaio de faixas começa no marco C1 e a travessia desde o cais usa outro roteiro.
- **Android**. Emulador 37.1.11.0, API 36 x86_64, horizontal, APK de depuração ARM64. No SwiftShader houve lentidão e [falha de ligação de SceneShaderGLES3](../build/qa/linha_shader.log) por excesso de uniformes. Há capturas da [Heroína](../build/qa/linha_toque.png) e [direção por toque](../build/qa/linha_direita.png). A sessão com GPU do PC teve travamentos da interface do próprio Android e precisou reabrir pelo inicializador público. Na segunda abertura, [OpenGL ES 3.1 com Radeon](../build/qa/linha_host_gles.log) recompilou o cache e não repetiu aquele erro de ligação no log coletado. [Seleção](../build/qa/linha_host_inicio.png), [Herói no cais](../build/qa/linha_host_heroi.png), [direção](../build/qa/linha_host_mov.png), [salto](../build/qa/linha_host_ataque.png) e [retorno](../build/qa/linha_host_fim.png) mostram resposta com atraso. Os três toques simultâneos foram injetados no HUD em teste separado. Faltam aparelho real, multitoque físico, desempenho, leitura a 1× por jogador e avaliação de Emerson.

### Identificar a versão testada

Use `Get-FileHash -Algorithm SHA256` no PowerShell para conferir a versão antes de comparar gravações.

| Arquivo | SHA-256 |
| --- | --- |
| `build/windows/Rasura.pck` | `30FEC0F0ACFF5FE252C4A24AA454B94EA71186DABEDD2CEA4620E69603EDBC54` |
| `build/android/Rasura.apk` | `76943F1D19E140331474FB7B2047623A878579959CD98895EF52C46ED327EF24` |
| `build/Rasura.mp4` | `973C8868C215FE7035909B60F668599A3EE227281DFB311CF7649212280E8E98` |

## Repetir a captura no Windows

Abra o PowerShell na raiz. Use o Godot 4.8 estável oficial, compilação 6b1d9928d. Defina `GODOT_BIN` com o executável de console se ele não estiver no PATH. A exportação deve estar atualizada. O script da lente substitui apenas as medidas e imagens da etapa indicada. Preserve a amostra anterior. Use `--depois` ao repetir.

```powershell
powershell -NoProfile -File .\tools\godot.ps1 testar
$godot = if ($env:GODOT_BIN) { $env:GODOT_BIN } else { 'godot_console.exe' }
& $godot --path . --resolution 1152x648 --windowed --script res://tests/lente.gd -- --ensaio --treino --demo --depois
foreach ($nome in 'lente','patio') {
    $extras = if ($nome -eq 'lente') { @('--treino','--depois') } else { @() }
    & $godot --path . --main-pack "$PWD\build\windows\Rasura.pck" --resolution 1152x648 --windowed --quit-after 1180 --script "$PWD\tests\$nome.gd" --fixed-fps 60 --write-movie "$PWD\build\qa\pack_$nome.avi" -- --ensaio --demo @extras
    if ($LASTEXITCODE -ne 0) { throw "Falha em $nome" }
}
pwsh -NoProfile -File .\tools\revisao.ps1
```

Para uma nova comparação, grave a passagem anterior **antes** de trocar a arte. No FFmpeg use os quadros 20–131 e 385–496 de cada lente, recorte 1152 × 286 em (0, 200) e empilhe as duas faixas. Acrescente a lente atual inteira e o pátio inteiro com áudio. Confira a decodificação até o fim e conserve apenas `build/Rasura.mp4` como filme de QA. As gravações temporárias desta revisão foram descartadas após a montagem.

## Escolhas e fontes

- A [animação de sprites 2D no Godot 4.x](https://docs.godotengine.org/pt-br/4.x/tutorials/2d/2d_sprite_animation.html) e [SpriteFrames](https://docs.godotengine.org/en/stable/classes/class_spriteframes.html) permitem conferir regiões e desenhos no editor. A distância já comanda a troca. Uma segunda linha de tempo com AnimationPlayer ou [AnimationTree](https://docs.godotengine.org/en/stable/classes/class_animationtree.html) duplicaria o controle aqui.
- O [Sprite Sheet Builder Importer](https://github.com/xyh2005-qq/sprite-sheet-builder-godot-importer) de Jinyan LLC já estava instalado em versão 1.0.0, [MIT](../addons/sprite_sheet_builder_importer/LICENSE). O [importador local](../addons/sprite_sheet_builder_importer/importer.gd) lê os retângulos. O teste examina as regiões e margens resultantes no ator. Não instalei [Aseprite Wizard 9.8.0](https://godotengine.org/asset-library/asset/1572), listado para Godot 4.4, MIT. As fontes já são PNG. Não foi testado nesse projeto.
- Confira [CharacterBody2D](https://docs.godotengine.org/en/stable/classes/class_characterbody2d.html) e [Camera2D](https://docs.godotengine.org/en/stable/classes/class_camera2d.html) separadamente. [TileMapLayer](https://docs.godotengine.org/en/stable/classes/class_tilemaplayer.html) e [Parallax2D](https://docs.godotengine.org/en/stable/classes/class_parallax2d.html) ficam no cenário. Foram consultados [CPUParticles2D](https://docs.godotengine.org/en/stable/classes/class_cpuparticles2d.html) e [GPUParticles2D](https://docs.godotengine.org/en/stable/classes/class_gpuparticles2d.html). A antecipação curta reaproveita as partículas locais de `game/atmosfera.gd` e o impacto no alvo. O [loop original](../tools/linha_87.mjs) usa síntese a 144 bpm, oito compassos, 24 kHz, 16 bits, sem amostras externas.
- Para estudar apoio e passagem, veja [Saultoons, 00:25–01:47](https://www.youtube.com/watch?v=7T6yOk5n-zk), [Manning Krull](https://manningkrull.com/__pixel-art/walking.php) e o [debate de desenvolvedores sobre deslocamento](https://www.reddit.com/r/godot/comments/1rxgqwb/what_are_your_tricks_for_moving_pixelanimated/). Para o emulador há [relato técnico sobre GLES no Godot](https://github.com/godotengine/godot/issues/109550). A evidência desta revisão é o log do APK local.
