# Tickets de exemplo, um de cada tipo de rota. Todos fictícios.
# Cada ticket passa pelo orquestrador na hora (com a API real, isso usa tokens).
EXAMPLES = [
  { customer: "Marina, Construtora Horizonte", title: "Preciso do relatório em PDF",
    body: "Bom dia! Toda semana preciso mandar o relatório de solicitações para a diretoria em PDF, mas só aparece CSV e XLSX. Tem como exportar em PDF?" },
  { customer: "Rafael, Grupo Andorinha", title: "Campo oculto impede o envio do formulário",
    body: "Temos um formulário de compras com o campo 'Justificativa' obrigatório, que só aparece quando o valor passa de R$ 5 mil. Quando o valor é menor, o campo fica oculto, mas o formulário não deixa enviar dizendo que falta preencher a justificativa. Isso está travando nosso time." },
  { customer: "Camila, Logística Veloz", title: "Lembrete chegou no domingo",
    body: "O aprovador recebeu o lembrete de aprovação pendente num domingo, contando o fim de semana como dia. Achei estranho." },
  { customer: "Diego, Clínica Bem Viver", title: "Como deixar alguém aprovando no meu lugar nas férias?",
    body: "Vou tirar férias semana que vem. Tem como outra pessoa aprovar as solicitações no meu lugar enquanto eu estiver fora?" },
  { customer: "Patrícia, Escola Aurora", title: "Sugestão: aprovar pelo celular com um toque",
    body: "Seria ótimo se os gestores pudessem aprovar direto pela notificação no celular, sem abrir o sistema. Muitos dos nossos diretores aprovam na rua." },
  { customer: "Thiago, Metalúrgica Forte", title: "Visitante consegue editar processo",
    body: "Um usuário com perfil Visitante conseguiu editar as etapas de um processo de compras que foi compartilhado com ele. Ele não deveria nem ver o botão de editar." }
].freeze

EXAMPLES.each do |attrs|
  ticket = Ticket.find_or_create_by!(title: attrs[:title]) { |t| t.assign_attributes(attrs) }
  next if ticket.agent_runs.any?

  print "Processando: #{ticket.title}… "
  TicketOrchestrator.new(ticket).call
  puts ticket.reload.status_label
end
