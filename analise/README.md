# Análise em R

Execute `Rscript analise/executar.R` na raiz do projeto.

| Bloco | Treino e teste | Métodos |
| --- | --- | --- |
| Fronteiras em 2D | 300 casos de treino, 3.000 de teste, 20 repetições por cenário | LDA, QDA, Naive Bayes, KNN e SVM radial |
| Tamanho amostral | Treinos de 20, 40, 80, 150, 300 e 600 casos, 3.000 de teste, 50 repetições por condição | LDA, QDA e Naive Bayes, com sete preditores e covariâncias iguais ou diferentes |
| Pima | 200 casos de treino e 332 de teste nas partições do MASS | Os cinco classificadores |

Os modelos usam o mesmo treino e teste dentro de cada repetição. No segundo bloco, cada regime compartilha o teste entre tamanhos de treino dentro da repetição. Os treinos são gerados separadamente. No regime de covariâncias diferentes, a segunda classe tem sinal oposto na correlação dos dois primeiros preditores e maior variância em três outros.

Na simulação em 2D, KNN usa `k = 15` e SVM radial usa `C = 2` e `gamma = 1/p`. Na Pima, os dois modelos usam as mesmas cinco dobras estratificadas, com padronização recalculada a cada dobra. A seleção usa a acurácia balanceada média de validação. A tabela de dobras registra as contagens por classe, sem rótulos individuais.

A acurácia balanceada é a média da sensibilidade e da especificidade. Na Pima, o bootstrap pareado reamostra os casos de teste separadamente em cada classe. O intervalo é condicionado aos modelos já ajustados.

`05_diagnosticos.R` adapta a QDA manual de Leonardo e compara as classes preditas com as de `MASS::qda()`. Os tempos registrados descrevem esta execução. O custo de busca de hiperparâmetros fica fora da medição.

## Análises complementares

Execute `Rscript analise/suplemento.R` na raiz. O script reproduz o gradiente de covariância com sementes fixas, a referência de Bayes, as verificações de sensibilidade com e sem glicose, as 50 partições estratificadas da Pima e a seleção do peso de regularização no treino. As tabelas registram resultados agregados.

Na QDA, a matriz de covariância amostral da classe k tem posto de no máximo n_k − 1. Para invertê-la no caso usual, cada classe precisa de mais observações que preditores e as colunas não podem ter dependência linear exata. A diferença entre dois escores da LDA é linear porque ambos usam a mesma covariância e os termos quadráticos em x e de log-determinante se cancelam. Com prioris iguais, o escore binário dá o mesmo peso às classes, como faz a acurácia balanceada.
