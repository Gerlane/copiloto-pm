module ApplicationHelper
  CATEGORY_LABELS = { "bug" => "Bug", "melhoria" => "Melhoria", "duvida" => "Dúvida", "duplicado" => "Duplicado" }.freeze

  FIELD_LABELS = {
    "area_produto" => "Área do produto", "duplicado_de" => "Duplicado de", "confianca" => "Confiança",
    "justificativa" => "Justificativa", "status_regra" => "Status da regra", "comportamento_esperado" => "Comportamento esperado",
    "descricao" => "Descrição", "referencia" => "Referência", "sugestao_de_regra" => "Sugestão de regra",
    "pergunta_para_pm" => "Pergunta para a PM", "esforco_semanas" => "Esforço (semanas)", "suposicoes" => "Suposições",
    "rice" => "Nota RICE", "usa_paliativo" => "Usa paliativo", "pontos_de_atencao_para_revisor" => "Pontos de atenção",
    "resposta" => "Resposta", "assunto" => "Assunto"
  }.freeze

  def field_label(key) = FIELD_LABELS.fetch(key.to_s) { key.to_s.humanize }

  def category_badge(category)
    return "" if category.blank?

    tag.span(CATEGORY_LABELS.fetch(category, category), class: "badge badge-#{category}")
  end

  def severity_badge(severity)
    return "" if severity.blank?

    tag.span(severity.capitalize, class: "badge sev-#{severity}")
  end

  def status_badge(ticket)
    tag.span(ticket.status_label, class: "status status-#{ticket.status}")
  end

  def format_time(time) = time&.strftime("%d/%m %H:%M")

  def metric_value(value, suffix = "")
    value.nil? ? "—" : "#{value}#{suffix}"
  end

  # Mostra a saída de um agente (um Hash) como uma lista legível.
  def render_output(value)
    case value
    when Hash
      tag.dl(class: "kv") do
        safe_join(value.map { |key, inner| tag.dt(field_label(key)) + tag.dd(render_output(inner)) })
      end
    when Array
      return tag.span("nenhum", class: "muted") if value.empty?

      tag.ul(safe_join(value.map { |item| tag.li(render_output(item)) }))
    when true then "sim"
    when false then "não"
    when "", nil then tag.span("vazio", class: "muted")
    else value.to_s
    end
  end
end
