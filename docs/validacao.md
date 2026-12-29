# Rasura · Verificação de 19 de dezembro de 2026

Veja a [rodada atual no cais](amanhecer.md) para os executáveis, filmes e limites da validação.

**Revisão posterior** — [primeira passada e inspeção em C1](ensaio_estacao.md). Abaixo segue o registro histórico da versão anterior. Rapidez, ciclo e contagens desse registro dizem respeito àquela execução. Para jogar a versão atual use os atalhos da raiz.

[Vídeo de revisão](../build/Rasura.mp4) · [Casos das três personas](skatistas/README.md) · [Testes](../build/qa/verificacao.log) · [Windows](../build/Rasura-Windows.zip) · [Android](../build/android/Rasura.apk)

## Revisão de câmera e prancha

- [220 verificações](../build/qa/verificacao.log) em Godot 4.8 com física de 60 Hz. As duas travessias da Estação chegaram à saída. A menor folga da figura no enquadramento foi de 14,6 unidades de interface.
- [Resumo das 17 referências](referencias/visuais/estacao_em_movimento.md) e [medições da câmera](../tests/nova.gd). [Ciclo do Herói](../build/qa/passo_atual.png), [ciclo da Heroína](../build/qa/passo_ela.png) e [impacto com a prancha](../build/qa/prancha.png).
- A [tomada do treino](../build/Rasura.mp4) dura 37,2 s com 60 imagens por segundo. A caminhada começa em 1,2 s e os pulos aparecem entre 2,7 e 4,2 s. O Herói acerta a prancha em 8,3 s. A Heroína caminha em 21,2 s e usa o bastão em 27,4 s. O ensaio isola o Vigia durante a primeira passada e reinicia os atores entre demonstrações. O vídeo não mede desempenho em tempo real.
- O APK ARM64 de depuração passou no apksigner com assinaturas v2 e v3. As quatro sequências projetadas estão no pacote. Os hashes SHA-256 do EXE e PCK do ZIP coincidiram com a exportação local. O teste de abertura do executável terminou sem erro.

### Android 16 no emulador isolado

O Android executou o APK ARM64 em uma imagem x86_64 com tradução ARM e tela de 1560 × 720. A primeira abertura retornou ao launcher. A segunda permitiu [selecionar o Herói](../build/qa/android_ciclo_menu.png), [entrar com o skate](../build/qa/android_ciclo_skate.png), [montar](../build/qa/android_ciclo_montado.png) e [equipar a corrente](../build/qa/android_ciclo_corrente.png) por toque.

O [log do SwiftShader](../build/qa/android_36.log) aponta excesso de uniformes ao compilar SceneShaderGLES3. O cenário e os controles 2D apareceram. A execução foi muito lenta. A causa da primeira saída e o desempenho em celular físico seguem sem confirmação.

## Histórico das versões anteriores

Os resultados abaixo são registros históricos. A versão atual substitui as gravações antigas.

### Treino de combate e morte

O vídeo atual mostra [o início](../build/qa/treino_novo.png), [a queda do Herói](../build/qa/derrota.png), [a corrente prendendo o alvo](../build/qa/prender.png), [a detonação](../build/qa/explosao.png) e [Ruptura](../build/qa/ruptura.png). O [teste](../tests/duelo.gd) percorre o treino com ações simuladas e confere a reação do Porteiro em uma situação isolada. A rota jogada em Windows foi gravada no Godot em 1152 × 648 a 60 fps. No APK desta revisão foram conferidos assinatura e recursos. A validação do toque foi simulada no PC.

## Arquivo da revisão da câmera

A [medição da referência](referencias/visuais/camera.md) usa a altura do trecho jogável. A [captura do cais](../build/qa/camera_cais.png) mostra o piso a cerca de 64% da tela. O [teste de travessia](../tests/travessia.gd) transforma os limites visíveis de cada pose em coordenadas de tela. A menor margem até uma borda foi de 20,2 unidades lógicas na rota dos saltos e 19,2 na da corrente. O zoom ficou constante nas duas. Veja também a [arena do Porteiro](../build/qa/camera_chefe_grid.png).

A gravação da fase une dois trechos em tempo real, com corte aos 16,7 s para a rota superior. A gravação do treino usa `tests/atuacao.gd` com `--ensaio --treino --demo --vista`, sem acionar a lupa. Foram 68 poses em 1.218 passos de física, cinco acertos e duas travessias. A [grade de quadros](../build/qa/camera_treino_grid.png) facilita a revisão do gesto. Os dois MP4 foram decodificados por inteiro a 1152 × 648, 60 quadros/s, com áudio.

## Movimento em detalhe

O comparativo de arte, o ensaio com lupa e a [grade anterior](../build/qa/prova.png) foram gravados na revisão anterior de câmera. Servem para a leitura dos desenhos e da empunhadura.

No PC, o [balão da passarela](../build/qa/camera_passarela.png) usa o espaço livre entre o indicador da arma e o pulso. O [teste do Herói](../tests/heroi.gd) verifica o comando Q e o mapeamento LB, troca durante corrida, ataque e balanço, os alcances e a restauração da partida. A freada da corrida mediu 4,62 unidades. A disposição de toque foi conferida no PC na [vista normal](../build/qa/treino_toque.png) e na [aproximação](../build/qa/treino_detalhe.png). A movimentação de um controle físico ainda precisa de teste manual.

## Arquivo da revisão anterior

A Estação, o Porteiro e as capturas desta tabela foram gravados antes da revisão do Herói, das datas e do zoom. Para conferir as armas atuais, consulte o treino acima.

| Trecho | O que conferir |
| --- | --- |
| [Abertura](../build/qa/abertura.png) | A estrela e três batidas. A revelação final fica fora das demonstrações. |
| [Cais](../build/qa/cais.png) e [passarela](../build/qa/passarela.png) | Apresentação do bônus, horizonte móvel, balão com cauda, salto e área de pouso visível. |
| [Inspeção](../build/qa/toque.png) | Ataque de bastão, sinal de perigo, [contraste sem cor](../build/qa/contraste.png) e [contato do Eco](../build/qa/impacto.png). |
| [Cabine](../build/qa/cabine.png) | Confirmar pelos símbolos ou usar T para digitar. Conferir [primeiro aviso](../build/qa/aviso.png) e [acolhimento](../build/qa/apoio.png). Para abrir direto no PC com Godot instalado, use [Testar cabine](../Testar%20cabine.cmd). |
| [Corrente](../build/qa/gancho.png) e [resultado](../build/qa/fim.png) | Registro do antigo engate automático. Ao sair, a linha do tempo indica a diferença de 22 minutos. |
| [Porteiro](../build/qa/porteiro.png) | Salte a onda e golpeie o núcleo aberto. A vitória libera [o abraço](../build/qa/abraco.png). [Testar Porteiro](../Testar%20Porteiro.cmd) inicia diretamente a luta em ensaio. |

## Conferência de figurino

O [teste de inicialização](../tests/smoke.gd) confere o figurino, o recorte, a continuidade dos pixels da figura e a posição da empunhadura em 81 quadros. O teste do Herói confere a arma nas duas direções. A [caminhada](../build/qa/ciclo_16.png) usa 16 quadros e a [corrida](../build/qa/revisao/corrida.png) usa 16. Compare as versões em [repouso](../build/qa/comparacao_parado.png) e em [movimento](../build/qa/comparacao.png). A montagem recorta o mesmo trecho das duas gravações, a partir do quadro 104, sem mudança de velocidade.

## Pacotes e controles

As 86 texturas importadas foram comparadas por SHA-256 com as presentes no APK de teste. As 81 poses, as duas sequências de efeito, o retrato, a abertura e a lembrança final coincidiram. Os arquivos EXE e PCK dentro do ZIP do Windows também coincidiram com os exportados. As [ações por toque](../build/qa/treino_toque.png) foram simuladas no Godot para Windows. Na revisão anterior de câmera, no emulador isolado de Android 16, API 36, com tradução ARM64, a tela de 1560 × 720 preservou a área jogável em 1280 × 720. Conferi o [cais](../build/qa/camera_android_jogo.png), a [pausa](../build/qa/camera_android_pausa.png), o [treino](../build/qa/camera_android_treino.png), a [corrente](../build/qa/camera_android_elo.png), a [lupa](../build/qa/camera_android_lupa.png) e a [volta à distância da fase](../build/qa/camera_android_volta.png).

O teste em emulador precedeu o último ajuste de posição do balão no modo sem toque. O emulador retornou à tela inicial na primeira tentativa. O aplicativo abriu na segunda. O [registro do SwiftShader](../build/qa/camera_android.log) aponta falhas ao compilar SceneShaderGLES3 por limite de uniformes. A imagem 2D apareceu e os toques foram reconhecidos. O teste não mede fluidez de aparelho físico.

### Arquivo do treino em Android 16 com o figurino anterior

No emulador isolado de API 36, toquei em Pausa e Treinar Herói. Verifiquei o [bastão inicial](../build/qa/android_treino.png), a [troca e aproximação](../build/qa/android_treino_troca.png), o [acerto à distância com corrente](../build/qa/android_treino_acerto.png), o [golpe curto fora do alcance](../build/qa/android_treino_bastao.png) e o [segundo acerto depois de avançar](../build/qa/android_treino_perto.png). A barra de energia passou de zero a dois segmentos.

O primeiro arranque teve um travamento da interface do Android. Após reabrir, o SwiftShader registrou [falhas na compilação de SceneShaderGLES3](../build/qa/android_treino.log) por limite de uniformes. O treino 2D carregou e os comandos responderam. O emulador foi lento. Os 60 quadros/s pertencem ao vídeo gravado no Windows com passo fixo. Desempenho e latência do toque em hardware Android continuam sem medição.

### Ensaio de controles com o figurino anterior

Instalei a versão ARM64 anterior num emulador isolado de API 36 com tradução ARM, perfil Pixel 5 e tela de 1560 × 720. A área de jogo de 1280 × 720 fica centralizada. Registrei a [abertura](../build/qa/emulador_check.png), o [cais](../build/qa/android.png), a [direção pressionada](../build/qa/android_movimento.png) e o [pulso aberto por toque](../build/qa/android_pulso.png).

A interface do sistema do emulador travou no primeiro arranque. Após reiniciar o aplicativo, o Godot recompilou um shader de cache e apresentou a fase. O [registro](../build/qa/android.log) inclui as tentativas anteriores. O emulador foi lento. O teste demonstrou carregamento e comandos de toque. Teclado virtual, latência e fluidez em aparelho físico ainda precisam de avaliação.

## Execução e limites

O Godot 4.8 para Windows rodou a física a 60 Hz. Na raiz, `powershell -NoProfile -File .\tools\godot.ps1 testar` faz a importação e executa onze scripts de teste, incluindo duas rotas de travessia. O relatório registra 140 verificações aprovadas. O modo `exportar` gera executável e pacote de depuração para Windows e APK de depuração para Android ARM64. O executável exportado abriu e encerrou com código zero. O apksigner validou as assinaturas v2 e v3.

- [Percurso](../tests/percurso.gd) — O vão vai de x=624 a x=672. Com corrida a 172 unidades/s e salto pressionado por 15 passos, saídas em x=599, 604, 610 e 615 deram pousos em x=705,1, 710,1, 716,1 e 721,1. O engate por toque funcionou nos dois extremos testados.
- [Mecânicas](../tests/mecanicas.gd) e [pulso](../tests/pulso.gd) — Dano único por golpe, reação vermelha, derrota, retorno, vidas, memória, conclusão de enigma, controles simultâneos e antigas transcrições. [Travessia](../tests/travessia.gd) concluiu a fase por salto e por corrente.
- [Entradas](../tests/entradas.gd) e [teclado](../tests/cabine.gd) — As 23 formas ofensivas da amostra foram barradas. As 18 entradas de controle foram aceitas pela classificação. Testados avisos, acolhimento, recusa de código errado, correção e envio local da prévia. A amostra não garante detecção universal. Consulte a [bíblia de proibições](proibicoes.md).
- [Chefe](../tests/porteiro.gd) — O teste escolhe a luta na tela de resultado e usa movimento, salto e ataque. Verifica a vitória e as duas respostas. O vídeo exibe a primeira escolha. O encontro é uma prévia da fase dos Telhados.
- Os dois vídeos de partida da revisão anterior foram gravados no motor, com comandos programados, áudio e 60 quadros/s em 1152 × 648. Ambos foram decodificados até o fim. As pausas de leitura são programadas. As capturas fixas em [capturas.gd](../tests/capturas.gd) posicionam os atores para inspeção. O tempo de conclusão por jogadores em primeira tentativa e a fluidez num telefone físico permanecem sem medição.
- As quatro skills de projeto passaram na verificação estrutural. As referências de vídeo e entrevistas estão em [arte](arte.md) e na [análise dos Reels](referencias/visuais/reels.md).
