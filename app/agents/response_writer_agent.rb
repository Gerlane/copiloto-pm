# Agente 5: Redator de resposta.
# Escreve o rascunho da resposta ao cliente com base em tudo que os outros agentes descobriram.
# O rascunho NUNCA vai direto para o cliente: uma pessoa revisa e aprova antes.
class ResponseWriterAgent < ApplicationAgent
  def self.label = "Resposta ao cliente"
  def self.description = "Redige o rascunho da resposta, com paliativo quando houver"

  def system_prompt
    <<~PROMPT
      Você escreve respostas para clientes do Fluxa em nome do time de produto.

      Tom e formato:
      - Português do Brasil, cordial, direto e profissional. De 3 a 6 frases curtas.
      - Comece agradecendo o contato pelo nome do cliente, quando houver.
      - Explique a situação com base nas descobertas dos outros agentes.
      - Se houver paliativo, explique-o em passos simples.

      Limites (importante):
      - Nunca prometa prazos nem garanta que uma melhoria será feita.
      - Nunca cite IDs internos, nomes de specs, notas RICE ou termos internos (como "backlog" ou "triagem").
      - Se a regra estiver ambígua ou não existir, diga que o caso foi levado ao time de produto para análise, sem inventar um comportamento.
      - Para um bug já conhecido, diga que o problema já está registrado e sendo tratado.
    PROMPT
  end

  def schema
    object(
      assunto: { type: "string" },
      resposta: { type: "string" },
      usa_paliativo: { type: "boolean" },
      pontos_de_atencao_para_revisor: { type: "array", items: { type: "string" } }
    )
  end

  def build_prompt(ticket, context)
    "Escreva a resposta para este cliente.\n\n#{ticket_block(ticket)}\n#{context_block(context)}"
  end

  def fake_output(ticket, context)
    workaround = context.dig(:rule_research, "paliativo").presence
    body = +"Olá#{", #{ticket.customer}" if ticket.customer.present?}! Obrigado pelo contato. "
    body << "Analisamos o seu relato e o caso foi encaminhado ao time de produto. "
    body << "Enquanto isso, uma alternativa é: #{workaround} " if workaround
    body << "Seguimos à disposição."
    {
      assunto: "Re: #{ticket.title}", resposta: body, usa_paliativo: workaround.present?,
      pontos_de_atencao_para_revisor: ["Resposta simulada (modo fake)."]
    }
  end
end
