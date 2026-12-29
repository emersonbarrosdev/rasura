# Rasura · Fichas de Sete Pontes

No Windows, **Jogar Rasura.cmd** inicia a campanha com gravação. No Android, abra o aplicativo. A opção **Testar desde o cais.cmd** isola o teste e descarta o saldo ao sair. F9 continua sendo um treino de Véspera sem progressão.

## No cais

A máquina rosa fica à direita do ponto inicial. Use **E** ou **Y** perto dela, clique ou toque no gabinete. A compra no cais entra em vigor na hora. Abra a pausa para consultar o saldo, as cartas ativas e quantos reparos de emergência ainda restam.

Cada inimigo comum rende **1 ou 2 fichas** ao cair. A primeira descoberta de uma fita rara vale **3 fichas**. Vencer Véspera na campanha rende **10 fichas**. Os créditos entram automaticamente. Recolher a mesma fita ou golpear o chefe durante a animação de derrota não gera fichas extras.

## Loja no fim da tentativa

Ao morrer ou vencer o chefe, confira o ganho da tentativa e o saldo disponível no topo da loja. Cada opção mostra o nível atual e o preço do próximo nível. As três marcas acendem conforme as compras. Definimos estes custos iniciais para testar o ritmo de progressão.

| Compra permanente | Nível 1 | Nível 2 | Nível 3 | Benefício por nível |
| --- | ---: | ---: | ---: | --- |
| Fôlego extra | 2 | 4 | 6 | +1 ponto de vida máxima |
| Shape duplo | 3 | 5 | 7 | +20 pontos de resistência máxima do skate |
| Oficina de bolso | 4 | 6 | 8 | +1 reparo completo automático quando o skate quebra, renovado a cada tentativa |

**Reiniciar fase** volta ao cais. Na derrota, **Retomar do marco** preserva os encontros vencidos. As duas opções começam outra tentativa com as compras permanentes e sem as cartas antigas. É possível sair da loja sem gastar fichas.

| Ação | Teclado | Controle | Mouse ou toque |
| --- | --- | --- | --- |
| Mudar seleção | Setas laterais | Direcional ou analógico esquerdo | Apontar ou tocar na opção |
| Escolher ou comprar | Enter, pulo, ataque ou diretamente 1, 2, 3 | A no Xbox ou cruz no PlayStation | Clicar ou tocar uma vez |
| Ir para os botões de saída | Seta para baixo | Para baixo | Clicar ou tocar no botão desejado |
| Sair da loja | Esc | B ou círculo | Botão de saída |

Esc e o botão de cancelar retomam do marco após a derrota e voltam ao cais depois da vitória. Durante uma escolha de carta é necessário escolher uma opção para continuar.

## Durante a tentativa

O jogo aguarda o pouso e a saída do golpe antes de mostrar três cartas diferentes. Selecione uma para continuar. Cartas escolhidas saem do sorteio até a próxima tentativa.

| Carta | Efeito |
| --- | --- |
| Rolamento turbo | +35% nas duas velocidades do io-iô e +5 de dano |
| Corda elétrica | Ao estender todo o fio, descarga de 12 de dano em raio de 38 px |
| Taco reforçado | +30% de dano e de impulso do taco |
| Punhos relâmpago | +4 de dano e recuperação 25% mais curta |
| Luvas de pulso | O terceiro soco consecutivo emite uma onda de 15 de dano em raio de 46 px. A janela entre acertos é de um segundo. Sofrer dano ou errar rompe a sequência |
| Shape blindado | +40 de resistência máxima e reparo completo |
| Cerâmica | +25% sobre o bônus de velocidade e metade do desgaste. Dois gastos de 25 passam a custar 12 e 13 |
| Energético duplo | +2 de vida máxima e cura completa |

Com os três níveis permanentes o Herói começa com até 7 de vida, 160 de skate e 3 reparos. Com as duas cartas de capacidade chega a 9 de vida e 200 de skate. A roda mostra a durabilidade atual, o limite e o custo de arremesso em pontos. Uma queda que tira vida preserva as cartas. A morte desfaz as cartas e mantém os encontros concluídos. Recomeçar devolve o Herói ao cais. A oficina guarda a seleção pendente, as cartas equipadas e a carga de reparo.

## Variações da rota

| Setor | Sorteio e recompensa |
| --- | --- |
| Cais | Uma escolha de cartas depois do primeiro nocaute. Reparo em x igual a 584, 606, 634 ou 662 |
| Trilhos | No pouso da margem oposta, cura de 2, reparo de 35 ou uma escolha de cartas. A fita continua escondida na rota alta |
| Flamingo | Energético em 1060, 1085, 1110 ou 1130. Reparo em 1830, 1870, 1904 ou 1944. Vencer o último inimigo dá uma escolha entre três cartas antes da arena |
| Cisterna | A bancada recupera vida e skate. Oferece uma escolha se faltar a do Flamingo, inclusive ao retomar uma nova tentativa na bancada |

Uma cura ou um reparo que não teria efeito vira uma escolha. Os três adversários comuns variam entre perseguição rápida com 19% de chance de guarda e perseguição cautelosa com 52%. Os dois mantêm os dois golpes frontais como condição da guarda. A ordem dos ataques à distância, os perigos e os apoios conservam as posições da [Fase 1](fase_01.md).

## Arquivos e validação

- [UpgradeManager](../game/upgrade_manager.gd) cuida da pausa, da seleção e dos atributos. [Tentativa](../game/fase_01/tentativa.gd) conecta encontros, ondas, sorteios e bancada.
- O autoload [SaveManager](../game/save_manager.gd) guarda fichas, fitas e níveis em `user://demo_save.cfg`. Na primeira leitura, se o perfil novo ainda não existir, importa `rasura_fliperama.cfg` e `rasura_fitas.cfg` da pasta de usuário. Mantém os arquivos antigos e converte compras anteriores para o nível 1. O [catálogo](../game/fliperama.gd) define os preços.
- O arquivo `user://rasura_cisterna_01.cfg` conserva a posição da oficina e a tentativa em andamento. Reabrir uma oferta pendente mantém as três opções. Vencer encerra o checkpoint da luta. Os arquivos de teste ficam separados do perfil real.
- A [seleção no GameHUD](../game/hud/upgrade_selection_ui.tscn) usa [UpgradeSelectionUI](../game/hud/upgrade_selection_ui.gd) para receber as entradas mesmo durante a pausa. Os [botões](../game/hud/cartas.gd) desenham os ícones e níveis. A [máquina](../game/fase_01/maquina.gd) fica no mundo, sem colisão.
- [Teste da progressão](../tests/roguelite.gd) usa arquivos isolados por processo. [Travessia](../tests/stage_01.gd) escolhe cartas com uma semente fixa. Testes de tempo de animação, som e perseguição isolam os atributos de referência.

```powershell
godot --headless --path . --fixed-fps 60 --script res://tests/roguelite.gd -- --ensaio --demo
powershell -NoProfile -File .\tools\godot.ps1 testar
```
