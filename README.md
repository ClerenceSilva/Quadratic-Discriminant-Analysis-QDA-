# Análise Discriminante Quadrática

Seminário final de Aprendizado Supervisionado, UFPR  
Vinicius de Lima Santana · João Victor Pietchaki Gonçalves · Leonardo Eizo Sakai

Investigamos como as diferenças entre covariâncias e o tamanho do treino afetam a comparação entre QDA e LDA nos cenários simulados. Comparamos com a LDA em dados simulados e na base Pima. KNN, SVM radial e Naive Bayes gaussiano completam a comparação.

- [Slides para o vídeo](apresentacao/slides_qda.pdf) e [roteiro de falas](apresentacao/roteiro_falas_qda.md)
- [Scripts em R](analise/) e [resultados](resultados/)
- [Origem e descrição da base Pima](dados/)

## Reprodução

Instale os pacotes no R.

```r
install.packages(c("MASS", "class", "e1071", "ggplot2", "scales", "knitr", "rmarkdown"))
```

Com R, Quarto e XeLaTeX com Beamer disponíveis, execute da raiz do repositório.

```sh
Rscript analise/executar.R
Rscript analise/suplemento.R
quarto render apresentacao/slides_qda.qmd
```

O primeiro comando gera os resultados usados no vídeo. O segundo reproduz as análises complementares. O terceiro compila o PDF. As saídas usadas nos slides também estão disponíveis no repositório.

A [versão inicial de Leonardo Eizo Sakai](qda/) reúne os slides originais e as funções em R. A [apresentação final do grupo](apresentacao/) usa o pipeline em `analise/`.
