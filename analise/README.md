# Análise em R

Rode `Rscript analise/executar.R` da raiz. O script carrega os módulos em ordem e executa todos os experimentos.

| Arquivo | Responsabilidade |
| --- | --- |
| `01_dados.R` | Gera os cenários simulados e carrega as partições Pima do pacote MASS. |
| `02_modelos.R` | Ajusta e prevê com os cinco classificadores, calcula métricas e seleciona hiperparâmetros por validação cruzada. |
| `03_experimentos.R` | Executa as simulações e a aplicação. Cada bloco tem uma semente própria. |
| `04_saidas.R` | Resume as repetições e exporta tabelas, figuras e versões do ambiente. |

Nas simulações bidimensionais, KNN usa `k = 15` e a SVM radial usa `C = 2` e `gamma = 1/p`. Na base Pima, os dois métodos usam as mesmas cinco dobras estratificadas de treino e são selecionados pela acurácia balanceada média. Em cada ajuste, inclusive dentro das dobras, a padronização usa somente o subconjunto de treino correspondente.

No experimento gaussiano, ambas as classes são simuladas com médias opostas. O regime de covariâncias iguais usa correlação 0,75 entre os dois primeiros preditores em ambas as classes. No regime de covariâncias diferentes, a segunda classe usa correlação −0,75 nesse par e tem maior variância em três outros preditores. Cada repetição gera um teste independente do treino, compartilhado entre tamanhos amostrais e modelos dentro do regime. Os treinos são gerados separadamente para cada tamanho.

Os tempos registrados separam ajuste e predição e excluem o tempo da validação cruzada. São medições de tempo decorrido dependentes da máquina e da resolução do relógio. No KNN, boa parte do custo aparece na predição.
