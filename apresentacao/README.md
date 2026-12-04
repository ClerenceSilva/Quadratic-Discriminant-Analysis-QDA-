# Slides para a gravação

[PDF](slides_qda.pdf) · [Fonte Quarto](slides_qda.qmd)

O arquivo [main.tex](main.tex) é o tema Prism original. O Quarto carrega dele a paleta, os cartões e os blocos e produz os gráficos a partir das tabelas em resultados/.

O vídeo tem limite de 10 minutos. Esta divisão reserva 40 segundos para transições.

| Tempo | Conteúdo |
| --- | --- |
| 0:00–0:45 | Apresentar os integrantes, registrar a autorização do trio e justificar a escolha da QDA. |
| 0:45–2:30 | Explicar o escore, a fronteira e a diferença entre LDA e QDA. |
| 2:30–4:30 | Contrastar elipses e espirais. No gráfico, explicar o desempenho radial de QDA e Naive Bayes e identificar os hiperparâmetros fixos. |
| 4:30–6:15 | Mostrar o contraste nos dois regimes. Em n = 20, são 10 casos por classe para sete preditores. |
| 6:15–8:35 | Explicar os casos completos, a priori positiva de 34% e os erros observados. |
| 8:35–9:20 | Interpretar o intervalo da Pima e delimitar as conclusões aos cenários estudados. |

Na abertura, expliquem como os três contribuíram para o desenvolvimento e para a gravação. Reservem uma fala para cada integrante.

Ao explicar a regra de decisão, lembrar que a QDA usa uma matriz invertível por classe. Em círculos concêntricos, até um modelo com covariâncias diagonais pode separar as classes pelo raio. Na Pima, mencionar que a glicose pertence ao contexto diagnóstico e que a cronologia da medição e do rótulo não está estabelecida nesta base. O intervalo usa apenas a reamostragem dos casos de teste, com os modelos já ajustados.

O [material complementar](../resultados/) reúne os resultados com prioris iguais, sem glicose, com diferentes partições e sob regularização. O contraste principal do vídeo usa as configurações originais. A QDA é o método novo do seminário. Usamos a LDA como referência direta para comparar o efeito de estimar uma covariância por classe. No slide 6, indiquem que KNN, Naive Bayes gaussiano e SVM com kernel são os métodos estudados em aula que entram na comparação.

Para gerar o PDF, execute `quarto render apresentacao/slides_qda.qmd` da raiz do repositório.
