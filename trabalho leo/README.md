# Seminário de QDA

Versão de Leonardo Eizo Sakai revisada para o seminário de Aprendizado Supervisionado da UFPR. Os slides principais vão até a conclusão. O apêndice reúne detalhes para consulta após o vídeo.

- [Slides em PDF](slides_qda.pdf)
- [Fonte Quarto](slides_qda.qmd)
- [Funções dos modelos](funcoes.R)
- [Experimentos complementares](analises_complementares.R)
- [Resultados em RDS](resultados/)

## Reprodução

Use R, Quarto e XeLaTeX com Beamer. A partir desta pasta, instale os pacotes no R.

```r
install.packages(c("MASS", "class", "e1071", "ggplot2", "dplyr", "tidyr", "knitr", "rmarkdown"))
```

```sh
Rscript rodar_experimentos.R
quarto render slides_qda.qmd
```

O primeiro comando refaz todos os experimentos com sementes fixas. O segundo checa os hashes das fontes usados na execução e gera as figuras e o PDF. É possível recompilar com as saídas versionadas desde que o conteúdo e a codificação dos scripts estejam preservados. Os tempos são medições locais e podem variar entre execuções.

## Como ler os resultados

- **Simulações.** Todos os métodos veem os mesmos dados em cada repetição. A classe B é positiva. As diferenças pareadas usam as 20 repetições simuladas. A comparação de regime usa 40 repetições para cada combinação de tamanho do treino e número de preditores.
- **Pima.** A análise principal conserva a partição original do MASS. O bootstrap estratificado reamostra as predições emparelhadas no teste, mantendo os modelos fixos. A validação cruzada aninhada de 5 dobras e 3 repetições sobre os 532 registros completos é uma verificação complementar com outro tamanho de treino. O desempenho com e sem glicose descreve uma análise de sensibilidade. [Documentação do MASS](https://search.r-project.org/CRAN/refmans/MASS/html/Pima.tr.html)
- **Probabilidades.** AUC, Brier e log-loss são calculados para QDA e LDA no teste original. O limiar 0,35 é ilustrativo. O desempenho diagnóstico exigiria um protocolo e validação próprios.
- **Tempos.** O fluxo inclui a busca quando aplicável. O ajuste final usa hiperparâmetros já escolhidos. A predição usa modelos ajustados. As três medidas vêm de lotes com aquecimento e duração acumulada de pelo menos 0,20 s.
- **Arquivos.** `sim.rds` guarda resultados por repetição. `evidencias.rds` guarda o experimento de regime, a referência de Bayes e as verificações das implementações manuais. `pima_res.rds` guarda predições, hiperparâmetros, contrastes, métricas, diagnóstico de distribuição e validação cruzada. `res_custo.rds` guarda os tempos por tamanho de treino e repetição. `meta.rds` registra a sessão e os hashes das fontes.
