# Roteiro de falas — Seminário de QDA

Aprendizado Supervisionado · UFPR  
Vinicius de Lima Santana, João Victor Pietchaki Gonçalves e Leonardo Eizo Sakai

**Duração-alvo de 9min20s**, com 40 segundos de margem até o limite de 10 minutos. As falas seguem a ordem dos [13 slides](slides_qda.pdf). Em itálico ficam as indicações de gravação. Para revisar os conceitos e cálculos antes do ensaio, usem o [guia didático](guia_didatico_qda.md).

## Divisão sugerida

| Integrante | Slides | Tempo-alvo | Parte |
| --- | --- | --- | --- |
| João | 1–4 | 0:00–2:38 | Abertura, escolha do tema, escore da QDA e comparação com a LDA |
| Leonardo | 5–8 | 2:38–6:04 | Fronteiras simuladas, comparação com os métodos da disciplina e efeito do tamanho do treino |
| Vinicius | 9–13 | 6:04–9:20 | Base Pima, erros, análise crítica e conclusão |

Antes de gravar, preencham os trechos entre colchetes no slide 1 com as contribuições reais. Usem uma expressão curta para cada pessoa. O tempo da abertura já inclui essa fala.

## João · Slides 1–4

### Slide 1 — Apresentação · 0:00–0:24

> Olá! Sou João. Eu, Leonardo e Vinicius fizemos este seminário em trio, com autorização do professor. Eu contribuí com [contribuição do João], o Leonardo com [contribuição do Leonardo] e o Vinicius com [contribuição do Vinicius]. Vamos apresentar a análise discriminante quadrática, ou QDA.

### Slide 2 — Por que escolhemos a QDA? · 0:24–1:00

> Escolhemos a QDA porque ela permite investigar uma pergunta concreta. Se duas classes têm dispersões e inclinações diferentes, vale estimar uma matriz de covariância para cada uma? Comparamos com a LDA porque ambas partem de um modelo gaussiano e diferem nessa hipótese. Também retomamos o Naive Bayes gaussiano, visto em aula. Ele permite variâncias por classe, com covariâncias nulas dentro de cada classe. A QDA também capta as correlações.

### Slide 3 — Como a QDA atribui uma classe? · 1:00–1:49

*Indique os três termos do escore na ordem em que aparecem.*

> A QDA supõe uma normal multivariada dentro de cada classe. Pela regra de Bayes, calculamos um escore por classe. O maior escore corresponde à maior probabilidade posterior.
>
> O primeiro termo é a priori, o peso inicial da classe. O segundo leva em conta a dispersão conjunta. Pensem numa nuvem mais espalhada. Ela distribui densidade por uma região maior. O terceiro termo mede quão longe o ponto está do centro, levando em conta a escala e a relação entre as variáveis. Essa é a distância de Mahalanobis ao quadrado.

### Slide 4 — A diferença está na covariância · 1:49–2:38

*Comece pelas elipses. Mostre os números depois de explicar as fronteiras.*

> Na LDA, essa matriz é compartilhada. Por isso, quando igualamos os escores para encontrar a fronteira, os termos de segundo grau se cancelam. Em duas dimensões, sobra uma reta. Na QDA, cada classe tem sua própria matriz, então esses termos podem permanecer. Aí aparece a fronteira quadrática.
>
> Essa flexibilidade tem um custo. Com sete preditores, uma matriz simétrica tem 28 variâncias e covariâncias distintas ao todo. Com duas classes, a QDA estima duas matrizes, ou seja, 56 parâmetros só de covariância. Com sete preditores, até sete casos numa classe tornam a matriz singular. Mesmo depois desse limite, uma matriz invertível pode ser instável.
>
> O Leonardo vai mostrar como isso aparece nas simulações.

## Leonardo · Slides 5–8

### Slide 5 — Elipses e espirais · 2:38–3:22

*Mostre primeiro os dois painéis de elipses. Passe para os de espirais quando mudar de cenário.*

> Os pontos são do treino. A cor do fundo mostra a classe que o modelo prevê. Cada painel é um ajuste ilustrativo.
>
> Nas elipses, reparem que as duas nuvens têm inclinações diferentes. A LDA precisa separar as classes com uma reta. A QDA leva em conta a inclinação de cada nuvem e consegue traçar uma fronteira mais adequada.
>
> Nas espirais, os braços dão voltas um em torno do outro. A QDA consegue curvar a fronteira, mas uma única curva quadrática não acompanha todas essas voltas. Vamos ver o que acontece quando repetimos a comparação.

### Slide 6 — Quando a fronteira quadrática ajuda? · 3:22–4:27

*Use o cursor em três painéis, seguindo elipses, espirais e círculos.*

> Cada ponto mostra a acurácia balanceada média de 20 repetições. Usamos 300 casos de treino e 3 mil de teste por repetição. Os métodos usaram as mesmas amostras em cada repetição. Além de LDA e QDA, entraram três métodos vistos em aula: Naive Bayes gaussiano, KNN e SVM com kernel radial. Nesse experimento, KNN e SVM usaram hiperparâmetros fixos.
>
> Nas elipses, a QDA chegou perto de 80%, contra 64% da LDA. Nas espirais, ficou perto de 53%, enquanto KNN e SVM passaram de 95%. O KNN segue os vizinhos, e a SVM radial consegue traçar uma fronteira mais flexível.
>
> Nos círculos, QDA e Naive Bayes ficaram perto de 97%. A distância ao centro distingue o centro do anel. Uma regra que usa a soma dos quadrados dos dois preditores já captura essa diferença. Isso explica por que o Naive Bayes também funciona bem nesse cenário.

### Slide 7 — O tamanho do treino muda a comparação · 4:27–5:13

*Mostre os títulos dos dois painéis antes de acompanhar as curvas.*

> Aqui mudamos a pergunta. Com sete preditores, o que acontece quando damos mais dados de treino aos modelos? Simulamos dois regimes, um com covariâncias iguais e outro com covariâncias diferentes. Para cada condição, fizemos 50 repetições. Começamos com 20 casos no total, ou só 10 por classe, e chegamos a 600.
>
> À esquerda, onde as covariâncias são iguais, a LDA fica acima da QDA em média. Conforme o treino cresce, a diferença diminui. À direita, mudamos a correlação e algumas variâncias de uma das classes. A vantagem da QDA fica mais clara conforme aumentamos o treino.

### Slide 8 — A diferença entre QDA e LDA nos dois cenários · 5:13–6:04

*Aponte primeiro a linha de zero. Depois mostre o painel de covariâncias diferentes.*

> Em cada repetição, subtraímos a acurácia balanceada da LDA da acurácia balanceada da QDA. Cada ponto é a média dessas diferenças. Acima de zero, vantagem da QDA. Abaixo, vantagem da LDA. Os traços mostram um desvio-padrão para cada lado da média e dão uma ideia de quanto a diferença variou entre repetições.
>
> Com covariâncias diferentes, a vantagem média da QDA vai de cerca de 3 pontos percentuais com 20 casos para 11 com 600. Com 20 casos, são só dez por classe para sete preditores. A margem média é pequena e o traço mais largo mostra que o ganho foi irregular de uma repetição para outra. O Vinicius vai mostrar o que encontramos com dados reais, na Pima.

## Vinicius · Slides 9–13

### Slide 9 — Da base Pima ao teste · 6:04–6:46

*Siga o fluxo do diagrama, dos 532 casos até o teste.*

> A Pima é uma amostra histórica de mulheres de origem Pima da região de Phoenix. Usamos os 532 casos completos disponíveis no pacote MASS, com sete preditores. A tarefa é classificar o rótulo histórico de diabetes.
>
> O pacote já fornece uma divisão com 200 casos de treino e 332 de teste. Escolhemos as configurações de KNN e SVM em cinco dobras do treino, calculando a padronização dentro da parte de ajuste de cada dobra. Reservamos o teste para a avaliação final.
>
> Para a LDA e a QDA, a priori positiva veio da proporção do treino. São 68 casos positivos em 200, ou 34%.

### Slide 10 — Acurácia balanceada no teste da Pima · 6:46–7:19

*Mostre a primeira coluna. Em seguida, indique sensibilidade e especificidade.*

> No teste, havia 109 positivos e 223 negativos. Por isso destacamos a acurácia balanceada, que dá o mesmo peso à sensibilidade, o acerto entre os positivos, e à especificidade, o acerto entre os negativos.
>
> A LDA liderou com 75,1%, seguida pela SVM radial com 74,2%. A QDA fez 71,9%. A SVM teve a maior especificidade, e a LDA, a maior sensibilidade. Vamos olhar os erros de LDA e QDA por classe.

### Slide 11 — Que erros os dois modelos cometeram? · 7:19–8:10

*Percorra os falsos negativos e os falsos positivos. Faça uma pausa antes de interpretar o intervalo.*

> À esquerda temos os falsos negativos. Foram 42 para a LDA e 47 para a QDA. À direita, os falsos positivos. Foram 25 e 29, nessa ordem.
>
> A QDA ficou 3,2 pontos percentuais atrás da LDA em acurácia balanceada. No bootstrap, sorteamos casos do teste com reposição dentro de cada classe. As duas previsões do caso entram juntas, com os modelos já ajustados.
>
> O intervalo de 95% vai de menos 7,1 a mais 0,5 pontos percentuais. Como inclui zero, o intervalo também admite uma pequena vantagem da QDA.

### Slide 12 — Análise crítica da QDA · 8:10–8:56

*Percorra os três blocos. Use as espirais e o treino de 20 casos como pontos de referência.*

> A vantagem da QDA é transformar diferenças de dispersão e correlação em uma fronteira que conseguimos explicar. O ajuste clássico também dispensa busca de hiperparâmetros. O preço é estimar uma matriz inteira para cada classe. Vimos essa instabilidade no treino pequeno. Pontos extremos também podem deslocar as médias e distorcer as covariâncias.
>
> Se uma matriz comum descreve bem as classes, a LDA aproveita os dados dos dois grupos para estimá-la. Se as matrizes separadas forem instáveis, dá para aproximá-las da matriz comum com regularização. Já nas espirais, o limite é a forma da fronteira. Ali, KNN e SVM radial conseguiram acompanhar melhor as voltas.

### Slide 13 — O que os experimentos permitem concluir? · 8:56–9:20

*Retome a pergunta inicial e delimite o alcance da Pima.*

> Nos cenários gaussianos que simulamos, a QDA ganhou mais quando as covariâncias eram diferentes e o treino aumentou. Na Pima, a LDA ficou à frente nesse teste, com incerteza no contraste. Avaliamos um rótulo histórico, e a ordem entre a medição de glicose e o diagnóstico é incerta. Obrigado!

## Ensaio e gravação

- Cronometrem uma passada com os três blocos em sequência, incluindo pausas, trocas de slide e passagens de fala. Os tempos da tabela servem como referência para o ensaio.
- Se passar do tempo, cortem as frases que repetem uma informação visível no gráfico. Preservem a justificativa da escolha da QDA, os métodos vistos em aula e a interpretação do intervalo.
- Na hora de gravar, usem palavras-chave em cada slide. Por exemplo, no slide 3, as três palavras são “priori”, “dispersão” e “distância”. Digam a ideia enquanto apontam o elemento no slide.
- Confiram se cada integrante fala e se o vídeo final fica dentro dos 10 minutos. [Enunciado](../instru%C3%A7oes/seminario_final.md)
