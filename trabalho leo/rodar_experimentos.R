source("funcoes.R", encoding = "UTF-8")
source("analises_complementares.R", encoding = "UTF-8")

set.seed(316)
dados <- lapply(cenarios, function(g) g(400))
pt <- rename(MASS::Pima.tr, classe = type)
pe <- rename(MASS::Pima.te, classe = type)
message("Fronteiras")
set.seed(317)
malhas <- lapply(dados, calcular_malha)
names(malhas) <- c("elipses", "circulos", "espiral", "mesma_cov")
malhas$pima <- calcular_malha(transmute(pt, x1 = glu, x2 = bmi, classe))

message("Simulações")
set.seed(318)
sim <- simular_comparacao()
set.seed(319)
regime <- estudo_regime()
set.seed(320)
bayes <- benchmark_bayes()
set.seed(324)
outliers <- estudo_outliers()

message("Pima")
set.seed(321)
pima <- estudo_pima(pt, pe)
set.seed(322)
pima$cv <- pima_cv(bind_rows(pt, pe))

message("Tempos")
set.seed(323)
tempos <- benchmark_tempo()

quatro <- lapply(dados, function(d) {
  c(qda = mean(predict(qda_manual(d), d) == predict(MASS::qda(classe ~ ., d), d)$class),
    nb = mean(predict(nb_manual(d), d) ==
                predict(e1071::naiveBayes(classe ~ ., d), d)))
})
stopifnot(all(unlist(quatro) == 1), nrow(sim) == 400,
          nrow(pima$pred) == 332 * 5, all(is.finite(regime$acuracia)),
          nrow(pima$cv) == 532 * 5 * 3)
evidencias <- list(regime = regime, bayes = bayes, outliers = outliers, verificacao = quatro)
meta <- list(data = Sys.time(), sessao = sessionInfo(),
             sistema = Sys.info()[c("sysname", "release", "machine")],
             fontes = tools::md5sum(c("funcoes.R", "analises_complementares.R",
                                      "rodar_experimentos.R")))
saidas <- list(dados = dados, malhas = malhas, sim = sim, pima_res = pima,
               res_custo = tempos, evidencias = evidencias, meta = meta)
# Um diretório temporário mantém resultados incompletos fora dos nomes publicados.
dir.create("resultados", showWarnings = FALSE)
temporaria <- tempfile("experimentos-", tmpdir = "resultados")
dir.create(temporaria)
for (nome in names(saidas)) {
  saveRDS(saidas[[nome]], file.path(temporaria, paste0(nome, ".rds")), version = 3)
}
stopifnot(all(file.copy(list.files(temporaria, full.names = TRUE), "resultados",
                        overwrite = TRUE)))
unlink(temporaria, recursive = TRUE)
