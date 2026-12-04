# Geradores das simulações e origem da aplicação.
classes <- c("No", "Yes")
cenarios <- c("Elipses", "Círculos", "Espirais", "Covariância igual")

dados_2d <- function(n, cenario) {
  stopifnot(n %% 2 == 0L, cenario %in% cenarios)
  m <- n / 2
  amostra <- lapply(seq_along(classes), function(k) {
    x <- switch(
      cenario,
      "Elipses" = {
        rho <- c(0.78, -0.78)[k]
        MASS::mvrnorm(m, c(c(-0.35, 0.35)[k], 0),
                      matrix(c(1, rho, rho, 1), 2))
      },
      "Círculos" = {
        angulo <- runif(m, 0, 2 * pi)
        raio <- rnorm(m, c(1, 2.3)[k], 0.28)
        cbind(raio * cos(angulo), raio * sin(angulo))
      },
      "Espirais" = {
        angulo <- runif(m, 0.4, 2.15 * pi)
        raio <- 0.35 * angulo
        fase <- angulo + (k - 1) * pi
        cbind(raio * cos(fase) + rnorm(m, 0, 0.17),
              raio * sin(fase) + rnorm(m, 0, 0.17))
      },
      "Covariância igual" = {
        MASS::mvrnorm(m, c(c(-0.65, 0.65)[k], 0),
                      matrix(c(1, 0.35, 0.35, 1), 2))
      }
    )
    data.frame(x1 = x[, 1], x2 = x[, 2], classe = classes[k])
  })
  dados <- do.call(rbind, amostra)
  dados$classe <- factor(dados$classe, levels = classes)
  dados
}

dados_gaussianos <- function(n, diferentes) {
  stopifnot(n %% 2 == 0L)
  p <- 7
  covariancia <- diag(p)
  covariancia[1, 2] <- covariancia[2, 1] <- 0.75
  outra_covariancia <- covariancia
  if (diferentes) {
    outra_covariancia[1, 2] <- outra_covariancia[2, 1] <- -0.75
    diag(outra_covariancia)[3:5] <- 2.5
  }
  media <- c(0.55, 0.25, 0.35, rep(0, p - 3))
  x <- rbind(MASS::mvrnorm(n / 2, -media, covariancia),
             MASS::mvrnorm(n / 2, media, outra_covariancia))
  dados <- as.data.frame(x)
  names(dados) <- paste0("x", seq_len(p))
  dados$classe <- factor(rep(classes, each = n / 2), levels = classes)
  dados
}

dados_pima <- function() {
  treino <- MASS::Pima.tr
  teste <- MASS::Pima.te
  names(treino)[names(treino) == "type"] <- "classe"
  names(teste)[names(teste) == "type"] <- "classe"
  list(treino = treino, teste = teste)
}
