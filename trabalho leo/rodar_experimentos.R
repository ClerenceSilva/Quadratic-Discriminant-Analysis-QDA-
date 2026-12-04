# =====================================================================
# rodar_experimentos.R
# Roda UMA vez os cálculos caros (simulações, tunagem de hiperparâmetros,
# malhas das fronteiras, tempos) e salva tudo em resultados/*.rds.
# O slides_qda.qmd só LÊ esses arquivos, então renderizar o slide depois
# de mudar só o texto leva segundos.
#
# Como usar (com a pasta de trabalho = pasta de funcoes.R e slides_qda.qmd):
#   Rscript rodar_experimentos.R          # no terminal
#   source("rodar_experimentos.R")        # ou no console do R
#
# Para refazer um experimento: apague o .rds correspondente em resultados/
# (ou ponha FORCAR <- TRUE para refazer todos).
#
# IMPORTANTE para os tempos: rode com o computador "quieto" (sem renderizar
# outros documentos, sem navegador pesado, sem outros processos de R em
# paralelo) e na MESMA máquina onde os tempos serão apresentados.
# =====================================================================

source("funcoes.R")

FORCAR <- FALSE
dir.create("resultados", showWarnings = FALSE)

executar <- function(arquivo, fun) {
  f <- file.path("resultados", arquivo)
  if (file.exists(f) && !FORCAR) {
    message("[pulado]   ", arquivo, " (já existe)")
    return(invisible(readRDS(f)))
  }
  message("[rodando]  ", arquivo, " ...")
  t0 <- Sys.time()
  res <- fun()
  saveRDS(res, f)
  message("[salvo]    ", arquivo, "  (",
          round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), " min)")
  invisible(res)
}

pima_tr <- MASS::Pima.tr |> rename(classe = type)
pima_te <- MASS::Pima.te |> rename(classe = type)

# 1) Dados simulados usados nas figuras (400 observações por cenário) ----------
dados <- executar("dados.rds", function() {
  set.seed(316)
  lapply(cenarios, function(g) g(400))
})

# 1b) Conferência: nb_manual() deve classificar igual ao e1071::naiveBayes() --------
conc_nb <- sapply(dados, function(d) {
  nb_ref <- e1071::naiveBayes(classe ~ ., data = d)
  mean(predict(nb_manual(d), d) == predict(nb_ref, d[c("x1", "x2")], type = "class"))
})
message("Concordância nb_manual x e1071::naiveBayes (esperado ~100%): ",
        paste0(sprintf("%.1f%%", 100 * conc_nb), collapse = " | "))

# 2) Malhas das fronteiras de decisão (inclui a tunagem de k-NN e SVM) ---------
malhas <- executar("malhas.rds", function() {
  set.seed(316)
  m <- lapply(dados, calcular_malha)
  names(m) <- c("elipses", "circulos", "espiral", "mesma_cov")
  pima_2d <- pima_tr |> transmute(x1 = glu, x2 = bmi, classe = classe)
  m$pima <- calcular_malha(pima_2d)
  m
})

# 3) Comparação em dados simulados: métricas e tempos (20 repetições) ----------
sim <- executar("sim.rds", function() {
  set.seed(316)
  simular_comparacao(reps = 20, n_treino = 300)
})

# 4) Pima: partição original (Pima.tr treina; Pima.te testa) -------------------
pima_res <- executar("pima_res.rds", function() {
  set.seed(316)
  avaliar_metodos(pima_tr, pima_te)
})

# 5) Custo x tamanho do treino --------------------------------------------------
res_custo <- executar("res_custo.rds", function() {
  set.seed(316)
  custo_vs_n(gerar_elipses, ns = c(200, 500, 1000, 2000), n_teste = 2000, reps = 3)
})

# 6) Metadados (para saber de quando/onde vieram os resultados) ----------------
saveRDS(
  list(
    data     = Sys.time(),
    R        = R.version.string,
    sistema  = Sys.info()[c("sysname", "release", "machine")],
    pacotes  = sapply(c("MASS", "e1071", "class", "ggplot2", "dplyr", "tidyr"),
                      function(p) as.character(packageVersion(p))),
    funcoes_md5 = unname(tools::md5sum("funcoes.R"))
  ),
  file.path("resultados", "meta.rds")
)

message("\nPronto. Arquivos em: ", normalizePath("resultados"))
print(list.files("resultados"))
