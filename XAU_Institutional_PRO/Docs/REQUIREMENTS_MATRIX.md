# Requirements Matrix - XAU Institutional PRO

| Requisito do cliente | Status | Implementacao |
|---|---:|---|
| Indicador para MetaTrader 5 | Entregue | `XAU_Institutional_PRO.mq5` |
| Estrutura modular profissional | Entregue | Arquivos `.mqh` separados por motor |
| Configuracoes editaveis | Entregue | `Include/Config.mqh` |
| Trend Engine | Entregue | EMAs 20/50/200 em H1 e H4 |
| Momentum Engine | Entregue | RSI, MACD e ADX |
| Structure Engine | Entregue | Swings, estrutura e BOS simples |
| Volatility Engine | Entregue | ATR, stop, take e filtro dinamico |
| Filtro de sessao | Entregue | `RiskEngine`, configuravel |
| Painel de status dos filtros | Entregue | Dashboard v2.00 |
| Suporte e resistencia automaticos | Entregue | `SupportResistanceEngine` |
| Score com pesos configuraveis | Entregue | `ScoreEngine` ponderado |
| Score minimo para sinal | Entregue | `InpXIPStrongSignalScore` e `InpXIPPossibleSignalScore` |
| Liquidity / Smart Money | Entregue inicial | Sweep e equal highs/lows |
| Order Blocks | Entregue inicial | Zonas OB simplificadas |
| Fair Value Gaps | Entregue inicial | Gaps de 3 candles |
| Market Regime | Entregue | Trend, range e volatile |
| Adaptive Engine | Entregue inicial | Modo NORMAL, SELETIVO ou CAUTELOSO |
| News Filter | Entregue inicial | Bloqueio manual por data/hora |
| Qualidade A+, A, B, C | Entregue | `ConfidenceEngine` |
| Dashboard profissional | Entregue | Sinal, score, motores, SMC, contexto e performance |
| Alertas | Entregue | Popup, som, push e e-mail configuraveis |
| Performance de sinais | Entregue inicial | WR, PF, DD em R e expectativa |
| Backtest formal | Pendente | Deve ser feito no MT5 apos compilar |
| Expert Advisor automatico | Pendente | Recomendado apenas apos demo/backtests |

## Observacoes

- "Assertividade" foi convertida em score, confluencia e classificacao de qualidade. O indicador nao promete acerto garantido.
- Os motores de Smart Money usam regras objetivas e testaveis. Isso evita interpretacoes subjetivas demais na primeira versao.
- A evolucao natural e validar historico, ajustar pesos e depois criar um EA usando o mesmo Decision Engine.
