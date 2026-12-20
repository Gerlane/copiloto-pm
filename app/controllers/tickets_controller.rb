class TicketsController < ApplicationController
  before_action :set_ticket, only: %i[show approve reprocess]

  def index
    @tickets = Ticket.order(created_at: :desc).includes(:agent_runs)
    @metrics = Metrics.new(Ticket.all)
  end

  def new
    @ticket = Ticket.new
  end

  def create
    @ticket = Ticket.new(ticket_params)
    if @ticket.save
      ProcessTicketJob.perform_later(@ticket.id)
      redirect_to @ticket
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show; end

  def approve
    @ticket.approve!(params.require(:final_response))
    redirect_to @ticket, notice: "Resposta aprovada."
  end

  def reprocess
    @ticket.update!(status: "recebido")
    ProcessTicketJob.perform_later(@ticket.id)
    redirect_to @ticket
  end

  private

  def set_ticket
    @ticket = Ticket.find(params[:id])
  end

  def ticket_params
    params.require(:ticket).permit(:title, :body, :customer)
  end
end
