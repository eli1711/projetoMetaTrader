# Sprint 11 - Frontend Compact Fix

Objetivo:

Corrigir o visual observado no grafico real do MetaTrader.

## Problemas identificados

- O titulo ficava muito proximo da versao.
- O painel estava largo para algumas janelas do grafico.
- Alguns textos estavam longos demais para leitura rapida.

## Ajustes feitos

- Versao atualizada para 1.21.
- Largura padrao reduzida para 520.
- Altura padrao ajustada para 326.
- Titulo alterado para uma unica linha: `XAU Institutional PRO v1.21`.
- Cards de Sinal e Direcao compactados.
- Cards dos motores reorganizados.
- Textos dos blocos principais encurtados.

## Como validar

1. Compile no MetaEditor.
2. Abra o grafico XAUUSD M15.
3. Adicione o indicador.
4. Confira se o painel cabe sem cortar textos.
5. Confira se o titulo nao fica sobreposto.

Atualizacao:

- A versao 1.22 adicionou modo diagnostico para quando o painel nao aparece ou os motores falham.

Se ainda ficar grande, reduza:

- `InpXIPDashboardWidth`.
- `InpXIPDashboardHeight`.

Se ficar pequeno demais, aumente esses mesmos parametros.
