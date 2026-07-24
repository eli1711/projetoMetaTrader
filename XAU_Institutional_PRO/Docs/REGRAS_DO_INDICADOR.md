# Regras do indicador

## Trend Engine

Timeframes padrao:

- H1.
- H4.

Tendencia de alta:

- Preco acima da EMA 200.
- EMA 20 acima da EMA 50.
- EMA 50 acima da EMA 200.
- H1 e H4 alinhados para score completo.

Tendencia de baixa:

- Preco abaixo da EMA 200.
- EMA 20 abaixo da EMA 50.
- EMA 50 abaixo da EMA 200.
- H1 e H4 alinhados para score completo.

Pontuacao:

- Tendencia confirmada: 30 pontos.
- Tendencia parcial: 10 pontos.

## Momentum Engine

Indicadores:

- RSI 14.
- MACD 12, 26, 9.
- ADX 14.

Compra:

- RSI acima de 55.
- MACD principal acima da linha de sinal.
- MACD principal acima de zero.
- ADX acima de 20 com +DI acima de -DI.

Venda:

- RSI abaixo de 45.
- MACD principal abaixo da linha de sinal.
- MACD principal abaixo de zero.
- ADX acima de 20 com -DI acima de +DI.

Pontuacao maxima:

- 25 pontos.

## Structure Engine

O motor procura swings confirmados no timeframe M15.

Estrutura compradora:

- Ultima maxima maior que a maxima anterior.
- Ultima minima maior que a minima anterior.
- Fechamento acima do ultimo swing high adiciona BOS comprador.

Estrutura vendedora:

- Ultima maxima menor que a maxima anterior.
- Ultima minima menor que a minima anterior.
- Fechamento abaixo do ultimo swing low adiciona BOS vendedor.

Pontuacao:

- Estrutura direcional: 20 pontos.
- BOS: 10 pontos.

## Volatility Engine

Indicador:

- ATR 14.

Uso:

- Filtra mercado parado ou exageradamente volatil.
- Calcula stop loss sugerido.
- Calcula take profit sugerido.

Pontuacao:

- ATR adequado: 15 pontos.
- ATR baixo ou alto: 5 pontos.
- Na versao 2.00, por padrao o ATR e comparado contra a media recente do proprio ATR.
- Se o ATR atual ficar abaixo da razao minima, o mercado e tratado como lento.
- Se o ATR atual ficar acima da razao maxima, o mercado e tratado como volatil demais.

## Support Resistance Engine

O motor identifica:

- Maior maxima do periodo configurado como resistencia.
- Menor minima do periodo configurado como suporte.
- Distancia do preco ate suporte e resistencia.
- Se o preco esta perto de um nivel importante.

## Liquidity Engine

O motor procura:

- Sweep comprador quando o preco varre a minima de referencia e fecha acima dela.
- Sweep vendedor quando o preco varre a maxima de referencia e fecha abaixo dela.
- Equal highs e equal lows dentro da tolerancia configurada.

## Order Block Engine

O motor usa uma regra inicial objetiva:

- Bullish OB: candle vendedor seguido por fechamento acima da maxima desse candle.
- Bearish OB: candle comprador seguido por fechamento abaixo da minima desse candle.
- A zona ganha mais peso quando o preco esta dentro ou perto dela.

## FVG Engine

O motor procura Fair Value Gaps de 3 candles:

- Bullish FVG quando a minima do candle mais novo fica acima da maxima do candle mais antigo.
- Bearish FVG quando a maxima do candle mais novo fica abaixo da minima do candle mais antigo.
- O gap precisa respeitar o tamanho minimo configurado.

## Market Regime Engine

Classificacoes:

- TREND: mercado direcional.
- RANGE: mercado lateral.
- VOLATILE: volatilidade acima do normal.

Se `InpXIPBlockRangeSignals` estiver ligado, sinais em range podem ser bloqueados.

## News Engine

O filtro de noticias e manual:

- `InpXIPNewsFilterEnabled` liga ou desliga o filtro.
- `InpXIPNewsBlockFrom` define o inicio do bloqueio.
- `InpXIPNewsBlockTo` define o fim do bloqueio.

Quando o horario atual estiver dentro da janela, o score fica bloqueado.

## Score Engine

O score usa pesos configuraveis:

- Trend.
- Structure.
- Momentum.
- Volatility.
- Liquidity.
- Order Block.
- FVG.

O score adiciona a volatilidade para o lado dominante.

Se houver conflito entre compra e venda, o indicador mostra WAIT.

Se o filtro de noticias ou regime bloquear, o indicador tambem mostra WAIT.

## Confidence Engine

O motor transforma score e confluencias em qualidade:

- A+.
- A.
- B.
- C.
- D.

Essa nota nao garante resultado. Ela apenas mostra o nivel de alinhamento dos filtros.

## Decision Engine

Sinais:

- BUY.
- SELL.
- POSSIBLE BUY.
- POSSIBLE SELL.
- WAIT.

O indicador mostra entrada, stop loss e take profit sugeridos, mas nao executa ordem.

## Risk Engine

O Risk Engine calcula se um sinal pode ser considerado operacional.

Validacoes:

- Spread dentro do limite configurado.
- Sessao liberada, se o filtro estiver ativo.
- Stop disponivel.
- Lote calculavel com base no risco percentual.

Padrao inicial:

- Risco por operacao: 1%.
- Spread maximo: 350 pontos.
- Filtro de sessao: desligado.
- Lote maximo sugerido: 10.00.

## Visual Engine

Quando um sinal e liberado pelos filtros, o indicador pode desenhar:

- Seta de compra ou venda.
- Linha de entrada.
- Linha de stop loss.
- Linha de take profit.

Esses elementos sao apenas visuais e nao executam ordem.

## Performance Engine

O motor acompanha sinais enquanto o indicador esta ativo no grafico:

- Total de sinais.
- Wins.
- Losses.
- Win rate.
- Profit factor.
- Drawdown em R.
- Expectativa em R.

Essas metricas nao substituem backtest formal no MT5.
