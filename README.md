# Análise Discriminante Quadrática (QDA)

Seminário final de **Aprendizado Supervisionado · UFPR**. A pergunta é quando estimar uma matriz de covariância por classe melhora a classificação o suficiente para justificar o maior número de parâmetros.

- [Slides em PDF](apresentacao/slides_qda.pdf) e [fonte Quarto](apresentacao/slides_qda.qmd)
- [Scripts em R](analise/) e [resultados](resultados/)
- [Descrição da base Pima](dados/)

## Reproduzir

Da raiz do repositório, instale os pacotes necessários no R.

```r
install.packages(c("MASS", "class", "e1071", "ggplot2", "scales", "knitr", "rmarkdown"))
```

Com R, Quarto e uma distribuição LaTeX com XeLaTeX e Beamer disponíveis, execute no terminal.

```sh
Rscript analise/executar.R
quarto render apresentacao/slides_qda.qmd
```

O primeiro comando recria as tabelas e as figuras. O segundo lê essas saídas e gera `apresentacao/slides_qda.pdf`. As saídas usadas pelos slides estão no repositório, então é possível renderizar novamente após editar apenas o texto.

## Desenho experimental

| Bloco | Comparação |
| --- | --- |
| Geometrias em 2D | Elipses, círculos concêntricos, espirais e uma configuração gaussiana com covariância igual. Compara LDA, QDA, Naive Bayes gaussiano, KNN e SVM radial em 20 repetições por cenário, com 300 observações de treino e 3.000 de teste. |
| Tamanho amostral | Duas classes balanceadas e sete preditores sob covariâncias iguais ou diferentes. LDA, QDA e Naive Bayes em 50 repetições por condição, com tamanhos totais de treino de 20, 40, 80, 150, 300 e 600 e 3.000 casos de teste. |
| Base Pima | Compara os cinco classificadores usando as mesmas partições de MASS, com 200 observações de treino e 332 de teste. KNN e SVM radial usam validação cruzada estratificada de cinco dobras somente no treino. |

Para cada comparação, os modelos usam os mesmos dados. O desfecho principal é a acurácia balanceada, definida como a média da sensibilidade e da especificidade. Também são calculadas acurácia, sensibilidade e especificidade. Nos dados simulados, a dispersão entre repetições é descrita pelo desvio-padrão.

## Referências

- James, Witten, Hastie e Tibshirani (2021). *An Introduction to Statistical Learning*, 2ª ed., cap. 4. [Livro e materiais](https://www.statlearning.com/).
- MASS. [Documentação de Pima.tr e Pima.te](https://www.quantargo.com/help/r/latest/packages/MASS/7.3-54/Pima.tr).
