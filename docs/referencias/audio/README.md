# Mesa de som de Rasura

Abra [index.html](index.html) em um navegador com suporte a Ogg Vorbis, MP3, FLAC e WAV. A reprodução, a busca e a troca de versão funcionam sem servidor. Mantenha esta pasta na árvore do projeto para carregar a fonte, a imagem da baía e os 29 sons da demo.

## O que ouvir

Este ensaio de 16 segundos monta uma sequência de ações com os sons do jogo. É uma simulação de mixagem feita fora da Godot. Os tempos são iguais nos três arquivos.

| Versão | Percurso | Arena | Efeitos |
| --- | --- | --- | --- |
| [A · Original](ensaio/a.ogg) | Cais | Linha 87 | Somente arquivos da demo |
| [B · Novos efeitos](ensaio/b.ogg) | Cais | Linha 87 | Rodinhas gravadas, madeira, metal e camadas de contato |
| [C · Novas trilhas](ensaio/c.ogg) | Synthwave House Loop | Boss Fight 2 | Efeitos de B |

Em **Pouso**, ouça a prancha tocar o metal. Em **Taco**, ouça a diferença entre o som do giro no ar e o contato logo depois. Em **Véspera**, compare como o rugido e os projéteis se destacam sob cada trilha. O botão de cada ação volta um pouco antes do contato.

As três versões mediram −22,1 LUFS integrados após a codificação. Os picos verdadeiros foram −7,7, −3,8 e −4,1 dBTP, respectivamente. Para recriar as mixagens, execute `node docs/referencias/audio/mix.mjs` na raiz com FFmpeg no PATH. Os ganhos e os cortes estão em [mix.mjs](mix.mjs).

## Arquivos e origens

O [catálogo](catalogo.js) contém a origem, o caminho local, a duração e o SHA-256 de cada um dos 354 arquivos de áudio pesquisáveis. Dois pares de passos no carpete dão o mesmo sinal depois da decodificação em mono a 22.050 Hz. A mesa exibe uma entrada por sinal e mantém os arquivos de origem. São 352 entradas distintas. As três mixagens ficam separadas.

| Autor | Material | Arquivos | Registro |
| --- | --- | ---: | --- |
| Rasura | [Trilhas e efeitos da demo](../../audio.md) | 29 | Áudio do projeto, sem alteração |
| Kenney | [Interface Sounds](https://kenney.nl/assets/interface-sounds) | 100 | CC0 segundo o índice |
| Kenney | [Impact Sounds](https://kenney.nl/assets/impact-sounds) | 130 | CC0 segundo o índice |
| Kenney | [RPG Audio](https://kenney.nl/assets/rpg-audio) | 51 | CC0 segundo o índice |
| Fupi | [Synthwave House Loop](https://opengameart.org/content/synthwave-house-loop) | 1 | CC0 na página da faixa |
| Luis Zuno, ansimuz | [Boss Fight 2](https://opengameart.org/content/boss-fight-2) | 1 | CC0 na página e [licença fornecida no pacote](opengameart/public-license.txt) |
| Independent.nu, envio de qubodup | [37 hits/punches](https://opengameart.org/content/37-hitspunches) | 37 | CC0 na página do pacote |
| pyranostudios | [Air Whoosh](https://opengameart.org/content/air-whoosh) | 1 | CC0 na página do efeito |
| Lanterr | [SkateRolling.wav](https://freesound.org/people/Lanterr/sounds/688733/) | 1 | Prévia MP3 pública, CC0 na página do som |
| ThunderQuads | [Yo-Yo.wav](https://freesound.org/people/ThunderQuads/sounds/467208/) | 1 | Prévia MP3 pública, CC0 na página do som |
| pasdepoisson | [Bat Bludgeoning](https://freesound.org/people/pasdepoisson/sounds/201217/) | 1 | Prévia MP3 pública, CC0 na página do som |
| apintofmild | [Gas Burner Ignition.wav](https://freesound.org/people/apintofmild/sounds/649092/) | 1 | Prévia MP3 pública, CC0 na página do som |

O servidor da Kenney recusou as requisições diretas. Os 281 OGG vieram do [Open Game SFX Index, revisão 34bbe8b](https://github.com/Mcamento8/open-game-sfx-index/tree/34bbe8b525b5ceff3804915ea745532af11f6055). A conferência comparou cada arquivo com o identificador de conteúdo do Git dessa revisão. A [ficha de atribuição](https://github.com/Mcamento8/open-game-sfx-index/blob/34bbe8b525b5ceff3804915ea745532af11f6055/ATTRIBUTION.md) registra [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) e anuncia 50 sons de RPG. A pasta publicada contém 51 OGG distintos. Antes de incorporar sons da Kenney à distribuição, vale conferir a ficha original do pacote escolhido.

As prévias do Freesound servem para escolher timbres. Para fechar o loop das rodas na demo, prefira a gravação original e confira a emenda com o controle de velocidade do skate. Para sons curtos, preserve o início do transiente e remova as pausas longas da gravação.

## Outras opções

- [jsfxr](https://sfxr.me/) permite experimentar variações de efeitos retrô. Os geradores atuais da demo estão relacionados no [guia de áudio](../../audio.md).
- [Galactic Circuit 1984](https://pixabay.com/music/electronic-galactic-circuit-1984-471179/) de SlimeyFox e [Chiptune Boss Fight Music](https://pixabay.com/music/video-games-chiptune-boss-fight-music-265080/) de NickPanek ficam apenas como links. A [licença do Pixabay](https://pixabay.com/service/license-summary/) restringe a redistribuição das faixas avulsas.

O acervo fica em `docs/`, ignorado pela Godot e excluído dos presets de exportação. A mesa usa os arquivos atuais como referência e não altera o AudioManager ou as versões Windows e Android.
