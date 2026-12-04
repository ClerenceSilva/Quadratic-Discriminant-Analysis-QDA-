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

.monta <- function(m1, m2) {
  d <- data.frame(
    x1 = c(m1[, 1], m2[, 1]),
    x2 = c(m1[, 2], m2[, 2]),
    classe = factor(c(rep("A", nrow(m1)), rep("B", nrow(m2))), levels = c("A", "B"))
  )
  d[sample(nrow(d)), ]
}

# (a) Duas gaussianas com matrizes de covariância DIFERENTES (cenário ideal do QDA)
gerar_elipses <- function(n) {
  n1 <- n %/% 2; n2 <- n - n1
  S1 <- matrix(c(1, 0.8, 0.8, 1), 2)
  S2 <- matrix(c(1, -0.8, -0.8, 1), 2)
  .monta(MASS::mvrnorm(n1, c(0, 0), S1), MASS::mvrnorm(n2, c(1.5, 0), S2))
}

# (b) Círculos concêntricos: miolo (classe A) e anel (classe B)
gerar_circulo <- function(n) {
  n1 <- n %/% 2; n2 <- n - n1
  raio <- c(rnorm(n1, mean = 1, sd = 0.4), rnorm(n2, mean = 3, sd = 0.5))
  ang  <- runif(n, 0, 2 * pi)
  m <- cbind(raio * cos(ang), raio * sin(ang))
  .monta(m[seq_len(n1), , drop = FALSE], m[n1 + seq_len(n2), , drop = FALSE])
}

# (c) Espiral de dois braços (classe B = classe A rotacionada em 180 graus)
gerar_espiral <- function(n, ruido = 0.4, voltas = 1.5) {
  n1 <- n %/% 2; n2 <- n - n1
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

qda_manual <- function(treino) {
  vars <- setdiff(names(treino), "classe")
  X <- as.matrix(treino[, vars, drop = FALSE])
  y <- treino$classe
  niveis <- levels(y)
  par <- lapply(niveis, function(k) {
    Xk <- X[y == k, , drop = FALSE]
    list(mu = colMeans(Xk), S = cov(Xk), pi = mean(y == k))
  })
  names(par) <- niveis
  structure(list(par = par, vars = vars, niveis = niveis), class = "qda_manual")
}

# delta_k(x) = -1/2 log|S_k| - 1/2 (x - mu_k)' S_k^{-1} (x - mu_k) + log pi_k
predict.qda_manual <- function(object, newdata, ...) {
  X <- as.matrix(newdata[, object$vars, drop = FALSE])
  delta <- sapply(object$par, function(p) {
    Xc <- sweep(X, 2, p$mu)
    logdet <- as.numeric(determinant(p$S, logarithm = TRUE)$modulus)
    -0.5 * logdet - 0.5 * rowSums((Xc %*% solve(p$S)) * Xc) + log(p$pi)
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
  vars <- setdiff(names(treino), "classe")
  y <- treino$classe
  niveis <- levels(y)
  par <- lapply(niveis, function(k) {
    Xk <- as.matrix(treino[y == k, vars, drop = FALSE])
    list(mu = colMeans(Xk), sd = apply(Xk, 2, sd), pi = mean(y == k))
  })
  names(par) <- niveis
  structure(list(par = par, vars = vars, niveis = niveis), class = "nb_manual")
}

predict.nb_manual <- function(object, newdata, ...) {
  X <- as.matrix(newdata[, object$vars, drop = FALSE])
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

metodos_padrao <- c("QDA", "Naive Bayes", "k-NN", "SVM radial")

ajustar <- function(metodo, treino) {
  vars <- setdiff(names(treino), "classe")
  p <- length(vars)

  obj <- switch(metodo,
    "QDA" = MASS::qda(classe ~ ., data = treino),
    # Naive Bayes gaussiano: normal univariada por preditor e por classe
    # (equivale a uma QDA com covariância diagonal); implementação própria
    "Naive Bayes" = nb_manual(treino),
    "k-NN" = {
      centro <- colMeans(treino[vars])
      escala <- apply(treino[vars], 2, sd)
      Z <- scale(treino[vars], center = centro, scale = escala)
      ks <- c(3, 5, 7, 11, 15, 21)
      acc <- sapply(ks, function(k) mean(class::knn.cv(Z, treino$classe, k = k) == treino$classe))
      list(centro = centro, escala = escala, k = ks[which.max(acc)])
    },
    "SVM radial" = {
      e1071::tune.svm(
        classe ~ ., data = treino, kernel = "radial",
        gamma = (2^(-2:3)) / p, cost = c(1, 10, 100),
        tunecontrol = e1071::tune.control(cross = 5)
      )$best.model
    },
    stop("Método desconhecido: ", metodo)
  )
  list(metodo = metodo, obj = obj, vars = vars, treino = treino)
}

predizer <- function(modelo, novos) {
  o <- modelo$obj
  v <- modelo$vars
  switch(modelo$metodo,
    "QDA" = predict(o, novos[v])$class,
    "Naive Bayes" = predict(o, novos[v]),
    "k-NN" = class::knn(
      train = scale(modelo$treino[v], center = o$centro, scale = o$escala),
      test  = scale(novos[v],         center = o$centro, scale = o$escala),
      cl = modelo$treino$classe, k = o$k
    ),
    "SVM radial" = predict(o, novos[v])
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
calcular_malha <- function(dados, metodos = metodos_padrao, n_grade = 200) {
  g <- expand.grid(
    x1 = seq(min(dados$x1) - 0.5, max(dados$x1) + 0.5, length.out = n_grade),
    x2 = seq(min(dados$x2) - 0.5, max(dados$x2) + 0.5, length.out = n_grade)
  )
  malha <- lapply(metodos, function(m) {
    mod <- ajustar(m, dados)
    g$pred <- predizer(mod, g)
    g$acc_treino <- mean(predizer(mod, dados) == dados$classe)
    g$metodo <- sprintf("%s (acc. treino %.0f%%)", m, 100 * g$acc_treino)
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
plot_fronteira <- function(dados, metodos = metodos_padrao, n_grade = 200) {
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

# Ajusta todos os métodos no treino e avalia no teste (uma partição)
avaliar_metodos <- function(treino, teste, metodos = metodos_padrao) {
  lapply(metodos, function(m) {
    t_ajuste <- system.time(mod <- ajustar(m, treino))[["elapsed"]]
    t_pred   <- system.time(pred <- predizer(mod, teste))[["elapsed"]]
    tibble(metodo = m, !!!as.list(metricas(pred, teste$classe)),
           tempo_ajuste = t_ajuste,  # segundos; inclui a escolha de hiperparâmetros (k-NN, SVM)
           tempo_pred   = t_pred)    # segundos para classificar todo o conjunto de teste
  }) |> bind_rows()
}

# Repete treino/teste em dados simulados. Devolve uma linha por
# (repetição, método) com as quatro métricas.
comparar <- function(gerador, metodos = metodos_padrao,
                     n_treino = 300, n_teste = 3000, reps = 20) {
  lapply(seq_len(reps), function(r) {
    tr <- gerador(n_treino)
    te <- gerador(n_teste)
    avaliar_metodos(tr, te, metodos) |> mutate(rep = r)
  }) |> bind_rows()
}

# Todos os cenários simulados (saída "crua", uma linha por repetição e método)
simular_comparacao <- function(reps = 20, n_treino = 300, metodos = metodos_padrao) {
  lapply(names(cenarios), function(nm) {
    comparar(cenarios[[nm]], metodos, n_treino = n_treino, reps = reps) |>
      mutate(cenario = nm)
  }) |>
    bind_rows() |>
    mutate(cenario = factor(cenario, levels = names(cenarios)),
           metodo  = factor(metodo, levels = metodos))
}

# Resume (média e desvio-padrão, em %) por grupo
resumir_metricas <- function(raw, por = c("cenario", "metodo")) {
  raw |>
    group_by(across(all_of(por))) |>
    summarise(across(c(acuracia, acuracia_bal, sensibilidade, especificidade),
                     ~ sprintf("%.1f (%.1f)", 100 * mean(.x), 100 * sd(.x))),
              .groups = "drop")
}

# Resume os tempos (em milissegundos) por grupo: média (desvio-padrão)
resumir_tempos <- function(raw, por = "metodo") {
  raw |>
    group_by(across(all_of(por))) |>
    summarise(across(c(tempo_ajuste, tempo_pred),
                     ~ sprintf("%.1f (%.1f)", 1000 * mean(.x), 1000 * sd(.x))),
              .groups = "drop")
}

# ---------------------------------------------------------------------
# 6. Custo computacional em função do tamanho do treino
# ---------------------------------------------------------------------

# Mede ajuste e predição para vários tamanhos de treino (teste fixo).
custo_vs_n <- function(gerador = gerar_elipses, ns = c(200, 500, 1000, 2000),
                       n_teste = 2000, reps = 3, metodos = metodos_padrao) {
  te <- gerador(n_teste)
  lapply(ns, function(n) {
    lapply(seq_len(reps), function(r) {
      avaliar_metodos(gerador(n), te, metodos) |> mutate(rep = r)
    }) |>
      bind_rows() |>
      mutate(n_treino = n)
  }) |>
    bind_rows() |>
    mutate(metodo = factor(metodo, levels = metodos))
}

# Tempos abaixo da resolução do relógio (~1 ms) são exibidos como 0,5 ms
# para caberem na escala logarítmica.
plot_custo <- function(res, n_teste = 2000) {
  res |>
    group_by(n_treino, metodo) |>
    summarise(across(c(tempo_ajuste, tempo_pred), mean), .groups = "drop") |>
    pivot_longer(c(tempo_ajuste, tempo_pred), names_to = "fase", values_to = "seg") |>
    mutate(
      fase = factor(fase, levels = c("tempo_ajuste", "tempo_pred"),
                    labels = c("Ajuste (inclui escolha de hiperparâmetros)",
                               sprintf("Predição (%d observações)", n_teste))),
      ms = pmax(1000 * seg, 0.5)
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
