# Guia de estudo: entendendo o projeto pelo código

Leia nesta ordem. Cada passo tem o arquivo, o conceito e uma pergunta para checar se entendeu.

## 1. O problema e as decisões (sem código)
- Leia `docs/PRD.md` e `docs/decisoes.md`.
- **Cheque:** por que a rota é decidida pelo código e não pela IA?

## 2. A base de conhecimento
- Arquivos: `knowledge/specs/`, `knowledge/docs/`, `knowledge/problemas-conhecidos.md`.
- **Conceito:** é a "memória" dos agentes. Os agentes só podem afirmar o que está aqui.
- Repare nas lacunas de propósito (SPEC-02: campo oculto é obrigatório?).
- **Cheque:** que agente deveria encontrar essa lacuna?

## 3. A chamada à Claude API
- Arquivo: `app/services/llm.rb`.
- **Conceitos:**
  - `system`: as instruções fixas (quem o agente é). `messages`: o caso da vez.
  - `output_config.format` com JSON Schema: obriga a resposta a vir num formato exato. É isso que deixa o código confiar no campo `categoria`.
  - `effort`: quanto o modelo "pensa". Tarefa simples, esforço baixo e mais barato.
  - `cache_control`: a parte do prompt que se repete (a base de conhecimento) fica em cache e custa menos.
  - `stop_reason`: por que a resposta terminou. Tratamos `refusal` (recusa) e `max_tokens` (resposta cortada).
- **Cheque:** o que aconteceria se a resposta viesse em texto livre em vez de JSON?

## 4. Um agente
- Comece por `app/agents/application_agent.rb` e depois `app/agents/triage_agent.rb`.
- **Conceito:** todo agente tem 3 partes: `system_prompt` (papel e regras), `schema` (formato da saída) e `build_prompt` (o caso concreto).
- O `fake_output` é a versão simulada, usada sem API.
- **Cheque:** se você quisesse uma nova categoria "elogio", que arquivos mudaria?

## 5. O orquestrador
- Arquivo: `app/orchestrators/ticket_orchestrator.rb`.
- **Conceitos:**
  - `ROUTES`: a tabela de rotas por categoria.
  - `@context`: o "caderno" onde cada agente anota o que descobriu, que o próximo agente lê.
  - `needs_spec_review?`: a regra que decide se a Revisão de spec roda.
  - `run`: executa um agente e grava um `AgentRun` (a caixa-preta para auditoria).
- **Cheque:** em que ordem os agentes rodam para um pedido de melhoria cuja regra está definida?

## 6. A parte Rails
- `app/jobs/process_ticket_job.rb`: roda o orquestrador em segundo plano, para a tela não travar.
- `app/controllers/tickets_controller.rb`: criar, ver, aprovar, reprocessar.
- `app/models/ticket.rb`: o `approve!` registra se a PM editou o rascunho (a métrica principal).
- `app/views/tickets/show.html.erb`: a tela com a rota, o trabalho de cada agente e a revisão.

## 7. Evals
- `evals/casos_triagem.yml` (os casos) e `lib/tasks/evals.rake` + `app/services/eval_report.rb` (a medição).
- Rode com `LLM_MODE=fake bin/rails evals:triagem` e leia o relatório em `evals/resultados/`.
- **Exercício:** rode com a API, ache a confusão mais comum na matriz, ajuste o prompt da triagem e rode de novo. Registre em `docs/evals.md`. Essa história de "medi, aprendi, melhorei" é o coração do case.

## Vocabulário rápido
| Termo | Significado |
|---|---|
| Agente | Um modelo de IA com um papel, instruções e formato de saída definidos |
| Orquestrador | Quem decide a ordem dos agentes e passa informação entre eles |
| Prompt de sistema | Instruções fixas que definem o papel do agente |
| Saída estruturada | Resposta obrigatoriamente num formato (JSON Schema) |
| Token | Pedaço de texto; é a unidade de custo da API |
| Eval | Bateria de testes com gabarito para medir a qualidade |
| Human-in-the-loop | Uma pessoa revisa antes da ação final |
| Linha de base | Um método simples para comparar; o agente precisa ser melhor que ela |
