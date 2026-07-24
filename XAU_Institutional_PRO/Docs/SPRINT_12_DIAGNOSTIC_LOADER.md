# Sprint 12 - Diagnostic Loader

Objetivo:

Evitar que o indicador pareca nao fazer nada quando o grafico ainda nao tem historico suficiente ou algum motor falha na inicializacao.

## O que mudou

- O dashboard e criado antes dos motores.
- O indicador nao falha silenciosamente se algum motor nao inicializar.
- O painel mostra mensagens como:
  - `Inicializando`.
  - `Falha nos motores`.
  - `Modo diagnostico`.
  - `Painel ativo | confira a aba Experts`.

## Como usar para diagnosticar

1. Compile a versao 1.22.
2. Adicione no grafico XAUUSD M15.
3. Se o painel aparecer, leia o status na parte inferior.
4. Se o painel disser para conferir a aba Experts, abra a aba Experts no terminal do MT5.
5. Envie a mensagem de erro exibida ali.

## Se ainda nao aparecer nada

Verifique:

- `InpXIPShowDashboard = true`.
- Se o indicador esta anexado ao grafico em `Ctrl+I`.
- Se a versao compilada e `1.22`.
- Se o arquivo novo substituiu o antigo em `MQL5/Indicators/XAU_Institutional_PRO`.
