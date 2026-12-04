# Dados

## Base Pima

O pipeline lê `MASS::Pima.tr` (200 linhas) e `MASS::Pima.te` (332 linhas) diretamente do pacote. Cada linha representa uma mulher de origem Pima de 21 anos ou mais, em uma amostra histórica da região de Phoenix, Arizona. O MASS reúne 532 registros completos após excluir o preditor insulina sérica, que tinha muitos valores ausentes. O desfecho `type`, chamado de `classe` no código, tem níveis `No` e `Yes`. A classe positiva é `Yes`.

| Campo | Descrição |
| --- | --- |
| `npreg` | Número de gestações |
| `glu` | Concentração de glicose no teste oral |
| `bp` | Pressão arterial diastólica (mmHg) |
| `skin` | Espessura da dobra cutânea tricipital (mm) |
| `bmi` | Índice de massa corporal (kg/m²) |
| `ped` | Medida de histórico familiar de diabetes |
| `age` | Idade em anos |

As partições do pacote contêm os casos completos descritos na [documentação do conjunto](https://cran.r-project.org/web/packages/MASS/refman/MASS.html#Pima.tr).

## Simulações

Os dados sintéticos são criados em memória pelos geradores em [`analise/01_dados.R`](../analise/01_dados.R). As sementes e os tamanhos de amostra são definidos em [`analise/03_experimentos.R`](../analise/03_experimentos.R).
