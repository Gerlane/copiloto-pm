# Registro de decisões

Formato curto de ADR (Architecture Decision Record), escrito do ponto de vista de produto.

### D1. Rota decidida por regras, não pelo modelo
**Contexto:** o orquestrador poderia ser outro modelo de linguagem, escolhendo livremente que agente chamar.
**Decisão:** a Triagem (modelo) classifica; a rota (código) é uma tabela fixa por categoria.
**Por quê:** previsível, explicável para o time, fácil de testar e mais barato. Para quatro categorias, flexibilidade extra não paga o custo.
**Quando rever:** se surgirem casos que não cabem em nenhuma rota.

### D2. Agentes especialistas em vez de um prompt único
**Decisão:** cinco agentes com uma tarefa cada.
**Por quê:** cada um pode ser avaliado e melhorado separadamente (dá para fazer eval só da triagem); prompts menores são mais fáceis de manter; a rota pula agentes desnecessários (um duplicado não passa por pesquisa nem priorização).
**Custo aceito:** mais chamadas à API por ticket.

### D3. Revisão humana obrigatória
**Decisão:** nenhuma resposta sai sem aprovação.
**Por quê:** o erro de uma resposta errada para o cliente custa caro (confiança, promessa indevida). A métrica "aprovadas sem edição" mostra quando o sistema ganha confiança para, no futuro, automatizar casos simples.

### D4. O modelo estima, o código calcula
**Decisão:** no RICE, o agente estima alcance, impacto, confiança e esforço; a fórmula roda em Ruby.
**Por quê:** a conta é sempre a mesma e auditável. Modelos de linguagem não são calculadoras confiáveis.

### D5. Saída estruturada (JSON Schema) em todos os agentes
**Por quê:** o orquestrador precisa de campos confiáveis (por exemplo, `categoria`) para decidir a rota. Texto livre exigiria interpretação e quebraria com facilidade.

### D6. Base de conhecimento inteira no prompt, sem RAG
**Por quê:** a base tem poucos documentos; mandar tudo é mais simples e evita o risco de a busca não achar o trecho certo. Com cache, o custo de repetir a base cai.
**Quando rever:** quando a base passar de algumas dezenas de documentos.

### D7. "Não sei" é uma resposta válida
**Decisão:** a Pesquisa de regras tem o status `inexistente`, e o Redator é instruído a não inventar comportamento.
**Por quê:** o maior risco do produto é afirmar uma regra que não existe. Preferimos encaminhar para a PM a arriscar.

### D8. Modo fake
**Decisão:** com `LLM_MODE=fake`, os agentes devolvem respostas simuladas por palavras-chave.
**Por quê:** permite demonstrar e desenvolver sem custo nem credencial. De bônus, serve de **linha de base** no eval: um classificador "burro" por palavras-chave acerta 57% da categoria, então o agente real precisa superar isso com folga.
