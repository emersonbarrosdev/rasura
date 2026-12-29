# Rasura · Verificação da integração

O [teste da Fase 01](tests/skatista.gd) compara o skatista do cais com o do galpão, do playground e da sala do skate. O ensaio verifica também manobras de espera, pausa, inversão, pulo duplo, dash, remada, chute aéreo, ataques, roda, jaqueta e contato com Véspera. A verificação de toque injeta eventos na janela da Godot. O teste em aparelho Android continua pendente.

Os testes de [travessia](tests/stage_01.gd), [câmera](tests/dynamic_camera.gd) e [tinta](tests/ink_stage.gd) rodam na mesma cena. [Os registros](build/qa/) usam nomes fixos.

## Tinta e combate

A [cena InkBurst](scenes/fx/ink_burst.tscn) reúne 7 massas e 24 pingos em dois GPUParticles2D com Nearest. O [shader](scenes/fx/ink_edge.gdshader) aplica limiar de alfa 0,36 e contorno de um texel na textura transparente de 160 × 112. O [efeito](scripts/fx/ink_burst.gd) verifica o apoio por raios, limita a largura à área sustentada e deixa uma das três marcas em espaço global. A emissão dura até 750 ms, a poça some em 2,6 s. O SubViewport para de renderizar assim que termina o jato.

O [ouvinte de derrotas](scripts/fx/ink_deaths.gd) acompanha o sinal defeated. A Fase 01 usa o relógio local da campanha e respeita efeitos reduzidos. O galpão retém a pose do alvo por um intervalo configurado em 45 ms, com dois passos observados no ensaio. Não há escrita em Engine.time_scale pelo efeito. A comparação de 245 passos por cadência preservou movimento, colisões, poses e temporizadores. A perda de foco foi simulada durante pausa com escala externa 0,75.

| Inimigo original | Pigmento | Cor |
| --- | --- | --- |
| Fagulha | Nanquim | `#12151c` |
| Bote | Ocre | `#b87a2c` |
| Disparo | Carmim | `#8f2d38` |

## Como jogar

**[Treinar Rasura](Treinar%20Rasura.cmd)** abre o galpão com o skatista das três folhas. Chegue perto do primeiro alvo, use J duas vezes deixando cada soco terminar, selecione 3 e toque em C. O alvo deve soltar tinta ao zerar os 60 HP. Um único golpe de taco contra outro alvo com vida cheia só o derruba. Use F e L para testar o chute com a prancha solta.


**[Testar Fase 01](Testar%20Fase%2001.cmd)** usa a cena principal no perfil de ensaio. A integração roda diretamente na raiz do projeto.

## Repetir os ensaios no Windows

Na raiz de Rasura, com Godot 4.8, execute os comandos abaixo. A rotina gráfica substitui as montagens em build/qa. O parâmetro -Fonte do terceiro comando permite indicar o backup original em outro computador.

```powershell
powershell.exe -NoProfile -File .\tools\godot.ps1 testar
powershell.exe -NoProfile -File .\tools\revisao.ps1 -Capturas
powershell.exe -NoProfile -File .\tools\fase01.ps1 -Testar -Foto
```

## Histórico do galpão

Os pareceres e links abaixo identificam a revisão anterior à unificação. As capturas dessa revisão foram arquivadas junto do protótipo.

## Pareceres independentes

| Perspectiva | Resultado | Evidência e limite |
| --- | --- | --- |
| [Animação de plataformas 2D](.codex/agents/animacao_2d.toml) | APROVADO | 30 clipes com 150 posições em duas orientações de entrada. [Passada](build/qa/revisao-animacao/walk_1.0.png), [passada inversa](build/qa/revisao-animacao/walk_1.0_esq.png) e [giro no topo](build/qa/revisao-animacao/patamar.png). Os pés se sobrepõem brevemente na passagem de perfil. |
| [Engenharia de movimento](.codex/agents/movimento_godot.toml) | APROVADO | A [matriz complementar](build/qa/revisao-godot/ladder_results.txt) cobriu 195 verificações de marcha e escada a 30, 60 e 120 FPS simulados, com física a 60 Hz. O teste de retorno da jaqueta cobre a soltura no último subpixel. |
| [Efeitos e camadas](.codex/agents/efeitos_2d.toml) | APROVADO | [252 capturas](build/qa/revisao-animacao/validar_jaqueta.log) com e sem jaqueta, nas duas orientações. [As cores da roupa e da prancha no patamar](build/qa/revisao-animacao/jaqueta_patamar.png) mantêm máscaras separadas. |

A [regressão do projeto](build/qa/parecer/regressao.log) registrou 390 verificações bem-sucedidas nas seis suítes. A [revisão gráfica das folhas](build/qa/parecer/player_sheets.log) passou em 64 verificações, e a [de impacto](build/qa/parecer/ink_burst.log) em 16. Os ensaios têm casos em comum. A cobertura dos desenhos usa [entradas simuladas na cena](tests/revisao/montar.gd), com [registro das exposições](build/qa/revisao-animacao/montagem.txt).

## O que mudou no Player

- A marcha usa 20 poses para 48 px e a corrida usa 16 para 49,33 px. A velocidade nominal exibe um desenho por passo de física a 60 Hz. A 30 FPS a exibição amostra metade deles. Medimos a variação do centro da sola plana nas duas metades do ciclo com os desenhos do atlas e o avanço nominal. O máximo foi 0,30 px andando e 0,167 px correndo. O teste não mede escorregamento nas fases de rolamento do calcanhar e da ponta. O segundo impulso reinicia a subida mesmo quando o primeiro salto ainda está subindo. O giro da prancha passa pelo ápice.
- A saída do skate consome corretamente a oportunidade de salto. O relógio de borda avança durante ações no ar. A poeira nasce no último apoio, inclusive ao sair da passarela montado. O tempo de tolerância é de 120 ms e o buffer de 130 ms. Ambos aceitaram o comando a 116,7 ms e o recusaram a 133,3 ms.
- A cápsula permanece baixa sob o duto, inclusive depois de sofrer dano ou durante a morte. Na escada, o contato alterna a cada 12 px e a posição na subida determina a pose. A prancha não troca de ombro. A saída tem duas poses em 83 ms e pode ser interrompida. O rastejo ainda aproveita desenhos da coleta e há poeira desenhada na prancha durante o salto.
- O taco acerta no quadro 4, o io-iô parte da mão no quadro 2, e o combo acerta nos quadros 2, 4 e 5. [O chute aéreo](build/qa/revisao-animacao/chute_prancha.png) usa o perfil da prancha da própria folha. A área de colisão do skate deslizando continua em 30 × 6.
- O rastro pintado acompanha a direção da arrancada até o fim, com opacidade inicial de 0,56 e duração de 210 ms no galpão. O dash percorre 54,6 px no treino e 84,5 px no playground. A água usa um emissor ciano independente.
