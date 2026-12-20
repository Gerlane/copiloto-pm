# Eval do agente de Triagem.
#
#   bin/rails evals:triagem              # roda com a Claude API (usa tokens)
#   LLM_MODE=fake bin/rails evals:triagem  # roda com respostas simuladas (grátis, para testar o script)
#
# Compara a resposta do agente com o gabarito de evals/casos_triagem.yml,
# mostra a taxa de acerto, a matriz de confusão e os erros, e salva um relatório em evals/resultados/.
namespace :evals do
  desc "Mede a taxa de acerto do agente de Triagem"
  task triagem: :environment do
    cases = YAML.load_file(Rails.root.join("evals/casos_triagem.yml"))
    puts "Rodando #{cases.size} casos#{' (modo fake)' if Llm.fake?}…"

    # Roda até 5 casos ao mesmo tempo para ser mais rápido.
    queue = Queue.new
    cases.each { |c| queue << c }
    results = Concurrent::Array.new
    Array.new(5) do
      Thread.new do
        while (item = (queue.pop(true) rescue nil))
          ticket = Ticket.new(title: item["titulo"], body: item["mensagem"])
          begin
            result = TriageAgent.new.perform(ticket)
            results << { caso: item, saida: result.data, tokens_in: result.input_tokens, tokens_out: result.output_tokens }
          rescue Llm::Error => e
            results << { caso: item, erro: e.message, tokens_in: 0, tokens_out: 0 }
          end
          print "."
        end
      end
    end.each(&:join)
    puts

    report = EvalReport.new(results.sort_by { _1[:caso]["id"] })
    puts report.summary
    path = Rails.root.join("evals/resultados/triagem-#{Time.current.strftime('%Y%m%d-%H%M')}#{'-fake' if Llm.fake?}.md")
    File.write(path, report.markdown)
    puts "\nRelatório salvo em #{path.relative_path_from(Rails.root)}"
  end
end
