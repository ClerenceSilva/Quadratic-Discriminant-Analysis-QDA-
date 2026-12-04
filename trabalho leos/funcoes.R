# =====================================================================
# funcoes.R  --  Funções compartilhadas por relatorio.qmd e slides.qmd
# Seminário Final: Quadratic Discriminant Analysis (QDA)
# Pacotes necessários: MASS, e1071, class, ggplot2, dplyr, tidyr, knitr
# (MASS, e1071 e class são chamados com `::` para não mascarar dplyr)
# =====================================================================

suppressPackageStartupMessages({
  library(ggplot2)
  library(dplyr)
  library(tidyr)
})

# ---------------------------------------------------------------------
# 1. Geradores de dados simulados (2 preditores: x1, x2; classe A/B)
# ---------------------------------------------------------------------

validar_inteiro <- function(x, minimo, nome) {
  if (length(x) != 1L || !is.numeric(x) || !is.finite(x) ||
      x < minimo || x != trunc(x)) {
    stop(nome, " deve ser um inteiro >= ", minimo, call. = FALSE)
  }
}

.monta <- function(m1, m2) {
  if (is.null(dim(m1))) m1 <- matrix(m1, nrow = 1L)
  if (is.null(dim(m2))) m2 <- matrix(m2, nrow = 1L)
  d <- data.frame(
    x1 = c(m1[, 1], m2[, 1]),
    x2 = c(m1[, 2], m2[, 2]),
    classe = factor(c(rep("A", nrow(m1)), rep("B", nrow(m2))), levels = c("A", "B"))
  )
  d[sample(nrow(d)), ]
}

# (a) Duas gaussianas com matrizes de covariância DIFERENTES (cenário ideal do QDA)
gerar_elipses <- function(n) {
  validar_inteiro(n, 2L, "n")
  n1 <- n %/% 2; n2 <- n - n1
  S1 <- matrix(c(1, 0.8, 0.8, 1), 2)
  S2 <- matrix(c(1, -0.8, -0.8, 1), 2)
  .monta(MASS::mvrnorm(n1, c(0, 0), S1), MASS::mvrnorm(n2, c(1.5, 0), S2))
}

# (b) Círculos concêntricos: miolo (classe A) e anel (classe B)
gerar_circulo <- function(n) {
  validar_inteiro(n, 2L, "n")
  n1 <- n %/% 2; n2 <- n - n1
  raio <- c(rnorm(n1, mean = 1, sd = 0.4), rnorm(n2, mean = 3, sd = 0.5))
  ang  <- runif(n, 0, 2 * pi)
  m <- cbind(raio * cos(ang), raio * sin(ang))
  .monta(m[seq_len(n1), , drop = FALSE], m[n1 + seq_len(n2), , drop = FALSE])
}

# (c) Espiral de dois braços (classe B = classe A rotacionada em 180 graus)
gerar_espiral <- function(n, ruido = 0.4, voltas = 1.5) {
  validar_inteiro(n, 2L, "n")
  n1 <- n %/% 2; n2 <- n - n1
  if (length(ruido) != 1L || !is.numeric(ruido) || !is.finite(ruido) || ruido < 0 ||
      length(voltas) != 1L || !is.numeric(voltas) || !is.finite(voltas) || voltas <= 0) {
    stop("Use ruido >= 0 e voltas > 0, ambos finitos.")
  }
  espiral <- function(m) {
    ang <- runif(m, 0.1, 1) * voltas * 2 * pi
    cbind(ang * cos(ang), ang * sin(ang)) + matrix(rnorm(2 * m, sd = ruido), m, 2)
  }
  a <- espiral(n1)
  b <- -espiral(n2)
  .monta(a, b)
}

# (d) Gaussianas com a MESMA covariância (QDA estima parâmetros a mais que o necessário)
gerar_mesma_cov <- function(n) {
  validar_inteiro(n, 2L, "n")
  n1 <- n %/% 2; n2 <- n - n1
  S <- matrix(c(1, 0.5, 0.5, 1), 2)
  .monta(MASS::mvrnorm(n1, c(0, 0), S), MASS::mvrnorm(n2, c(2, 1), S))
}

cenarios <- list(
  "Elipses (covariâncias diferentes)" = gerar_elipses,
  "Círculos concêntricos"             = gerar_circulo,
  "Espiral"                           = gerar_espiral,
  "Mesma covariância"                 = gerar_mesma_cov
)

# ---------------------------------------------------------------------
# 2. QDA "do zero" (para mostrar a função discriminante quadrática)
# ---------------------------------------------------------------------

preditores <- function(dados, vars) {
  if (!is.data.frame(dados) || anyDuplicated(names(dados)) ||
      !length(vars) || !all(vars %in% names(dados))) {
    stop("Forneça um data.frame com todos os preditores esperados.")
  }
  x <- dados[vars]
  if (!all(vapply(x, is.numeric, logical(1))) || any(!is.finite(as.matrix(x)))) {
    stop("Os preditores devem ser numéricos e finitos.")
  }
  x
}

validar_treino <- function(treino) {
  vars <- setdiff(names(treino), "classe")
  preditores(treino, vars)
  y <- treino$classe
  if (!is.factor(y) || nlevels(y) < 2L || anyNA(y) || any(table(y) < 2L)) {
    stop("A coluna classe deve ser um fator com pelo menos duas observações por nível.")
  }
  vars
}

qda_manual <- function(treino) {
  vars <- validar_treino(treino)
  X <- as.matrix(treino[vars])
  y <- treino$classe
  niveis <- levels(y)
  par <- lapply(niveis, function(k) {
    Xk <- X[y == k, , drop = FALSE]
    R <- tryCatch(chol(cov(Xk)), error = function(e) {
      stop("QDA: covariância singular ou indefinida na classe ", k, call. = FALSE)
    })
    list(mu = colMeans(Xk), R = R, logdet = 2 * sum(log(diag(R))),
         pi = mean(y == k))
  })
  names(par) <- niveis
  structure(list(par = par, vars = vars, niveis = niveis), class = "qda_manual")
}

# delta_k(x) = -1/2 log|S_k| - 1/2 (x - mu_k)' S_k^{-1} (x - mu_k) + log pi_k
predict.qda_manual <- function(object, newdata, ...) {
  X <- as.matrix(preditores(newdata, object$vars))
  if (!nrow(X)) return(factor(character(), levels = object$niveis))
  delta <- sapply(object$par, function(p) {
    Xc <- sweep(X, 2L, p$mu)
    Z <- forwardsolve(t(p$R), t(Xc))
    -0.5 * p$logdet - 0.5 * colSums(Z^2) + log(p$pi)
  })
  if (is.null(dim(delta))) delta <- matrix(delta, nrow = 1)
  factor(object$niveis[max.col(delta, ties.method = "first")], levels = object$niveis)
}

# ---------------------------------------------------------------------
# Naive Bayes gaussiano "do zero", vetorizado (= QDA com covariância diagonal)
#   delta_k(x) = sum_j [ -1/2 ((x_j - mu_kj)/sd_kj)^2 - log sd_kj ] + log pi_k
# Substitui e1071::naiveBayes(): implementação própria e vetorizada, para que a
# comparação de tempo não dependa da implementação de um pacote específico.
# ---------------------------------------------------------------------

nb_manual <- function(treino) {
  vars <- validar_treino(treino)
  y <- treino$classe
  niveis <- levels(y)
  par <- lapply(niveis, function(k) {
    Xk <- as.matrix(treino[y == k, vars, drop = FALSE])
    desvios <- apply(Xk, 2L, sd)
    if (any(!is.finite(desvios) | desvios <= 0)) {
      stop("Naive Bayes: variância nula ou indefinida na classe ", k, call. = FALSE)
    }
    list(mu = colMeans(Xk), sd = desvios, pi = mean(y == k))
  })
  names(par) <- niveis
  structure(list(par = par, vars = vars, niveis = niveis), class = "nb_manual")
}

predict.nb_manual <- function(object, newdata, ...) {
  X <- as.matrix(preditores(newdata, object$vars))
  if (!nrow(X)) return(factor(character(), levels = object$niveis))
  delta <- sapply(object$par, function(p) {
    Z <- sweep(sweep(X, 2, p$mu), 2, p$sd, "/")
    -0.5 * rowSums(Z^2) - sum(log(p$sd)) + log(p$pi)
  })
  if (is.null(dim(delta))) delta <- matrix(delta, nrow = 1)
  factor(object$niveis[max.col(delta, ties.method = "first")], levels = object$niveis)
}

# Número de parâmetros estimados (K classes, p preditores)
n_parametros <- function(p, K = 2) {
  tibble(
    p   = p,
    QDA = K * (p + p * (p + 1) / 2) + (K - 1),
    LDA = K * p + p * (p + 1) / 2 + (K - 1),
    `Naive Bayes` = K * 2 * p + (K - 1)
  )
}

# ---------------------------------------------------------------------
# 3. Ajuste e predição unificados
#    treino: data.frame com coluna `classe` (fator) e preditores numéricos
# ---------------------------------------------------------------------

metodos_graficos <- c("QDA", "Naive Bayes", "k-NN", "SVM radial")
metodos_padrao <- c("QDA", "LDA", "Naive Bayes", "k-NN", "SVM radial")

ajustar_escala <- function(x) {
  centro <- colMeans(x)
  escala <- apply(x, 2L, sd)
  if (any(!is.finite(escala) | escala <= 0)) {
    stop("k-NN: preditor constante ou inválido no treino.")
  }
  list(centro = centro, escala = escala)
}

selecionar_k <- function(x, y, ks = c(3L, 5L, 7L, 11L, 15L, 21L)) {
  x <- as.matrix(x)
  ks <- ks[ks < nrow(x)]
  if (!length(ks)) stop("Treino insuficiente para a grade de k.")
  acertos <- vapply(seq_len(nrow(x)), function(i) {
    tr <- x[-i, , drop = FALSE]
    escala <- ajustar_escala(tr)
    z <- scale(tr, center = escala$centro, scale = escala$escala)
    va <- scale(x[i, , drop = FALSE], center = escala$centro, scale = escala$escala)
    vapply(ks, function(k) class::knn(z, va, y[-i], k = k) == y[i],
           logical(1))
  }, logical(length(ks)))
  ks[which.max(rowMeans(matrix(acertos, nrow = length(ks))))]
}

ajustar <- function(metodo, treino) {
  metodo <- match.arg(metodo, metodos_padrao)
  vars <- validar_treino(treino)
  x <- treino[vars]

  obj <- switch(metodo,
    "QDA" = MASS::qda(classe ~ ., data = treino),
    "LDA" = MASS::lda(classe ~ ., data = treino),
    "Naive Bayes" = nb_manual(treino),
    "k-NN" = {
      escala <- ajustar_escala(x)
      k <- selecionar_k(x, treino$classe)
      z <- scale(x, center = escala$centro, scale = escala$escala)
      c(escala, list(k = k, treino_z = z, classe = treino$classe))
    },
    "SVM radial" = {
      if (nrow(treino) < 5L) stop("SVM radial: são necessárias pelo menos cinco linhas.")
      e1071::tune.svm(
        classe ~ ., data = treino, kernel = "radial",
        gamma = 2^(-2:3) / length(vars), cost = c(1, 10, 100),
        tunecontrol = e1071::tune.control(cross = 5)
      )$best.model
    }
  )
  list(metodo = metodo, obj = obj, vars = vars, niveis = levels(treino$classe))
}

predizer <- function(modelo, novos) {
  o <- modelo$obj
  x <- preditores(novos, modelo$vars)
  if (!nrow(x)) return(factor(character(), levels = modelo$niveis))
  switch(modelo$metodo,
    "QDA" = predict(o, x)$class,
    "LDA" = predict(o, x)$class,
    "Naive Bayes" = predict(o, x),
    "k-NN" = class::knn(
      train = o$treino_z,
      test = scale(x, center = o$centro, scale = o$escala),
      cl = o$classe, k = o$k
    ),
    "SVM radial" = predict(o, x)
  )
}

# ---------------------------------------------------------------------
# 4. Gráficos
# ---------------------------------------------------------------------

cores <- c("#E69F00", "#0072B2")

plot_dados <- function(dados, titulo = NULL) {
  ggplot(dados, aes(x1, x2, colour = classe)) +
    geom_point(size = 1.4, alpha = 0.8) +
    scale_colour_manual(values = cores) +
    coord_equal() +
    labs(title = titulo, colour = "Classe") +
    theme_minimal(base_size = 12) +
    theme(legend.position = "bottom")
}

# Calcula a malha de predições de cada método. É a parte cara (ajuste +
# escolha de hiperparâmetros), por isso o resultado pode ser salvo em disco
# (ver rodar_experimentos.R) e a figura refeita depois sem reajustar nada.
calcular_malha <- function(dados, metodos = metodos_graficos, n_grade = 200) {
  validar_inteiro(n_grade, 2L, "n_grade")
  if (!identical(validar_treino(dados), c("x1", "x2"))) {
    stop("A malha requer os preditores x1 e x2, nessa ordem.")
  }
  g <- expand.grid(
    x1 = seq(min(dados$x1) - 0.5, max(dados$x1) + 0.5, length.out = n_grade),
    x2 = seq(min(dados$x2) - 0.5, max(dados$x2) + 0.5, length.out = n_grade)
  )
  malha <- lapply(metodos, function(m) {
    mod <- ajustar(m, dados)
    g$pred <- predizer(mod, g)
    # Preserve a sequência aleatória dos próximos ajustes ao medir a reclassificação.
    estado <- get0(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
    acc_treino <- tryCatch(mean(predizer(mod, dados) == dados$classe),
                           finally = if (!is.null(estado)) assign(".Random.seed", estado, envir = .GlobalEnv))
    g$acc_treino <- acc_treino
    g$metodo <- m
    g
  }) |> bind_rows()
  malha$metodo <- factor(malha$metodo, levels = unique(malha$metodo))
  malha
}

# Desenha a figura a partir da malha já calculada (rápido).
# equal = TRUE: mesma escala nos dois eixos (bom para os cenários simulados).
# equal = FALSE: painéis preenchem o espaço (bom quando os eixos têm escalas
# muito diferentes, como glicose x IMC). nrow: linhas de painéis.
plot_malha <- function(malha, dados, equal = TRUE, nrow = 1) {
  coord <- if (equal) coord_equal(expand = FALSE) else coord_cartesian(expand = FALSE)
  ggplot() +
    geom_raster(data = malha, aes(x1, x2, fill = pred), alpha = 0.25) +
    geom_point(data = dados, aes(x1, x2, colour = classe), size = 1.1) +
    scale_fill_manual(values = cores, guide = "none") +
    scale_colour_manual(values = cores) +
    facet_wrap(~metodo, nrow = nrow) +
    coord +
    labs(colour = "Classe", x = names(dados)[1], y = names(dados)[2]) +
    theme_minimal(base_size = 12) +
    theme(legend.position = "bottom")
}

# Atalho: calcula a malha e desenha (use calcular_malha + plot_malha para reaproveitar)
plot_fronteira <- function(dados, metodos = metodos_graficos, n_grade = 200) {
  plot_malha(calcular_malha(dados, metodos, n_grade), dados)
}

# ---------------------------------------------------------------------
# 5. Métricas de classificação e comparação de desempenho
# ---------------------------------------------------------------------

# Métricas para duas classes. `positiva` é a classe de interesse
# (por padrão, o segundo nível do fator: "B" nos simulados, "Yes" no Pima).
#   sensibilidade   = VP / (VP + FN)   (acerto na classe positiva)
#   especificidade  = VN / (VN + FP)   (acerto na classe negativa)
#   acuracia_bal    = (sensibilidade + especificidade) / 2
metricas <- function(pred, real, positiva = levels(real)[2]) {
  if (!is.factor(real) || nlevels(real) != 2L || !length(real) ||
      !is.atomic(pred) || !is.null(dim(pred)) ||
      length(pred) != length(real) || anyNA(real) || anyNA(pred)) {
    stop("Forneça vetores pareados, sem NA, com resposta binária.")
  }
  if (length(positiva) != 1L || !positiva %in% levels(real) ||
      !all(pred %in% levels(real)) || any(table(real) == 0L)) {
    stop("Use classes válidas e inclua as duas classes no teste.")
  }
  pos <- real == positiva
  prev <- pred == positiva
  vp <- sum(prev & pos);  vn <- sum(!prev & !pos)
  fp <- sum(prev & !pos); fn <- sum(!prev & pos)
  sens  <- vp / (vp + fn)
  espec <- vn / (vn + fp)
  c(acuracia = (vp + vn) / length(real),
    acuracia_bal = (sens + espec) / 2,
    sensibilidade = sens,
    especificidade = espec)
}

# A primeira execução entrega o objeto usado nas métricas. Para operações
# rápidas, as próximas chamadas formam um lote para reduzir o erro do relógio.
medir_operacao <- function(operacao, alvo_seg = 0.05, max_chamadas = 200L) {
  t0 <- proc.time()[["elapsed"]]
  valor <- operacao()
  decorrido <- proc.time()[["elapsed"]] - t0
  chamadas <- 1L
  if (decorrido < alvo_seg && exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)) {
    estado <- get(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
    on.exit(assign(".Random.seed", estado, envir = .GlobalEnv))
  }
  while (decorrido < alvo_seg && chamadas < max_chamadas) {
    invisible(operacao())
    chamadas <- chamadas + 1L
    decorrido <- proc.time()[["elapsed"]] - t0
  }
  list(valor = valor, segundos = decorrido / chamadas)
}

# Ajusta todos os métodos no treino e avalia no teste (uma partição).
avaliar_metodos <- function(treino, teste, metodos = metodos_padrao) {
  lapply(metodos, function(m) {
    ajuste <- medir_operacao(function() ajustar(m, treino))
    pred <- medir_operacao(function() predizer(ajuste$valor, teste))
    tibble(metodo = m, !!!as.list(metricas(pred$valor, teste$classe)),
           tempo_ajuste = ajuste$segundos, tempo_pred = pred$segundos)
  }) |> bind_rows()
}

# Gera todos os pares antes de iniciar os ajustes, que também usam o RNG.
comparar <- function(gerador, metodos = metodos_padrao,
                     n_treino = 300, n_teste = 3000, reps = 20) {
  validar_inteiro(reps, 1L, "reps")
  pares <- lapply(seq_len(reps), function(r) {
    list(treino = gerador(n_treino), teste = gerador(n_teste))
  })
  lapply(seq_along(pares), function(r) {
    par <- pares[[r]]
    avaliar_metodos(par$treino, par$teste, metodos) |> mutate(rep = r)
  }) |> bind_rows()
}

# Sementes distintas por cenário mantêm os pares independentes dos outros ajustes.
simular_comparacao <- function(reps = 20, n_treino = 300, metodos = metodos_padrao,
                               semente = 316L) {
  lapply(seq_along(cenarios), function(i) {
    set.seed(semente + i - 1L)
    comparar(cenarios[[i]], metodos, n_treino = n_treino, reps = reps) |>
      mutate(cenario = names(cenarios)[i])
  }) |>
    bind_rows() |>
    mutate(cenario = factor(cenario, levels = names(cenarios)),
           metodo = factor(metodo, levels = metodos))
}

# Resume (média e desvio-padrão, em %) por grupo
resumir_metricas <- function(raw, por = c("cenario", "metodo")) {
  raw |>
    group_by(across(all_of(por))) |>
    summarise(across(c(acuracia, acuracia_bal, sensibilidade, especificidade),
                     ~ sprintf("%.1f (%.1f)", 100 * mean(.x), 100 * sd(.x))),
              .groups = "drop")
}

# Resume os tempos por grupo: mediana (intervalo interquartil), em ms
resumir_tempos <- function(raw, por = "metodo") {
  raw |>
    group_by(across(all_of(por))) |>
    summarise(across(c(tempo_ajuste, tempo_pred),
                     ~ sprintf("%.2f (%.2f)", 1000 * median(.x), 1000 * IQR(.x))),
              .groups = "drop")
}

# ---------------------------------------------------------------------
# 6. Custo computacional em função do tamanho do treino
# ---------------------------------------------------------------------

# Mede ajuste e predição para vários tamanhos de treino (teste fixo).
custo_vs_n <- function(gerador = gerar_elipses, ns = c(200, 500, 1000, 2000),
                       n_teste = 2000, reps = 3, metodos = metodos_padrao) {
  validar_inteiro(reps, 1L, "reps")
  te <- gerador(n_teste)
  treinos <- lapply(ns, function(n) replicate(reps, gerador(n), simplify = FALSE))
  lapply(seq_along(ns), function(i) {
    lapply(seq_len(reps), function(r) {
      avaliar_metodos(treinos[[i]][[r]], te, metodos) |> mutate(rep = r)
    }) |>
      bind_rows() |>
      mutate(n_treino = ns[i])
  }) |>
    bind_rows() |>
    mutate(metodo = factor(metodo, levels = metodos))
}

# Valores não mensuráveis são omitidos no gráfico logarítmico.
plot_custo <- function(res, n_teste = 2000) {
  res |>
    group_by(n_treino, metodo) |>
    summarise(across(c(tempo_ajuste, tempo_pred), median), .groups = "drop") |>
    pivot_longer(c(tempo_ajuste, tempo_pred), names_to = "fase", values_to = "seg") |>
    mutate(
      fase = factor(fase, levels = c("tempo_ajuste", "tempo_pred"),
                    labels = c("Ajuste (inclui escolha de hiperparâmetros)",
                               sprintf("Predição (%d observações)", n_teste))),
      ms = if_else(seg > 0, 1000 * seg, NA_real_)
    ) |>
    ggplot(aes(n_treino, ms, colour = metodo)) +
    geom_line() +
    geom_point() +
    scale_x_log10() +
    scale_y_log10() +
    facet_wrap(~fase) +
    labs(x = "Tamanho do treino (n)", y = "Tempo (ms, escala log)", colour = "Método") +
    theme_minimal(base_size = 12) +
    theme(legend.position = "bottom")
}

# O manifesto identifica os scripts experimentais e cada saída da rodada.
arquivos_experimento <- c("funcoes.R", "rodar_experimentos.R")
arquivos_resultados <- c("dados.rds", "malhas.rds", "sim.rds", "pima_res.rds", "res_custo.rds")

pasta_resultados <- function() Sys.getenv("QDA_RESULTADOS", unset = "resultados")

md5_por_nome <- function(arquivos, pasta = ".") {
  setNames(unname(tools::md5sum(file.path(pasta, arquivos))), arquivos)
}

verificar_resultados <- function(pasta) {
  f <- file.path(pasta, "meta.rds")
  if (!file.exists(f)) stop("Rodada ausente ou incompleta. Consulte README.md.")
  meta <- readRDS(f)
  scripts <- md5_por_nome(arquivos_experimento)
  resultados <- md5_por_nome(arquivos_resultados, pasta)
  if (anyNA(scripts) || anyNA(resultados) ||
      !identical(meta$scripts_md5, scripts) || !identical(meta$resultados_md5, resultados)) {
    stop("Resultados incompatíveis com este código ou arquivos alterados. Gere nova rodada.")
  }
  invisible(meta)
}

