# Seminário de Análise Discriminante Quadrática

`slides_qda.pdf` é a apresentação. `funcoes.R` contém os geradores, os classificadores e a avaliação. `rodar_experimentos.R` gera os arquivos lidos por `slides_qda.qmd`.

## Requisitos

R com `MASS`, `e1071`, `class`, `ggplot2`, `dplyr`, `tidyr` e `knitr`. A renderização usa Quarto, XeLaTeX, Beamer e as dependências LaTeX já instaladas. Use um locale UTF-8 e execute os comandos desta pasta.

## Renderizar com os resultados publicados

No Windows, use um locale UTF-8 reconhecido pela instalação do R. Esta configuração foi testada em PowerShell com R, Quarto e XeLaTeX no `PATH`:

```powershell
$env:LC_ALL = 'Portuguese_Brazil.utf8'
quarto render slides_qda.qmd
```

Em Linux ou macOS, escolha um locale UTF-8 disponível antes de executar `quarto render slides_qda.qmd`. O Quarto verifica a assinatura dos scripts e de todos os arquivos da rodada.

## Reexecutar os experimentos

Escolha um diretório com nome novo. Use o mesmo valor de `QDA_RESULTADOS` no cálculo e na renderização.

```powershell
$env:LC_ALL = 'Portuguese_Brazil.utf8'
$env:QDA_RESULTADOS = 'resultados-nova-rodada'
Rscript --vanilla rodar_experimentos.R
quarto render slides_qda.qmd
```

Sem `QDA_RESULTADOS`, o caminho padrão é `resultados`. Aguarde o runner concluir e gravar `meta.rds`. O manifesto registra as versões e os hashes daquela rodada.

## Protocolo

- Simulados com 20 pares de treino e teste independentes por cenário. Todos os métodos são avaliados nos mesmos pares.
- k-NN com padronização dentro de cada divisão leave-one-out. SVM radial com busca por validação cruzada de cinco partes. A LDA é referência linear nas tabelas.
- Pima com a partição original do MASS. Os modelos dos gráficos com glicose e IMC foram ajustados separadamente.
- O tempo de ajuste inclui a busca de hiperparâmetros quando aplicável. Operações rápidas são medidas em lotes. A tabela apresenta mediana e intervalo interquartil em milissegundos. Compare os valores no contexto desta máquina e deste protocolo.
