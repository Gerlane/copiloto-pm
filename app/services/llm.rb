# Ponto único de contato com a Claude API.
#
# Todos os agentes pedem uma resposta em JSON que segue um schema (structured outputs),
# então o orquestrador recebe dados que pode usar direto, sem "parsear texto livre".
#
# Modo fake (LLM_MODE=fake): os agentes devolvem respostas simuladas, sem chamar a API.
# Serve para demo, desenvolvimento e para rodar o app sem credencial.
module Llm
  MODEL = "claude-opus-5-5"

  Result = Struct.new(:data, :input_tokens, :output_tokens, keyword_init: true)

  class Error < StandardError; end
  class RefusalError < Error; end
  class TruncatedError < Error; end

  module_function

  def fake?
    ENV["LLM_MODE"] == "fake"
  end

  def client
    @client ||= Anthropic::Client.new
  end

  # system: instruções fixas do agente (+ base de conhecimento). Fica em cache entre chamadas.
  # prompt: o caso a analisar (muda a cada chamada).
  # schema: JSON Schema que a resposta precisa seguir.
  # effort: profundidade de raciocínio ("low" para tarefas simples, "medium"/"high" para as de julgamento).
  def structured(system:, prompt:, schema:, effort: "medium", max_tokens: 16_000)
    response = client.beta.messages.create(
      model: MODEL,
      max_tokens: max_tokens,
      system_: [{ type: "text", text: system, cache_control: { type: "ephemeral" } }],
      messages: [{ role: "user", content: prompt }],
      output_config: { effort: effort, format: { type: "json_schema", schema: schema } },
      # Se o modelo recusar por política, a API tenta de novo num modelo alternativo.
      fallbacks: :default,
      betas: ["server-side-fallback-2026-07-01"]
    )

    case response.stop_reason
    when :refusal
      raise RefusalError, "O modelo recusou a solicitação (#{response.stop_details&.category || 'sem categoria'})."
    when :max_tokens
      raise TruncatedError, "A resposta foi cortada por limite de tokens."
    end

    text = response.content.select { |block| block.type == :text }.map(&:text).join
    Result.new(
      data: JSON.parse(text),
      input_tokens: response.usage.input_tokens,
      output_tokens: response.usage.output_tokens
    )
  rescue Anthropic::Errors::AuthenticationError
    raise Error, "Credencial da Claude API inválida ou ausente. Defina ANTHROPIC_API_KEY ou rode com LLM_MODE=fake."
  rescue Anthropic::Errors::RateLimitError
    raise Error, "Limite de uso da API atingido. Tente de novo em instantes."
  rescue Anthropic::Errors::APIConnectionError
    raise Error, "Não foi possível conectar à Claude API."
  rescue Anthropic::Errors::APIStatusError => e
    raise Error, "Erro da Claude API (#{e.type}): #{e.message}"
  rescue JSON::ParserError => e
    raise Error, "A resposta não veio em JSON válido: #{e.message}"
  end
end
