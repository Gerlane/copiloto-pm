# Agente 2: Pesquisador de regras.
# Procura nas specs e na documentação se já existe regra para o que o cliente relata,
# qual é o comportamento esperado e se há um paliativo (solução provisória).
class RuleResearchAgent < ApplicationAgent
  def self.label = "Pesquisa de regras"
  def self.description = "Procura a regra nas specs e na documentação"

  def system_prompt
    <<~PROMPT
      Você é um analista de produto do Fluxa. Sua tarefa é procurar, nas specs e na documentação abaixo,
      a regra que vale para o caso relatado pelo cliente.

      Regras de trabalho:
      - Use somente o que está escrito nos documentos. Não invente regras nem comportamentos.
      - Cite as fontes no formato "SPEC-01 R3" ou "docs/guia-exportacao.md".
      - status_regra:
        - definida: existe uma regra clara que responde ao caso.
        - ambigua: existe regra, mas ela não responde ao caso com clareza, ou dá margem a mais de uma leitura.
        - inexistente: nenhum documento trata do caso.
      - paliativo: uma forma de o cliente contornar o problema hoje, apenas se estiver nos documentos. Senão, string vazia.
      - lacunas: o que falta definir nas specs para responder ao caso. Lista vazia se nada faltar.

      <base_de_conhecimento>
      #{KnowledgeBase.text}
      </base_de_conhecimento>
    PROMPT
  end

  def schema
    object(
      status_regra: { type: "string", enum: %w[definida ambigua inexistente] },
      regra: { type: "string", description: "A regra aplicável, com suas palavras, ou string vazia" },
      fontes: { type: "array", items: { type: "string" } },
      comportamento_esperado: { type: "string" },
      paliativo: { type: "string" },
      lacunas: { type: "array", items: { type: "string" } }
    )
  end

  def build_prompt(ticket, context)
    "Encontre a regra que se aplica a este ticket.\n\n#{ticket_block(ticket)}\n#{context_block(context)}"
  end

  def fake_output(ticket, _context)
    if text_matches?(ticket, "export", "pdf")
      {
        status_regra: "definida", regra: "Exportação apenas em CSV e XLSX. PDF está fora do escopo.",
        fontes: ["SPEC-03 R1", "docs/guia-exportacao.md"], comportamento_esperado: "Não há exportação direta em PDF.",
        paliativo: "Exportar em XLSX e usar 'Salvar como PDF' no Excel.", lacunas: []
      }
    elsif text_matches?(ticket, "oculto", "condicional", "visibilidade")
      {
        status_regra: "ambigua", regra: "Campos obrigatórios bloqueiam o envio (SPEC-02 R3).",
        fontes: ["SPEC-02 R3", "SPEC-02 R6"], comportamento_esperado: "Não está claro se um campo oculto continua obrigatório.",
        paliativo: "", lacunas: ["Definir se campo oculto por regra condicional continua obrigatório."]
      }
    else
      {
        status_regra: "inexistente", regra: "", fontes: [], comportamento_esperado: "Nenhum documento trata do caso.",
        paliativo: "", lacunas: ["Não há regra documentada para este caso."]
      }
    end
  end
end
