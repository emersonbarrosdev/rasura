# Rasura · Percurso clássico do Quebra-Mar

Use `Jogar percurso classico.cmd` ou abra `scenes/linha.tscn` no Godot 4.8 e pressione F6. A nova rota está em [Fase 1](fase_01.md). A travessia inicial já faz parte da demo. Para editar posições, abra `game/fase_01/percurso.tscn`. Use a cena de entrada para jogar com o Herói, a câmera e a cidade.

## Blockout em quatro setores

Posições em pixels de mundo, com Y positivo para baixo. A rota principal segue à direita. As referências de tempo correspondem ao ensaio automatizado a 60 Hz. Há margem para explorar sem cronômetro.

| Setor | Terreno e ritmo | Decisão e recuperação |
| --- | --- | --- |
| 1 · Cais, movimento | De x 0 a 350, piso em y 132. O Herói surge em 64. A peça em 233 fica no trecho de embalo. | Há 286 px de pista até a borda. Dá para montar, acelerar e decidir entre salto e io-iô vendo a próxima margem. |
| 2 · Cinema e loja de discos | Primeiro vão de 350 a 404. Pouso em y 108, peça em 542. A rua baixa para y 140 em 580. A chapa vai de 646 a 766 em y 82. A marquise fixa ocupa 800–868. | Siga pelo chão ou use um salto duplo perto do começo da loja para subir na chapa. O trilho acende e entrega o Herói junto à peça de 837. Por baixo há piso contínuo e uma pista opcional. |
| 3 · Fliperama e metrô | Segundo vão em 930–980, piso em y 128. Espinhos em 1100, peça em 1150, degrau em 1216, energético em 1276, terceiro vão em 1400–1460. Peça em 1572 e bancada em 1700. | A segunda margem oferece 105 px até a primeira ponta. Salte antes dos dentes, retome o apoio e suba a cobertura. Depois do terceiro salto há 240 px para frear até a oficina. A bancada tem entrada livre e saída plana. |
| 4 · Preparação e combate | Saída da bancada em y 118. Carga em 1954, primeiro combate em 1993. A ponte tem dois Fagulhas, corrimão de 3070 a 3273, uma segunda lata em 3520 e passagem para o Quebra-Mar. A saída fica após 4560. | Escolha o equipamento no respiro antes do Flamingo. A lente se abre, a carga chega a três e Bigorna fecha a passagem. Os Fagulhas apresentam bote e disparo em sequência. A derrota no chefe final preserva as vitórias da ponte. |

## Árvore em execução

Os nomes de referência do jogo aparecem à esquerda. A cidade, o Herói, o mapa e o Distrito são montados por `scenes/inicio.gd`. Os nomes dentro de Percurso são os da cena editável.

```text
Linha · scenes/linha.tscn
├─ janela · SubViewport
│  ├─ mapa · Node2D
│  │  └─ paredes sob o TileMapLayer e apoios fixos
│  ├─ heroi · CharacterBody2D [player]
│  │  ├─ CollisionShape2D
│  │  ├─ Visual e sprite
│  │  └─ arsenal
│  ├─ camera · Camera2D
│  └─ distrito · Node2D · game/linha.gd
│     ├─ cidade · Node2D · paralaxe e letreiros
│     ├─ argolas · três Area2D
│     └─ Percurso · Node2D
│        ├─ Pisos
│        │  └─ seis TileMapLayer, gerados a partir de PISOS
│        ├─ Abismos
│        │  └─ Cais, Discos, Cinema · Area2D → Contato
│        ├─ Plataforma · AnimatableBody2D → Chapa
│        ├─ Espinhos · Area2D → Contato, Dentes (Sprite2D), Efeitos
│        ├─ Bancada · Area2D → Contato, Efeitos
│        └─ Pecas
│           └─ doze Area2D → Contato, Bobina, Efeitos
└─ tela e HUD · fade, vida, avisos de reparo
```

Cada Contato é um `CollisionShape2D`. Cada instância de `efeitos.tscn` contém uma luz `PointLight2D` sem sombras e um emissor `GPUParticles2D` com material aditivo. O modo H reduz esses efeitos. O piso compartilha um único atlas de 16 px. O último tile de cada faixa usa a largura real até a borda. A parede começa abaixo da superfície física. A parte após x 1844 preserva o tablado contínuo da ponte.

## Como os scripts se conectam

| Cena e script em `game/fase_01/` | Contrato e ajustes |
| --- | --- |
| `percurso.tscn` / `percurso.gd` | `instalar(distrito)` constrói terreno e peças e vincula o validador do Herói. Emite `recuperado(destino)` e `marco_ativado(destino)`. O ciclo do Distrito controla pausa, morte, trânsito e câmera lenta. |
| `abismo.tscn` / `abismo.gd` | Cada fundo começa em y 192 e detecta o grupo `player`. O sinal `caiu(jogador)` agenda a transição fora do callback da física. O fade leva 0,15 s por sentido. O custo é meio segmento de vida. Ao esgotar a última metade, respeita a vida extra e a animação de derrota. |
| `espinhos.tscn` / `espinhos.gd` | Os dentes medem 30 × 14. A área efetiva mede 23 × 8, recuada das pontas. Cada contato válido tira um segmento, emite `atingiu(jogador, impulso)` e aciona recuo de 127 × 128 px/s, faíscas e 1,1 s de proteção. Ficar no obstáculo depois da proteção volta a ferir. |
| `plataforma.tscn` / `plataforma.gd` | `distancia` é um vetor de deslocamento. O padrão é (120, 0) a 84 px/s com `pausa` de 0,32 s por ponta. `ao_pisar` exige apoio superior. Desmarque para viagem contínua. `partiu(origem, destino)` sinaliza o início do ciclo. |
| `collectible_item.tscn` / `collectible_item.gd` | Base das [três variantes](equipamentos_87.md). O ícone flutua e o sensor fica fixo. Emite `recolhida(jogador, pontos)` após conceder o benefício. |
| `repair_pickup.tscn` | Só aparece com desgaste. Cada chave recupera até 25 pontos do skate. Recarrega em 22 s. |
| `health_pickup.tscn` | Só aparece com dano. Cada lata recupera até três segmentos, uma vez na tentativa. |
| `small_health_pickup.tscn` | [Curativo](dano_87.md) de um segmento. Pode cair no chão ao vencer Bigorna ou um Fagulha. |
| `exclusive_loot.tscn` | A fita da galeria tem luz e partículas próprias. O desbloqueio cosmético fica na coleção persistente. |
| `repair_bench.tscn` / `bancada.gd` | Ao cruzar a pé ou montado, restaura a vida e o skate até 100%, muda de âmbar para verde e emite `ativada(jogador, ponto)`. E, Enter ou Y permitem repetir o serviço. Desmarque `automatica` para exigir a ação `usar`. |
| `piso.gd` e `efeitos.tscn` / `efeitos.gd` | Geram o atlas, a luz radial compartilhada e uma emissão curta de 16 faíscas. Os sensores funcionam também em execução sem GPU. |

### Física e continuidade

1. O Herói atualiza `seguro` em piso estável. A posição precisa estar a pelo menos 18 px da borda e fora da faixa protegida em torno dos espinhos. A chapa móvel nunca é registrada como apoio seguro.
2. Uma queda comum conserva a energia. Se o Herói cair montado, a prancha perde 25 pontos. A transição escurece, cobra uma vez, alinha a câmera ao último apoio e reaparece. Para seguir pela galeria, mantenha S, ↓ ou agachar durante a queda. A rota opcional cobra a mesma metade e sai na próxima margem.
3. A plataforma tem colisão de mão única e `sync_to_physics` ligado. O Tween fica pausado para que só `custom_step(dt)` avance no relógio de física da fase. A velocidade do deslocamento já sincronizado é informada antes do único `move_and_slide()` do Herói. O motor transporta o passageiro. Na saída, o salto conserva a velocidade própria. O primeiro passo após reposicionamento descarta o apoio antigo.
4. A bancada grava em `user://rasura_sete_pontes.cfg` no jogo normal. Ao reabrir, retoma no metrô com equipamento, vida, meia vida, bônus, energia e durabilidade completa. Na mesma partida, marcos de combate posteriores continuam valendo. Recomeçar a campanha limpa a retomada e preserva o álbum. Os ensaios e treinos preservam o arquivo da campanha. A cópia de desenvolvimento no ZIP usa o nome de projeto `Rasura Fase-1` para que os testes fiquem em outra pasta de usuário.

## Testar

No PC, use A/D ou setas para mover, F para montar ou desmontar, Espaço para saltar, R para a roda e G para a ação do equipamento. Com o skate equipado, arremesse uma vez para gastar 25% e tornar a peça visível. No Android, passe pela bancada para reparar automaticamente. A opção de interação manual é útil para testar com teclado e controle.

Com o executável do Godot no PATH, abra o terminal na raiz do projeto e execute em sequência.

```powershell
godot --headless --path . --import
godot --headless --path . --fixed-fps 60 --script res://tests/fase_01.gd -- --ensaio --demo
New-Item -ItemType Directory -Force -Path build/qa
godot --path . --fixed-fps 60 --script res://tests/fase_01.gd -- --ensaio --demo --foto
```

O ensaio exercita os três vãos, o custo da última metade, a pausa, o trilho nos dois sentidos, a variante inclinada, a roda de armas, o salto de saída, o reinício, os dois sentidos do recuo, a proteção, a oscilação da peça e a leitura da bancada num arquivo temporário. A execução com GPU confere a borda luminosa e grava três capturas em `build/qa`. No repositório completo, `tools/godot.ps1 testar` inclui a Fase 1 na validação geral.
