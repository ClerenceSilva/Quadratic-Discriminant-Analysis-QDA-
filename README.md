# Análise Discriminante Quadrática (QDA)

Repositório do seminário final de **Aprendizado Supervisionado**. O objetivo é explicar a regra de classificação da QDA e ilustrar sua aplicação a um problema de classificação. A comparação com a Análise Discriminante Linear (LDA) ajuda a discutir o efeito de estimar uma matriz de covariância para cada classe.

## Onde colocar cada material

| Pasta | Conteúdo |
| --- | --- |
| [`analise/`](analise/) | Scripts em R para preparação, ajuste e avaliação dos modelos. |
| [`dados/`](dados/) | Origem da base, descrição das variáveis e instruções para obtenção. |
| [`resultados/`](resultados/) | Gráficos e tabelas gerados pela análise. |
| [`apresentacao/`](apresentacao/) | Arquivo-fonte dos slides e versão final exportada. |

## Roteiro do seminário

1. Definir o problema de classificação, a variável resposta e os preditores.
2. Apresentar a regra de decisão da QDA, seus pressupostos e a diferença em relação à LDA.
3. Descrever a base e separar treino e avaliação. Ajustar o pré-processamento usando os dados de treino.
4. Ajustar QDA e LDA com as mesmas partições e comparar os classificadores com as mesmas métricas.
5. Interpretar os erros por classe e discutir as limitações da QDA quando há poucos exemplos por classe ou forte colinearidade.

A escolha da base, os scripts e os slides serão registrados nas pastas conforme o trabalho avançar.
