cor_modelo <- c("LDA" = "#27E7F2", "QDA" = "#FF4FD8", "Naive Bayes" = "#FFD166",
                "KNN" = "#9EFFA8", "SVM radial" = "#8B5CFF")
tema_prism <- ggplot2::theme_minimal(base_size = 13) +
  ggplot2::theme(
    text = ggplot2::element_text(color = "#EAFBFF"),
    axis.text = ggplot2::element_text(color = "#B9D2DD"),
    axis.title = ggplot2::element_text(color = "#EAFBFF"),
    panel.grid.major = ggplot2::element_line(color = "#294452", linewidth = 0.3),
    panel.grid.minor = ggplot2::element_blank(),
    plot.background = ggplot2::element_rect(fill = "#091B2A", colour = NA),
    panel.background = ggplot2::element_rect(fill = "#091B2A", colour = NA),
    strip.background = ggplot2::element_rect(fill = "#102B3D", colour = NA),
    strip.text = ggplot2::element_text(color = "#EAFBFF", face = "bold"),
    legend.position = "bottom",
    legend.text = ggplot2::element_text(color = "#EAFBFF"),
    legend.title = ggplot2::element_blank()
  )

resumir_metricas <- function(dados, grupos) {
  medidas <- c("acuracia", "balanceada", "sensibilidade", "especificidade",
               "ajuste_s", "predicao_s")
  grupo <- dados[, grupos, drop = FALSE]
  medias <- aggregate(dados[medidas], grupo, mean)
  desvios <- aggregate(dados[medidas], grupo, sd)
  stopifnot(identical(medias[grupos], desvios[grupos]))
  names(desvios)[match(medidas, names(desvios))] <- paste0(medidas, "_dp")
  cbind(medias, desvios[setdiff(names(desvios), grupos)])
}

contraste_pareado <- function(tamanho) {
  chaves <- c("regime", "n", "repeticao")
  qda <- subset(tamanho, modelo == "QDA", c(chaves, "balanceada"))
  lda <- subset(tamanho, modelo == "LDA", c(chaves, "balanceada"))
  pares <- merge(qda, lda, by = chaves, suffixes = c("_qda", "_lda"))
  stopifnot(nrow(pares) == nrow(qda), nrow(pares) == nrow(lda))
  pares$diferenca_pp <- 100 * (pares$balanceada_qda - pares$balanceada_lda)
  grupos <- pares[c("regime", "n")]
  resumo <- aggregate(pares["diferenca_pp"], grupos, mean)
  resumo$dp_pp <- aggregate(pares["diferenca_pp"], grupos, sd)$diferenca_pp
  resumo$vitorias_qda <- aggregate(pares["diferenca_pp"], grupos, function(x) sum(x > 0))$diferenca_pp
  resumo$repeticoes <- aggregate(pares["diferenca_pp"], grupos, length)$diferenca_pp
  resumo
}

figura_fronteiras <- function(exibir = cenarios) {
  set.seed(1404)
  grade <- expand.grid(x1 = seq(-3.4, 3.4, length.out = 110),
                       x2 = seq(-3.4, 3.4, length.out = 110))
  predicoes <- list()
  pontos <- list()
  for (cenario in cenarios) {
    treino <- dados_2d(300L, cenario)
    cenario <- factor(cenario, levels = cenarios)
    for (modelo in c("LDA", "QDA")) {
      classe <- ajustar(modelo, treino)$predizer(grade)
      predicoes[[length(predicoes) + 1L]] <-
        data.frame(grade, classe, cenario, modelo)
      pontos[[length(pontos) + 1L]] <- data.frame(treino, cenario, modelo)
    }
  }

  regioes <- subset(do.call(rbind, predicoes), cenario %in% exibir)
  observacoes <- subset(do.call(rbind, pontos), cenario %in% exibir)
  ggplot2::ggplot(regioes, ggplot2::aes(x1, x2)) +
    ggplot2::geom_raster(ggplot2::aes(fill = classe)) +
    ggplot2::geom_point(data = observacoes,
                        ggplot2::aes(color = classe), size = 0.55, alpha = 0.85) +
    ggplot2::facet_grid(modelo ~ cenario) +
    ggplot2::scale_colour_manual(values = c(No = "#27E7F2", Yes = "#FF4FD8"),
                                 labels = c("Classe A", "Classe B")) +
    ggplot2::scale_fill_manual(values = c(No = "#153647", Yes = "#4B2348"),
                               guide = "none") +
    ggplot2::coord_fixed(xlim = c(-3.35, 3.35), ylim = c(-3.35, 3.35),
                         expand = FALSE) +
    ggplot2::labs(x = NULL, y = NULL) +
    tema_prism +
    ggplot2::theme(axis.text = ggplot2::element_blank())
}

figura_tamanho <- function(resumo) {
  resumo$modelo <- factor(resumo$modelo, levels = names(cor_modelo))
  resumo$regime <- factor(resumo$regime, levels = c("Iguais", "Diferentes"),
                          labels = c("Covariâncias iguais", "Covariâncias diferentes"))
  ggplot2::ggplot(resumo, ggplot2::aes(n, balanceada, color = modelo)) +
    ggplot2::geom_line(linewidth = 0.9) +
    ggplot2::geom_point(size = 2.3) +
    ggplot2::facet_wrap(~ regime) +
    ggplot2::scale_color_manual(values = cor_modelo) +
    ggplot2::scale_x_log10(breaks = c(20, 40, 80, 150, 300, 600)) +
    ggplot2::scale_y_continuous(labels = scales::label_percent(decimal.mark = ",")) +
    ggplot2::labs(x = "Observações de treino (escala log)", y = "Acurácia balanceada média") +
    tema_prism
}

figura_covariancias <- function(dados) {
  dados$classe <- factor(dados$classe, levels = classes,
                         labels = c("Sem diabetes", "Com diabetes"))
  limite <- max(abs(dados$covariancia))
  ggplot2::ggplot(dados, ggplot2::aes(variavel_1, variavel_2, fill = covariancia)) +
    ggplot2::geom_tile(colour = "#294452") +
    ggplot2::facet_wrap(~ classe) +
    ggplot2::scale_fill_gradient2(low = "#FF4FD8", mid = "#142636", high = "#27E7F2",
                                  limits = c(-limite, limite), name = "Covariância") +
    ggplot2::coord_fixed() +
    ggplot2::labs(x = NULL, y = NULL) +
    tema_prism +
    ggplot2::theme(legend.position = "bottom",
                   legend.title = ggplot2::element_text(colour = "#EAFBFF"))
}

salvar_saidas <- function(geometrias, tamanho, pima, verificacao) {
  dir.create("resultados/tabelas", recursive = TRUE, showWarnings = FALSE)
  dir.create("resultados/figuras", recursive = TRUE, showWarnings = FALSE)
  resumo_2d <- resumir_metricas(geometrias, c("cenario", "modelo"))
  resumo_n <- resumir_metricas(tamanho, c("regime", "n", "modelo"))
  matriz_confusao <- do.call(rbind, lapply(modelos, function(modelo) {
    matriz <- as.data.frame(table(real = pima$predicoes$real,
                                  predita = pima$predicoes[[modelo]]))
    data.frame(modelo, matriz, row.names = NULL)
  }))
  correlacoes <- do.call(rbind, lapply(classes, function(nivel) {
    x <- subset(pima$treino, classe == nivel, select = -classe)
    dados <- as.data.frame(as.table(cor(x)))
    names(dados) <- c("variavel_1", "variavel_2", "correlacao")
    data.frame(classe = nivel, dados)
  }))
  covariancias <- covariancias_pima(pima$treino)
  resumo_dobras <- as.data.frame(with(pima$folds, table(fold, classe)),
                                 responseName = "n", stringsAsFactors = FALSE)
  tabelas <- list(
    simulacoes_2d_repeticoes = geometrias, simulacoes_2d = resumo_2d,
    tamanho_repeticoes = tamanho, tamanho = resumo_n,
    tamanho_contraste = contraste_pareado(tamanho),
    pima_metricas = pima$metricas, pima_confusao = matriz_confusao,
    pima_folds = resumo_dobras, pima_knn_cv = pima$busca_knn,
    pima_svm_cv = pima$busca_svm, pima_correlacoes_treino = correlacoes,
    pima_covariancias_treino = covariancias,
    pima_contraste = bootstrap_pima(pima$predicoes), qda_manual_verificacao = verificacao
  )
  for (nome in names(tabelas)) {
    write.csv(tabelas[[nome]], file.path("resultados/tabelas", paste0(nome, ".csv")),
              row.names = FALSE, fileEncoding = "UTF-8")
  }

  ggplot2::ggsave("resultados/figuras/fronteiras.png", figura_fronteiras(),
                  width = 9, height = 4.3, dpi = 170)
  ggplot2::ggsave("resultados/figuras/fronteiras_video.png",
                  figura_fronteiras(c("Elipses", "Espirais")), width = 6.8, height = 5.1, dpi = 170)
  ggplot2::ggsave("resultados/figuras/tamanho_amostral.png", figura_tamanho(resumo_n),
                  width = 8.4, height = 3.4, dpi = 170)
  ggplot2::ggsave("resultados/figuras/pima_covariancias.png", figura_covariancias(covariancias),
                  width = 8, height = 4, dpi = 170)
  writeLines(capture.output(sessionInfo()), "resultados/session-info.txt")
}
