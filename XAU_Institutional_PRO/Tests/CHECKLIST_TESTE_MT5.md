# Checklist de teste no MetaTrader 5

## Compilacao

- Abrir XAU_Institutional_PRO.mq5 no MetaEditor.
- Pressionar F7.
- Confirmar 0 errors.
- Anotar qualquer warning.

## Teste visual

- Abrir XAUUSD no M15.
- Adicionar o indicador ao grafico.
- Confirmar que o dashboard aparece.
- Confirmar que o dashboard aparece com cabecalho, cards e barras visuais.
- Confirmar que o titulo aparece como `XAU Institutional PRO v2.00`, sem sobreposicao.
- Se os motores falharem, confirmar que o painel mostra modo diagnostico.
- Confirmar que bid, ask e spread aparecem.
- Confirmar que Trend, Momentum, Structure, Volatility, Score e Sinal aparecem.
- Confirmar que Smart Money mostra Liquidez, OB e FVG.
- Confirmar que Contexto mostra Regime, Adaptive, SR e News.
- Confirmar que Qualidade mostra A+, A, B, C ou D.
- Confirmar que Performance mostra WR, PF e DD.
- Confirmar que Risco e Lote sugerido aparecem.
- Confirmar que textos nao ficam sobrepostos no monitor usado.

## Dados historicos

Se aparecer "Historico insuficiente":

- Abrir graficos M15, H1 e H4 do XAUUSD.
- Rolar os graficos para tras para carregar historico.
- Aguardar alguns segundos.
- Recarregar o indicador.

## Alertas

- Manter alertas fortes ligados.
- Aguardar BUY ou SELL.
- Confirmar que o alerta nao repete na mesma vela.
- Confirmar que alertas nao disparam quando o spread estiver bloqueado.

## Elementos visuais

- Quando houver sinal liberado, confirmar seta no grafico.
- Confirmar linha de entrada.
- Confirmar linha de stop loss.
- Confirmar linha de take profit.
- Se `InpXIPShowOnlyLatestSignal` estiver ligado, confirmar que apenas o ultimo sinal fica desenhado.

## Validacao inicial

Registrar pelo menos 30 sinais em conta demo:

- Data e hora.
- Sinal.
- Score.
- Entrada sugerida.
- Stop sugerido.
- Take sugerido.
- Resultado.
- Qualidade do sinal.
- Regime de mercado.
- Win rate e profit factor acumulados no painel.

So depois dessa amostra inicial faz sentido ajustar os pesos do score.
