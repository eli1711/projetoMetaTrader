# Sprint 9 - Professional Upgrade

Objetivo:

Deixar o indicador com aspecto e comportamento mais profissional para uso em grafico real.

## Melhorias visuais

- Dashboard agora tem fundo escuro e borda.
- As informacoes ficam organizadas por blocos.
- O painel mostra status operacional, score, sinal, risco e lote sugerido.
- Sinais aprovados podem desenhar seta no grafico.
- Entrada, stop loss e take profit podem ser desenhados como linhas horizontais.

## Risk Engine

O novo motor de risco calcula:

- Saldo da conta.
- Valor em risco por operacao.
- Lote sugerido.
- Validacao de spread.
- Validacao de sessao, se o usuario ativar.

Parametros principais:

- `InpXIPRiskPercent`: risco percentual por operacao.
- `InpXIPMaxSuggestedLot`: limite maximo do lote sugerido.
- `InpXIPEnableSpreadFilter`: liga/desliga filtro de spread.
- `InpXIPMaxSpreadPoints`: spread maximo permitido.
- `InpXIPEnableSessionFilter`: liga/desliga filtro de sessao.
- `InpXIPSessionStartHour`: hora inicial da sessao.
- `InpXIPSessionEndHour`: hora final da sessao.

## Visual Engine

O novo motor visual cria:

- Seta de compra.
- Seta de venda.
- Texto com sinal e score.
- Linha de entrada.
- Linha de stop loss.
- Linha de take profit.

Parametros principais:

- `InpXIPShowSignalArrows`.
- `InpXIPShowTradeLevels`.
- `InpXIPShowOnlyLatestSignal`.
- `InpXIPBuyColor`.
- `InpXIPSellColor`.
- `InpXIPEntryColor`.
- `InpXIPStopColor`.
- `InpXIPTakeColor`.

## Comportamento profissional

O indicador so desenha sinais e dispara alertas quando:

- Existe BUY, SELL, POSSIBLE BUY ou POSSIBLE SELL.
- O spread esta dentro do limite configurado.
- A sessao esta liberada, se o filtro de sessao estiver ativo.
- O lote sugerido consegue ser calculado.

Se algum filtro bloquear, o painel mostra o motivo e o indicador evita tratar o sinal como operacional.

## Importante

Esta versao ainda e um indicador de apoio a decisao. Ela nao abre ordens automaticamente.

O Expert Advisor deve ser criado somente depois de:

- Compilar com 0 errors.
- Testar visualmente no XAUUSD M15.
- Registrar sinais em conta demo.
- Ajustar pesos e filtros com base em dados.
