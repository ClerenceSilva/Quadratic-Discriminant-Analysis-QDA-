estudo_regime <- function(reps = 40) {
  desenho <- expand.grid(p = c(2, 10, 30), n = c(100, 300))
  gerar <- function(n, p) {
    dados <- gerar_mesma_cov(n)
    extras <- seq_len(p - 2) + 2
    for (j in extras) dados[[paste0("x", j)]] <- rnorm(n)
    dados
  }

  bind_rows(lapply(seq_len(nrow(desenho)), function(i) {
    p <- desenho$p[i]
    n <- desenho$n[i]
    bind_rows(lapply(seq_len(reps), function(r) {
      avaliar_metodos(gerar(n, p), gerar(3000, p), c("QDA", "LDA", "Naive Bayes")) |>
        mutate(p = p, n = n, rep = r)
    }))
  }))
}

benchmark_bayes <- function(n = 400000) {
  elipses <- gerar_elipses(n)
  q <- list(vars = c("x1", "x2"), niveis = c("A", "B"),
            par = list(list(mu = c(0, 0), S = matrix(c(1,.8,.8,1), 2), pi = .5),
                       list(mu = c(1.5, 0), S = matrix(c(1,-.8,-.8,1), 2), pi = .5)))
  el <- mean(predict.qda_manual(q, elipses) == elipses$classe)
  S <- matrix(c(1, .5, .5, 1), 2)
  delta <- c(2, 1)
  comum <- pnorm(sqrt(drop(crossprod(delta, solve(S, delta)))) / 2)
  # Para r = |R|, a densidade radial de cada classe soma as duas caudas.
  # O ângulo uniforme tem a mesma distribuição nas duas classes.
  melhor <- function(r) {
    a <- dnorm(r, 1,.4) + dnorm(-r, 1,.4)
    b <- dnorm(r, 3,.5) + dnorm(-r, 3,.5)
    pmax(a, b) / 2
  }
  tibble(cenario = names(cenarios), acuracia = c(el, integrate(melhor, 0, Inf)$value,
                                                NA_real_, comum),
         ep_mc = c(sqrt(el * (1-el) / n), NA_real_, NA_real_, NA_real_))
}

prever_pima <- function(treino, teste, dobras) {
  bind_rows(lapply(metodos_padrao, function(m) {
    fit <- ajustar(m, treino, dobras = dobras, balanceada = TRUE)
    prob <- if (m %in% c("QDA", "LDA")) {
      predict(fit$obj, teste[fit$vars])$posterior[, "Yes"]
    } else NA_real_
    tibble(metodo = m, real = teste$classe, pred = predizer(fit, teste),
           prob = prob, id = seq_len(nrow(teste)), hiper = list(fit$hiper))
  }))
}

estudo_pima <- function(pt, pe, B = 2000) {
  pred <- prever_pima(pt, pe, dobras_estratificadas(pt$classe))
  # O bootstrap é pareado por pessoa e estratificado pela classe real.
  blocos <- split(seq_len(nrow(pe)), pe$classe)
  reamostras <- replicate(B, unlist(lapply(blocos, function(i) sample(i, replace = TRUE)),
                                   use.names = FALSE))
  qda <- filter(pred, metodo == "QDA")$pred
  deltas <- bind_rows(lapply(split(pred, pred$metodo), function(d) {
    diferencas_boot <- vapply(seq_len(B), function(b) {
      i <- reamostras[, b]
      metricas(qda[i], d$real[i])[["acuracia_bal"]] -
        metricas(d$pred[i], d$real[i])[["acuracia_bal"]]
    }, numeric(1))
    tibble(metodo = d$metodo[1],
           dif = metricas(qda, d$real)[["acuracia_bal"]] -
             metricas(d$pred, d$real)[["acuracia_bal"]],
           inferior = unname(quantile(diferencas_boot, .025)),
           superior = unname(quantile(diferencas_boot, .975)))
  }))
  metric <- pred |> group_by(metodo) |>
    group_modify(~ tibble::as_tibble_row(metricas(.x$pred, .x$real))) |> ungroup()
  metric <- bind_rows(metric, tibble(metodo = "Majoritária",
    !!!as.list(metricas(factor(rep("No", nrow(pe)), levels = levels(pe$classe)), pe$classe))))
  probabilidades <- pred |> filter(metodo %in% c("QDA", "LDA")) |> group_by(metodo) |>
    group_modify(function(d, key) {
      y <- d$real == "Yes"
      n1 <- sum(y)
      p <- pmin(pmax(d$prob, 1e-15), 1 - 1e-15)
      p35 <- factor(ifelse(p >= .35, "Yes", "No"), levels = levels(d$real))
      m35 <- metricas(p35, d$real)
      tibble(auc = (sum(rank(p)[y]) - n1 * (n1 + 1) / 2) / (n1 * sum(!y)),
             brier = mean((p-y)^2), logloss = -mean(ifelse(y, log(p), log1p(-p))),
             sens35 = m35[["sensibilidade"]], espec35 = m35[["especificidade"]])
    }) |> ungroup()
  diag <- lapply(split(pt, pt$classe), function(d) {
    X <- select(d, -classe)
    S <- cov(X)
    S_pad <- cov(scale(X, center = colMeans(select(pt, -classe)),
                        scale = vapply(select(pt, -classe), sd, numeric(1))))
    list(cov = S, cov_pad = S_pad, cor = cor(X), condicao = kappa(S_pad, exact = TRUE),
         quantis = quantile(mahalanobis(X, colMeans(X), S), c(.5,.9,.99)),
         assimetria = colMeans(scale(X)^3),
         media = colMeans(X), n = nrow(X))
  })
  sem_glu <- prever_pima(select(pt, -glu), select(pe, -glu),
                           dobras_estratificadas(pt$classe)) |>
    group_by(metodo) |> group_modify(~ tibble::as_tibble_row(metricas(.x$pred, .x$real))) |> ungroup()
  list(pred = pred, metricas = metric, deltas = deltas, probabilidades = probabilidades,
       diagnostico = diag, sem_glicose = sem_glu)
}

pima_cv <- function(dados, repeticoes = 3) {
  bind_rows(lapply(seq_len(repeticoes), function(r) {
    externa <- dobras_estratificadas(dados$classe)
    bind_rows(lapply(seq_len(5), function(j) {
      ids <- which(externa == j)
      treino <- dados[externa != j, ]
      prever_pima(treino, dados[ids, ], dobras_estratificadas(treino$classe)) |>
        mutate(id = ids[id], rep = r, dobra = j)
    }))
  }))
}

benchmark_tempo <- function(ns = c(200, 500, 1000), reps = 3) {
  teste <- gerar_elipses(2000)
  medir <- function(f, minimo = .20) {
    f()
    lote <- 1L
    repeat {
      segundos <- system.time(for (i in seq_len(lote)) f(), gcFirst = FALSE)[["elapsed"]]
      if (segundos >= minimo) return(1000 * segundos / lote)
      lote <- lote * 2L
    }
  }
  bind_rows(lapply(ns, function(n) {
    bind_rows(lapply(seq_len(reps), function(r) {
      treino <- gerar_elipses(n)
      dobras <- dobras_estratificadas(treino$classe)
      bind_rows(lapply(sample(metodos_padrao), function(m) {
        fluxo <- function() ajustar(m, treino, dobras = dobras)
        modelo <- fluxo()
        ajuste <- function() ajustar(m, treino, hiper = modelo$hiper)
        tibble(n = n, rep = r, metodo = m,
               fluxo_ms = medir(fluxo), ajuste_ms = medir(ajuste),
               pred_ms = medir(function() predizer(modelo, teste)))
      }))
    }))
  }))
}

estudo_outliers <- function(reps = 40) {
  bind_rows(lapply(seq_len(reps), function(r) {
    treino <- gerar_elipses(300)
    teste <- gerar_elipses(3000)
    sujo <- treino
    a <- sample(which(sujo$classe == "A"), 8)
    sujo[a, c("x1", "x2")] <- sujo[a, c("x1", "x2")] + cbind(rnorm(8, 0, 8), rnorm(8, 0, 8))
    bind_rows(limpo = avaliar_metodos(treino, teste, c("QDA", "LDA", "Naive Bayes")),
              contaminado = avaliar_metodos(sujo, teste, c("QDA", "LDA", "Naive Bayes")),
              .id = "treino") |> mutate(rep = r)
  }))
}
