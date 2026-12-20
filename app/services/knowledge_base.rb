# Lê a base de conhecimento (specs, guias e problemas conhecidos) da pasta knowledge/.
#
# Decisão do MVP: a base é pequena, então vai inteira no prompt (e fica em cache).
# Quando crescer, o passo seguinte é buscar só os trechos relevantes (RAG).
module KnowledgeBase
  ROOT = Rails.root.join("knowledge")

  module_function

  def files
    Dir[ROOT.join("**/*.md")].sort.reject { |path| File.basename(path) == "README.md" }
  end

  def text
    files.map do |path|
      relative = Pathname(path).relative_path_from(ROOT)
      "<documento caminho=\"#{relative}\">\n#{File.read(path)}\n</documento>"
    end.join("\n\n")
  end

  def known_issues
    File.read(ROOT.join("problemas-conhecidos.md"))
  end
end
