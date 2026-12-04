# Resultados

- [Fronteiras dos quatro cenários](figuras/fronteiras.png) e [painéis do vídeo](figuras/fronteiras_video.png).
- [Acurácia balanceada por tamanho de treino](figuras/tamanho_amostral.png) e [diferenças pareadas QDA − LDA](tabelas/tamanho_contraste.csv).
- [Métricas na Pima](tabelas/pima_metricas.csv), [matrizes de confusão](tabelas/pima_confusao.csv) e [intervalo para a diferença QDA − LDA](tabelas/pima_contraste.csv).
- [Painel das covariâncias na escala comum do treino](figuras/pima_covariancias.png), [valores da matriz](tabelas/pima_covariancias_treino.csv) e [comparação da QDA manual com o MASS](tabelas/qda_manual_verificacao.csv).
- [Versões do R e dos pacotes](session-info.txt).

As tabelas de simulação registram médias e desvios-padrão entre repetições.

## Análises complementares

### Cenários gaussianos

A [grade de simulação](tabelas/simulacao_gradiente.csv) separa mudanças de correlação, de variância e das duas ao mesmo tempo. Em cada mecanismo, a intensidade percorre 0,25 a 1, mantendo as médias fixas. O cenário de referência tem covariâncias iguais. A acurácia balanceada de Bayes é estimada em 10 mil novas observações por cenário, com as médias e covariâncias verdadeiras. Cada contraste pareado usa 50 repetições. O erro de Monte Carlo é o desvio-padrão da diferença dividido pela raiz do número de repetições.

Com 20 observações de treino e intensidade máxima, a diferença QDA − LDA foi de −1,1 p.p. ao mudar só a correlação, −7,0 p.p. ao mudar só as variâncias e +2,8 p.p. ao mudar ambas. As diferenças dependem dos parâmetros escolhidos no gerador.

### Base Pima

- [Sensibilidade às prioris e à glicose](tabelas/pima_sensibilidade.csv). No split original, com prioris iguais e glicose, LDA e QDA obtiveram 76,4% e 70,9% de acurácia balanceada. Sem glicose e sob prioris empíricas, obtiveram 65,4% e 64,4%. Esta análise mede dependência da variável na tarefa observada.
- [Cinquenta partições estratificadas](tabelas/pima_reparticoes.csv). Os dois modelos foram reajustados em cada partição com prioris iguais e todos os preditores. A diferença média QDA − LDA foi de −1,9 p.p. e a QDA ganhou em 7 de 50. As partições reutilizam a mesma amostra. O desvio-padrão descreve sensibilidade às divisões e não é um intervalo de confiança.
- [Grade de regularização no treino](tabelas/pima_regularizacao_cv.csv) e [desempenho no teste](tabelas/pima_regularizacao_teste.csv). Com prioris iguais, combinamos a covariância de cada classe com a matriz comum na proporção `lambda` e selecionamos o peso em cinco dobras estratificadas do treino. A grade inclui QDA (`lambda = 0`) e LDA (`lambda = 1`). A configuração selecionada foi `lambda = 0`, com 70,9% de acurácia balanceada no teste. É uma análise de regularização em um parâmetro, baseada na ideia discutida por [Friedman (1989)](https://doi.org/10.1080/01621459.1989.10478752).
