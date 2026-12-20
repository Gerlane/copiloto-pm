# Calcula as métricas do eval de Triagem e monta o relatório.
class EvalReport
  SEVERITY_ORDER = TriageAgent::SEVERITIES
  # Preço do modelo por milhão de tokens (entrada, saída), em dólares.
  PRICE_PER_MTOK = { input: 4.0, output: 20.0 }.freeze

  def initialize(results)
    @results = results
    @ok = results.reject { _1[:erro] }
  end

  def category_hit?(r) = r[:saida]["categoria"] == r[:caso]["esperado"]["categoria"]
  def severity_hit?(r) = r[:saida]["severidade"] == r[:caso]["esperado"]["severidade"]

  # Erra a severidade por no máximo um nível (ex.: disse "media" e era "alta").
  def severity_near?(r)
    (SEVERITY_ORDER.index(r[:saida]["severidade"]).to_i - SEVERITY_ORDER.index(r[:caso]["esperado"]["severidade"]).to_i).abs <= 1
  end

  def duplicates = @ok.select { _1[:caso]["esperado"]["categoria"] == "duplicado" }
  def duplicate_hit?(r) = r[:saida]["duplicado_de"] == r[:caso]["esperado"]["duplicado_de"]

  def pct(list, &block) = list.empty? ? 0 : (list.count(&block) * 100.0 / list.size).round

  def cost_usd
    tokens_in = @results.sum { _1[:tokens_in].to_i }
    tokens_out = @results.sum { _1[:tokens_out].to_i }
    (tokens_in * PRICE_PER_MTOK[:input] + tokens_out * PRICE_PER_MTOK[:output]) / 1_000_000
  end

  def summary
    <<~TXT
      Categoria correta:       #{pct(@ok) { category_hit?(_1) }}%  (#{@ok.count { category_hit?(_1) }}/#{@ok.size})
      Severidade exata:        #{pct(@ok) { severity_hit?(_1) }}%
      Severidade (±1 nível):   #{pct(@ok) { severity_near?(_1) }}%
      ID do duplicado correto: #{pct(duplicates) { duplicate_hit?(_1) }}%  (#{duplicates.count { duplicate_hit?(_1) }}/#{duplicates.size})
      Erros de execução:       #{@results.size - @ok.size}
      Custo estimado:          US$ #{format('%.4f', cost_usd)}
    TXT
  end

  def confusion_matrix
    cats = TriageAgent::CATEGORIES
    header = "| esperado ↓ / previsto → | #{cats.join(' | ')} |\n|---|#{'---|' * cats.size}\n"
    rows = cats.map do |expected|
      counts = cats.map { |predicted| @ok.count { _1[:caso]["esperado"]["categoria"] == expected && _1[:saida]["categoria"] == predicted } }
      "| **#{expected}** | #{counts.join(' | ')} |"
    end
    header + rows.join("\n")
  end

  def errors_table
    wrong = @ok.reject { category_hit?(_1) && severity_hit?(_1) }
    return "Nenhum erro. 🎉" if wrong.empty?

    lines = wrong.map do |r|
      e = r[:caso]["esperado"]
      s = r[:saida]
      "| #{r[:caso]['id']} | #{r[:caso]['titulo']} | #{e['categoria']} / #{e['severidade']} | #{s['categoria']} / #{s['severidade']} | #{s['justificativa'].to_s.tr("\n|", '  ')} |"
    end
    "| Caso | Título | Esperado | Previsto | Justificativa do agente |\n|---|---|---|---|---|\n#{lines.join("\n")}"
  end

  def markdown
    <<~MD
      # Eval da Triagem · #{Time.current.strftime('%d/%m/%Y %H:%M')}#{' (modo fake)' if Llm.fake?}

      Modelo: `#{Llm::MODEL}` · #{@results.size} casos

      ## Resultado
      ```
      #{summary.strip}
      ```

      ## Matriz de confusão (categoria)
      #{confusion_matrix}

      ## Casos com erro
      #{errors_table}

      ## O que fazer com isso
      - Olhe primeiro as células fora da diagonal da matriz: elas mostram qual confusão é mais comum.
      - Ajuste o prompt da triagem (`app/agents/triage_agent.rb`) para a confusão mais frequente e rode de novo.
      - Registre a comparação entre versões em `docs/evals.md`.
    MD
  end
end
