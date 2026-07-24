# Sprint 3 a 8 - MVP funcional

Esta entrega transforma a base inicial em um indicador funcional para leitura manual no MetaTrader 5.

Motores incluidos:

- Trend Engine.
- Momentum Engine.
- Structure Engine.
- Volatility Engine.
- Score Engine.
- Decision Engine.
- Alert Engine.
- Dashboard.

Peso do score:

- Trend Engine: ate 30 pontos.
- Structure Engine: ate 30 pontos.
- Momentum Engine: ate 25 pontos.
- Volatility Engine: ate 15 pontos.
- Total maximo: 100 pontos.

Decisoes:

- Score comprador maior ou igual a 75: BUY.
- Score vendedor maior ou igual a 75: SELL.
- Score comprador entre 50 e 74: POSSIBLE BUY.
- Score vendedor entre 50 e 74: POSSIBLE SELL.
- Score menor que 50, empate ou conflito entre motores: WAIT.

Regras anti-repaint:

- Por padrao os motores usam candle fechado.
- As configuracoes `UseClosedBar` podem ser alteradas nos parametros do indicador.

Gerenciamento de risco inicial:

- O stop sugerido usa ATR multiplicado por 1.5.
- O take profit sugerido usa risco-retorno 1:2.
- O indicador nao calcula lote nesta versao.
- O indicador nao abre ordens automaticamente.

Alertas:

- Popup esta ativo por padrao.
- Som, push e e-mail estao desligados por padrao.
- Por padrao, alertas sao disparados apenas para BUY e SELL fortes.
- O mesmo sinal nao repete na mesma vela.

Como testar:

1. Copie a pasta XAU_Institutional_PRO para MQL5 > Indicators.
2. Abra XAU_Institutional_PRO.mq5 no MetaEditor.
3. Pressione F7 para compilar.
4. Abra um grafico XAUUSD no M15.
5. Adicione o indicador ao grafico.
6. Se aparecer "Historico insuficiente", carregue mais dados de M15, H1 e H4.

Resultado esperado:

- Dashboard com tendencia, momentum, estrutura, volatilidade, score e sinal.
- Nenhuma ordem automatica.
- Alertas apenas quando houver sinal forte, caso os alertas estejam habilitados.
