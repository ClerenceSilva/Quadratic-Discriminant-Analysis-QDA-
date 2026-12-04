# Execute com Rscript --vanilla rodar_experimentos.R na pasta trabalho leos.
# QDA_RESULTADOS pode apontar para uma pasta nova para cada execução.
if (!l10n_info()[["UTF-8"]]) {
  stop("Configure um locale UTF-8 antes de executar. Consulte README.md.")
}
pacotes <- c("MASS", "e1071", "class", "ggplot2", "dplyr", "tidyr")
disponiveis <- vapply(pacotes, requireNamespace, logical(1), quietly = TRUE)
if (any(!disponiveis)) {
  stop("Instale os pacotes: ", paste(pacotes[!disponiveis], collapse = ", "))
}
source("funcoes.R", encoding = "UTF-8")
pasta <- pasta_resultados()
if (file.exists(pasta) || !dir.create(pasta, recursive = TRUE, showWarnings = FALSE)) {
  stop("Use uma pasta nova em QDA_RESULTADOS: ", pasta)
}

executar <- function(arquivo, fun) {
  message("[rodando] ", arquivo)
  resultado <- fun()
  saveRDS(resultado, file.path(pasta, arquivo))
  resultado
}

pima_tr <- MASS::Pima.tr |> rename(classe = type)
pima_te <- MASS::Pima.te |> rename(classe = type)

dados <- executar("dados.rds", function() {
  set.seed(316)
  lapply(cenarios, function(gerar) gerar(400L))
})

# Confere as implementações manuais num conjunto independente.
set.seed(317)
for (nome in names(cenarios)) {
  d <- dados[[nome]]
  teste <- cenarios[[nome]](800L)
  qda_ref <- MASS::qda(classe ~ ., data = d)
  nb_ref <- e1071::naiveBayes(classe ~ ., data = d)
  stopifnot(all(predict(qda_manual(d), teste) == predict(qda_ref, teste)$class),
            all(predict(nb_manual(d), teste) == predict(nb_ref, teste, type = "class")))
}

malhas <- executar("malhas.rds", function() {
  set.seed(316)
  chaves <- c(
    elipses = "Elipses (covariâncias diferentes)",
    circulos = "Círculos concêntricos",
    espiral = "Espiral",
    mesma_cov = "Mesma covariância"
  )
  stopifnot(all(chaves %in% names(dados)))
  m <- lapply(setNames(dados[unname(chaves)], names(chaves)), calcular_malha)
  pima_2d <- pima_tr |> transmute(x1 = glu, x2 = bmi, classe = classe)
  m$pima <- calcular_malha(pima_2d)
  m
})

sim <- executar("sim.rds", function() {
  simular_comparacao(reps = 20L, n_treino = 300L)
})

pima_res <- executar("pima_res.rds", function() {
  set.seed(316)
  avaliar_metodos(pima_tr, pima_te)
})

res_custo <- executar("res_custo.rds", function() {
  set.seed(316)
  custo_vs_n(gerar_elipses, ns = c(200, 500, 1000, 2000), n_teste = 2000, reps = 3L)
})

# Publica o manifesto por último. Rodadas incompletas não podem ser renderizadas.
manifesto <- list(
  data = Sys.time(),
  R = R.version.string,
  sistema = Sys.info()[c("sysname", "release", "machine")],
  pacotes = vapply(pacotes, function(p) as.character(packageVersion(p)), character(1)),
  scripts_md5 = md5_por_nome(arquivos_experimento),
  resultados_md5 = md5_por_nome(arquivos_resultados, pasta)
)
temp <- tempfile(tmpdir = pasta)
saveRDS(manifesto, temp)
if (!file.rename(temp, file.path(pasta, "meta.rds"))) {
  stop("Não foi possível publicar o manifesto dos resultados.")
}
message("Resultados validados em ", normalizePath(pasta))
