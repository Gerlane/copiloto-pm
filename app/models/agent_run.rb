# Registro de cada execução de agente: o que entrou, o que saiu, quanto tempo e quantos tokens.
# É a "caixa-preta" que permite auditar uma decisão e calcular métricas.
class AgentRun < ApplicationRecord
  belongs_to :ticket

  def agent_class = TicketOrchestrator::AGENTS.fetch(agent.to_sym)
  def label = agent_class.label
end
