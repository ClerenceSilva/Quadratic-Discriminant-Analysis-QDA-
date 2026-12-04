# Resultados

- [`figuras/`](figuras/) contém as fronteiras de LDA e QDA e as curvas de desempenho por tamanho amostral.
- [`tabelas/`](tabelas/) contém as métricas resumidas, o contraste pareado entre QDA e LDA e as saídas da aplicação Pima.

`Rscript analise/executar.R` também gera as métricas por repetição, um registro do ambiente de execução e as saídas de apoio à análise. Os CSVs armazenam proporções entre zero e um, exceto o contraste entre QDA e LDA, expresso em pontos percentuais. As colunas com sufixo `_dp` contêm desvios-padrão entre repetições.
