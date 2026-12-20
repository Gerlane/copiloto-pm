# PRD · Copiloto de PM

> Projeto de portfólio. O produto atendido (Fluxa) e todos os dados são fictícios.

## 1. Problema
Em empresas B2B SaaS, a PM recebe um fluxo constante de tickets de clientes: bugs, pedidos de melhoria e dúvidas.
Para cada um, ela repete o mesmo trabalho manual:

1. entender o que o cliente quer e classificar;
2. procurar nas specs e na documentação se já existe regra para aquilo;
3. perceber quando a spec tem uma lacuna;
4. estimar a prioridade de uma melhoria;
5. escrever uma resposta cordial, com paliativo quando houver.

**Hipótese de custo:** 10 a 20 minutos por ticket. Com 30 tickets por semana, são de 5 a 10 horas semanais de trabalho repetitivo, tempo que sai de discovery e estratégia.

## 2. Persona
**Ana, PM de uma plataforma B2B de workflow.** Atende cerca de 400 empresas clientes. Responde tickets encaminhados pelo suporte, mantém as specs e prioriza o backlog. Dor principal: "passo o dia apagando incêndio e procurando regra em documento".

## 3. Objetivo
Reduzir o tempo da PM por ticket **sem perder qualidade nem controle**: o Copiloto prepara tudo, e a PM revisa e decide.

## 4. Fora do escopo (v1)
- Enviar resposta ao cliente sem aprovação humana.
- Integração com Jira, Zendesk ou e-mail (os tickets entram por formulário).
- Busca semântica (RAG) na base: a base é pequena e vai inteira no prompt.
- Atualizar specs automaticamente: o agente só **sugere**.

## 5. Solução
Um **orquestrador** que recebe o ticket, chama a **Triagem** e, com base na categoria, escolhe a rota de agentes especialistas:

| Categoria | Rota |
|---|---|
| Bug | Triagem → Pesquisa de regras → (Revisão de spec) → Resposta |
| Dúvida | Triagem → Pesquisa de regras → (Revisão de spec) → Resposta |
| Melhoria | Triagem → Pesquisa de regras → (Revisão de spec) → Priorização RICE → Resposta |
| Duplicado | Triagem → Resposta |

A Revisão de spec só roda quando a regra está ambígua ou não existe. Toda rota termina em **revisão humana**.

## 6. Requisitos
- **RF1.** Classificar o ticket em bug, melhoria, dúvida ou duplicado, com severidade e área.
- **RF2.** Identificar duplicados a partir da lista de problemas conhecidos.
- **RF3.** Citar a fonte (spec e regra) de toda afirmação sobre o comportamento do produto.
- **RF4.** Apontar lacunas na spec e propor uma pergunta objetiva para a PM.
- **RF5.** Estimar fatores RICE para melhorias; a nota é calculada pelo sistema.
- **RF6.** Redigir resposta sem prometer prazo e sem expor termos internos.
- **RF7.** Exigir aprovação humana antes de qualquer resposta ser considerada enviada.
- **RNF1.** Registrar cada execução de agente (entrada, saída, tempo, tokens) para auditoria.
- **RNF2.** Funcionar sem credencial em modo de demonstração (respostas simuladas).

## 7. Métricas de sucesso
| Métrica | Como medir | Meta da v1 |
|---|---|---|
| Acerto da triagem (categoria) | Eval com 30 casos e gabarito | ≥ 85% |
| Respostas aprovadas sem edição | Comparação entre rascunho e texto aprovado | ≥ 60% |
| Tempo da PM por ticket | Antes x depois (autorrelato) | −50% |
| Custo por ticket | Tokens registrados × preço | Acompanhar |

**Métrica de proteção:** nenhuma resposta com prazo prometido ou termo interno (verificar na revisão).

## 8. Riscos e mitigação
| Risco | Mitigação |
|---|---|
| O modelo inventa uma regra | Prompt exige citar a fonte; revisão humana obrigatória; status "inexistente" é uma saída válida |
| Tom inadequado com o cliente | Regras de tom no prompt e campo "pontos de atenção" para o revisor |
| Classificação errada leva à rota errada | Eval de triagem; campo de confiança; a PM vê a rota e pode reprocessar |
| Custo alto | Triagem com esforço baixo; cache da base de conhecimento; rota curta para duplicados |
| Exposição de dados reais | Projeto usa só dados fictícios |

## 9. Próximos passos (v2)
- Eval da resposta com rubrica e um modelo como juiz (LLM-as-judge).
- Aprender com as edições da PM: guardar o antes e o depois para melhorar o prompt.
- Integração com uma ferramenta de tickets.
- RAG quando a base de conhecimento crescer.
