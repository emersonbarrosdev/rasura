# Som do cais e da cisterna

O [AudioManager](../game/audio_manager.gd) entra pelo Autoload do [projeto](../project.godot). A fase chama o tema do cais na entrada e no retorno à bancada. Na transição para Véspera entra a faixa Linha 87. O sinal de derrota do chefe troca a música pela fanfarra, uma vez. Ao encerrar a cena, o Distrito libera os canais.

| Ação | Resposta |
| --- | --- |
| Começar ou retomar | Cais, 100 bpm, 19,2 s em laço. Entrada de 1 s. |
| Entrar na cisterna | Linha 87, 144 bpm, transição de 0,8 s. A primeira aparição de Véspera dispara um rugido. |
| Abrir e soltar Q | Volume de −4 para −12 dB e afinação de 1 para 0,75 em 0,15 s de tempo real. Fechar, cancelar ou pausar desfaz a alteração. |
| Pausar | As duas músicas param na mesma posição. A mistura continua ao retomar. |
| Derrotar Véspera | Fanfarra de 2,85 s sem laço. O fim da fase permite que a última nota termine. |

A proporção da mistura e a atenuação da roda têm controles independentes. Uma nova troca substitui a anterior a partir do volume atual. O volume geral continua no barramento Master e respeita a opção de silenciar.

## Efeitos

O conjunto de dez canais compartilha os efeitos curtos. Se todos estiverem ocupados, o próximo pedido é descartado. O canal contínuo da prancha acompanha a velocidade sobre o chão e para ao desmontar, quebrar a prancha ou saltar. A chuva usa o canal ambiente da cena.

- O ataque aceito dispara o movimento do taco ou do soco. O io-iô soa quando o disco sai da mão. Após confirmar o dano, a arma escolhe o som de corpo ou de guarda.
- O Herói toca o efeito de dano depois de conferir a proteção. Uma tentativa de coleta com inventário cheio fica em silêncio.
- Cada salva do chefe compartilha um disparo. Nas três marcas simultâneas, só a central toca o estrondo.

Os WAVs são locais. Para recriar o tema do cais, a fanfarra e os efeitos novos, execute `node tools/som_cisterna.mjs` na raiz e reimporte o projeto. O tema do chefe é de `tools/linha_87.mjs` e os sons das rodas são de `tools/som_prancha.mjs`. A demo funciona sem Node instalado.

## Comparação de timbres

Abra a [mesa de som](referencias/audio/index.html) para comparar a mesma sequência com os sons atuais, efeitos alternativos e novas trilhas. O [registro de fontes](referencias/audio/README.md) indica quais arquivos são prévias e como reproduzir o ensaio. A seleção fica fora da demo.

## Conferência

Execute `powershell -NoProfile -File .\tools\godot.ps1 testar`. O [teste de áudio](../tests/audio_manager.gd) ativa a reprodução até no driver sem janela e aguarda a liberação do mixer em tempo real. Os demais testes acelerados executam a lógica sem enviar sons ao dispositivo. O [teste da fase](../tests/stage_01.gd) também confere a entrada na arena pela porta, o retorno à bancada e a vitória.

Para conferir a mixagem na janela, rode `godot --path . --fixed-fps 60 --script res://tests/audio_manager.gd -- --ensaio --demo` com o executável da Godot 4.8. No teste manual, abra **Testar desde o cais.cmd**, segure **Q**, solte, monte no skate com **F**, use **D** e pule com **Espaço**. Abra **Testar Vespera.cmd** para ouvir a entrada do chefe.
