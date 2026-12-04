# Resultados dos experimentos

Os arquivos desta pasta alimentam as tabelas e os gráficos da [apresentação](../slides_qda.pdf).

| Arquivo | Conteúdo |
|---|---|
| `dados.rds` | Amostras usadas nas figuras dos quatro cenários simulados. |
| `malhas.rds` | Predições na grade e acurácias de treino dos métodos mostrados nos gráficos. |
| `sim.rds` | Métricas e tempos por cenário, repetição e método. |
| `pima_res.rds` | Métricas e tempos na partição de teste da base Pima. |
| `res_custo.rds` | Medições por tamanho do conjunto de treino. |
| `meta.rds` | Versões do ambiente, hashes dos scripts e assinatura dos arquivos. |

Para examinar as tabelas no R, execute a partir da raiz:

```r
readRDS("resultados/pima_res.rds")
head(readRDS("resultados/sim.rds"))
```

