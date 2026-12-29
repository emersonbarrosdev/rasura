# Equipamentos e itens de Sete Pontes

## Teste rápido

Abra [Treinar Heroi.cmd](../Treinar%20Heroi.cmd) para enfrentar Bigorna. Segure **Q**, pressione **4**, solte Q e ataque com **J** três vezes. Os dois primeiros socos causam 24 de dano ao todo. O inimigo ergue a guarda. Use **Q + 3**, solte Q e bata com o taco para rompê-la. Com **Q + 2**, mire no direcional e use J para disparar o io-iô.

**F6** alterna o treino e o cais no ensaio. Para gravar a campanha e o desbloqueio cosmético, abra [Jogar Rasura.cmd](../Jogar%20Rasura.cmd). O ensaio usa uma coleção temporária.

| Ação | PC | Controle | Tela de toque |
| --- | --- | --- | --- |
| Roda | Segurar Q, Tab ou R e soltar ao selecionar | Segurar LB ou L1 e apontar | Arrastar a partir do botão acima do salto ou tocar no setor |
| Ataque | J ou Z | X ou quadrado | Arma |
| Montar e descer | F | L3 com a roda fechada | Skate |
| Arremesso ou puxada pela argola | G | RT ou R2 | Acima do skate |
| Repetir o serviço da bancada | E ou Enter | Y ou triângulo | Sair da área e entrar novamente |

Os três setores são armas de uso ilimitado. Com a roda aberta, as teclas 1 e 5 mantêm os atalhos para skate e scanner. V percorre o equipamento disponível. Consulte o [guia de mira e controle](ioio.md).

## Cenas e ajuste

A [entrada](../scenes/inicio.gd) instancia [jogador_87.tscn](../game/jogador_87.tscn) em Sete Pontes. Os testes da estação anterior usam o controlador antigo. A [roda](../game/weapon_wheel.gd) emite `weapon_selected`. O [Herói](../game/heroi.gd) traduz o índice para o [arsenal](../game/arsenal_87.gd). Assim os atalhos e os códigos já gravados no checkpoint continuam válidos.

```text
Heroi (CharacterBody2D)
├── YoyoWeapon (Node2D)
│   ├── Line2D
│   └── Head (Area2D)
├── Taco (MeleeWeapon)
│   ├── CollisionShape2D
│   └── SlashSprite
├── SocoIngles (MeleeWeapon)
│   ├── CollisionShape2D
│   └── SlashSprite
└── SkateboardSystem (Node)
```

| Índice | Arma | Dano comum | Alcance ou área | Impulso em x | Preparação / contato / recuperação | Pausa de impacto |
| --- | --- | ---: | --- | ---: | --- | --- |
| 0 | [Io-iô](../game/yoyo_weapon.gd) | 15 | 175 a partir da mão, oito direções | Reação da IA | Retorna ao contato ou no limite | Reação do alvo |
| 1 | [Taco](../game/melee_weapon.tscn) | 30 | 46 × 24 | 450 | 0,11 / 0,14 / 0,45 s | 0,045 s |
| 2 | [Soco inglês](../game/melee_weapon.gd) | 12 por golpe | 28 × 24 | 120 | 0,06 / 0,065 / 0,15 s | 0,015 s |

Ajuste as duas instâncias de `MeleeWeapon` no Inspetor da cena do jogador. A fase dirige a janela ativa com o relógio do golpe. O rastro aparece durante o contato. Cada inimigo só recebe um acerto por golpe. Durante a recuperação, o Herói pode se deslocar. Na sequência de dois socos e chute, um passo curto acompanha o recuo do alvo se houver apoio. O próximo toque volta ao primeiro soco.

A 60 Hz, o congelamento local arredonda a duração do [taco](../build/qa/kit_taco.png) para três passos e a do [soco](../build/qa/kit_soco.png) para um. A roda mantém seu próprio fator de tempo. Inimigos comuns absorvem o impulso na reação da máquina de estados. Chefes conservam as trajetórias programadas. Os inimigos da demo passaram à escala de 15 pontos para cada ponto anterior. Bigorna tem 150, o Fagulha tem 30, o Quebra-Mar tem 180 e Véspera tem 630. Os quatro segmentos de vida do Herói continuam iguais.

## Skate e percurso

[SkateboardSystem](../game/skateboard_system.gd) controla montagem, durabilidade e os sinais de quebra e reparo. O teto das remadas é a marcha de 168 somada ao bônus de 160. A [prancha](../game/prancha_87.gd) controla a aceleração. Com velocidade acima de 90, pouse no corrimão da ponte e solte a direção para deslizar. Salte para sair, freie agachando ou inverta o sentido. A barra fina sob a vida permanece visível com qualquer arma.

- A prancha começa com 100. Cada acerto comum com ela custa 5. O arremesso e a abertura do especial gastam 25 por lançamento.
- Um golpe de inimigo com o skate montado custa 25. Nos espinhos o custo é 15. Um golpe absorvido pela invulnerabilidade preserva a prancha. A quebra desmonta o Herói, impede a montagem e reduz a velocidade a pé em 25% até o reparo.
- A [cena base dos itens](../game/fase_01/collectible_item.tscn) usa sensor fixo e anima apenas o ícone com Tween. O [percurso](../game/fase_01/percurso.gd) controla as instâncias e o relógio junto da pausa e da roda.

| Instância | Regra |
| --- | --- |
| [Chave](../game/fase_01/repair_pickup.tscn) | Duas chaves na Fase 1, com até 25 pontos cada. As 12 chaves do percurso clássico reaparecem após 22 s se houver desgaste. |
| [Energético](../game/fase_01/health_pickup.tscn) | Uma lata na Fase 1 e duas no percurso clássico. `heal(3)` preserva frações até o limite de quatro segmentos. Com a vida cheia a lata continua disponível. |
| [Curativo](../game/fase_01/small_health_pickup.tscn) | 25% de chance por inimigo comum derrotado. `heal(1)` ao recolher. Veja [dano e barras de vida](dano_87.md). |
| [Fita](../game/fase_01/exclusive_loot.tscn) | Um segredo com partículas na rota opcional. `collect_exclusive_loot(loot_id)` conta uma vez por identificador. A fita libera o rastro rosa na esquiva e coral no embalo do skate com efeitos habilitados. |
| [Bancada](../game/fase_01/repair_bench.tscn) | Com os pés no chão, a passagem ou a ação de uso recupera toda a vida e a durabilidade, muda a luz e atualiza a retomada da rota atual. |

A [coleção](../game/colecao_rara.gd) usa `user://rasura_fitas.cfg`. O arquivo sobrevive ao reinício do percurso. O progresso da bancada usa `user://rasura_sete_pontes.cfg`. O [HUD](../game/diario.gd) lê a quantidade de fitas separadamente das cartas do álbum.

## Verificação

Execute `powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\godot.ps1 testar` na raiz. Para rodar somente a integração, use o executável do Godot 4.8 com `--headless --path . --fixed-fps 60 --script res://tests/equipamentos_87.gd -- --ensaio --demo`. Para capturas, retire `--headless` e acrescente `--foto` ao fim.

- [Equipamentos](../tests/equipamentos_87.gd) verifica alcance em ambos os sentidos, tempo ativo, desgaste, reparo, cura fracionada, gravação isolada, desbloqueio e saída do corrimão.
- [Galeria](../tests/galeria.gd) percorre o caminho até a fita, retorna, verifica uma segunda visita e reinicia. As [capturas antes](../build/qa/neon_fita.png) e [após a coleta](../build/qa/neon_coleta.png) revelam o esconderijo.
- [Fase 1](../tests/fase_01.gd) cobre bancada e retomada. Veja [a lata](../build/qa/kit_lata.png) e [a oficina](../build/qa/fase_01_oficina.png).
- [Gestos](../tests/gestos_87.gd), [roda](../tests/roda_87.gd), [io-iô](../tests/yoyo_weapon.gd), [guarda](../tests/fsm_87.gd) e [Véspera](../tests/vespera.gd) verificam os comandos nas lutas.

## Resultado de 20 de dezembro de 2026

A [exportação da demo](../build/qa/kit_exportar.log) passou em 862 verificações. Os 17 roteiros sobre o pacote Windows com efeitos reduzidos passaram, incluindo [contato das armas](../build/qa/kit_equipamentos_87_pck.log), [rota secreta](../build/qa/kit_galeria_pck.log) e [travessia completa](../build/qa/kit_linha_pck.log).

O [APK de depuração](../build/android/Rasura.apk) teve [assinatura verificada](../build/qa/kit_apk.log) e foi testado em emulador Android 36 com área de 1200 × 540. Confira [roda](../build/qa/kit_android_roda.png), [taco](../build/qa/kit_android_taco.png), [soco](../build/qa/kit_android_soco.png), [io-iô](../build/qa/kit_android_ioio.png), [montagem](../build/qa/kit_android_montado.png) e [reparo de 25 pontos](../build/qa/kit_android_reparo.png). O [log do emulador](../build/qa/kit_android.log) registra uma recompilação de shader ao iniciar. O teste cobriu os comandos e as mudanças do HUD. O desempenho em celular físico ainda precisa de medição.
