modelos <- c("LDA", "QDA", "Naive Bayes", "KNN", "SVM radial")

ajustar <- function(modelo, treino, k = 15L, custo = 2, gamma = NULL) {
  inicio <- proc.time()[["elapsed"]]
  preditores <- setdiff(names(treino), "classe")
  classe <- treino$classe
  x <- treino[, preditores, drop = FALSE]
  if (is.null(gamma)) gamma <- 1 / ncol(x)

  if (modelo %in% c("KNN", "SVM radial")) {
    x <- scale(x)
    centro <- attr(x, "scaled:center")
    escala <- attr(x, "scaled:scale")
    transformar <- function(novos) {
      scale(novos[, preditores, drop = FALSE], center = centro, scale = escala)
    }
  } else {
    transformar <- function(novos) novos[, preditores, drop = FALSE]
  }

  predizer <- switch(
    modelo,
    "LDA" = {
      ajuste <- MASS::lda(x, classe)
      function(novos) stats::predict(ajuste, transformar(novos))$class
    },
    "QDA" = {
      ajuste <- MASS::qda(x, classe)
      function(novos) stats::predict(ajuste, transformar(novos))$class
    },
    "Naive Bayes" = {
      ajuste <- e1071::naiveBayes(x, classe)
      function(novos) stats::predict(ajuste, transformar(novos))
    },
    "KNN" = {
      function(novos) class::knn(x, transformar(novos), classe, k = k)
    },
    "SVM radial" = {
      ajuste <- e1071::svm(x, classe, kernel = "radial", scale = FALSE,
                           cost = custo, gamma = gamma)
      function(novos) stats::predict(ajuste, transformar(novos))
    },
    stop("Modelo desconhecido: ", modelo)
  )
  list(predizer = predizer, ajuste_s = proc.time()[["elapsed"]] - inicio)
}

avaliar <- function(observada, predita) {
  matriz <- table(
    real = factor(observada, levels = classes),
    predita = factor(predita, levels = classes)
  )
  stopifnot(all(rowSums(matriz) > 0), sum(matriz) == length(observada))
  acertos <- diag(matriz) / rowSums(matriz)
  data.frame(
    acuracia = sum(diag(matriz)) / sum(matriz),
    balanceada = mean(acertos),
    sensibilidade = unname(acertos[2]),
    especificidade = unname(acertos[1])
  )
}

avaliar_modelo <- function(modelo, treino, teste, parametros = list()) {
  ajuste <- do.call(ajustar, c(list(modelo, treino), parametros))
  inicio <- proc.time()[["elapsed"]]
  predita <- ajuste$predizer(teste)
  tempo_pred <- proc.time()[["elapsed"]] - inicio
  list(
    metricas = data.frame(modelo, avaliar(teste$classe, predita),
                           ajuste_s = ajuste$ajuste_s, predicao_s = tempo_pred),
    predicoes = predita
  )
}

folds_estratificados <- function(classe, k = 5L) {
  fold <- integer(length(classe))
  for (nivel in levels(classe)) {
    indice <- which(classe == nivel)
    fold[indice] <- sample(rep(seq_len(k), length.out = length(indice)))
  }
  fold
}

selecionar_parametros <- function(modelo, treino, fold) {
  grade <- switch(
    modelo,
    "KNN" = data.frame(k = c(3L, 5L, 9L, 15L, 25L)),
    "SVM radial" = expand.grid(custo = c(0.25, 1, 4, 16),
                              gamma = c(0.03, 0.1, 0.3))
  )
  pontuacao <- vapply(seq_len(nrow(grade)), function(i) {
    por_fold <- vapply(sort(unique(fold)), function(j) {
      resultado <- avaliar_modelo(modelo, treino[fold != j, ], treino[fold == j, ],
                                  as.list(grade[i, , drop = FALSE]))
      resultado$metricas$balanceada
    }, numeric(1))
    mean(por_fold)
  }, numeric(1))
  escolha <- which.max(round(pontuacao, 12))
  list(
    parametros = as.list(grade[escolha, , drop = FALSE]),
    busca = data.frame(modelo, grade, balanceada_cv = pontuacao,
                       selecionado = seq_len(nrow(grade)) == escolha)
  )
}
