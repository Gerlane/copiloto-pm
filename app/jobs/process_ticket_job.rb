# Roda o orquestrador em segundo plano, para a tela não ficar travada esperando os agentes.
class ProcessTicketJob < ApplicationJob
  queue_as :default

  def perform(ticket_id)
    TicketOrchestrator.new(Ticket.find(ticket_id)).call
  end
end
