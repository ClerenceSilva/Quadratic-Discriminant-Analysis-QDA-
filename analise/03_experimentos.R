simular_geometrias <- function(repeticoes = 20L) {
  set.seed(1401)
  linhas <- list()
  for (cenario in cenarios) {
    for (repeticao in seq_len(repeticoes)) {
      treino <- dados_2d(300L, cenario)
      teste <- dados_2d(3000L, cenario)
      for (modelo in modelos) {
        medida <- avaliar_modelo(modelo, treino, teste)$metricas
        linhas[[length(linhas) + 1L]] <- data.frame(cenario, repeticao, medida)
      }
    }
  }
  do.call(rbind, linhas)
}

simular_tamanho <- function(repeticoes = 50L) {
  set.seed(1402)
  linhas <- list()
  tamanhos <- c(20L, 40L, 80L, 150L, 300L, 600L)
  for (regime in c("Iguais", "Diferentes")) {
    diferentes <- regime == "Diferentes"
    for (repeticao in seq_len(repeticoes)) {
      teste <- dados_gaussianos(3000L, diferentes)
      for (n in tamanhos) {
        treino <- dados_gaussianos(n, diferentes)
        for (modelo in c("LDA", "QDA", "Naive Bayes")) {
          medida <- avaliar_modelo(modelo, treino, teste)$metricas
          linhas[[length(linhas) + 1L]] <- data.frame(regime, n, repeticao, medida)
        }
      }
    }
  }
  do.call(rbind, linhas)
}

aplicar_pima <- function() {
  set.seed(1403)
  dados <- dados_pima()
  fold <- folds_estratificados(dados$treino$classe)
  knn <- selecionar_parametros("KNN", dados$treino, fold)
  svm <- selecionar_parametros("SVM radial", dados$treino, fold)
  parametros <- list(KNN = knn$parametros, "SVM radial" = svm$parametros)
  avaliacoes <- lapply(modelos, function(modelo) {
    avaliar_modelo(modelo, dados$treino, dados$teste, parametros[[modelo]])
  })
  metricas <- do.call(rbind, lapply(avaliacoes, function(x) x$metricas))
  predicoes <- data.frame(real = dados$teste$classe)
  for (i in seq_along(modelos)) predicoes[[modelos[i]]] <- avaliacoes[[i]]$predicoes

  list(
    metricas = metricas,
    predicoes = predicoes,
    folds = data.frame(linha = seq_along(fold), fold, classe = dados$treino$classe),
    busca_knn = knn$busca,
    busca_svm = svm$busca,
    treino = dados$treino
  )
}
