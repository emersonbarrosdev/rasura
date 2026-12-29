# Rasura · Bíblia de proibições e acolhimento

O Herói quer voltar para casa. Ele pode recusar uma provocação e ainda dar ao jogador uma forma de continuar. A resposta vale para o conteúdo daquela tentativa. Nunca tire uma vida, apague uma escolha, feche o jogo ou ameace destruir um save por causa de texto.

## Onde vale

| Entrada | Para prosseguir | Em caso de recusa |
| --- | --- | --- |
| Apelido na cabine | De 1 a 18 caracteres, começando por letra ou número. Depois cabem acentos, espaços, hífen, apóstrofo, ponto e sublinhado. Há a opção de pular. | Limpar o campo. Não registrar o texto como nome. |
| Código na cabine | O reflexo indica `312`. Aceitar a sequência exata após aparar espaços externos. Também é possível usar os três sinais. | Deixar a saída trancada. Um código incorreto recebe uma pista e preserva o contador. |
| Mensagem na prévia do final | Texto com letra latina e até 240 caracteres. Envio apenas dentro da ficção. | Voltar ao modelo editável. A cena aguarda nova confirmação. |

As verificações acontecem no aparelho, ao confirmar. Não mandar tentativas para serviços, histórico do pulso, save ou log. O apelido aceito pode ser salvo. Conferir o apelido também ao ler dados antigos. A linha simples aceita até 128 caracteres antes da confirmação. O validador rejeita texto bruto acima de 512 antes de avaliar expressões.

## Listas e ordem da classificação

[Palavras e frases editáveis](../game/palavras.gd) é a lista oficial. A interface publicada neste protótipo está em português brasileiro. Há proteção complementar em inglês e espanhol. Consultar todas as listas em conjunto. Cobertura de gírias e de idiomas é parcial.

1. Em [filtro.gd](../game/filtro.gd), comparar duas versões em minúsculas, com e sem substituições de símbolos. Remover marcas combinantes e invisíveis comuns, converter caracteres latinos de largura cheia e reduzir diacríticos. Tratar pontuação como separador. Exemplos de trocas são `@ → a`, `! → i`, `3 → e`, `0 → o` e `$ → s`.
2. Comparar expressões completas com letras repetidas e separadores opcionais. Preservar limites externos. Assim “Filh@DAPut@”, “filha da puta”, “FilhaDaPuta”, “F.D.P.”, “f d p”, “vtc”, “VaTomarNoCu” e “d3sgr4ç4d0” seguem o fluxo de recusa. “Cultura”, “Cunha”, “disputa” e “computador” devem passar.
3. Reconhecer negações testadas como “Não quero morrer” e “Eu não quero que você morra”. Priorizar a lista `APOIO` sobre ofensas. “Eu quero morrer” interrompe o envio, preserva os avisos e oferece acolhimento. “Eu quero q vc morra mesmo” é uma agressão dirigida ao Herói.
4. Validar o formato original do campo separadamente. Mesmo que uma nova grafia passe pela lista, ela não vira uma senha válida.

## Respostas do Herói

| Ocorrência de ofensa | Resposta na cabine de códigos |
| --- | --- |
| 1 | Isso é errado. Se continuar, vou reiniciar a conversa. Preciso voltar pra casa. Você se importa? |
| 2 | Isso nem merece resposta. Me ajuda a seguir, por favor. |
| 3 | Essas palavras são proibidas. Tá testando se passa? Mesmo se passar, eu preciso do código certo. |
| 4 | Só mais uma chance. Não vou reiniciar a fase. Eu preciso ir pra casa. Isso importa pra você? |
| 5 | Vamos recomeçar a conversa. Seu progresso tá guardado. Tenta de novo. |

Na terceira resposta, ajustar o pedido ao apelido ou à mensagem se esse for o campo ativo. Na quinta, zerar a sequência de avisos e permitir nova tentativa no mesmo campo. Uma entrada aceita também zera a sequência.

Para sofrimento pessoal, mostrar “Sinto muito que você esteja sentindo isso. Fale com alguém de confiança agora. Se estiver em perigo, procure a emergência local.” Preservar o progresso. Evitar culpa, castigo e fala sobre o Herói precisar de ajuda nesse momento.

## Como testar no PC

Abra `Testar cabine.cmd` na raiz do projeto. O ensaio usa o Godot instalado e ignora o save. Experimente um apelido, confirme com Enter ou pule com Esc. No painel, T abre o campo de código. Esc volta aos símbolos. O [teste de teclado](../tests/cabine.gd) envia eventos de tecla para o campo real e cobre a correção após um aviso.

## Como manter

- Cadastrar formas básicas em `PT`, `EN`, `ES`, `ABREVIACOES` ou `APOIO`. Evitar duplicar todas as combinações de maiúsculas. Para outra localização, incluir lista revisada por falantes locais, negações, alfabeto, equivalências e respostas traduzidas.
- Para cada regra, acrescentar um exemplo barrado, uma variação disfarçada e uma frase permitida em [entradas.gd](../tests/entradas.gd). Verificar no teclado e no toque a saída voluntária e a correção. Usar dados inventados nos testes.
- Testar as cinco respostas, uma frase de sofrimento no meio da sequência, a recusa de senha errada e a retomada com um valor válido. Conferir as [capturas de aviso](../build/qa/aviso.png) e [acolhimento](../build/qa/apoio.png).
- A análise por listas não interpreta ironia, contexto amplo, alfabetos misturados ou todas as grafias possíveis. Revisar os falsos positivos a cada ampliação. Nunca usar as listas como única regra de um quebra-cabeça.
