# Rasura · Seleção e passada

[Seleção](../../build/qa/escolha.png) · [Vídeo atual](../../build/Rasura.mp4) · [Golpe de skate](../../build/qa/prancha.png) · [Passada](../../build/qa/manha_comparacao.png) · [Resultado dos testes](../../build/qa/manha_suite.log)

Escolha pelo retrato, pelo nome, pelas teclas 1 e 2 ou pelas setas e Enter. F2 reabre a seleção no treino. A escolha vale para a sessão.

| Personagem | Ciclo com Q | Ação própria |
| --- | --- | --- |
| Herói | Skate → corrente → punhos → skate | J bate com a prancha a pé. F, L3 ou o botão de skate para montar. O especial de punhos abre com a prancha. A corrente aquece o alvo. |
| Heroína | Bastão → corda → punhos → bastão | A estocada avança em linha reta. A corda puxa e derruba sem aquecer. O especial de punhos abre com um chute. F e o toque de skate ficam desativados. |

J golpeia ou prende a corrente ou a corda na argola ao alcance. L dispara o especial. Os dois compartilham a física e o percurso.

## Controle visual

- No menu, confira as margens do boné, do cabelo e da ponta do bastão. O toque entre os retratos deve preservar a escolha.
- Na caminhada, observe contato do calcanhar, transferência do peso, passagem do pé livre e impulso. O pé em apoio deve permanecer plantado em relação ao piso. Confira joelhos, ombros, quadril e punhos na reversão e na parada. Na corrida, procure dois momentos de voo por ciclo.
- O relógio pertence ao pulso direito. Ao olhar para a esquerda, o [shader](../../game/pulso_lateral.gdshader) apaga o mostrador espelhado. Nos quadros mapeados, a luz volta quando o braço distante sai de trás do corpo. Conferir os dois lados depois de mudar uma pose.

## Preparar a arte

1. Compare o repouso equipado (44 ou 48), a primeira passada, o voo, o golpe e a freada. Refaça as cores e proporções sobre a mesma ficha de figurino do personagem em `docs/skatistas`. Edite quadros **completos** de 256 × 192 em `assets/passos/poses/pisada`. As coordenadas em cada JSON são [luva x, luva y, pulso distante x, pulso distante y], em pixels relativos a (128, 176). Use -256, -256 para pulso encoberto. Evite compensar uma perna errada esticando a imagem.
2. Rode `godot --headless --path . --script res://tools/pisada.gd` para ler os PNGs e o JSON de cada ciclo e empacotar sem redimensionar. A opção `-- --pintar` recompõe os desenhos a partir das chaves anteriores e sobrescreve os retoques da pasta `pisada`. Use somente para reconstrução deliberada. `tools/caderno.gd` gera as folhas antigas e `tools/marcha.mjs` pertence ao estudo de projeção.
3. Rode `godot --headless --path . --import` e depois `godot --headless --path . --script res://tools/importar_passos.gd`. Confira os quatro `*_arte.tres`, regiões inteiras, margem zero e mipmaps. O plugin já instalado só lê a grade. O empacotamento e os testes não dependem de uma assinatura ou serviço externo.
4. O passo completo de caminhada usa 36 exposições em 60 unidades de mundo, com recuo de 5 px de arte por tick na sola plana em velocidade constante. A corrida usa 30 em 86, com dois voos. As velocidades continuam em 100 e 172 unidades por segundo. Reveja o calcanhar, a passagem e a troca de apoio nos dois sentidos. Veja o [ensaio do cais](../amanhecer.md).

- O corpo físico em pé mede 14 × 38. A área vulnerável mede 10 × 32. A área letal recua 5 unidades de cada lado e 6 no topo dos espinhos. O salto aceita 120 ms depois da borda e guarda a intenção por 140 ms antes do pouso. A gravidade é menor no ápice e maior na queda.
- O relé de treino fica 127 unidades depois da argola. Ao selecionar a resposta errada, o relógio explica a contagem e aceita outra tentativa. A interação funciona sem rede e sem digitação.

## Referências consultadas

A tolerância de borda e a correção de quinas foram comparadas com o [Reel de assistência](https://www.instagram.com/reel/Dg5rpPlx7GA/), o [relato de Maddy Thorson](https://maddymakesgames.com/articles/celeste_and_forgiveness/index.html) e os [testes de gravidade na comunidade Godot](https://www.reddit.com/r/godot/comments/1c0ysbx/). Os valores de Rasura foram ajustados no percurso local.

Para as poses, a revisão usou [O Genoma Perdido](https://www.instagram.com/reel/DhGQnCas-O0/), [Moonwell](https://www.instagram.com/reel/DgTdJoYIS0W/) e o [ciclo da passada](https://www.instagram.com/reel/Dg5ehg0ycOX/). A consulta técnica incluiu [CharacterBody2D](https://docs.godotengine.org/en/stable/tutorials/physics/using_character_body_2d.html), a [discussão de janelas de combo no fórum Godot](https://forum.godotengine.org/t/time-window-for-linking-combo-attacks/102401) e o resultado de busca do [tutorial de combos no YouTube](https://www.youtube.com/watch?v=wlx7lH6jNHI). Nenhuma folha de outro jogo integra os sprites.

Para estudar contato e passagem, consulte [Manning Krull](https://manningkrull.com/__pixel-art/walking.php) e a [aula de Saultoons](https://www.youtube.com/watch?v=7T6yOk5n-zk).

## Três perfis de teste

| Perfil simulado | Casos em [personas.gd](../../tests/personas.gd) |
| --- | --- |
| [Bia, novata](../../.codex/agents/novato.toml) | Clicar no divisor e no Herói, andar nos dois sentidos, parar, trocar duas vezes e montar. |
| [Ivo, veterano](../../.codex/agents/veterano.toml) | Tentar montar com a Heroína, inverter a marcha, trocar armas e testar o chute. Verificar cortes, apoio e voo nas quatro sequências. |
| [Lia, casual](../../.codex/agents/casual.toml) | Conferir ausência da área de skate para ela, selecionar pelo nome, correr por toque, soltar, montar com ele e trocar de personagem. |

Rode `powershell -NoProfile -File .\tools\godot.ps1 testar`. A pista de caminhada isola o adversário. O [ensaio de combate](../../tests/rua.gd) verifica os acertos separadamente. A passagem dos testes técnicos não mede a naturalidade percebida. Confira o vídeo em velocidade normal e quadro a quadro. O toque simulado ainda precisa de validação em aparelho físico.

Para gravar, use `godot --path . --script res://tests/rua.gd --write-movie build/qa/atual.avi --fixed-fps 60 -- --ensaio --treino --demo`. Após converter e validar a reprodução, mantenha `build/Rasura.mp4` e, nesta entrega, o anexo `build/Rasura-Android.mp4` abaixo de 5 MiB. Remova o AVI temporário. Preserve as referências enviadas pelo jogador.
