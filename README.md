# Análise Discriminante Quadrática (QDA)

Seminário final de **CE316 · Aprendizado Supervisionado**, Universidade Federal do Paraná (UFPR).

**Autores** — João Victor Pietchaki Gonçalves, Leonardo Eizo Sakai e Vinicius de Lima Santana.

[**Abrir os slides em PDF**](slides_qda.pdf) · [Consultar os resultados](resultados/) · [Ver o código dos experimentos](rodar_experimentos.R)

## Objetivo

Investigar quando estimar uma matriz de covariância por classe ajuda na classificação e em quais cenários a fronteira quadrática é insuficiente. A comparação inclui **QDA, LDA, Naive Bayes gaussiano, k-NN e SVM radial**.

### Desenho experimental

- **Simulações.** Quatro cenários — elipses com covariâncias diferentes, círculos concêntricos, espiral e classes com covariância comum. Cada cenário usa 20 repetições com 300 observações no treino e 3.000 no teste. Os métodos compartilham as mesmas partições em cada repetição.
- **Dados reais.** A base Pima do pacote `MASS` usa sua partição original, com 200 observações no treino e 332 no teste.
- **Avaliação.** Acurácia, acurácia balanceada, sensibilidade e especificidade. Os tempos de ajuste incluem a busca de hiperparâmetros quando aplicável.

### Principais resultados

| Cenário | Resultado |
|---|---|
| Elipses | A QDA obteve **85,0%** de acurácia média no teste. |
| Covariância comum | QDA e LDA tiveram acurácias médias próximas, **83,9%** e **84,0%**, respectivamente. |
| Espiral | A QDA obteve **60,9%**, enquanto k-NN e SVM radial chegaram a **99,9%** de acurácia média. |
| Pima | A LDA obteve a maior acurácia balanceada, **75,1%**, na partição avaliada. |

## Arquivos

| Local | Conteúdo |
|---|---|
| [slides_qda.pdf](slides_qda.pdf) | Apresentação final. |
| [slides_qda.qmd](slides_qda.qmd) | Fonte Quarto que gera a apresentação. |
| [funcoes.R](funcoes.R) | Geradores, classificadores, métricas e visualizações. |
| [rodar_experimentos.R](rodar_experimentos.R) | Script que executa os experimentos e salva os resultados. |
| [resultados/](resultados/) | Métricas, malhas de decisão e manifesto da execução. |
| [slides_figs/](slides_figs/) | Figuras geradas para a apresentação. |

## Reprodução

Execute os comandos na raiz do repositório. Para calcular os experimentos, use R com os pacotes `MASS`, `e1071`, `class`, `ggplot2`, `dplyr` e `tidyr`. Para gerar o PDF, instale também `knitr`, Quarto e uma distribuição TeX com XeLaTeX e Beamer.

**Renderizar com os resultados publicados.** Use um locale UTF-8 disponível no sistema. Em PowerShell no Windows:

```powershell
$env:LC_ALL = 'Portuguese_Brazil.utf8'
quarto render slides_qda.qmd
```

**Reexecutar os experimentos.** Escolha um diretório novo e use o mesmo valor de `QDA_RESULTADOS` para o cálculo e a renderização.

```powershell
$env:QDA_RESULTADOS = 'resultados-nova-rodada'
Rscript --vanilla rodar_experimentos.R
quarto render slides_qda.qmd
```

Em Linux e macOS, configure um locale UTF-8 disponível, use `export QDA_RESULTADOS=resultados-nova-rodada` e execute os mesmos comandos `Rscript` e `quarto`. Se `QDA_RESULTADOS` estiver ausente, o projeto abre `resultados/`. O manifesto verifica a correspondência entre os scripts e os arquivos usados nos slides.

## Referências

- James, Witten, Hastie e Tibshirani. *An Introduction to Statistical Learning with Applications in R*, 2ª ed., 2021, cap. 4.
- Hastie, Tibshirani e Friedman. *The Elements of Statistical Learning*, 2ª ed., 2009, cap. 4.
- Venables e Ripley. *Modern Applied Statistics with S*, 4ª ed., 2002. Base Pima no pacote `MASS`.

