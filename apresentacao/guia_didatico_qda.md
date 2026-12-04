# Análise Discriminante Quadrática (QDA)

Guia didático do seminário final de Aprendizado Supervisionado · UFPR  
Vinicius de Lima Santana, João Victor Pietchaki Gonçalves e Leonardo Eizo Sakai

A pergunta do trabalho é **quando vale a pena estimar uma matriz de covariância para cada classe?** Para investigá-la, comparamos QDA e LDA em simulações nas quais conhecemos a origem dos dados, mudamos a geometria das classes e variamos o tamanho do treino. Depois aplicamos os classificadores à base Pima e examinamos tanto o desempenho quanto os tipos de erro no teste.

Use o guia com os [12 slides finais](slides_qda.pdf), o [roteiro de tempo](README.md) e o [enunciado do seminário](../instru%C3%A7oes/seminario_final.md).

## 1. Do problema à comparação (slides 1–2)

Em **classificação supervisionada**, cada observação do treino tem um vetor de preditores $x=(x_1,\ldots,x_p)$ e um rótulo $Y$. O objetivo é aprender uma regra que atribua uma classe a uma observação nova a partir de seus preditores. Aqui a classificação é binária. Nas simulações, as classes são dois grupos construídos pelo gerador. Na Pima, o desfecho é o rótulo histórico de diabetes, representado por `No` e `Yes`.

Escolhemos a QDA porque ela permite que cada classe tenha um padrão diferente de dispersão e de associação entre os preditores. A LDA é o comparador mais direto para essa pergunta, pois mantém a estrutura gaussiana, mas estima uma covariância comum. KNN, Naive Bayes gaussiano e SVM com kernel radial ampliam a comparação e são as abordagens estudadas na disciplina que entram no experimento.

O trabalho separa três perguntas. Com dois preditores, podemos **enxergar** as fronteiras. Com sete preditores e diferentes tamanhos de treino, podemos **medir** o custo de estimar covariâncias separadas. Com uma base real, podemos **avaliar** os modelos em casos que ficaram de fora do ajuste.

## 2. Como a QDA aprende e prevê (slides 3–4)

### 2.1 Média, variância e covariância

O vetor de médias $\mu_k$ indica o centro da classe $k$. A matriz de covariância $\Sigma_k$ contém, na diagonal, as variâncias de cada preditor dentro daquela classe. Fora da diagonal, contém as covariâncias entre pares de preditores. Uma covariância positiva indica que as duas variáveis tendem a subir juntas. Uma negativa indica que valores maiores de uma tendem a acompanhar valores menores da outra. A correlação divide a covariância pelo produto dos desvios-padrão e varia de −1 a +1.

Em duas dimensões, curvas de densidade constante de uma normal multivariada são elipses. O centro é dado pelas médias, a dispersão afeta o comprimento dos eixos e a associação entre os preditores pode inclinar a elipse. Duas classes com centros próximos ainda podem ser separáveis se suas elipses tiverem orientações ou dispersões diferentes.

### 2.2 Hipótese do modelo e regra de Bayes

A QDA modela **os preditores dentro de cada classe** como uma normal multivariada:

$$
X \mid Y=k \sim \mathcal N_p(\mu_k,\Sigma_k).
$$

A probabilidade **a priori** $\pi_k$ é o peso inicial da classe, antes de observar os preditores do novo caso. A densidade $f_k(x)$ descreve o quanto o perfil $x$ é compatível com a classe $k$. Pela regra de Bayes,

$$
P(Y=k\mid X=x)=\frac{\pi_k f_k(x)}{\sum_j \pi_j f_j(x)}.
$$

O denominador é comum a todas as classes. Assim, a classe de maior probabilidade a posteriori também é a que maximiza o logaritmo de $\pi_k f_k(x)$. Ao tirar os termos comuns da densidade normal, obtemos o escore do slide 3:

$$
\delta_k(x)=\log\pi_k-\frac12\log\lvert\Sigma_k\rvert
-\frac12(x-\mu_k)^\top\Sigma_k^{-1}(x-\mu_k).
$$

| Termo | Como explicar |
| --- | --- |
| $\log\pi_k$ | Incorpora o peso inicial da classe. Priori empírica usa a proporção no treino. |
| $\log\lvert\Sigma_k\rvert$ | Ajusta o escore pela dispersão conjunta, medida pelo determinante. Uma distribuição mais espalhada distribui sua densidade por uma região maior. |
| $(x-\mu_k)^\top\Sigma_k^{-1}(x-\mu_k)$ | É o quadrado da distância de Mahalanobis. Mede quão distante o ponto está do centro em relação à escala e à associação entre as variáveis da classe. |

Na prática, estimamos as médias, as covariâncias e, quando empíricas, as prioris usando o **treino**. Em seguida, calculamos um escore por classe para o novo caso e escolhemos a classe de maior escore. No caso binário, a fronteira é o conjunto de pontos em que $\delta_1(x)=\delta_2(x)$.

### 2.3 Por que LDA é linear e QDA é quadrática?

Ao expandir a distância de Mahalanobis, aparece o termo $x^\top\Sigma_k^{-1}x$. Na LDA, a mesma matriz entra nos dois escores. O termo quadrático e o log-determinante se cancelam quando subtraímos os escores. A expressão restante é linear em $x$, com um intercepto. Na QDA, cada classe tem sua matriz e o termo quadrático em geral permanece. A fronteira pode assumir formas como uma elipse ou uma hipérbole.

Uma matriz simétrica de $p$ preditores tem $p(p+1)/2$ entradas distintas, contando variâncias e covariâncias. Com sete preditores isso dá **28** parâmetros de covariância na LDA e **56** na QDA binária. As médias e as prioris ficam fora dessa contagem. A covariância amostral da classe tem posto de no máximo $n_k-1$. Para invertê-la no ajuste usual, precisamos de $n_k>p$ e de preditores sem dependência linear exata dentro da classe. Mesmo com inversão possível, poucos casos por classe podem produzir estimativas instáveis.

É esse o compromisso entre **viés e variância** que os experimentos exploram. Compartilhar a matriz impõe uma restrição que pode esconder diferenças reais entre as classes. Estimar matrizes separadas dá flexibilidade, mas exige mais informação no treino.

### 2.4 Implementação e conferência

O pipeline principal usa `MASS::qda()` e `MASS::lda()`. O [script de diagnósticos](../analise/05_diagnosticos.R) implementa a QDA manualmente. Ele estima uma média e uma covariância por classe, usa a decomposição de Cholesky da covariância para calcular o log-determinante e resolve um sistema triangular para obter a distância de Mahalanobis, sem formar explicitamente a inversa. Por fim, escolhe a classe de maior escore.

A verificação encontrou **zero divergências** em relação ao `MASS::qda()` em 100 casos simulados de elipses, nos 332 casos de teste da Pima e na chamada com uma única linha da Pima. Isso confere a implementação nesses casos. [Tabela da verificação](../resultados/tabelas/qda_manual_verificacao.csv)

## 3. Modelos de comparação e métricas

| Modelo | Como chega à previsão | Relação com o experimento |
| --- | --- | --- |
| LDA | Compara escores gaussianos com uma covariância comum, estimada a partir das covariâncias dentro das classes. | Isola a escolha de compartilhar a covariância. |
| QDA | Compara escores gaussianos com uma covariância por classe. | Captura diferenças de dispersão e de correlação. |
| Naive Bayes gaussiano | Multiplica as densidades normais univariadas dos preditores dentro de cada classe e combina o produto com a priori. | A independência condicional corresponde a covariâncias diagonais no modelo gaussiano. Variâncias específicas por classe ainda permitem fronteiras quadráticas. |
| KNN | Busca os $k$ vizinhos mais próximos no treino padronizado e classifica por voto. | Adapta-se à geometria local, como espirais. A escala das variáveis e o valor de $k$ afetam os vizinhos. |
| SVM radial | Usa uma margem de separação com kernel radial. Em termos intuitivos, a similaridade entre pontos cai com a distância. | A fronteira pode curvar-se. $C$ controla a penalidade por violações de margem e $\gamma$ controla a escala de influência do kernel. |

No KNN e na SVM, a padronização subtrai a média e divide pelo desvio-padrão calculados no conjunto usado para ajustar o modelo. A validação e o teste recebem a mesma transformação, com os parâmetros já calculados. Isso evita que informações da validação ou do teste influenciem o ajuste.

A **matriz de confusão** cruza a classe real e a predita. Para a classe positiva `Yes`:

| Medida | Fórmula | Leitura |
| --- | --- | --- |
| Acurácia | $(VP+VN)/(VP+VN+FP+FN)$ | Fração correta entre todos os casos. |
| Sensibilidade | $VP/(VP+FN)$ | Entre os casos positivos, fração prevista como positiva. |
| Especificidade | $VN/(VN+FP)$ | Entre os casos negativos, fração prevista como negativa. |
| Acurácia balanceada | $(\text{sensibilidade}+\text{especificidade})/2$ | Dá o mesmo peso ao desempenho nas duas classes, mesmo quando têm tamanhos diferentes. |

$VP$ e $VN$ são os verdadeiros positivos e negativos. $FP$ é prever positivo para um negativo real. $FN$ é prever negativo para um positivo real. Nas simulações, os testes são balanceados e as duas acurácias coincidem. Na Pima, elas podem ordenar os modelos de forma diferente. Uma mudança de 75% para 72% representa **−3 pontos percentuais (p.p.)**.


## 4. Experimento 1 — Fronteiras em duas dimensões (slides 5–6)

1. Geramos quatro cenários com dois preditores e duas classes de mesmo tamanho.
2. Em cada cenário, sorteamos 300 observações de treino e 3.000 de teste, em amostras separadas.
3. Ajustamos os cinco modelos no mesmo treino e avaliamos todos no mesmo teste. O KNN usa $k=15$. A SVM usa $C=2$ e $\gamma=1/p$, ou seja, $0{,}5$ com dois preditores. Esses valores são fixos neste bloco.
4. Repetimos o procedimento 20 vezes por cenário. O slide 6 mostra a acurácia balanceada média no teste. Já o slide 5 mostra **um ajuste ilustrativo** por modelo e cenário. Para desenhá-lo, o código prevê a classe em uma grade de coordenadas e colore as regiões.

| Cenário | LDA | QDA | Naive Bayes | KNN | SVM radial |
| --- | ---: | ---: | ---: | ---: | ---: |
| Elipses | 63,9% | 79,7% | 63,3% | 78,6% | 78,8% |
| Círculos | 50,9% | 97,0% | 97,2% | 98,6% | 98,7% |
| Espirais | 52,8% | 53,1% | 53,1% | 98,1% | 95,8% |
| Covariância igual | 75,5% | 75,3% | 74,1% | 74,2% | 74,9% |

[Tabela completa das simulações 2D](../resultados/tabelas/simulacoes_2d.csv) · [Fronteiras dos quatro cenários](../resultados/figuras/fronteiras.png)

- **Elipses.** As classes gaussianas têm variâncias marginais iguais, correlações de sinais opostos e centros ligeiramente diferentes. A QDA aproveita a inclinação diferente das nuvens. A LDA perde essa informação ao usar uma matriz comum, e o Naive Bayes gaussiano modela os preditores como independentes dentro de cada classe.
- **Círculos.** As classes estão a distâncias diferentes do centro. Tanto a QDA quanto o Naive Bayes podem produzir uma regra que depende aproximadamente de $x_1^2+x_2^2$, o raio ao quadrado. É por isso que o Naive Bayes pode ir bem mesmo sem estimar correlações. O gerador circular também mostra que uma fronteira gaussiana pode funcionar como aproximação mesmo quando a forma da distribuição dentro da classe foge da normalidade.
- **Espirais.** Os dois braços se entrelaçam. Uma única fronteira quadrática é insuficiente para acompanhar as voltas. O KNN e a SVM radial conseguem adaptar melhor a fronteira a essa configuração.
- **Covariância igual.** Os centros diferem e a estrutura de dispersão é compartilhada. A LDA tem a maior média nesse cenário, por uma margem pequena sobre a QDA com 300 casos de treino.

Os números pertencem aos geradores e aos hiperparâmetros utilizados. O experimento ilustra como a forma da fronteira afeta o desempenho.

## 5. Experimento 2 — Tamanho do treino e covariâncias (slides 7–8)

1. Geramos dados normais multivariados com **sete preditores**, duas classes balanceadas e os mesmos vetores de médias nos dois regimes.
2. No regime **igual**, ambas as classes têm a mesma matriz. No **diferente**, a segunda classe tem correlação de sinal oposto entre os dois primeiros preditores ($+0{,}75$ passa a $-0{,}75$) e maior variância nos preditores 3 a 5 (de $1$ para $2{,}5$).
3. Usamos treinos de 20, 40, 80, 150, 300 e 600 casos. Em cada repetição de um regime, os tamanhos compartilham o mesmo teste de 3.000 casos. Os treinos são gerados separadamente para cada tamanho.
4. Em cada regime e tamanho, comparamos LDA, QDA e Naive Bayes em 50 repetições. O slide 7 mostra a acurácia balanceada média de cada método. O eixo horizontal é logarítmico para acomodar a faixa de tamanhos.
5. Para o slide 8, calculamos **QDA − LDA dentro de cada repetição**, em p.p., usando as mesmas observações de treino e teste para os dois métodos. Os pontos são as diferenças médias. Os traços correspondem à média mais ou menos um desvio-padrão das diferenças entre repetições.

| Treino total | QDA − LDA, covariâncias iguais | QDA − LDA, covariâncias diferentes |
| ---: | ---: | ---: |
| 20 | −9,29 p.p. | +2,72 p.p. |
| 40 | −7,42 p.p. | +9,57 p.p. |
| 80 | −4,40 p.p. | +10,77 p.p. |
| 150 | −3,10 p.p. | +10,78 p.p. |
| 300 | −1,48 p.p. | +10,99 p.p. |
| 600 | −0,86 p.p. | +11,17 p.p. |

[Tabela do contraste pareado](../resultados/tabelas/tamanho_contraste.csv) · [Curvas por modelo](../resultados/figuras/tamanho_amostral.png)

Com **20 casos no total, há 10 por classe para sete preditores**. Mesmo quando as covariâncias são diferentes, a QDA ganha em 34 das 50 repetições e sua vantagem média de 2,72 p.p. vem com desvio-padrão de 6,77 p.p. A partir de 40 casos ganhou nas 50 repetições, para cada tamanho avaliado nesse regime. Com covariâncias iguais, a maior média da LDA é coerente com a vantagem de estimar menos parâmetros quando sua hipótese de covariância comum corresponde ao gerador. A diferença diminui com o aumento do treino.

As barras do slide 8 descrevem **quanto os resultados variam entre repetições**. Um intervalo de confiança para a média responderia a outra pergunta. Como o cenário principal altera correlações e variâncias juntas, usamos uma análise suplementar para investigar cada mecanismo separadamente.

## 6. Experimento 3 — Aplicação à base Pima (slides 9–11)

### 6.1 Dados e separação treino–teste

A Pima reúne **532 registros completos** de mulheres de origem Pima, com pelo menos 21 anos, em uma amostra histórica da região de Phoenix. As partições vêm prontas em `MASS::Pima.tr` (200 casos, 68 positivos e 132 negativos) e `MASS::Pima.te` (332 casos, 109 positivos e 223 negativos). A versão do pacote usa casos completos após a exclusão da variável insulina sérica, que tinha muitos valores ausentes. O pipeline lê essas partições e renomeia o desfecho `type` para `classe`.

| Variável | O que representa |
| --- | --- |
| `npreg` | Número de gestações |
| `glu` | Concentração de glicose no teste oral |
| `bp` | Pressão arterial diastólica |
| `skin` | Espessura da dobra cutânea tricipital |
| `bmi` | Índice de massa corporal |
| `ped` | Medida de histórico familiar de diabetes |
| `age` | Idade |

[Origem e dicionário dos dados](../dados/README.md)

### 6.2 Ajuste, validação e teste

1. Estimamos os parâmetros dos modelos usando o treino. No ajuste principal de LDA e QDA, a priori positiva é a frequência de `Yes` no treino, $68/200=34\%$.
2. Para o KNN e a SVM, usamos as **mesmas cinco dobras estratificadas** dentro do treino. Estratificar preserva aproximadamente os tamanhos relativos das classes em cada dobra. A cada rodada, quatro dobras servem para ajustar e a dobra restante para validar. A padronização é recalculada nas quatro dobras e aplicada à dobra de validação.
3. Comparamos a acurácia balanceada média de validação. A grade do KNN usou $k$ igual a 3, 5, 9, 15 ou 25, e selecionou $k=15$. A SVM avaliou $C$ em 0,25, 1, 4 e 16 e $\gamma$ em 0,03, 0,10 e 0,30. A configuração selecionada foi $C=1$ e $\gamma=0{,}03$.
4. Ajustamos os modelos com os 200 casos de treino e as configurações selecionadas. Aplicamos os cinco modelos aos mesmos 332 casos de teste, reservados para a avaliação final.

Os **34% da priori** entram na regra de decisão. Já a **acurácia balanceada** é uma métrica para julgar as previsões. Usar uma métrica que dá igual peso às duas classes é compatível com manter prioris empíricas no ajuste. O suplemento compara o que muda se também dermos pesos iguais na regra de decisão.

[Tabela de dobras](../resultados/tabelas/pima_folds.csv) · [Busca do KNN](../resultados/tabelas/pima_knn_cv.csv) · [Busca da SVM](../resultados/tabelas/pima_svm_cv.csv)

### 6.3 Resultados e tipos de erro

| Modelo | Acurácia | Acurácia balanceada | Sensibilidade | Especificidade |
| --- | ---: | ---: | ---: | ---: |
| LDA | 79,8% | 75,1% | 61,5% | 88,8% |
| QDA | 77,1% | 71,9% | 56,9% | 87,0% |
| Naive Bayes | 75,6% | 71,8% | 60,6% | 83,0% |
| KNN | 77,1% | 70,5% | 51,4% | 89,7% |
| SVM radial | 79,8% | 74,2% | 57,8% | 90,6% |

LDA e SVM tiveram a mesma acurácia geral. A SVM teve mais especificidade, e a LDA combinou melhor as duas taxas segundo a acurácia balanceada. Entre os 109 positivos, a LDA deixou passar **42** e a QDA, **47**. Entre os 223 negativos, a LDA classificou **25** como positivos e a QDA, **29**. Por exemplo, a sensibilidade da QDA é $62/109$ e sua especificidade é $194/223$. A média dessas duas taxas dá os 71,9%.

[Métricas completas](../resultados/tabelas/pima_metricas.csv) · [Matrizes de confusão](../resultados/tabelas/pima_confusao.csv)

### 6.4 Por que o bootstrap é pareado e estratificado?

A diferença observada em acurácia balanceada foi **QDA − LDA = −3,2 p.p.** Os dois modelos receberam exatamente os mesmos casos, então seus acertos podem estar relacionados. Para construir um intervalo, reamostramos **os casos do teste com reposição**, separadamente dentro das classes negativa e positiva para conservar suas contagens. Se um caso é sorteado, levamos juntos o rótulo real e as previsões dos dois modelos. A cada uma das 10.000 reamostragens, recalculamos a diferença em acurácia balanceada. Usamos os percentis de 2,5% e 97,5% das diferenças reamostradas.

O **IC de 95% foi de −7,1 a +0,5 p.p.** A LDA ficou à frente na amostra. O intervalo inclui zero e a magnitude da diferença fica incerta. Como os modelos ficam fixos durante o bootstrap, o intervalo descreve a incerteza de reamostrar o teste **condicionada aos ajustes que já fizemos**. Esse cálculo não incorpora a variabilidade de treinar os modelos em outras amostras. [Tabela do bootstrap](../resultados/tabelas/pima_contraste.csv)

### 6.5 Limites da aplicação

O conjunto é histórico e restrito às participantes com registros completos. A glicose oral faz parte do contexto diagnóstico, e a documentação disponível deixa em aberto a relação temporal entre a medição registrada e a atribuição do rótulo. Para a apresentação, descrevam a tarefa como **classificação do rótulo histórico**. As estimativas se referem à classificação nessa amostra e nesse protocolo de avaliação. Para investigar o quanto os números dependiam da glicose, repetimos a comparação sem esse preditor.


## 7. Análises complementares para estudar

Estas verificações aprofundam a interpretação dos resultados principais. O código está em [`analise/suplemento.R`](../analise/suplemento.R) e as saídas estão no [índice dos resultados](../resultados/README.md).

### 7.1 Separar o efeito de correlação e variância

No cenário gaussiano complementar, mantivemos as médias fixas e testamos três mecanismos: mudar somente a correlação, somente as variâncias, ou ambas. Cada mecanismo foi avaliado em quatro intensidades entre 0,25 e 1, além da referência sem diferença. Usamos treinos de 20, 80 e 600, 50 repetições por contraste e 3.000 casos de teste por repetição.

Com 20 casos e intensidade máxima, a diferença média QDA − LDA foi de **−1,1 p.p.** ao alterar só a correlação, **−7,0 p.p.** ao alterar só as variâncias e **+2,8 p.p.** ao alterar ambas. É possível haver covariâncias distintas e a QDA ainda perder em treino pequeno. A magnitude e a maneira como as matrizes diferem importam.

Também calculamos uma **referência de Bayes** usando as médias e matrizes verdadeiras do gerador, prioris iguais e 10 mil novas observações por cenário. É uma estimativa do desempenho da regra ideal nas condições simuladas. O **erro de Monte Carlo** na tabela é o desvio-padrão das diferenças pareadas dividido pela raiz de 50. Ele descreve a precisão da média simulada diante do número finito de repetições. [Tabela do gradiente](../resultados/tabelas/simulacao_gradiente.csv)

### 7.2 Variar a priori e retirar glicose na Pima

| Glicose | Priori positiva | LDA, acurácia balanceada | QDA, acurácia balanceada |
| --- | ---: | ---: | ---: |
| Incluída | 34% | 75,1% | 71,9% |
| Excluída | 34% | 65,4% | 64,4% |
| Incluída | 50% | 76,4% | 70,9% |
| Excluída | 50% | 71,7% | 65,0% |

A retirada da glicose diminuiu a acurácia balanceada de ambos os modelos sob as duas escolhas de priori. Com glicose, aumentar a priori positiva de 34% para 50% elevou a sensibilidade de ambos e reduziu a especificidade. Na QDA, por exemplo, a sensibilidade passou de 56,9% a 61,5% e a especificidade de 87,0% a 80,3%. A análise quantifica quanto as previsões observadas dependem da variável e da regra de classificação. [Tabela de sensibilidade](../resultados/tabelas/pima_sensibilidade.csv)

### 7.3 Repartir a mesma amostra histórica

Juntamos os 532 casos e sorteamos 50 divisões estratificadas, mantendo o tamanho do treino e as contagens de cada classe. Em cada divisão, reajustamos LDA e QDA com glicose e prioris iguais. A diferença média QDA − LDA foi de **−1,9 p.p.**, com desvio-padrão de **1,8 p.p.** A QDA obteve maior acurácia balanceada em **7 de 50** divisões. As divisões reutilizam observações e servem para avaliar sensibilidade à partição dentro da mesma amostra. [Resumo das repartições](../resultados/tabelas/pima_reparticoes.csv)

### 7.4 Regularizar as covariâncias

A regularização aproxima a covariância de cada classe $S_k$ da covariância comum $S_{\text{comum}}$:

$$
S_k(\lambda)=(1-\lambda)S_k+\lambda S_{\text{comum}}.
$$

Com $\lambda=0$, temos QDA. Com $\lambda=1$, temos LDA. Os valores intermediários compartilham parte da informação entre classes. Testamos $\lambda \in \{0,0{,}25,0{,}50,0{,}75,1\}$ em cinco dobras do treino, com prioris iguais. A validação selecionou **$\lambda=0$**, com 73,75% de acurácia balanceada média, muito próximo dos 73,69% de $\lambda=1$. A configuração escolhida atingiu **70,9%** no teste. A experiência ilustra como escolher a regularização no treino e por que um vencedor na validação pode ter desempenho diferente no teste. [Grade de validação](../resultados/tabelas/pima_regularizacao_cv.csv) · [Resultado no teste](../resultados/tabelas/pima_regularizacao_teste.csv)

## 8. Como o código produz os resultados

| Etapa | Arquivo | O que faz |
| --- | --- | --- |
| Gerar ou carregar dados | [`01_dados.R`](../analise/01_dados.R) | Gera as classes sintéticas e carrega as partições fixas da Pima. |
| Ajustar e avaliar | [`02_modelos.R`](../analise/02_modelos.R) | Aplica os cinco classificadores, transforma os preditores de KNN e SVM com parâmetros do treino e calcula as métricas. |
| Executar os experimentos | [`03_experimentos.R`](../analise/03_experimentos.R) | Define sementes, amostras, repetições e a busca de hiperparâmetros na Pima. |
| Resumir e exportar | [`04_saidas.R`](../analise/04_saidas.R) | Calcula médias, desvios-padrão, contrastes e matrizes de confusão. Salva CSVs, figuras e versões de R e pacotes. |
| Conferir e diagnosticar | [`05_diagnosticos.R`](../analise/05_diagnosticos.R) | Verifica a QDA manual, calcula o intervalo bootstrap e descreve as covariâncias da Pima depois de colocar os preditores na escala comum do treino. |
| Executar tudo e renderizar | [`executar.R`](../analise/executar.R) · [`slides_qda.qmd`](slides_qda.qmd) | O primeiro reúne as etapas principais. O Quarto lê os resultados e gera o PDF usado na gravação. |

O código guarda sementes para repetir os sorteios. Os tempos medidos de ajuste e predição dependem da máquina e da resolução do relógio, e não incluem o custo da busca de hiperparâmetros. O foco dos slides é o desempenho preditivo.

Para reproduzir, instale os pacotes conforme o [README do repositório](../README.md). Na raiz, execute os comandos abaixo. O último usa Quarto e XeLaTeX com Beamer. Os slides e as tabelas publicadas permitem acompanhar o guia diretamente.

```sh
Rscript analise/executar.R
Rscript analise/suplemento.R
quarto render apresentacao/slides_qda.qmd
```

## 9. Ensaio pelos 12 slides

O quadro segue o [roteiro de gravação](README.md), com **9min20s de conteúdo e 40 segundos de margem**. Na abertura, os três dizem os nomes, mencionam a autorização do professor para o trio e registram a contribuição de cada integrante. Distribuam os blocos de modo que todos tenham uma fala de conteúdo.

| Tempo | Slides | O que explicar em voz alta |
| --- | --- | --- |
| 0:00–0:45 | 1–2 | Apresentem o trio e a pergunta. Expliquem por que comparar uma covariância comum com uma por classe e por que usar simulação e dados reais. |
| 0:45–2:30 | 3–4 | Percorram a regra da QDA em três ideias: priori, dispersão e distância ao centro. Mostrem que estimar uma matriz por classe permite uma fronteira quadrática e aumenta a contagem de 28 para 56 parâmetros de covariância. |
| 2:30–4:30 | 5–6 | Mostrem as regiões nas elipses e nas espirais. Identifiquem KNN, Naive Bayes e SVM como comparadores da disciplina. Expliquem o resultado dos círculos pelo raio e lembrem que KNN e SVM usaram hiperparâmetros fixos nas simulações 2D. |
| 4:30–6:15 | 7–8 | Comecem pelos dois regimes de covariância. Em $n=20$, são 10 casos por classe para sete preditores. Expliquem como ler QDA − LDA, o sinal da diferença e os traços de desvio-padrão. |
| 6:15–8:35 | 9–11 | Identifiquem a origem da Pima, treino, teste, cinco dobras e priori positiva de 34%. Expliquem a acurácia balanceada e usem os falsos negativos ou positivos para dar sentido às métricas. |
| 8:35–9:20 | 11–12 | Interpretem o intervalo da Pima e retomem a pergunta inicial. Mencionem a limitação da glicose e fechem com o que os cenários ensinaram sobre a escolha entre LDA e QDA. |

### Perguntas para praticar

**Por que a LDA é a comparação principal?** Com as duas versões gaussianas lado a lado, fica mais fácil entender como a escolha de estimar uma covariância por classe altera a fronteira e o desempenho. Os outros três métodos mostram o que acontece com regras diferentes de classificação.

**O termo “quadrática” descreve o quê?** A expressão que define a igualdade entre os escores pode conter termos de segundo grau nos preditores. A parte quadrática vem das matrizes diferentes que entram nas distâncias de Mahalanobis.

**Por que a QDA pode perder com covariâncias diferentes?** A estrutura pode favorecer uma fronteira quadrática, mas a estimativa de cada matriz ainda precisa de dados suficientes. O suplemento mostra inclusive um cenário de variâncias distintas no qual a QDA perde em média com 20 casos.

**Como a QDA foi bem em círculos e mal em espirais?** Uma regra quadrática radial separa o centro do anel. A espiral pede uma fronteira que acompanhe mais de uma volta. KNN e SVM radial tiveram vantagem nessa geometria.

**Como evitar que o teste influencie o ajuste?** Escolhemos os hiperparâmetros da Pima em cinco dobras internas ao treino. A padronização é estimada no subconjunto de ajuste de cada dobra. Só depois de escolher as configurações aplicamos os modelos finais ao teste.

**Qual a diferença entre o traço do slide 8 e o intervalo do slide 11?** O primeiro é a dispersão das diferenças entre repetições da simulação. O segundo é um intervalo obtido ao reamostrar, de forma pareada e estratificada, os casos de teste com os modelos já ajustados.

**O intervalo cruzar zero prova que os modelos são iguais?** O intervalo é compatível com diferenças de ambos os sinais. Demonstrar equivalência exigiria definir previamente uma margem de diferença considerada irrelevante e realizar uma análise apropriada para essa margem.

**Por que a LDA ficou à frente na Pima?** Os resultados mostram a vantagem observada nessa divisão e métrica. É plausível que estimar uma matriz comum ajude com um número limitado de casos por classe, mas a avaliação na Pima, isoladamente, não identifica a causa da diferença nem demonstra que as matrizes populacionais sejam iguais.

**A glicose implica vazamento de dados?** Sabemos que a glicose faz parte do contexto diagnóstico. A documentação deixa em aberto se a medição presente em cada linha foi usada para formar o próprio rótulo. Por isso delimitamos a aplicação ao rótulo histórico e mostramos as métricas também sem glicose.

**Qual é a conclusão para o vídeo?** “Nos cenários gaussianos estudados, estimar uma covariância por classe ajudou quando as matrizes eram diferentes e havia treino suficiente. As espirais mostraram o limite da fronteira quadrática. Na Pima, a LDA teve a maior acurácia balanceada observada, com um intervalo para a diferença que ainda inclui zero.”

### Checklist do vídeo e da entrega

- Usem o [PDF final dos slides](slides_qda.pdf) e confirmem no ensaio que o vídeo completo dura até 10 minutos.
- Confiram se o vídeo registra a contribuição de cada integrante e se os três têm uma fala.
- Publiquem o vídeo e testem o link sem sessão ou permissão prévia. O PDF de entrega deve trazer os nomes completos, o método e o link. Cada integrante envia o mesmo PDF no UFPR Virtual até o prazo do [enunciado](../instru%C3%A7oes/seminario_final.md).


## Referências e materiais de estudo

### Por onde começar

| Se você vai explicar… | Comece por aqui | O que praticar |
| --- | --- | --- |
| **Slides 1–4 · Fundamentos da QDA** | Capítulo 4 do ISL com R e aula de análise discriminante do I2ML. | Explique cada termo do escore e mostre por que o termo quadrático se cancela na LDA. |
| **Slides 5–8 · Fronteiras e tamanho do treino** | Exemplo visual do scikit-learn e capítulos 4 e 9 do ISL com R. | Compare elipses, círculos e espirais. Para cada um, diga qual característica da fronteira ajuda a separar as classes. |
| **Slides 9–12 · Pima, métricas e incerteza** | Manual do MASS para a Pima, vídeo sobre matriz de confusão e capítulo 5 do ISL com R. | Calcule a acurácia balanceada com a [matriz do projeto](../resultados/tabelas/pima_confusao.csv) e explique o que é reamostrado no nosso [bootstrap](../analise/05_diagnosticos.R). |

### Livros

- **James, G., Witten, D., Hastie, T. e Tibshirani, R. (2021). *An Introduction to Statistical Learning with Applications in R*, 2ª ed.** Comece pelo capítulo 4 para LDA, QDA, Naive Bayes e exemplos em R. Consulte o capítulo 5 para validação cruzada e bootstrap e o 9 para SVM. O capítulo 4 também ajuda a ligar os modelos gaussianos ao classificador de Bayes. [Livro no site dos autores](https://www.statlearning.com/) · [Laboratórios e slides da 2ª edição](https://www.statlearning.com/resources-second-edition)
- **Izbicki, R. e Santos, T. M. dos (2020). *Aprendizado de máquina: uma abordagem estatística*.** Livro gratuito em português. O capítulo 8 é um ponto de partida para revisar métodos de classificação e sua relação com o classificador de Bayes. [Página do livro e PDF](https://rafaelizbicki.com/ame/)
- **Hastie, T., Tibshirani, R. e Friedman, J. (2009). *The Elements of Statistical Learning*, 2ª ed.** A seção 4.3 aprofunda a análise discriminante, incluindo o caso quadrático e a regularização. Use para entender como estimar covariâncias separadas muda a regra de decisão. [Página do livro na Springer](https://doi.org/10.1007/978-0-387-84858-7)
- **Efron, B. e Tibshirani, R. J. (1993). *An Introduction to the Bootstrap*.** Referência para aprofundar a reamostragem e os intervalos bootstrap, incluindo o intervalo percentil. Para entender a adaptação pareada e estratificada do seminário, leia junto com a seção 6.4 deste guia. [Página do livro na editora](https://www.routledge.com/An-Introductionto-the-Bootstrap/Efron-Tibshirani/p/book/9780429246593)
- **Venables, W. N. e Ripley, B. D. (2002). *Modern Applied Statistics with S*, 4ª ed.** Referência para quem quer estudar análise de dados em R a partir do livro que acompanha o pacote MASS. [Página dos autores em Oxford](https://www.stats.ox.ac.uk/pub/MASS4/)

### Artigos

- **Friedman, J. H. (1989). *Regularized Discriminant Analysis*.** Leitura para aprofundar a ideia de estabilizar a estimativa de covariância na análise discriminante. Ajuda a contextualizar a combinação de um parâmetro usada na seção 7.4. [DOI](https://doi.org/10.1080/01621459.1989.10478752)
- **Smith, J. W., Everhart, J. E., Dickson, W. C., Knowler, W. C. e Johannes, R. S. (1988). *Using the ADAP Learning Algorithm to Forecast the Onset of Diabetes Mellitus*.** Fonte histórica citada pelo MASS. Consulte para entender a origem dos dados e o contexto da glicose. Para conferir variáveis e partições usadas no seminário, leia a documentação do MASS. [Artigo em acesso aberto](https://pmc.ncbi.nlm.nih.gov/articles/PMC2245318/)
- **Brodersen, K. H., Ong, C. S., Stephan, K. E. e Buhmann, J. M. (2010). *The Balanced Accuracy and Its Posterior Distribution*.** Explica por que a acurácia geral pode ser enganosa com classes desbalanceadas e motiva a acurácia balanceada. O artigo segue uma abordagem posterior para a incerteza. Nosso intervalo é o bootstrap descrito na seção 6.4. [DOI](https://doi.org/10.1109/ICPR.2010.764)

### Sites e documentação

- **Minitab · O que é análise discriminante quadrática?** Explicação curta em português para revisar o papel das covariâncias específicas por grupo. [Página em português](https://support.minitab.com/pt-br/minitab/help-and-how-to/statistical-modeling/multivariate/supporting-topics/discriminant-analysis/what-is-quadratic-discriminant-analysis/)
- **Penn State, STAT 505 · Discriminant Analysis.** Notas de aula com exemplos, prioris, probabilidades posteriores e avaliação da classificação. [Lição 10](https://online.stat.psu.edu/stat505/Lesson10)
- **scikit-learn · Linear and Quadratic Discriminant Analysis.** Traz a derivação pela regra de Bayes, a ligação entre QDA com covariâncias diagonais e Naive Bayes gaussiano e um exemplo com elipses e fronteiras de decisão. [Guia com exemplo visual](https://scikit-learn.org/stable/modules/lda_qda.html)
- **Documentação do MASS.** Use as páginas das funções para conferir os argumentos e as prioris. A documentação dos dados descreve a população, os preditores e as partições da Pima. [QDA](https://stat.ethz.ch/R-manual/R-devel/library/MASS/html/qda.html) · [LDA](https://stat.ethz.ch/R-manual/R-devel/library/MASS/html/lda.html) · [Pima](https://stat.ethz.ch/R-manual/R-devel/library/MASS/html/Pima.tr.html)
- **tidymodels, yardstick · Balanced accuracy.** Consulte a definição e os exemplos da métrica. No nosso caso binário, compare a fórmula com a média de sensibilidade e especificidade da seção 3. [Documentação](https://yardstick.tidymodels.org/reference/bal_accuracy.html)
- **tidymodels, rsample · V-Fold Cross-Validation.** Ajuda a visualizar a divisão entre ajuste e validação em cada dobra e o papel da estratificação. [Documentação](https://rsample.tidymodels.org/reference/vfold_cv.html)

### Vídeos e cursos

- **I2ML · Discriminant Analysis.** Aula focada em LDA e QDA para rever a diferença entre matrizes compartilhadas e específicas por classe. A página reúne o vídeo, os slides e um teste curto. [Aula e materiais](https://slds-lmu.github.io/i2ml/chapters/03_supervised_classification/03-05-classification-discranalysis/)
- **Statistical Learning with R · Curso complementar do ISL.** Procure os blocos de classificação, métodos de reamostragem e SVM. A playlist reúne teoria e sessões práticas em R. [Página do curso](https://www.statlearning.com/online-courses) · [Playlist](https://www.youtube.com/playlist?list=PLoROMvodv4rOzrYsAxzQyHb8n_RWNuS1e)
- **StatQuest · The Confusion Matrix.** Revisão visual de verdadeiros e falsos positivos e negativos. Depois de assistir, refaça a leitura das duas barras de erros do slide 11. [Vídeo](https://www.youtube.com/watch?v=Kdsp6soqA7o)
- **StatQuest · Bootstrapping Main Ideas.** Introdução visual à reamostragem com reposição e aos intervalos de confiança. Aplique a ideia ao seminário imaginando cada sorteio de um caso dentro de sua classe junto com as duas previsões. [Vídeo](https://www.youtube.com/watch?v=Xz0x-8-cgaQ)
