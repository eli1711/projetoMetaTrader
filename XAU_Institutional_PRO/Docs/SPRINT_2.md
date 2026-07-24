# Sprint 2 - Trend Engine

Objetivo:

Criar o primeiro motor real do indicador: o Trend Engine.

Regras implementadas:

- EMA rapida: 20 periodos.
- EMA media: 50 periodos.
- EMA lenta: 200 periodos.
- Timeframe rapido: H1.
- Timeframe lento: H4.
- Usar candle fechado por padrao para reduzir repaint.

Tendencia de alta:

- Preco acima da EMA 200.
- EMA 20 acima da EMA 50.
- EMA 50 acima da EMA 200.
- H1 e H4 precisam confirmar para score completo.

Tendencia de baixa:

- Preco abaixo da EMA 200.
- EMA 20 abaixo da EMA 50.
- EMA 50 abaixo da EMA 200.
- H1 e H4 precisam confirmar para score completo.

Score:

- Alta confirmada em H1 e H4: BUY recebe 30/30.
- Baixa confirmada em H1 e H4: SELL recebe 30/30.
- Apenas um timeframe alinhado: score parcial de 10/30.
- Sem alinhamento: score 0.

Como testar:

1. Copie a pasta XAU_Institutional_PRO para MQL5 > Indicators.
2. Abra XAU_Institutional_PRO.mq5 no MetaEditor.
3. Pressione F7 para compilar.
4. Abra um grafico do XAUUSD no MetaTrader 5.
5. Coloque o indicador no grafico.

Resultado esperado:

- O dashboard mostra o estado da tendencia.
- O dashboard mostra EMAs de H1 e H4.
- O indicador ainda nao gera compra ou venda final.

Observacao:

Se aparecer "Historico insuficiente", role o grafico para tras ou aguarde o MetaTrader baixar mais dados de H1 e H4.
