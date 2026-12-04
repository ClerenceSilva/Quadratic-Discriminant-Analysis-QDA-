# Roteiro de falas — Seminário de QDA

Aprendizado Supervisionado · UFPR  
Vinicius de Lima Santana, João Victor Pietchaki Gonçalves e Leonardo Eizo Sakai

**Duração-alvo de 9min20s**, com 40 segundos de margem até o limite de 10 minutos. As falas seguem a ordem dos [12 slides finais](slides_qda.pdf). Em itálico ficam as indicações de gravação. Para revisar os conceitos e cálculos antes do ensaio, usem o [guia didático](guia_didatico_qda.md).

## Divisão sugerida

| Integrante | Slides | Tempo-alvo | Parte |
| --- | --- | --- | --- |
| João | 1–4 | 0:00–2:38 | Abertura, escolha do tema, escore da QDA e comparação com a LDA |
| Leonardo | 5–8 | 2:38–6:04 | Fronteiras simuladas, comparação com os métodos da disciplina e efeito do tamanho do treino |
| Vinicius | 9–12 | 6:04–9:20 | Base Pima, validação, erros, intervalo e conclusão |

Antes de gravar, preencham os trechos entre colchetes no slide 1 com as contribuições reais. Usem uma expressão curta para cada pessoa. O tempo da abertura já inclui essa fala.

## João · Slides 1–4

### Slide 1 — Apresentação · 0:00–0:24

> Olá! Sou João. Eu, Leonardo e Vinicius fizemos este seminário em trio, com autorização do professor. Eu contribuí com [contribuição do João], o Leonardo com [contribuição do Leonardo] e o Vinicius com [contribuição do Vinicius]. Vamos apresentar a análise discriminante quadrática, ou QDA.

### Slide 2 — Por que estudar a QDA? · 0:24–0:51

> Imaginem duas nuvens de pontos inclinadas em direções opostas. Vale a pena estimar uma covariância para cada classe? A QDA faz isso. A LDA usa uma matriz comum. Para entender quando essa escolha importa, primeiro controlamos a forma das nuvens nas simulações. Depois levamos a comparação para uma base real.

### Slide 3 — Como a QDA atribui uma classe? · 0:51–1:45

*Indique os três termos do escore na ordem em que aparecem.*

> A QDA supõe que, dentro de cada classe, os preditores seguem uma normal multivariada. A partir daí, usamos a regra de Bayes para avaliar a qual classe um caso novo tem mais chance de pertencer. Na prática, calculamos este escore para cada classe.
>
> O primeiro termo é a priori, o peso inicial da classe. O segundo leva em conta a dispersão conjunta. Pensem numa nuvem mais espalhada. Ela distribui densidade por uma região maior. O terceiro termo mede quão longe o ponto está do centro, levando em conta a escala e a relação entre as variáveis. Essa é a distância de Mahalanobis ao quadrado.
>
> A classe com o maior escore é a escolhida.

### Slide 4 — A diferença está na covariância · 1:45–2:38

*Comece pelas elipses. Mostre os números depois de explicar as fronteiras.*

> Na LDA, essa matriz é compartilhada. Por isso, quando igualamos os escores para encontrar a fronteira, os termos de segundo grau se cancelam. Em duas dimensões, sobra uma reta. Na QDA, cada classe tem sua própria matriz, então esses termos podem permanecer. Aí aparece a fronteira quadrática.
>
> Essa flexibilidade tem um custo. Com sete preditores, uma matriz simétrica tem 28 variâncias e covariâncias distintas ao todo. Com duas classes, a QDA estima duas matrizes, ou seja, 56 parâmetros só de covariância. Além de precisar que cada matriz seja invertível, a gente precisa de dados suficientes para estimá-la com estabilidade.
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
> Nos círculos, QDA e Naive Bayes ficaram perto de 97%. O que distingue o centro do anel é a distância ao centro. Uma regra que usa a soma dos quadrados dos dois preditores já consegue capturar essa diferença, mesmo sem usar a correlação.

### Slide 7 — O tamanho do treino muda a comparação · 4:27–5:13

*Mostre os títulos dos dois painéis antes de acompanhar as curvas.*

> Aqui mudamos a pergunta. Com sete preditores, o que acontece quando damos mais dados de treino aos modelos? Simulamos dois regimes, um com covariâncias iguais e outro com covariâncias diferentes. Para cada condição, fizemos 50 repetições. Começamos com 20 casos no total, ou só 10 por classe, e chegamos a 600.
>
> À esquerda, onde as covariâncias são iguais, a LDA fica acima da QDA em média. Conforme o treino cresce, a diferença diminui. À direita, mudamos a correlação e algumas variâncias de uma das classes. A vantagem da QDA fica mais clara conforme aumentamos o treino.

### Slide 8 — A diferença entre QDA e LDA · 5:13–6:04

*Aponte primeiro a linha de zero. Depois mostre o painel de covariâncias diferentes.*

> Em cada repetição, subtraímos a acurácia balanceada da LDA da acurácia balanceada da QDA. Cada ponto é a média dessas diferenças. Acima de zero, vantagem da QDA. Abaixo, vantagem da LDA. Os traços mostram um desvio-padrão para cada lado da média e dão uma ideia de quanto a diferença variou entre repetições.
>
> Com covariâncias diferentes, a vantagem média da QDA vai de cerca de 3 pontos percentuais com 20 casos para 11 com 600. No treino menor, o traço também é bem maior. O Vinicius vai mostrar o que encontramos com dados reais, na Pima.

## Vinicius · Slides 9–12

### Slide 9 — Da base Pima ao teste · 6:04–6:56

*Siga o fluxo do diagrama, dos 532 casos até o teste.*

> A Pima é uma amostra histórica de mulheres de origem Pima da região de Phoenix. Usamos os 532 casos completos disponíveis no pacote MASS, com sete preditores. A tarefa é classificar o rótulo histórico de diabetes.
>
> O pacote já fornece uma divisão com 200 casos de treino e 332 de teste. Dentro do treino, usamos cinco dobras estratificadas para escolher as configurações do KNN e da SVM. Em cada dobra, calculamos a padronização só com os casos usados no ajuste. Guardamos os 332 casos para avaliar os modelos finais.
>
> Para a LDA e a QDA, a priori positiva veio da proporção do treino. São 68 casos positivos em 200, ou 34%.

### Slide 10 — Acurácia balanceada no teste da Pima · 6:56–7:37

*Mostre a primeira coluna. Em seguida, indique sensibilidade e especificidade.*

> No teste, havia 109 positivos e 223 negativos. Por isso destacamos a acurácia balanceada, que dá o mesmo peso à sensibilidade, o acerto entre os positivos, e à especificidade, o acerto entre os negativos.
>
> A LDA teve o maior valor observado, 75,1%. A SVM radial ficou próxima, com 74,2%, e a QDA fez 71,9%. A SVM acertou mais entre os negativos, e a LDA acertou mais entre os positivos. Vamos olhar os erros de LDA e QDA por classe.

### Slide 11 — Que erros os dois modelos cometeram? · 7:37–8:34

*Percorra os falsos negativos e os falsos positivos. Faça uma pausa antes de interpretar o intervalo.*

> Do lado esquerdo estão os positivos que os modelos deixaram passar. A LDA deixou passar 42. A QDA, 47. Do lado direito estão os negativos classificados como positivos. Foram 25 para a LDA e 29 para a QDA.
>
> Em acurácia balanceada, a diferença da QDA em relação à LDA foi de menos 3,2 pontos percentuais. Para avaliar a incerteza, usamos um bootstrap pareado. Reamostramos os casos do teste com reposição, dentro de cada classe. Para cada caso sorteado, levamos juntas as previsões dos dois modelos, que já estão ajustados.
>
> O intervalo de 95% vai de menos 7,1 a mais 0,5 pontos percentuais. Então a LDA ficou à frente nesse teste, mas o intervalo inclui zero. Os dados são compatíveis tanto com uma vantagem da LDA quanto com uma pequena vantagem da QDA.

### Slide 12 — O que os experimentos permitem concluir? · 8:34–9:20

*Retome a pergunta inicial. Faça a última frase olhando para a câmera, se estiverem gravando com câmera.*

> Voltando à pergunta inicial. Nas simulações gaussianas, estimar uma matriz por classe ajudou quando as covariâncias eram diferentes e havia treino suficiente. Com matrizes iguais, a LDA foi melhor em média. As espirais mostraram o limite da fronteira quadrática.
>
> Na Pima, a LDA teve o melhor resultado observado. Essa aplicação se limita ao rótulo histórico da amostra. A glicose fazia parte do contexto diagnóstico, e a documentação deixa em aberto quando foi medida em relação ao rótulo.
>
> A escolha entre QDA e LDA depende da estrutura das classes e de quanto treino temos para estimar suas covariâncias. Obrigado!

## Ensaio e gravação

- Cronometrem uma passada com os três blocos em sequência, incluindo pausas, trocas de slide e passagens de fala. Os tempos da tabela servem como referência para o ensaio.
- Se passar do tempo, cortem as frases que repetem uma informação visível no gráfico. Preservem a justificativa da escolha da QDA, os métodos vistos em aula e a interpretação do intervalo.
- Na hora de gravar, usem palavras-chave em cada slide. Por exemplo, no slide 3, as três palavras são “priori”, “dispersão” e “distância”. Digam a ideia enquanto apontam o elemento no slide.
- Confiram se cada integrante fala e se o vídeo final fica dentro dos 10 minutos. [Enunciado](../instru%C3%A7oes/seminario_final.md)
