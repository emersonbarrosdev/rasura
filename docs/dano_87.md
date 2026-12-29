# Rasura · Leitura de dano e cura

## Como testar em menos de um minuto

Abra [Treinar Heroi.cmd](../Treinar%20Heroi.cmd). Segure **Q**, pressione **4**, solte Q e use **J** duas vezes perto de Bigorna. Cada soco aceito mostra um número branco. Um golpe bloqueado não cria um número. Quando ele erguer a guarda, escolha **Q + 3**, solte Q e use **J** para quebrá-la com o taco. O [30 laranja](../build/qa/dano_recuo.png) indica a pancada pesada.

Deixe o adversário acertar o [Herói](../build/qa/dano_heroi.png). Use **H** para comparar com efeitos reduzidos. **F7** repete o treino, **F8** abre [Quebra-Mar](../build/qa/dano_mare_recupera.png) e **F9** abre [Véspera](../build/qa/dano_vespera.png).

## O que cada golpe mostra

| Alvo | Vida | Impacto |
| --- | --- | --- |
| Bigorna e Fagulhas | [Barra de 32 × 4](../game/combate/enemy_health_bar.tscn) acima da cabeça, vermelha `#e62e2e` sobre preto. Oculta com vida cheia ou zero. | 0,10 s em branco e faíscas na direção do golpe. |
| Quebra-Mar e Véspera | [Barra inferior do HUD](../game/combate/boss_health_bar.tscn) centralizada na área segura, com o nome ao lado no [modo de toque](../build/qa/dano_toque.png). | O vermelho acompanha o dano na hora. O branco alcança o vermelho em 0,35 s. A barra sai 1 s depois da vitória. |
| Herói | Quatro segmentos. A queda tira um segmento na Fase 1 e meio no clássico. | 0,15 s em vermelho, impacto e oscilação de opacidade durante a invulnerabilidade. No percurso o tremor é vertical para preservar o avanço da câmera. |

[DamagePopup](../game/combate/damage_popup.gd) sobe, desvia para o lado e se apaga em 0,45 s. A fonte Jersey 10 tem contorno preto de 4. Um golpe do taco com pelo menos 25 pontos aparece 30% maior em laranja. Os demais aparecem em branco.

## Cura na fase

- O [curativo](../build/qa/dano_curativo.png) pequeno recupera **1** segmento. Cada derrota de Bigorna ou de um Fagulha tem 25% de chance de gerar um curativo, se houver piso. As criaturas invocadas e os chefes ficam fora do sorteio.
- Há uma [lata de energético](../game/fase_01/health_pickup.tscn) antes dos espinhos na [Fase 1](fase_01.md) e duas no percurso clássico. Cada uma recupera até **3** segmentos. A cura respeita o limite de quatro e preserva as frações de vida. Com a vida cheia, o item continua disponível.

A [Fase 1](inimigo_comum.md) expõe `health_drop_chance` em cada Fagulha. O [percurso clássico](../game/fase_01/percurso.gd) expõe `chance_cura` no Inspetor. O sorteio é independente da sequência de ataques. O [curativo](../game/fase_01/small_health_pickup.tscn) usa a mesma lógica de coleta da lata e só pode ser recolhido ao pousar.

## Integração

O [controlador de feedback](../game/combate/feedback.gd) ouve `damage_taken` e `impacto_recebido`. Ele compartilha seis emissores de partículas de disparo único entre golpes. O [shader de impacto](../game/vespera/hit_flash.gdshader) preserva o alfa do desenho. Com efeitos reduzidos, o número continua legível e a câmera fica estável.

A [barra comum](../game/combate/enemy_health_bar.gd) recebe `setup(max_hp)` e acompanha `health_changed`. Para um chefe, [bind_boss](../game/combate/boss_health_bar.gd) liga `health_changed` e `boss_defeated`. A troca de arena desconecta o alvo anterior e cancela a animação em andamento. O relógio da simulação controla os números e o atraso da barra durante a pausa e a roda de armas.

## Verificação

O [teste de dano](../tests/dano_87.gd) cobre golpes normais, pesados e bloqueados, flashes, recarga da arena, cura e sorteio com semente fixa. Execute na raiz do projeto com Godot 4.8.

```powershell
godot --headless --path . --fixed-fps 60 --script res://tests/dano_87.gd -- --ensaio --demo
godot --path . --resolution 1152x648 --fixed-fps 60 --script res://tests/dano_87.gd -- --ensaio --demo --foto
```

A segunda execução grava capturas em `build/qa/dano_*.png`. O modo de ensaio preserva o progresso pessoal.

### Evidências da versão de teste

A [suíte do projeto](../build/qa/dano_exportar.log) registrou 908 verificações aprovadas. Os 18 roteiros executados no pacote Windows com efeitos reduzidos passaram, inclusive o [roteiro de dano](../build/qa/dano_dano_87_pck.log). O [teste com renderização](../build/qa/dano_revisao_dano_87.log) inclui os efeitos normais.

No emulador Android 36 a 1200 × 540, o [treino da cisterna](../build/qa/dano_android_vespera.png) abriu pelo menu de pausa. O [registro](../build/qa/dano_android.log) mostra uma recompilação de shader na abertura. O desempenho em aparelho físico ainda precisa ser medido.
