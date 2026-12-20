# Métricas de produto do Copiloto. São elas que dizem se ele está ajudando de verdade.
class Metrics
  def initialize(tickets)
    @tickets = tickets.includes(:agent_runs).to_a
  end

  def total = @tickets.size
  def answered = @tickets.select { |t| t.status == "respondido" }

  # Principal métrica de qualidade: quantas respostas a PM aprovou sem precisar editar.
  def approved_without_edit_rate
    return nil if answered.empty?

    (answered.count { |t| !t.edited_by_human } * 100.0 / answered.size).round
  end

  def avg_duration_s
    done = @tickets.select { |t| t.agent_runs.any? && !t.processing? }
    return nil if done.empty?

    (done.sum(&:total_duration_ms) / done.size / 1000.0).round(1)
  end

  def avg_tokens
    done = @tickets.select { |t| t.agent_runs.any? }
    return nil if done.empty?

    done.sum(&:total_tokens) / done.size
  end

  def by_category
    @tickets.filter_map(&:category).tally
  end
end
