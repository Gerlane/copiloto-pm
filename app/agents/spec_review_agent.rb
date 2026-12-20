# Agente 3: Revisor de spec.
# Só entra quando a regra está ambígua ou não existe. Aponta o que falta na spec
# e devolve uma pergunta objetiva para a PM decidir.
class SpecReviewAgent < ApplicationAgent
  def self.label = "Revisão de spec"
  def self.description = "Aponta lacunas e ambiguidades na spec"

  def system_prompt
    <<~PROMPT
      Você é um revisor de specs de produto do Fluxa. Um ticket de cliente mostrou que uma regra está ambígua ou não existe.

      Analise as specs relacionadas e liste os problemas que precisam ser resolvidos para que o time saiba como o produto deve se comportar.
      Tipos de problema:
      - cenario_faltando: um caso de uso que a spec não cobre.
      - ambiguidade: um trecho que permite mais de uma interpretação.
      - inconsistencia: uma regra que contradiz outra, ou um exemplo que não bate com a regra.
      - caso_de_borda: valores vazios, nulos, negativos, duplicados ou no limite.

      Para cada problema, sugira um texto de regra que resolveria. Termine com UMA pergunta objetiva para a PM decidir.
      Seja específico: cite a spec e a regra (por exemplo, "SPEC-02 R3").

      <base_de_conhecimento>
      #{KnowledgeBase.text}
      </base_de_conhecimento>
    PROMPT
  end

  def schema
    problem = object(
      tipo: { type: "string", enum: %w[cenario_faltando ambiguidade inconsistencia caso_de_borda] },
      referencia: { type: "string" },
      descricao: { type: "string" },
      sugestao_de_regra: { type: "string" }
    )
    object(problemas: { type: "array", items: problem }, pergunta_para_pm: { type: "string" })
  end

  def build_prompt(ticket, context)
    "Revise as specs a partir deste caso.\n\n#{ticket_block(ticket)}\n#{context_block(context)}"
  end

  def fake_output(_ticket, context)
    gaps = Array(context.dig(:rule_research, "lacunas")).presence || ["Regra não documentada."]
    {
      problemas: gaps.map do |gap|
        { tipo: "cenario_faltando", referencia: "SPEC-02 R3", descricao: gap, sugestao_de_regra: "Texto sugerido (simulado)." }
      end,
      pergunta_para_pm: "Qual deve ser o comportamento padrão neste caso? (pergunta simulada)"
    }
  end
end
