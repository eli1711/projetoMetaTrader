# Changelog - XAU Institutional PRO

## Sprint 13 - Institutional V2

Data: 2026-07-24

Arquivos criados:

- Include/SupportResistanceEngine.mqh
- Include/LiquidityEngine.mqh
- Include/OrderBlockEngine.mqh
- Include/FVGEngine.mqh
- Include/MarketRegimeEngine.mqh
- Include/NewsEngine.mqh
- Include/AdaptiveEngine.mqh
- Include/ConfidenceEngine.mqh
- Include/PerformanceEngine.mqh
- Docs/SPRINT_13_INSTITUTIONAL_V2.md
- Docs/REQUIREMENTS_MATRIX.md

Arquivos atualizados:

- XAU_Institutional_PRO.mq5
- Include/Config.mqh
- Include/Types.mqh
- Include/Utils.mqh
- Include/Core.mqh
- Include/VolatilityEngine.mqh
- Include/ScoreEngine.mqh
- Include/Dashboard.mqh
- Tests/CHECKLIST_TESTE_MT5.md

Entregue nesta etapa:

- Versao 2.00 do indicador.
- Filtro de ATR dinamico usando a media recente do proprio ATR.
- Pesos configuraveis para cada motor do score.
- Suporte e resistencia automaticos.
- Liquidity Engine com sweep e equal highs/lows.
- Order Block Engine com zonas comprador/vendedor simplificadas.
- FVG Engine com gaps de 3 candles.
- Market Regime Engine para detectar tendencia, range e volatilidade.
- News Engine com janela manual de bloqueio.
- Adaptive Engine com modo NORMAL, SELETIVO ou CAUTELOSO.
- Confidence Engine com qualidade A+, A, B, C ou D.
- Performance Engine com win rate, profit factor, drawdown em R e expectativa em R.
- Dashboard atualizado com Smart Money, contexto e metricas.

Observacao:

- O indicador continua sem executar ordens automaticamente.
- O filtro de noticias e manual nesta versao.
- Order Blocks, FVG e liquidez usam regras objetivas e simplificadas para manter a compilacao e o teste inicial seguros.
- O Expert Advisor deve ser criado somente depois de backtests e validacao em conta demo.

## Sprint 12 - Diagnostic Loader

Data: 2026-07-24

Arquivos atualizados:

- XAU_Institutional_PRO.mq5
- Include/Core.mqh
- Include/Dashboard.mqh
- Tests/CHECKLIST_TESTE_MT5.md

Entregue nesta etapa:

- Versao 1.22 do indicador.
- Painel passa a ser criado antes dos motores.
- Se algum motor falhar na inicializacao, o indicador ainda mostra o painel.
- Modo diagnostico com mensagem no dashboard.
- Orientacao para conferir a aba Experts quando houver falha.

Motivo:

- Em alguns graficos sem historico ou com handles indisponiveis, o indicador podia parecer que nao fazia nada.
- Agora ele deve mostrar pelo menos o painel e o status do problema.

## Sprint 11 - Frontend Compact Fix

Data: 2026-07-24

Arquivos atualizados:

- XAU_Institutional_PRO.mq5
- Include/Config.mqh
- Include/Dashboard.mqh

Entregue nesta etapa:

- Versao 1.21 do indicador.
- Painel mais compacto para caber melhor na janela do MetaTrader.
- Correcao do titulo que ficava sobreposto com a versao.
- Cards menores e mais proporcionais.
- Textos mais curtos nos blocos visuais.
- Labels principais em portugues sem acentos para manter compatibilidade com MQL5.

Observacao:

- Esta versao melhora apenas o layout visual. A regra dos sinais nao foi alterada.

## Sprint 10 - Frontend Upgrade

Data: 2026-07-24

Arquivos atualizados:

- XAU_Institutional_PRO.mq5
- Include/Config.mqh
- Include/Core.mqh
- Include/Dashboard.mqh

Entregue nesta etapa:

- Versao 1.20 do indicador.
- Dashboard redesenhado com layout de produto.
- Cabecalho com ativo, timeframe e badge operacional.
- Card principal de sinal.
- Card de score direcional com barra visual.
- Cards separados para Trend, Momentum, Structure e Volatility.
- Barras visuais de pontuacao por motor.
- Area de plano operacional com entrada, stop, take, risco e lote.
- Paleta visual mais moderna e menos poluida.

Observacao:

- Esta entrega melhora a experiencia visual sem alterar a regra estrategica dos sinais.

## Sprint 9 - Professional Upgrade

Data: 2026-07-24

Arquivos criados:

- Include/RiskEngine.mqh
- Include/VisualEngine.mqh
- Docs/SPRINT_9_PROFESSIONAL_UPGRADE.md

Arquivos atualizados:

- XAU_Institutional_PRO.mq5
- Include/Config.mqh
- Include/Types.mqh
- Include/Utils.mqh
- Include/Core.mqh
- Include/Dashboard.mqh
- Tests/CHECKLIST_TESTE_MT5.md

Entregue nesta etapa:

- Versao 1.10 do indicador.
- Dashboard com painel de fundo e borda.
- Filtro de spread configuravel.
- Filtro de sessao configuravel.
- Calculo de risco financeiro por operacao.
- Calculo de lote sugerido com base no stop e no risco percentual.
- Setas de sinal no grafico.
- Linhas de entrada, stop loss e take profit.
- Alertas e desenhos liberados apenas quando filtros operacionais permitem.

Observacao:

- O indicador continua sem executar ordens automaticamente.
- O lote sugerido depende das propriedades do ativo informadas pela corretora.
- O filtro de sessao vem desligado por padrao porque cada corretora usa um horario de servidor diferente.

## Sprint 3 a 8 - MVP funcional do indicador

Data: 2026-07-23

Arquivos criados:

- Include/MomentumEngine.mqh
- Include/StructureEngine.mqh
- Include/VolatilityEngine.mqh
- Include/ScoreEngine.mqh
- Include/DecisionEngine.mqh
- Include/AlertEngine.mqh
- Docs/SPRINT_3_A_8_MVP.md
- Docs/REGRAS_DO_INDICADOR.md
- Tests/CHECKLIST_TESTE_MT5.md

Arquivos atualizados:

- Include/Config.mqh
- Include/Types.mqh
- Include/Utils.mqh
- Include/Core.mqh
- Include/Dashboard.mqh

Entregue nesta etapa:

- Momentum Engine com RSI, MACD e ADX.
- Structure Engine com swings, HH/HL, LH/LL e BOS simples.
- Volatility Engine com ATR, stop sugerido e take profit sugerido.
- Score Engine com pontuacao de 0 a 100.
- Decision Engine com WAIT, POSSIBLE BUY, POSSIBLE SELL, BUY e SELL.
- Alert Engine com alerta popup, som, push e e-mail configuraveis.
- Dashboard integrado com todos os motores.
- Logica sem execucao automatica de ordens.

Observacao:

- Esta versao ainda precisa ser compilada no MetaEditor.
- O Expert Advisor automatico deve ser criado apenas depois de backtests e validacao em conta demo.

## Sprint 2 - Trend Engine

Data: 2026-07-23

Arquivos criados:

- Include/TrendEngine.mqh

Arquivos atualizados:

- Include/Config.mqh
- Include/Types.mqh
- Include/Utils.mqh
- Include/Core.mqh
- Include/Dashboard.mqh

Entregue nesta etapa:

- Leitura de EMA 20, EMA 50 e EMA 200.
- Analise em dois timeframes: H1 e H4 por padrao.
- Classificacao de tendencia: BULLISH, BEARISH ou NEUTRAL.
- Regra anti-repaint usando candle fechado por padrao.
- Score parcial da tendencia: ate 30 pontos.
- Exibicao do Trend Engine no dashboard.

Pendencias para o proximo sprint:

- Criar MomentumEngine.mqh.
- Implementar RSI, MACD e ADX.
- Integrar momentum ao score geral.

## Sprint 1 - Base inicial

Data: 2026-07-23

Arquivos criados:

- XAU_Institutional_PRO.mq5
- Include/Config.mqh
- Include/Types.mqh
- Include/Utils.mqh
- Include/Core.mqh
- Include/Dashboard.mqh

Entregue nesta etapa:

- Estrutura inicial do indicador.
- Configuracoes editaveis no MetaTrader 5.
- Nucleo principal do projeto.
- Dashboard simples no grafico.
- Validacao inicial do ativo.
- Registro basico no log do MetaTrader.

Status:

- Concluido no Sprint 2.
