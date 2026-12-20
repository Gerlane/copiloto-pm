# Agente 4: Priorizador.
# Para pedidos de melhoria, estima os fatores do RICE (alcance, impacto, confiança e esforço).
# Decisão de produto: o modelo ESTIMA os fatores, mas a nota é CALCULADA no código,
# para a conta ser sempre a mesma e auditável.
class PrioritizerAgent < ApplicationAgent
  IMPACT = { "minimo" => 0.25, "baixo" => 0.5, "medio" => 1, "alto" => 2, "massivo" => 3 }.freeze
  CONFIDENCE = { "baixa" => 0.5, "media" => 0.8, "alta" => 1.0 }.freeze

  def self.label = "Priorização (RICE)"
  def self.description = "Estima alcance, impacto, confiança e esforço"

  def system_prompt
    <<~PROMPT
      Você ajuda a PM do Fluxa a priorizar pedidos de melhoria usando o método RICE.
      O Fluxa tem cerca de 400 empresas clientes.

      Estime:
      - alcance: quantas empresas clientes, por trimestre, provavelmente seriam beneficiadas (número inteiro).
      - impacto: minimo, baixo, medio, alto ou massivo, para quem for beneficiado.
      - confianca: baixa, media ou alta, de acordo com quantas evidências existem (um único ticket é pouca evidência).
      - esforco_semanas: esforço estimado do time em pessoa-semanas (número, pode ter casas decimais).

      Leve em conta o que está fora do escopo nas specs e o que já está no backlog.
      Não calcule a nota final: ela é calculada fora daqui.
      Explique o raciocínio em poucas frases, citando as suposições que você fez.

      <base_de_conhecimento>
      #{KnowledgeBase.text}
      </base_de_conhecimento>
    PROMPT
  end

  def schema
    object(
      alcance: { type: "integer" },
      impacto: { type: "string", enum: IMPACT.keys },
      confianca: { type: "string", enum: CONFIDENCE.keys },
      esforco_semanas: { type: "number" },
      suposicoes: { type: "array", items: { type: "string" } },
      justificativa: { type: "string" }
    )
  end

  def build_prompt(ticket, context)
    "Estime os fatores RICE para este pedido.\n\n#{ticket_block(ticket)}\n#{context_block(context)}"
  end

  def perform(ticket, context = {})
    result = super
    result.data["rice"] = self.class.rice(result.data)
    result
  end

  # RICE = (alcance × impacto × confiança) / esforço
  def self.rice(data)
    effort = [data["esforco_semanas"].to_f, 0.5].max
    score = data["alcance"].to_i * IMPACT.fetch(data["impacto"], 1) * CONFIDENCE.fetch(data["confianca"], 0.5) / effort
    score.round(1)
  end

  def fake_output(_ticket, _context)
    {
      alcance: 40, impacto: "medio", confianca: "baixa", esforco_semanas: 3,
      suposicoes: ["Estimativa simulada (modo fake)."], justificativa: "Pedido citado por um cliente; pouca evidência."
    }
  end
end
