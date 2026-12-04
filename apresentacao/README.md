# Slides para a gravação

[PDF](slides_qda.pdf) · [Fonte Quarto](slides_qda.qmd) · [Roteiro de falas](roteiro_falas_qda.md)

O arquivo [main.tex](main.tex) é o tema Prism original. O Quarto carrega dele a paleta, os cartões e os blocos e produz os gráficos a partir das tabelas em resultados/.

O vídeo tem limite de 10 minutos. A divisão sugerida no roteiro cobre os 13 slides em 9min20s e reserva 40 segundos para pausas e transições.

| Integrante | Slides | Tempo | Conteúdo |
| --- | --- | --- | --- |
| João | 1–4 | 0:00–2:38 | Justificativa, regra de decisão e relação com LDA e Naive Bayes gaussiano |
| Leonardo | 5–8 | 2:38–6:04 | Fronteiras e efeito do tamanho do treino |
| Vinicius | 9–13 | 6:04–9:20 | Pima, erros, intervalo, análise crítica e conclusão |

Na abertura, expliquem como os três contribuíram para o desenvolvimento e para a gravação. Reservem uma fala para cada integrante.

A revisão aproveita do PDF enviado por Leonardo a ligação com o Naive Bayes gaussiano, a leitura das geometrias e a discussão de pontos fortes e limitações. Os gráficos e as métricas vêm do pipeline do repositório.

Ao explicar a regra de decisão, lembrar que a QDA usa uma matriz invertível por classe. Em círculos concêntricos, até um modelo com covariâncias diagonais pode separar as classes pelo raio. Na Pima, mencionar que a glicose pertence ao contexto diagnóstico e que a cronologia da medição e do rótulo não está estabelecida nesta base. O intervalo usa apenas a reamostragem dos casos de teste, com os modelos já ajustados.

O [material complementar](../resultados/) reúne os resultados com prioris iguais, sem glicose, com diferentes partições e sob regularização. O contraste principal do vídeo usa as configurações originais. A QDA é o método novo do seminário. Usamos a LDA como referência direta para comparar o efeito de estimar uma covariância por classe. No slide 6, indiquem que KNN, Naive Bayes gaussiano e SVM com kernel são os métodos estudados em aula que entram na comparação.

Para gerar o PDF, execute `quarto render apresentacao/slides_qda.qmd` da raiz do repositório.
