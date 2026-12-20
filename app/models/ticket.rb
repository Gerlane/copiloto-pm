class Ticket < ApplicationRecord
  STATUSES = {
    "recebido" => "Recebido",
    "processando" => "Agentes trabalhando",
    "aguardando_revisao" => "Aguardando sua revisão",
    "respondido" => "Respondido",
    "erro" => "Erro"
  }.freeze

  has_many :agent_runs, -> { order(:position) }, dependent: :destroy

  validates :title, :body, presence: true
  validates :status, inclusion: { in: STATUSES.keys }

  attribute :status, default: "recebido"
  attribute :route, default: -> { [] }

  def status_label = STATUSES.fetch(status, status)
  def processing? = status.in?(%w[recebido processando])

  # Human-in-the-loop: a pessoa revisa o rascunho e aprova (editando ou não).
  def approve!(text)
    update!(
      final_response: text, status: "respondido", approved_at: Time.current,
      edited_by_human: text.strip != draft_response.to_s.strip
    )
  end

  def total_tokens = agent_runs.sum { |run| run.input_tokens.to_i + run.output_tokens.to_i }
  def total_duration_ms = agent_runs.sum { |run| run.duration_ms.to_i }
end
