# Evals

## O que é
Um eval é uma bateria de casos de teste com gabarito, usada para medir a taxa de acerto de um agente.
Como a resposta de um modelo varia, não basta testar uma vez: mede-se em vários casos e acompanha-se a evolução entre versões.

## Eval da Triagem
- **Casos:** `evals/casos_triagem.yml`, 30 tickets fictícios (9 bugs, 10 dúvidas, 5 melhorias, 6 duplicados).
- **Casos de fronteira de propósito:** dúvida x melhoria (T18, T23), bug x duplicado (T05, T09), regra ambígua (T26).
- **Métricas:** acerto de categoria, severidade exata, severidade com tolerância de um nível, acerto do ID de duplicado, custo.
- **Como rodar:**

```bash
bin/rails evals:triagem
```

O relatório sai em `evals/resultados/`, com a matriz de confusão e a lista de erros.

## Histórico de versões

| Versão | O que mudou | Categoria | Severidade exata | Duplicados | Custo |
|---|---|---|---|---|---|
| Linha de base | Palavras-chave (modo fake) | 57% | 63% | 33% | US$ 0 |
| v1 | Primeiro prompt da triagem | _rodar_ | _rodar_ | _rodar_ | _rodar_ |

> Preencha a linha da v1 depois de rodar com a API. A cada ajuste de prompt, adicione uma linha e escreva o que aprendeu.

## Próximo eval: qualidade da resposta
Para o Redator de resposta não há gabarito exato, então o plano é uma **rubrica** avaliada por outro modelo (LLM-as-judge):
1. Agradece e usa o nome do cliente?
2. Explica a situação de acordo com a regra encontrada?
3. Inclui o paliativo quando existe?
4. Não promete prazo?
5. Não usa termos internos (IDs, "backlog", nomes de spec)?
