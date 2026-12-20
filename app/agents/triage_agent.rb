# Agente 1: Triagem.
# Classifica o ticket (bug, melhoria, dúvida ou duplicado), define severidade e área do produto.
# É a saída dele que o orquestrador usa para escolher a rota.
class TriageAgent < ApplicationAgent
  CATEGORIES = %w[bug melhoria duvida duplicado].freeze
  SEVERITIES = %w[baixa media alta critica].freeze
  AREAS = %w[aprovacoes formularios relatorios notificacoes permissoes outro].freeze

  def self.label = "Triagem"
  def self.description = "Classifica o ticket e define severidade e área"
  def self.effort = "low"

  def system_prompt
    <<~PROMPT
      Você faz a triagem de tickets de clientes do Fluxa, uma plataforma B2B de workflow (processos, formulários e aprovações).

      Classifique cada ticket em uma categoria:
      - bug: o produto não se comporta como a regra ou a documentação dizem.
      - melhoria: o cliente pede algo que o produto não faz hoje.
      - duvida: o cliente quer saber como fazer algo que o produto já faz, ou se algo é possível.
      - duplicado: o ticket descreve um item que já está na lista de problemas conhecidos. Nesse caso, informe o ID.

      Severidade:
      - critica: impede o uso de uma função central para muitos usuários, ou envolve segurança ou perda de dados.
      - alta: impede um fluxo importante e não há contorno simples.
      - media: atrapalha, mas há contorno.
      - baixa: incômodo pequeno, dúvida ou pedido sem urgência.

      Uma dúvida em geral é de severidade baixa. Para um duplicado, use a severidade do problema original.
      Quando o ticket for ambíguo, escolha a categoria mais provável e diga no campo "confianca" que ela é baixa.

      Problemas conhecidos:
      #{KnowledgeBase.known_issues}
    PROMPT
  end

  def schema
    object(
      categoria: { type: "string", enum: CATEGORIES },
      severidade: { type: "string", enum: SEVERITIES },
      area_produto: { type: "string", enum: AREAS },
      duplicado_de: { type: "string", description: "ID do problema conhecido, ou string vazia" },
      resumo: { type: "string", description: "Uma frase, em português, com o que o cliente precisa" },
      confianca: { type: "string", enum: %w[alta media baixa] },
      justificativa: { type: "string" }
    )
  end

  def build_prompt(ticket, _context)
    "Faça a triagem deste ticket.\n\n#{ticket_block(ticket)}"
  end

  def fake_output(ticket, _context)
    category, severity, duplicate =
      if text_matches?(ticket, "lembrete", "fim de semana") then ["duplicado", "media", "FLX-101"]
      elsif text_matches?(ticket, "pdf") then ["duplicado", "baixa", "FLX-103"]
      elsif text_matches?(ticket, "erro", "não funciona", "nao funciona", "trava", "bug", "some") then ["bug", "alta", ""]
      elsif text_matches?(ticket, "seria", "gostaria", "poderia", "sugestão", "sugestao") then ["melhoria", "baixa", ""]
      else ["duvida", "baixa", ""]
      end

    {
      categoria: category, severidade: severity, area_produto: guess_area(ticket), duplicado_de: duplicate,
      resumo: "Resumo simulado: #{ticket.title}", confianca: "media",
      justificativa: "Resposta simulada (modo fake), baseada em palavras-chave."
    }
  end

  private

  def guess_area(ticket)
    return "aprovacoes" if text_matches?(ticket, "aprova", "lembrete", "delega")
    return "relatorios" if text_matches?(ticket, "export", "relatório", "relatorio", "pdf", "csv")
    return "formularios" if text_matches?(ticket, "formulário", "formulario", "campo", "anexo")
    return "notificacoes" if text_matches?(ticket, "notifica", "slack", "teams", "e-mail")
    return "permissoes" if text_matches?(ticket, "login", "sso", "perfil", "permiss")

    "outro"
  end
end
