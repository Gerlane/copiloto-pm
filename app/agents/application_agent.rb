# Base de todos os agentes.
#
# Cada agente é especialista em UMA tarefa e declara:
#   - system_prompt: quem ele é e como trabalha
#   - schema: o formato exato da resposta
#   - build_prompt(ticket, context): o caso concreto, com o que os agentes anteriores descobriram
#   - fake_output(ticket, context): resposta simulada para o modo fake
#
# O agente não decide para onde o ticket vai depois. Quem decide é o orquestrador.
class ApplicationAgent
  class << self
    def key = name.underscore.delete_suffix("_agent")
    def label = raise(NotImplementedError)
    def description = ""
    def effort = "medium"
  end

  # Executa o agente e devolve um Llm::Result. Não grava nada no banco,
  # para poder ser usado tanto pelo orquestrador quanto pelos evals.
  def perform(ticket, context = {})
    if Llm.fake?
      Llm::Result.new(data: fake_output(ticket, context).deep_stringify_keys, input_tokens: 0, output_tokens: 0)
    else
      Llm.structured(system: system_prompt, prompt: build_prompt(ticket, context), schema: schema, effort: self.class.effort)
    end
  end

  private

  def ticket_block(ticket)
    <<~TXT
      <ticket>
      Cliente: #{ticket.customer.presence || 'não informado'}
      Título: #{ticket.title}
      Mensagem:
      #{ticket.body}
      </ticket>
    TXT
  end

  def context_block(context)
    return "" if context.blank?

    "<descobertas_dos_agentes_anteriores>\n#{JSON.pretty_generate(context)}\n</descobertas_dos_agentes_anteriores>"
  end

  # Ajuda a montar schemas estritos (todos os campos obrigatórios, nada além deles).
  def object(properties)
    { type: "object", properties: properties, required: properties.keys.map(&:to_s), additionalProperties: false }
  end

  def text_matches?(ticket, *words)
    content = "#{ticket.title} #{ticket.body}".downcase
    words.any? { |word| content.include?(word) }
  end
end
