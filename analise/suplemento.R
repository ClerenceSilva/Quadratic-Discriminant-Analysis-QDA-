# Análises complementares. Rode da raiz com Rscript analise/suplemento.R.
for (arquivo in c("01_dados.R", "02_modelos.R", "05_diagnosticos.R")) {
  source(file.path("analise", arquivo), encoding = "UTF-8")
}

predizer_discriminante <- function(x, medias, covariancias, priori) {
  x <- as.matrix(x)
  escores <- vapply(seq_along(classes), function(k) {
    logdet <- as.numeric(determinant(covariancias[[k]], logarithm = TRUE)$modulus)
    log(priori[k]) - (logdet + mahalanobis(x, medias[[k]], covariancias[[k]])) / 2
  }, numeric(nrow(x)))
  factor(classes[max.col(matrix(escores, ncol = length(classes)), ties.method = "first")],
         levels = classes)
}

predizer_pima <- function(treino, teste, lambda, priori) {
  x <- treino[setdiff(names(treino), "classe")]
  grupos <- split(x, treino$classe)
  covariancias <- lapply(grupos, cov)
  pesos <- lengths(split(treino$classe, treino$classe)) - 1
  comum <- Reduce("+", Map("*", covariancias, pesos)) / sum(pesos)
  matrizes <- lapply(covariancias, function(s) (1 - lambda) * s + lambda * comum)
  predizer_discriminante(teste[names(x)], lapply(grupos, colMeans), matrizes, priori)
}

sensibilidade_pima <- function() {
  dados <- dados_pima()
  configuracoes <- expand.grid(glicose = c(TRUE, FALSE), prioris = c("Empíricas", "Iguais"),
                               stringsAsFactors = FALSE)
  do.call(rbind, lapply(seq_len(nrow(configuracoes)), function(i) {
    cfg <- configuracoes[i, ]
    d <- if (cfg$glicose) dados else lapply(dados, function(x) x[setdiff(names(x), "glu")])
    priori <- if (cfg$prioris == "Iguais") c(.5, .5) else as.numeric(prop.table(table(d$treino$classe)))
    do.call(rbind, lapply(c(LDA = 1, QDA = 0), function(lambda) {
      pred <- predizer_pima(d$treino, d$teste, lambda, priori)
      data.frame(cfg, modelo = if (lambda == 1) "LDA" else "QDA",
                 prior_positiva = priori[2], avaliar(d$teste$classe, pred))
    }))
  }))
}

regularizacao_pima <- function() {
  set.seed(1403)
  d <- dados_pima()
  fold <- folds_estratificados(d$treino$classe)
  grade <- seq(0, 1, by = .25)
  # Mesma política de prioris para comparar todos os valores de lambda.
  desempenho <- vapply(grade, function(lambda) {
    por_dobra <- vapply(sort(unique(fold)), function(j) {
      ajuste <- d$treino[fold != j, ]
      validacao <- d$treino[fold == j, ]
      pred <- predizer_pima(ajuste, validacao, lambda, c(.5, .5))
      avaliar(validacao$classe, pred)$balanceada
    }, numeric(1))
    mean(por_dobra)
  }, numeric(1))
  # Em empate, preferir a maior combinação com a covariância comum.
  escolhido <- tail(which(round(desempenho, 12) == max(round(desempenho, 12))), 1L)
  resumo <- data.frame(lambda = grade, balanceada_cv = desempenho,
                       selecionado = seq_along(grade) == escolhido)
  pred <- predizer_pima(d$treino, d$teste, grade[escolhido], c(.5, .5))
  list(grade = resumo, teste = data.frame(lambda = grade[escolhido], prior_positiva = .5,
                                         avaliar(d$teste$classe, pred)))
}

reparticoes_pima <- function(repeticoes = 50L) {
  set.seed(1411)
  d <- dados_pima()
  dados <- rbind(d$treino, d$teste)
  n_por_classe <- table(d$treino$classe)
  indices <- split(seq_len(nrow(dados)), dados$classe)
  diferencas <- replicate(repeticoes, {
    i <- unlist(Map(sample, indices, as.integer(n_por_classe)), use.names = FALSE)
    treino <- dados[i, ]
    teste <- dados[-i, ]
    lda <- avaliar(teste$classe, predizer_pima(treino, teste, 1, c(.5, .5)))$balanceada
    qda <- avaliar(teste$classe, predizer_pima(treino, teste, 0, c(.5, .5)))$balanceada
    100 * (qda - lda)
  })
  data.frame(repeticoes, diferenca_media_pp = mean(diferencas),
             dp_pp = sd(diferencas), vitorias_qda = sum(diferencas > 0),
             min_pp = min(diferencas), max_pp = max(diferencas))
}

simular_gradiente <- function(repeticoes = 50L, n_teste = 10000L) {
  set.seed(1412)
  tamanhos <- c(20L, 80L, 600L)
  efeito <- c(0, .25, .5, .75, 1)
  cenarios <- rbind(data.frame(mecanismo = "Sem diferença", intensidade = 0),
                    expand.grid(mecanismo = c("Correlação", "Variância", "Ambas"),
                                intensidade = efeito[-1], stringsAsFactors = FALSE))
  medias <- list(-c(.55, .25, .35, rep(0, 4)), c(.55, .25, .35, rep(0, 4)))
  comum <- diag(7)
  comum[1, 2] <- comum[2, 1] <- .75
  do.call(rbind, lapply(seq_len(nrow(cenarios)), function(i) {
    cfg <- cenarios[i, ]
    outra <- comum
    if (cfg$mecanismo %in% c("Correlação", "Ambas")) {
      outra[1, 2] <- outra[2, 1] <- .75 - 1.5 * cfg$intensidade
    }
    if (cfg$mecanismo %in% c("Variância", "Ambas")) {
      diag(outra)[3:5] <- 1 + 1.5 * cfg$intensidade
    }
    matrizes <- list(comum, outra)
    gerar <- function(n) {
      x <- as.data.frame(rbind(MASS::mvrnorm(n / 2, medias[[1]], comum),
                              MASS::mvrnorm(n / 2, medias[[2]], outra)))
      x$classe <- factor(rep(classes, each = n / 2), levels = classes)
      x
    }
    referencia <- gerar(n_teste)
    bayes <- predizer_discriminante(referencia[1:7], medias, matrizes, c(.5, .5))
    ba_bayes <- avaliar(referencia$classe, bayes)$balanceada
    do.call(rbind, lapply(tamanhos, function(n) {
      acertos <- replicate(repeticoes, {
        treino <- gerar(n)
        teste <- gerar(3000L)
        vapply(c("LDA", "QDA"), function(modelo) {
          avaliar_modelo(modelo, treino, teste)$metricas$balanceada
        }, numeric(1))
      })
      dif <- 100 * (acertos["QDA", ] - acertos["LDA", ])
      data.frame(cfg, n_treino = n, repeticoes, n_teste_bayes = n_teste,
                 ba_bayes, ba_lda = mean(acertos["LDA", ]), ba_qda = mean(acertos["QDA", ]),
                 diferenca_pp = mean(dif), dp_pp = sd(dif),
                 erro_monte_carlo_pp = sd(dif) / sqrt(repeticoes))
    }))
  }))
}

dir.create("resultados/tabelas", recursive = TRUE, showWarnings = FALSE)
regularizacao <- regularizacao_pima()
tabelas <- list(pima_sensibilidade = sensibilidade_pima(),
                pima_regularizacao_cv = regularizacao$grade,
                pima_regularizacao_teste = regularizacao$teste,
                pima_reparticoes = reparticoes_pima(),
                simulacao_gradiente = simular_gradiente())
for (nome in names(tabelas)) {
  write.csv(tabelas[[nome]], file.path("resultados/tabelas", paste0(nome, ".csv")),
            row.names = FALSE, fileEncoding = "UTF-8")
}
