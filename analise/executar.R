# Rode da raiz com Rscript analise/executar.R.
if (!file.exists("analise/01_dados.R")) {
  stop("Execute a partir da raiz do repositório.")
}
pacotes <- c("MASS", "class", "e1071", "ggplot2", "scales")
faltando <- pacotes[!vapply(pacotes, requireNamespace, logical(1), quietly = TRUE)]
if (length(faltando)) stop("Instale os pacotes: ", paste(faltando, collapse = ", "))

arquivos <- c("01_dados.R", "02_modelos.R", "03_experimentos.R", "04_saidas.R", "05_diagnosticos.R")
for (arquivo in arquivos) source(file.path("analise", arquivo), encoding = "UTF-8")

message("Simulações bidimensionais...")
geometrias <- simular_geometrias()
message("Experimento de tamanho amostral...")
tamanho <- simular_tamanho()
message("Aplicação à base Pima...")
pima <- aplicar_pima()
verificacao <- verificar_qda_manual()
salvar_saidas(geometrias, tamanho, pima, verificacao)
message("Resultados gerados em resultados/.")
