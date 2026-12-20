# SPEC-02 · Formulários

## Regras
- **R1.** Um formulário pode ter até 100 campos.
- **R2.** Tipos de campo: texto, número, data, lista, anexo e tabela.
- **R3.** Campos obrigatórios bloqueiam o envio enquanto estiverem vazios.
- **R4.** Campos do tipo anexo aceitam arquivos de até 10 MB cada, nos formatos PDF, PNG, JPG, DOCX e XLSX.
- **R5.** Campos do tipo número aceitam valores negativos apenas quando a opção "permitir negativos" estiver ligada.
- **R6.** Campos podem ter regra de visibilidade condicional (mostrar campo B quando o campo A tiver determinado valor).

## Observações
- Campos ocultos por regra condicional são obrigatórios? A regra R3 não diz.
