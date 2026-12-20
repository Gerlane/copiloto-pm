# Copiloto de PM

**Um orquestrador de agentes de IA que prepara a resposta a tickets de clientes para a PM revisar.**
Feito em Ruby on Rails + Claude API, como projeto de portfólio de Product Management.

> O produto atendido, o **Fluxa** (uma plataforma B2B de workflow), e todos os tickets são **fictícios**.

## O problema
A PM de um produto B2B gasta horas por semana com o mesmo ciclo: entender o ticket, procurar a regra na spec, notar lacunas, estimar prioridade e escrever a resposta.
O Copiloto faz o trabalho de preparação. A PM revisa e decide.

## Como funciona
1. O ticket chega.
2. O **orquestrador** chama a **Triagem**, que classifica em bug, melhoria, dúvida ou duplicado.
3. Com a categoria, o orquestrador escolhe a **rota** de agentes:

| Agente | Função |
|---|---|
| Triagem | Classifica, define severidade e detecta duplicados |
| Pesquisa de regras | Encontra a regra nas specs e o paliativo, citando a fonte |
| Revisão de spec | Só quando a regra é ambígua ou não existe: aponta a lacuna e faz uma pergunta para a PM |
| Priorização (RICE) | Para melhorias: estima os fatores; o sistema calcula a nota |
| Resposta ao cliente | Redige a resposta, sem prometer prazo |

4. A PM revisa o rascunho, edita se quiser e aprova. **Nada sai sem aprovação humana.**

Mais detalhes: [PRD](docs/PRD.md) · [Arquitetura](docs/arquitetura.md) · [Decisões](docs/decisoes.md) · [Evals](docs/evals.md) · [Guia de estudo](docs/guia-de-estudo.md)

## Como rodar

Requisitos: Ruby 3.3+.

```bash
bundle install
```

```bash
bin/rails db:prepare
```

**Modo demonstração** (sem custo, sem credencial, respostas simuladas):

```bash
LLM_MODE=fake bin/rails db:seed
```

```bash
LLM_MODE=fake bin/rails server
```

**Com a Claude API** (usa tokens): faça login com `ant auth login` ou defina a variável `ANTHROPIC_API_KEY`, depois:

```bash
bin/rails db:seed
```

```bash
bin/rails server
```

Abra http://localhost:3000.

## Evals
```bash
bin/rails evals:triagem
```
Roda 30 tickets com gabarito e mostra a taxa de acerto, a matriz de confusão e os erros. Detalhes em [docs/evals.md](docs/evals.md).

## Métricas no painel
- **Aprovadas sem edição:** principal sinal de qualidade.
- **Tempo e tokens por ticket:** custo da operação.

---

## English summary
**PM Copilot** is a multi-agent orchestrator (Ruby on Rails + Claude API) that prepares replies to customer tickets for a Product Manager to review.
A triage agent classifies each ticket (bug, feature request, question or duplicate), and a rule-based orchestrator routes it through specialist agents: rule research over product specs, spec gap review, RICE prioritization, and reply drafting. Every reply requires human approval.
The project includes a PRD, architecture and decision records, and an evaluation suite (30 labeled tickets) that measures triage accuracy against a keyword baseline.
All product data is fictional.
