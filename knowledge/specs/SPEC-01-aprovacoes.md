# SPEC-01 · Fluxo de aprovações

## Regras
- **R1.** Uma etapa de aprovação pode ter um ou mais aprovadores.
- **R2.** No modo "qualquer um", a etapa avança quando o primeiro aprovador aprova.
- **R3.** No modo "todos", a etapa só avança quando todos os aprovadores aprovam. Uma única reprovação encerra a etapa como reprovada.
- **R4.** O solicitante não pode aprovar a própria solicitação, mesmo que esteja na lista de aprovadores.
- **R5.** Uma aprovação pendente há mais de 3 dias úteis gera um lembrete por e-mail ao aprovador.
- **R6.** O aprovador pode delegar a aprovação para outro usuário do mesmo departamento.

## Exemplos
- Etapa com Ana e Bruno no modo "todos": Ana aprova e Bruno reprova, então a etapa é reprovada.
- Pedido criado na sexta às 18h: o lembrete é enviado na quarta seguinte.

## Pontos em aberto
- Não está definido o que acontece se o aprovador delegado também estiver ausente.
