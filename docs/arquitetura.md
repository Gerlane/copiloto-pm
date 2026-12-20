# Arquitetura

## Visão geral

```mermaid
flowchart TD
    C[Ticket do cliente] --> O{{Orquestrador}}
    O --> T[1. Triagem]
    T -->|categoria| R{Qual rota?}
    R -->|duplicado| W
    R -->|bug / dúvida / melhoria| P[2. Pesquisa de regras]
    P -->|regra ambígua ou inexistente| S[3. Revisão de spec]
    P -->|regra definida| X{É melhoria?}
    S --> X
    X -->|sim| Z[4. Priorização RICE]
    X -->|não| W[5. Resposta ao cliente]
    Z --> W
    W --> H[/Revisão humana/]
    H -->|aprova, com ou sem edição| E[Resposta final]

    KB[(Base de conhecimento:\nspecs, guias,\nproblemas conhecidos)] -.-> T & P & S & Z
```

## Peças do código

| Peça | Arquivo | O que faz |
|---|---|---|
| Orquestrador | `app/orchestrators/ticket_orchestrator.rb` | Decide a rota, passa o contexto entre agentes, registra tudo |
| Base dos agentes | `app/agents/application_agent.rb` | Contrato comum: prompt, schema, modo fake |
| Agentes | `app/agents/*_agent.rb` | Um especialista por arquivo |
| Cliente da API | `app/services/llm.rb` | Única chamada à Claude API, com saída estruturada e tratamento de erros |
| Base de conhecimento | `knowledge/` + `app/services/knowledge_base.rb` | Specs e guias do produto fictício |
| Job | `app/jobs/process_ticket_job.rb` | Roda o orquestrador em segundo plano |
| Registro | `AgentRun` (modelo) | Entrada, saída, tempo e tokens de cada agente |
| Evals | `evals/` + `lib/tasks/evals.rake` | Mede o acerto da triagem contra um gabarito |

## Como os agentes conversam
Os agentes não falam entre si. O orquestrador guarda um **contexto** (um Hash) e, a cada passo, entrega para o próximo agente tudo o que os anteriores descobriram.
Exemplo: o Redator de resposta recebe a triagem, a regra encontrada e o paliativo, e escreve a partir disso.

## Chamada à Claude API
Cada agente faz **uma** chamada com:
- `system`: instruções do agente + base de conhecimento (marcado para cache, porque se repete);
- `messages`: o ticket e o contexto;
- `output_config.format`: um JSON Schema. A resposta sempre volta nesse formato, pronta para o código usar;
- `output_config.effort`: "low" na triagem (tarefa simples), "medium" nas demais;
- `fallbacks: :default`: se o modelo recusar por política, a API tenta outro modelo automaticamente.
