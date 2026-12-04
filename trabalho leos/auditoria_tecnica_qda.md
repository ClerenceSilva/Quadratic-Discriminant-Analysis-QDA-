# Auditoria técnica da QDA

Escopo — pasta `trabalho leos` na `main`, commit [`0f5e57f`](https://github.com/ClerenceSilva/Quadratic-Discriminant-Analysis-QDA-/tree/0f5e57f8bf515964464c06dbe2f1c203c67bcc42/trabalho%20leos). Foram inspecionados `funcoes.R`, `rodar_experimentos.R`, `slides_qda.qmd` e a integração com os RDS e o PDF. Os trechos a seguir são correções propostas. A coluna de evidência distingue o que foi executado do que foi deduzido pela leitura.

## 1. Erros críticos e bloqueios de execução

Nenhum erro crítico foi confirmado no fluxo com os dados do seminário e o ambiente configurado. O comando de renderização padrão falhou no Windows testado. A nova execução isolada reproduziu exatamente as quatro métricas das 320 linhas simuladas e das quatro linhas de Pima. O estudo adicional de custo por tamanho reproduziu as quatro métricas das suas 48 linhas. Também reproduziu as coordenadas e classes da malha de 800.000 pontos acumulados nos cinco gráficos. A comparação foi por método e repetição, usando a posição dos quatro cenários para isolar a falha de codificação descrita abaixo.

### 1.1 Alto — O ambiente padrão falha na renderização e pode mudar os nomes dos cenários

**Onde:** `slides_qda.qmd:11–21, 82–85, 139–147 e 226–233` e `rodar_experimentos.R:20`.

**Evidência:** `quarto render slides_qda.qmd` falhou na detecção de ferramentas de recorte do TeX Live, após erro de acesso ao registro do Windows e avisos de locale. A renderização dos mesmos dados com XeLaTeX, figuras PNG, instalação automática desabilitada e locale UTF-8 produziu o PDF de 20 slides. Em execução direta do R, `LC_ALL=C.UTF-8` não era aceito neste Windows. Testei as opções do Quarto via `-M` e o locale via PowerShell. Comparando a lista regenerada com a publicada, as observações coincidiam, mas três nomes acentuados dos cenários saíram diferentes. No gráfico do slide 6, `factor(cenario, levels = names(cenarios))` converteu três nomes incompatíveis em `NA` no teste com os dados regenerados sob o locale problemático. A camada de facetas passa a receber esses três cenários com o mesmo rótulo ausente. A igualdade dos nomes foi confirmada usando locale aceito e leitura da fonte em UTF-8.

**Correção:** documentar os dois comandos, fixar as opções do Quarto testadas e usar UTF-8 antes de carregar os scripts. XeLaTeX e os pacotes de TeX precisam estar instalados. Para evitar artefatos com nomes corrompidos, usar o mesmo início no runner e no primeiro chunk do Quarto.

```yaml
format:
  beamer:
    pdf-engine: xelatex
    fig-format: png
    latex-auto-install: false
    # Manter as demais opções existentes.
```

```r
if (!l10n_info()[["UTF-8"]]) {
  stop("Use um locale UTF-8 aceito pelo sistema antes de executar.")
}
source("funcoes.R", encoding = "UTF-8")
```

```powershell
# Windows testado, no diretório trabalho leos, com R e Quarto no PATH.
$env:LC_ALL = 'Portuguese_Brazil.utf8'
Rscript --vanilla rodar_experimentos.R
quarto render slides_qda.qmd
```

Usar `requireNamespace(p, quietly = TRUE)` em cada entrada para diagnosticar pacotes ausentes antes dos cálculos. O runner precisa de `MASS, e1071, class, ggplot2, dplyr, tidyr`. O documento também usa `knitr`. Em Linux/macOS, escolher um locale UTF-8 instalado localmente.

## 2. Erros importantes

### 2.1 Alto — O cache permite misturar rodadas e reatribuir a origem dos resultados

**Onde:** `rodar_experimentos.R:22–39, 46–68 e 77–88` e `slides_qda.qmd:139–147`.

**Causa:** a única chave do cache é a existência do arquivo. Alterar uma semente, o código ou os dados das figuras deixa os RDS antigos aparentemente válidos. A malha depende de `dados.rds`, mas a rotina aceita o arquivo de malha anterior mesmo depois de regenerar seus dados de entrada. O runner escreve `meta.rds` ao final inclusive após reaproveitar arquivos. O slide verifica existência, depois confia no conteúdo.

**Evidência:** MD5 registrado para `funcoes.R`: `00f7586953cac298e564536f4c7d5418`. MD5 dos bytes auditados: `5e3291f8cab82f0e2b05bdc1971f6255`. A reexecução confirmou as métricas e fronteiras publicadas. Em uma cópia descartável, acrescentei um comentário a `funcoes.R` e rodei o script novamente. Ele pulou os cinco experimentos, preservou os cinco RDS byte a byte e substituiu o hash no manifesto. Isso demonstra que o registro pode passar a atribuir saídas antigas ao código novo.

**Correção:** gerar cada rodada em uma pasta nova, gravar o manifesto apenas depois dos cinco experimentos e fazer o Quarto ler essa mesma pasta. O caminho pode ser compartilhado via `QDA_RESULTADOS`, com padrão `resultados` para manter a convenção. No runner, substituir o bloco `FORCAR`, a criação e a função `executar`. No salvamento de `meta.rds`, usar `pasta` e adicionar a assinatura dos dois scripts ao objeto já gravado. Exigir a assinatura na próxima geração de artefatos, pois o cache histórico possui apenas o MD5 de `funcoes.R`.

```r
pasta <- Sys.getenv("QDA_RESULTADOS", unset = "resultados")
if (!dir.create(pasta, recursive = TRUE, showWarnings = FALSE)) {
  stop("Escolha uma pasta nova para QDA_RESULTADOS: ", pasta)
}

executar <- function(arquivo, fun) {
  resultado <- fun()
  saveRDS(resultado, file.path(pasta, arquivo))
  resultado
}
# No manifesto, incluir:
scripts_md5 <- tools::md5sum(c("funcoes.R", "rodar_experimentos.R"))
# Registrar scripts_md5 junto de data, R e pacotes em file.path(pasta, "meta.rds").
```

```r
# Em slides_qda.qmd, antes de ler as tabelas e malhas da nova rodada.
pasta <- Sys.getenv("QDA_RESULTADOS", unset = "resultados")
meta <- readRDS(file.path(pasta, "meta.rds"))
esperado <- tools::md5sum(c("funcoes.R", "rodar_experimentos.R"))
if (anyNA(esperado) || !identical(meta$scripts_md5, esperado)) {
  stop("Resultados incompatíveis com este código. Regenere a rodada.")
}
ler <- function(x) readRDS(file.path(pasta, x))
```

O manifesto final funciona como sinal de rodada completa. Usar uma pasta própria por execução também impede que dois processos escrevam sobre os mesmos RDS. A proposta de integração do manifesto foi revisada por leitura.

### 2.2 Alto — Métricas podem aceitar resultados impossíveis como se fossem válidos

**Onde:** `funcoes.R:256–267`.

**Evidência:** usei `metricas(c("X", "B"), factor(c("A", "B")))` e obtive 100% em todas as métricas. A classe desconhecida `X` vira uma previsão negativa. Um vetor unitário é reciclado para um teste maior. Com uma classe observada, sensibilidade ou especificidade pode resultar em `NaN`. Uma terceira classe é incorporada silenciosamente ao grupo negativo. As entradas padrão com A/B e No/Yes passaram.

**Correção:** validar contrato antes da contagem. Manter o corpo que calcula VP, VN, FP, FN e as quatro métricas depois da validação. O trecho foi testado com entradas válidas, vetor curto, classe desconhecida, NA, classe ausente e três classes.

```r
metricas <- function(pred, real, positiva = levels(real)[2L]) {
  if (!is.factor(real) || nlevels(real) != 2L || !length(real) ||
      length(pred) != length(real) || !is.null(dim(pred)) ||
      anyNA(real) || anyNA(pred)) {
    stop("Forneça vetores pareados, sem NA, com resposta binária.")
  }
  if (length(positiva) != 1L || !positiva %in% levels(real) ||
      !all(pred %in% levels(real)) || any(table(real) == 0L)) {
    stop("Use classes válidas e inclua as duas classes no teste.")
  }
  pos <- real == positiva
  prev <- pred == positiva
  vp <- sum(prev & pos)
  vn <- sum(!prev & !pos)
  sens <- vp / sum(pos)
  espec <- vn / sum(!pos)
  c(acuracia = (vp + vn) / length(real),
    acuracia_bal = (sens + espec) / 2,
    sensibilidade = sens,
    especificidade = espec)
}
```

### 2.3 Moderado — O k-NN vê a observação de validação durante a padronização

**Onde:** `funcoes.R:154–160, 180–183`.

**Causa:** `class::knn.cv()` exclui a linha no cálculo dos vizinhos, mas a matriz já foi padronizada com todas as linhas. No cálculo de distâncias, subtrair a mesma média dos dois pontos se cancela. Usar desvios ajustados com a linha de validação pode mudar a contribuição relativa dos preditores. O teste externo permanece separado.

**Evidência:** na amostra da espiral, retirar a observação com maior `x1` alterou os desvios de aproximadamente 4,150/4,150 para 4,125/4,155. O LOOCV estrito selecionou `k = 3`, o mesmo valor do original na amostra de 300 pontos testada. Também reproduzi avisos com `k > n − 1` em um treino de seis linhas e erro com preditor constante. A mudança de `k` no restante do benchmark ainda precisa ser medida. [Documentação de knn.cv](https://search.r-project.org/CRAN/refmans/class/html/knn.cv.html)

**Correção:** fazer a padronização dentro de cada treinamento interno. Depois de escolher `k`, reaproveitar o treino padronizado completo na predição. O seletor abaixo passou no teste de LOOCV e rejeitou treino pequeno e escala zero. A implementação explícita deve ser cronometrada antes de atualizar a tabela de tempos.

```r
selecionar_k <- function(x, y, ks = c(3, 5, 7, 11, 15, 21)) {
  x <- as.matrix(x)
  ks <- ks[ks < nrow(x)]
  if (!length(ks)) stop("Treino insuficiente para a grade de k.")
  acertos <- vapply(seq_len(nrow(x)), function(i) {
    tr <- x[-i, , drop = FALSE]
    centro <- colMeans(tr)
    escala <- apply(tr, 2L, sd)
    if (any(!is.finite(escala) | escala <= 0)) {
      stop("Preditor constante ou inválido no treino interno do k-NN.")
    }
    z <- scale(tr, center = centro, scale = escala)
    va <- scale(x[i, , drop = FALSE], center = centro, scale = escala)
    vapply(ks, function(k) class::knn(z, va, y[-i], k = k) == y[i],
           logical(1))
  }, logical(length(ks)))
  ks[which.max(rowMeans(matrix(acertos, nrow = length(ks))))]
}
# No bloco k-NN de ajustar(), preservando centro e escala já calculados:
list(centro = centro, escala = escala, treino_z = Z,
     k = selecionar_k(treino[vars], treino$classe))
# Em predizer(), usar train = o$treino_z na chamada class::knn().
```

### 2.4 Moderado — O ajuste recebe entradas inválidas e falha tarde

**Onde:** `funcoes.R:18–32, 56–60, 74–125, 145–171 e 174–186`.

**Evidência:** abaixo de quatro pontos, `gerar_elipses(3)` quebrou porque `MASS::mvrnorm(1, …)` retornou vetor. Colinearidade exata levou a erro de inversão na QDA manual apenas em `predict()`. No mesmo caso, `MASS::qda()` rejeitou o ajuste por posto deficiente. Variância zero no Naive Bayes devolveu duas previsões `NA`. A previsão manual com uma linha e um preditor passou para QDA e Naive Bayes. Resposta em texto, fator com níveis vazios, dados sem colunas, NA e colunas não numéricas foram inspecionados como incompatíveis com o contrato em `funcoes.R:140`.

**Correção:** validar os preditores, as classes observadas e o número de linhas na entrada. Adicionar nas funções manuais e em `ajustar()` ou compartilhar a validação entre as três. Checar a variância no Naive Bayes antes de salvar o objeto. Na QDA manual, usar Cholesky no ajuste e resolver o sistema triangular em predição. Isso antecipa o erro e evita montar a inversa em cada lote. Para os geradores pequenos, exigir `n` inteiro e `n >= 2` e preservar as dimensões na montagem. A validação do Naive Bayes e a conversão de vetor em matriz foram executadas. Conferi o cálculo com Cholesky contra a forma com a inversa em 100 pontos. A maior diferença absoluta foi de 2,7 × 10⁻¹⁵. O contrato compartilhado e a integração da versão Cholesky são propostas.

```r
validar_treino <- function(treino) {
  if (!is.data.frame(treino) || !nrow(treino) ||
      anyDuplicated(names(treino)) || !"classe" %in% names(treino)) {
    stop("Forneça um data.frame de treino com a coluna classe.")
  }
  y <- treino$classe
  x <- treino[setdiff(names(treino), "classe")]
  if (!length(x) || !all(vapply(x, is.numeric, logical(1))) ||
      any(!is.finite(as.matrix(x))) || !is.factor(y) ||
      nlevels(y) < 2L || anyNA(y) || any(table(y) < 2L)) {
    stop("Treino inválido: use preditores numéricos finitos e duas ou mais linhas por classe.")
  }
  invisible(treino)
}
# Em nb_manual(), depois de nomear par e antes de montar o objeto:
for (k in names(par)) {
  desvios <- par[[k]]$sd
  if (any(!is.finite(desvios) | desvios <= 0)) {
    stop("Naive Bayes: variância nula ou indefinida na classe ", k)
  }
}
# Em qda_manual(), substituir a lista dentro de lapply():
R <- tryCatch(chol(cov(Xk)), error = function(e) {
  stop("QDA: covariância singular ou indefinida na classe ", k)
})
list(mu = colMeans(Xk), R = R, logdet = 2 * sum(log(diag(R))),
     pi = mean(y == k))
# Em predict.qda_manual(), substituir o cálculo dentro de sapply():
Xc <- sweep(X, 2L, p$mu)
Z <- forwardsolve(t(p$R), t(Xc))
-0.5 * p$logdet - 0.5 * colSums(Z^2) + log(p$pi)

# No início de .monta(), após validar n no gerador:
if (is.null(dim(m1))) m1 <- matrix(m1, nrow = 1L)
if (is.null(dim(m2))) m2 <- matrix(m2, nrow = 1L)
```

Em `predizer()`, verificar a presença das colunas `modelo$vars` antes de selecioná-las. Validar tipos e finitude como no treino. Para zero linhas, retornar `factor(character(), levels = levels(modelo$treino$classe))`, preservando o tipo de saída.

### 2.5 Moderado — Os dados simulados mudam se mudar a lista de métodos

**Onde:** `funcoes.R:282–299`.

**Evidência:** com a mesma semente, o treino e teste da primeira repetição coincidiram ao comparar `QDA` com `QDA + SVM`, mas os dois conjuntos da segunda repetição mudaram. A busca da SVM consome a mesma sequência aleatória usada pelo gerador. As quatro técnicas do experimento publicado ainda receberam o mesmo par **dentro** de cada repetição.

**Correção:** preparar os pares antes de ajustar métodos. Para manter os cenários também independentes de ajustes anteriores, definir sementes explícitas por cenário ou preparar todos os pares antes de ajustar o primeiro método. Em simulações muito maiores, guardar e aplicar sementes por par em vez de guardar todos os dados. A criação de pares idênticos com semente fixa foi testada.

```r
# No corpo de comparar(), com semente controlada pelo chamador:
pares <- lapply(seq_len(reps), function(r) {
  list(treino = gerador(n_treino), teste = gerador(n_teste))
})
lapply(seq_along(pares), function(r) {
  par <- pares[[r]]
  avaliar_metodos(par$treino, par$teste, metodos) |> mutate(rep = r)
}) |> bind_rows()
```

### 2.6 Moderado — As tabelas podem receber cabeçalhos trocados

**Onde:** `slides_qda.qmd:299–318, 342–349`.

**Evidência:** a tabela publicada está na ordem correta. Alterar a ordem de chegada dos métodos ao `pivot_wider()` mudou a ordem das colunas, enquanto `col.names` permaneceu fixo. Se mudarem os métodos, a contagem de colunas também pode deixar de corresponder ao vetor de títulos. No Pima, a mesma fragilidade surge se a ordem das colunas do RDS mudar. Testei a restauração da ordem com `select()` após inverter a ordem de chegada.

**Correção:** ordenar as colunas explicitamente antes de aplicar os rótulos de apresentação.

```r
# Nos dois chunks simulados, imediatamente após pivot_wider():
select(cenario, all_of(metodos_padrao))
# No Pima, substituir select(-starts_with("tempo")) por:
select(metodo, acuracia, acuracia_bal, sensibilidade, especificidade)
```

### 2.7 Moderado — Tempos próximos de zero e escopo do benchmark

**Onde:** `funcoes.R:269–276, 311–317 e 339–358` e `slides_qda.qmd:372–391 e 429`.

**Evidência:** 73 de 80 ajustes da QDA, 78 do Naive Bayes e 47 do k-NN registraram `0 ms` no arquivo publicado. Na predição foram 57, 77 e 35, respectivamente. A rotina soma o custo de buscar hiperparâmetros ao ajuste de k-NN e SVM, e `plot_custo()` substitui médias menores do que 0,5 ms pelo piso de visualização. O ranking de custo nessa configuração é informativo em termos descritivos. Os valores pequenos têm resolução insuficiente para conclusões finas e o custo do ajuste final isolado não foi medido.

**Correção:** preservar a comparação de tempo de ponta a ponta, declarar a configuração e medir operações rápidas em lotes. Na validação, conferir se a duração total de cada lote excede com folga a escala dos zeros. Para isolar o ajuste final, medir tunagem separadamente e ajustar com os hiperparâmetros já escolhidos. O trecho abaixo é uma proposta. Os tempos precisam ser coletados novamente em execução dedicada.

```r
tempo_lote_ms <- function(operacao, chamadas = 30L, lotes = 5L) {
  invisible(operacao())
  medida <- replicate(lotes, {
    total <- system.time(for (i in seq_len(chamadas)) operacao())[["elapsed"]]
    1000 * total / chamadas
  })
  c(mediana = median(medida), iqr = IQR(medida))
}
# Exemplo para o mesmo conjunto de teste, com ajuste já feito:
tempo_lote_ms(function() predizer(mod, teste))
```

## 3. Problemas menores e interpretação

### 3.1 Alto para a interpretação — A explicação da espiral e dos círculos precisa de ajuste

**Onde:** `funcoes.R:36–54` e `slides_qda.qmd:270 e 283`.

**Evidência:** integrar o raio angular da espiral do próprio gerador deu médias populacionais de aproximadamente `(-0,277; 1,081)` e `(0,277; -1,081)`. A rotação preserva a covariância populacional e inverte a média. Isso dá sinal para QDA e Naive Bayes, compatível com os 60,9% e 61,3% de acurácia em teste. A limitação é a geometria da fronteira. Nos círculos, simetria radial implica covariâncias diagonais, mas o raio liga as duas coordenadas. Covariância zero não implica independência quando a distribuição conjunta é não gaussiana.

**Correção no Quarto:**

```markdown
<!-- Círculos -->
A diferença de escala radial favorece fronteiras aproximadamente circulares.
A simetria zera as covariâncias populacionais entre as coordenadas, embora
as coordenadas compartilhem o mesmo raio.

<!-- Espiral -->
A rotação preserva a covariância populacional e inverte as médias.
QDA e Naive Bayes captam parte da separação, porém uma fronteira quadrática
não acompanha os dois braços. k-NN e SVM radial se adaptam à geometria local.
```

### 3.2 Moderado — A comparação de covariância comum pede uma referência linear

**Onde:** `funcoes.R:129–135, 143–150 e 174–179` e `slides_qda.qmd:207–218, 285–293`.

**Evidência:** a LDA já aparece na contagem de parâmetros. Seu desempenho não entra nas tabelas ou nas figuras. Em um diagnóstico separado com 20 partições pareadas novas de 300/3.000 no cenário de covariância comum, QDA obteve 83,94% e LDA 84,02%. A diferença de 0,08 ponto percentual é descritiva. No Pima, LDA obteve 79,82% de acurácia e 75,13% de acurácia balanceada na partição original. Esses cálculos foram executados com `MASS::lda()` e `MASS::qda()` à parte. O ajuste de LDA é complemento experimental, não requisito para executar o projeto.

**Correção:** executar o contraste pareado antes de atribuir ganho de desempenho ou custo à restrição de covariância. Se incorporar a LDA no fluxo principal, tornar a lista de métodos a fonte de verdade dos cabeçalhos e atualizar o protocolo dos slides.

```r
# No switch de ajustar():
"LDA" = MASS::lda(classe ~ ., data = treino),
# No switch de predizer():
"LDA" = predict(o, novos[v])$class,
# Para avaliar só o contraste com o protocolo pareado existente:
comparar(gerar_mesma_cov, metodos = c("QDA", "LDA"),
         n_treino = 300, n_teste = 3000, reps = 20)
```

### 3.3 Moderado — Pima tem escopo de classificação retrospectiva

**Onde:** `rodar_experimentos.R:41–42, 62–68` e `slides_qda.qmd:326–365`.

A documentação define `glu` como glicemia do teste de tolerância oral e `type` como diagnóstico conforme critérios da OMS. A partição tem 200 e 332 registros completos, confirmados localmente, com 68 e 109 positivos. A documentação consultada não permite afirmar que `type` foi calculado diretamente a partir da mesma coluna `glu`. Para uma pergunta de triagem anterior à coleta de glicose, essa variável estaria indisponível. O fluxo atual responde à separação do rótulo disponível com os preditores disponíveis. [Documentação de Pima.tr e Pima.te](https://search.r-project.org/CRAN/refmans/MASS/html/Pima.tr.html)

```markdown
Resultados na partição histórica do MASS usando sete preditores, incluindo
glicemia do teste oral. O objetivo é comparar classificadores nessa base.
```

```r
# Somente para uma análise complementar de triagem pré-glicemia.
avaliar_metodos(select(pima_tr, -glu), select(pima_te, -glu))
```

### 3.4 Baixo — Notação da função discriminante e precisão de apresentação

**Onde:** `slides_qda.qmd:170–205, 311–321 e 410–415`.

A fórmula exibe `C` e o texto chama a constante de `Cst`. O lado direito da regra usa `\delta_k` sem defini-la separadamente. Para preditores contínuos, usar densidade e chamar o termo quadrático de distância de Mahalanobis **ao quadrado**. Na tabela de simulação, `%.0f` pode mostrar 100% depois de arredondar um desempenho inferior a 100%. Nos gráficos, `acc. treino` já rotula a reclassificação corretamente. A cifra de treino inclui o próprio ponto entre os candidatos a vizinho no k-NN e serve só para descrever a visualização. Uma opção é mostrar a fronteira sem percentual, mantendo a tabela de teste como referência.

```latex
\delta_k(x) = -\tfrac12\log|\Sigma_k|
-\tfrac12(x-\mu_k)^\top\Sigma_k^{-1}(x-\mu_k)+\log\pi_k,
\qquad
\hat y=\arg\max_k\delta_k(x).
```

```r
# Na tabela de sensibilidade e especificidade:
v = sprintf("%.1f / %.1f", 100 * mean(sensibilidade),
            100 * mean(especificidade))
# Aplicar virgula() depois de pivot_wider() e antes de knitr::kable().
```

### 3.5 Baixo — Integração da malha depende da ordem da lista

**Onde:** `rodar_experimentos.R:52–60`.

A lista atual está na ordem esperada. Se os cenários forem reordenados, atribuir nomes curtos por posição pode associar a figura ao cenário errado. A correção é nomear o vínculo pelos identificadores.

```r
indices <- c(
  elipses = "Elipses (covariâncias diferentes)",
  circulos = "Círculos concêntricos",
  espiral = "Espiral",
  mesma_cov = "Mesma covariância"
)
stopifnot(all(indices %in% names(dados)))
m <- lapply(setNames(dados[unname(indices)], names(indices)), calcular_malha)
```

## 4. Pontos corretos e verificações executadas

| Verificação | Resultado |
|---|---|
| Parse e execução de R | Os scripts foram processados no R 4.6.0. O runner terminou com código 0 partindo de diretório vazio. Gerou os seis RDS, incluindo o estudo de custo e o manifesto. |
| Comparação com o cache | Dados gráficos idênticos por cenário, predições das malhas idênticas e quatro métricas idênticas para cada uma das 324 linhas comparáveis. Os tempos são medidas de outra execução. |
| Implementações manuais | QDA concordou com `MASS::qda()` e Naive Bayes com `e1071::naiveBayes()` em 800 novas observações por cenário, nos quatro cenários. |
| Protocolo de teste | Os quatro métodos usam o mesmo treino e teste por repetição. A SVM seleciona parâmetros no treino. Pima preserva a separação do MASS. |
| Fórmulas e dimensões | Contagem de parâmetros coerente com médias por classe e `K − 1` probabilidades livres. Para a matriz de confusão escolhida, obtive acurácia 0,8, sensibilidade 1, especificidade 2/3 e acurácia balanceada 5/6. |
| Renderização | Falha reproduzida com a chamada padrão no ambiente disponível. PDF de 20 slides gerado com as opções explícitas da seção 1. |
| Correções isoladas | Testei a validação das métricas, a seleção estrita de `k`, o bloqueio de variância zero, a geração independente de pares, a restauração da ordem da tabela e a conversão da saída vetorial de `mvrnorm(1, …)` para matriz de uma linha. |

Documentação do ajuste da SVM e dos subconjuntos internos: [e1071 — Parametrização por busca em grade](https://cran.r-project.org/web/packages/e1071/refman/e1071.html).

## 5. Plano de correção

1. Fixar a configuração de renderização e a codificação. Recriar uma rodada em pasta nova e vincular os cinco artefatos ao manifesto.
2. Proteger as métricas e validar entradas, com cobertura para rótulos desconhecidos, NA, comprimentos diferentes e variância nula.
3. Isolar a geração dos pares da tunagem e corrigir a padronização do k-NN dentro da validação. Rodar os quatro métodos de novo nos mesmos pares e conferir a ordem das tabelas.
4. Atualizar a interpretação de círculos e espiral, explicitar o escopo de Pima e incluir LDA no cenário de covariância comum se esse contraste sustentar a conclusão do seminário.
5. Refazer as medições de tempo com lotes quando o resultado for usado para comparar diferenças de poucos milissegundos. Renderizar e conferir o PDF contra os artefatos regenerados.

## 6. Avaliação final

**Execução:** as métricas centrais e as fronteiras são reproduzíveis no ambiente testado, com os ajustes de configuração descritos. O fluxo atual precisa de documentação de ambiente e evidência confiável de procedência dos arquivos gerados.

**Entrega:** os números do seminário são utilizáveis para uma comparação didática. Recomendo corrigir antes da entrega a leitura da espiral e dos círculos, o procedimento interno do k-NN e a validação das métricas. A comparação de custo deve ficar restrita ao protocolo medido. As correções que mudam o protocolo pedem uma rodada nova, com resultados e PDF da mesma execução.
