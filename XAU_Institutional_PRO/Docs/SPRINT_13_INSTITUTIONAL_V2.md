# Sprint 13 - Institutional V2

Data: 2026-07-24

## Objetivo

Atualizar o indicador para atender a conversa do cliente com uma versao mais institucional, modular e apresentavel, mantendo a regra de nao executar ordens automaticamente.

## Entregas tecnicas

- Suporte e resistencia automaticos.
- Filtro de liquidez com sweep e equal highs/lows.
- Order Block Engine com zonas compradora e vendedora.
- FVG Engine com gaps de 3 candles.
- Market Regime Engine para tendencia, range e volatilidade.
- News Engine com bloqueio manual por janela de horario.
- Adaptive Engine para classificar o modo operacional.
- Confidence Engine com qualidade A+, A, B, C ou D.
- Performance Engine com win rate, profit factor, drawdown em R e expectativa em R.
- Score Engine ponderado por pesos configuraveis.
- Volatility Engine com ATR dinamico contra a media recente do ATR.
- Dashboard v2.00 com bloco Smart Money, Contexto e Performance.

## Pontos importantes

- O indicador continua sendo uma ferramenta de apoio a decisao.
- Nao existe promessa de assertividade garantida.
- Os sinais dependem de historico carregado no MT5 para M15, H1 e H4.
- O filtro de noticias e manual nesta versao, pois o MT5 nao oferece calendario economico universal para todos os brokers de forma simples e padronizada.
- As metricas de performance sao internas ao indicador, baseadas nos sinais gerados enquanto ele esta ativo no grafico.

## Proxima etapa recomendada

1. Compilar no MetaEditor com F7.
2. Testar em XAUUSD M15.
3. Carregar historico de M15, H1 e H4 se aparecer "Historico insuficiente".
4. Registrar pelo menos 30 sinais em conta demo.
5. Ajustar pesos do score, RSI, ATR e filtros de sessao.
6. So depois iniciar a especificacao do Expert Advisor.
