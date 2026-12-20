# O ORQUESTRADOR: o "gerente" dos agentes.
#
# Fluxo:
#   1. Sempre começa pela Triagem.
#   2. Com a categoria em mãos, escolhe a rota (quais agentes, em que ordem).
#   3. Passa para cada agente o que os anteriores descobriram (o "contexto").
#   4. Termina SEMPRE em revisão humana: nada vai para o cliente sem aprovação.
#
# Decisão de produto: a rota é decidida por regras no código, não pelo modelo.
# Motivo: é previsível, fácil de explicar e de testar, e custa menos.
# O modelo faz o que exige julgamento (classificar, pesquisar, escrever); o código faz o resto.
class TicketOrchestrator
  AGENTS = {
    triage: TriageAgent,
    rule_research: RuleResearchAgent,
    spec_review: SpecReviewAgent,
    prioritizer: PrioritizerAgent,
    response_writer: ResponseWriterAgent
  }.freeze

  # Rota por categoria. ":spec_review" só roda se a regra estiver ambígua ou não existir.
  ROUTES = {
    "bug" => %i[rule_research spec_review response_writer],
    "duvida" => %i[rule_research spec_review response_writer],
    "melhoria" => %i[rule_research spec_review prioritizer response_writer],
    "duplicado" => %i[response_writer]
  }.freeze

  def self.route_for(category) = ROUTES.fetch(category, ROUTES["duvida"])

  def initialize(ticket)
    @ticket = ticket
    @context = {}
    @position = 0
  end

  def call
    @ticket.agent_runs.destroy_all
    @ticket.update!(status: "processando", error_message: nil, route: [])

    triage = run(:triage)
    @ticket.update!(category: triage["categoria"], severity: triage["severidade"])

    route = self.class.route_for(triage["categoria"])
    @ticket.update!(route: [:triage, *route].map(&:to_s))

    route.each do |step|
      next if step == :spec_review && !needs_spec_review?

      run(step)
    end

    @ticket.update!(status: "aguardando_revisao", draft_response: @context.dig(:response_writer, "resposta"))
  rescue Llm::Error => e
    @ticket.update!(status: "erro", error_message: e.message)
  end

  private

  def needs_spec_review?
    @context.dig(:rule_research, "status_regra").in?(%w[ambigua inexistente])
  end

  # Roda um agente e registra tudo (entrada, saída, tempo e tokens) para auditoria e métricas.
  def run(step)
    agent_class = AGENTS.fetch(step)
    agent_run = @ticket.agent_runs.create!(agent: step.to_s, position: @position += 1, status: "rodando", input: @context)
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)

    result = agent_class.new.perform(@ticket, @context)
    @context[step] = result.data

    agent_run.update!(
      status: "concluido", output: result.data,
      duration_ms: elapsed_ms(started), input_tokens: result.input_tokens, output_tokens: result.output_tokens
    )
    result.data
  rescue Llm::Error => e
    agent_run&.update!(status: "erro", error: e.message, duration_ms: elapsed_ms(started))
    raise
  end

  def elapsed_ms(started) = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - started) * 1000).round
end
