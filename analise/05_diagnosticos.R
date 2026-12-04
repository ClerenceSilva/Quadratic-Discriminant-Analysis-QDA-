# Adaptação de qda/funcoes.R, de Leonardo Eizo Sakai.
qda_manual <- function(treino) {
  variaveis <- setdiff(names(treino), "classe")
  por_classe <- split(treino[variaveis], treino$classe, drop = TRUE)
  parametros <- lapply(por_classe, function(x) {
    triangular <- chol(cov(x))
    list(media = colMeans(x), triangular = triangular,
         logdet = 2 * sum(log(diag(triangular))),
         log_prior = log(nrow(x) / nrow(treino)))
  })
  structure(list(variaveis = variaveis, parametros = parametros), class = "qda_manual")
}

predict.qda_manual <- function(object, newdata, ...) {
  x <- as.matrix(newdata[object$variaveis])
  escores <- lapply(object$parametros, function(p) {
    centrado <- sweep(x, 2L, p$media)
    padronizado <- backsolve(p$triangular, t(centrado), transpose = TRUE)
    p$log_prior - (p$logdet + colSums(padronizado^2)) / 2
  })
  escores <- do.call(cbind, escores)
  niveis <- colnames(escores)
  factor(niveis[max.col(escores, ties.method = "first")], levels = niveis)
}

verificar_qda_manual <- function() {
  set.seed(1405)
  pima <- dados_pima()
  particoes <- list(
    Elipses = list(treino = dados_2d(300L, "Elipses"), teste = dados_2d(100L, "Elipses")),
    Pima = pima,
    "Uma linha da Pima" = list(treino = pima$treino, teste = pima$teste[1L, , drop = FALSE])
  )
  do.call(rbind, lapply(names(particoes), function(nome) {
    dados <- particoes[[nome]]
    manual <- predict(qda_manual(dados$treino), dados$teste)
    referencia <- ajustar("QDA", dados$treino)$predizer(dados$teste)
    divergencias <- sum(manual != referencia)
    stopifnot(identical(levels(manual), levels(referencia)), divergencias == 0L)
    data.frame(conjunto = nome, n_teste = nrow(dados$teste), divergencias)
  }))
}

bootstrap_pima <- function(predicoes, repeticoes = 10000L) {
  set.seed(123)
  diferenca <- (predicoes$QDA == predicoes$real) - (predicoes$LDA == predicoes$real)
  por_classe <- split(diferenca, predicoes$real)
  reamostras <- replicate(repeticoes, {
    100 * mean(vapply(por_classe, function(x) mean(sample(x, replace = TRUE)), numeric(1)))
  })
  limites <- quantile(reamostras, c(0.025, 0.975), names = FALSE)
  data.frame(diferenca_pp = 100 * mean(vapply(por_classe, mean, numeric(1))),
             inferior_pp = limites[1L], superior_pp = limites[2L], repeticoes)
}

covariancias_pima <- function(treino) {
  x <- scale(treino[setdiff(names(treino), "classe")])
  do.call(rbind, lapply(levels(treino$classe), function(nivel) {
    matriz <- cov(x[treino$classe == nivel, , drop = FALSE])
    dados <- as.data.frame(as.table(matriz))
    names(dados) <- c("variavel_1", "variavel_2", "covariancia")
    data.frame(classe = nivel, dados)
  }))
}
