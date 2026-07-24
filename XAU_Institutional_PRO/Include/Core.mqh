#ifndef XIP_CORE_MQH
#define XIP_CORE_MQH

#include "Config.mqh"
#include "Types.mqh"
#include "Utils.mqh"
#include "TrendEngine.mqh"
#include "MomentumEngine.mqh"
#include "StructureEngine.mqh"
#include "SupportResistanceEngine.mqh"
#include "VolatilityEngine.mqh"
#include "LiquidityEngine.mqh"
#include "OrderBlockEngine.mqh"
#include "FVGEngine.mqh"
#include "MarketRegimeEngine.mqh"
#include "NewsEngine.mqh"
#include "AdaptiveEngine.mqh"
#include "ScoreEngine.mqh"
#include "ConfidenceEngine.mqh"
#include "DecisionEngine.mqh"
#include "RiskEngine.mqh"
#include "AlertEngine.mqh"
#include "VisualEngine.mqh"
#include "PerformanceEngine.mqh"
#include "Dashboard.mqh"

class CXIPCore
{
private:
   bool                m_initialized;
   bool                m_engines_ready;
   int                 m_calculation_count;
   string              m_status;
   XIPMarketSnapshot   m_snapshot;
   XIPTrendResult      m_trend_result;
   XIPMomentumResult   m_momentum_result;
   XIPStructureResult  m_structure_result;
   XIPSupportResistanceResult m_sr_result;
   XIPVolatilityResult m_volatility_result;
   XIPLiquidityResult  m_liquidity_result;
   XIPOrderBlockResult m_order_block_result;
   XIPFVGResult        m_fvg_result;
   XIPMarketRegimeResult m_regime_result;
   XIPNewsResult       m_news_result;
   XIPAdaptiveResult   m_adaptive_result;
   XIPScoreResult      m_score_result;
   XIPConfidenceResult m_confidence_result;
   XIPDecisionResult   m_decision_result;
   XIPRiskResult       m_risk_result;
   XIPPerformanceResult m_performance_result;
   CXIPTrendEngine     m_trend_engine;
   CXIPMomentumEngine  m_momentum_engine;
   CXIPStructureEngine m_structure_engine;
   CXIPSupportResistanceEngine m_sr_engine;
   CXIPVolatilityEngine m_volatility_engine;
   CXIPLiquidityEngine m_liquidity_engine;
   CXIPOrderBlockEngine m_order_block_engine;
   CXIPFVGEngine       m_fvg_engine;
   CXIPMarketRegimeEngine m_regime_engine;
   CXIPNewsEngine      m_news_engine;
   CXIPAdaptiveEngine  m_adaptive_engine;
   CXIPScoreEngine     m_score_engine;
   CXIPConfidenceEngine m_confidence_engine;
   CXIPDecisionEngine  m_decision_engine;
   CXIPRiskEngine      m_risk_engine;
   CXIPAlertEngine     m_alert_engine;
   CXIPVisualEngine    m_visual_engine;
   CXIPPerformanceEngine m_performance_engine;
   CXIPDashboard       m_dashboard;

   void RefreshSnapshot(const int rates_total)
   {
      m_snapshot.symbol        = _Symbol;
      m_snapshot.timeframe     = (ENUM_TIMEFRAMES)_Period;
      m_snapshot.server_time   = TimeCurrent();
      m_snapshot.last_bar_time = iTime(_Symbol, (ENUM_TIMEFRAMES)_Period, 0);
      m_snapshot.bid           = SymbolInfoDouble(_Symbol, SYMBOL_BID);
      m_snapshot.ask           = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
      m_snapshot.bars          = rates_total;

      double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);

      if(point <= 0.0)
         point = _Point;

      if(point > 0.0 && m_snapshot.ask > 0.0 && m_snapshot.bid > 0.0)
         m_snapshot.spread_points = (m_snapshot.ask - m_snapshot.bid) / point;
      else
         m_snapshot.spread_points = (double)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   }

   void RefreshDashboard()
   {
      if(InpXIPShowDashboard)
      {
         m_dashboard.Update(m_snapshot,
                            m_trend_result,
                            m_momentum_result,
                            m_structure_result,
                            m_sr_result,
                            m_volatility_result,
                            m_liquidity_result,
                            m_order_block_result,
                            m_fvg_result,
                            m_regime_result,
                            m_news_result,
                            m_adaptive_result,
                            m_score_result,
                            m_confidence_result,
                            m_decision_result,
                            m_risk_result,
                            m_performance_result,
                            m_status);
      }
   }

   void ResetResults(const string message)
   {
      m_trend_result.ready          = false;
      m_trend_result.state          = XIP_TREND_NEUTRAL;
      m_trend_result.buy_score      = 0;
      m_trend_result.sell_score     = 0;
      m_trend_result.message        = message;
      m_trend_result.fast_tf.timeframe = InpXIPTrendTimeframeFast;
      m_trend_result.fast_tf.ready     = false;
      m_trend_result.fast_tf.state     = XIP_TREND_NEUTRAL;
      m_trend_result.fast_tf.message   = message;
      m_trend_result.slow_tf.timeframe = InpXIPTrendTimeframeSlow;
      m_trend_result.slow_tf.ready     = false;
      m_trend_result.slow_tf.state     = XIP_TREND_NEUTRAL;
      m_trend_result.slow_tf.message   = message;

      m_momentum_result.ready      = false;
      m_momentum_result.state      = XIP_MOMENTUM_NEUTRAL;
      m_momentum_result.buy_score  = 0;
      m_momentum_result.sell_score = 0;
      m_momentum_result.message    = message;

      m_structure_result.ready      = false;
      m_structure_result.state      = XIP_STRUCTURE_NEUTRAL;
      m_structure_result.buy_score  = 0;
      m_structure_result.sell_score = 0;
      m_structure_result.message    = message;

      m_sr_result.ready                         = false;
      m_sr_result.support                       = 0.0;
      m_sr_result.resistance                    = 0.0;
      m_sr_result.distance_to_support_points    = 0.0;
      m_sr_result.distance_to_resistance_points = 0.0;
      m_sr_result.near_support                  = false;
      m_sr_result.near_resistance               = false;
      m_sr_result.message                       = message;

      m_volatility_result.ready       = false;
      m_volatility_result.state       = XIP_VOLATILITY_LOW;
      m_volatility_result.atr         = 0.0;
      m_volatility_result.atr_points  = 0.0;
      m_volatility_result.atr_average_points = 0.0;
      m_volatility_result.atr_ratio   = 0.0;
      m_volatility_result.stop_points = 0.0;
      m_volatility_result.take_points = 0.0;
      m_volatility_result.score       = 0;
      m_volatility_result.message     = message;

      m_liquidity_result.ready          = false;
      m_liquidity_result.bullish_sweep  = false;
      m_liquidity_result.bearish_sweep  = false;
      m_liquidity_result.equal_highs    = false;
      m_liquidity_result.equal_lows     = false;
      m_liquidity_result.reference_high = 0.0;
      m_liquidity_result.reference_low  = 0.0;
      m_liquidity_result.buy_score      = 0;
      m_liquidity_result.sell_score     = 0;
      m_liquidity_result.message        = message;

      m_order_block_result.ready         = false;
      m_order_block_result.bullish_found = false;
      m_order_block_result.bearish_found = false;
      m_order_block_result.bullish_low   = 0.0;
      m_order_block_result.bullish_high  = 0.0;
      m_order_block_result.bearish_low   = 0.0;
      m_order_block_result.bearish_high  = 0.0;
      m_order_block_result.buy_score     = 0;
      m_order_block_result.sell_score    = 0;
      m_order_block_result.message       = message;

      m_fvg_result.ready         = false;
      m_fvg_result.bullish_found = false;
      m_fvg_result.bearish_found = false;
      m_fvg_result.bullish_low   = 0.0;
      m_fvg_result.bullish_high  = 0.0;
      m_fvg_result.bearish_low   = 0.0;
      m_fvg_result.bearish_high  = 0.0;
      m_fvg_result.buy_score     = 0;
      m_fvg_result.sell_score    = 0;
      m_fvg_result.message       = message;

      m_regime_result.ready         = false;
      m_regime_result.state         = XIP_REGIME_UNKNOWN;
      m_regime_result.allow_signals = true;
      m_regime_result.message       = message;

      m_news_result.ready   = true;
      m_news_result.blocked = false;
      m_news_result.message = message;

      m_adaptive_result.ready     = false;
      m_adaptive_result.mode      = "WAIT";
      m_adaptive_result.atr_ratio = 0.0;
      m_adaptive_result.message   = message;

      m_score_result.ready       = false;
      m_score_result.direction   = XIP_DIRECTION_NONE;
      m_score_result.buy_score   = 0;
      m_score_result.sell_score  = 0;
      m_score_result.final_score = 0;
      m_score_result.conflict    = false;
      m_score_result.message     = message;

      m_confidence_result.ready      = false;
      m_confidence_result.confidence = 0;
      m_confidence_result.grade      = "D";
      m_confidence_result.message    = message;

      m_decision_result.ready           = false;
      m_decision_result.signal          = XIP_SIGNAL_WAIT;
      m_decision_result.direction       = XIP_DIRECTION_NONE;
      m_decision_result.score           = 0;
      m_decision_result.entry           = 0.0;
      m_decision_result.stop_loss       = 0.0;
      m_decision_result.take_profit     = 0.0;
      m_decision_result.risk_points     = 0.0;
      m_decision_result.reward_points   = 0.0;
      m_decision_result.signal_bar_time = 0;
      m_decision_result.message         = message;

      m_risk_result.ready           = true;
      m_risk_result.spread_ok       = true;
      m_risk_result.session_ok      = true;
      m_risk_result.signal_allowed  = false;
      m_risk_result.account_balance = AccountInfoDouble(ACCOUNT_BALANCE);
      m_risk_result.risk_money      = 0.0;
      m_risk_result.suggested_lot   = 0.0;
      m_risk_result.min_lot         = 0.0;
      m_risk_result.max_lot         = 0.0;
      m_risk_result.lot_step        = 0.0;
      m_risk_result.message         = message;

      m_performance_result.ready          = true;
      m_performance_result.total_signals  = 0;
      m_performance_result.wins           = 0;
      m_performance_result.losses         = 0;
      m_performance_result.open_signals   = 0;
      m_performance_result.win_rate       = 0.0;
      m_performance_result.profit_factor  = 0.0;
      m_performance_result.max_drawdown_r = 0.0;
      m_performance_result.expectancy_r   = 0.0;
      m_performance_result.message        = message;
   }

   bool InitEngines()
   {
      if(!m_trend_engine.Init(_Symbol,
                              InpXIPTrendTimeframeFast,
                              InpXIPTrendTimeframeSlow,
                              InpXIPTrendEmaFastPeriod,
                              InpXIPTrendEmaMidPeriod,
                              InpXIPTrendEmaSlowPeriod,
                              InpXIPTrendUseClosedBar))
      {
         m_status = "Falha ao inicializar Trend Engine";
         return false;
      }

      if(!m_momentum_engine.Init(_Symbol,
                                 InpXIPMomentumTimeframe,
                                 InpXIPRsiPeriod,
                                 InpXIPRsiBullLevel,
                                 InpXIPRsiBearLevel,
                                 InpXIPMacdFastPeriod,
                                 InpXIPMacdSlowPeriod,
                                 InpXIPMacdSignalPeriod,
                                 InpXIPAdxPeriod,
                                 InpXIPAdxTrendLevel,
                                 InpXIPMomentumUseClosedBar))
      {
         m_status = "Falha ao inicializar Momentum Engine";
         return false;
      }

      if(!m_structure_engine.Init(_Symbol,
                                  InpXIPStructureTimeframe,
                                  InpXIPStructureSwingDepth,
                                  InpXIPStructureLookbackBars,
                                  InpXIPStructureUseClosedBar))
      {
         m_status = "Falha ao inicializar Structure Engine";
         return false;
      }

      if(!m_sr_engine.Init(_Symbol,
                           InpXIPSRTimeframe,
                           InpXIPSRLookbackBars,
                           InpXIPSRNearLevelPoints))
      {
         m_status = "Falha ao inicializar Support Resistance Engine";
         return false;
      }

      if(!m_volatility_engine.Init(_Symbol,
                                   InpXIPVolatilityTimeframe,
                                   InpXIPAtrPeriod,
                                   InpXIPMinAtrPoints,
                                   InpXIPMaxAtrPoints,
                                   InpXIPAtrStopMultiplier,
                                   InpXIPDefaultRiskReward,
                                   InpXIPVolatilityUseClosedBar,
                                   InpXIPUseDynamicAtrFilter,
                                   InpXIPAtrAveragePeriod,
                                   InpXIPAtrMinRatio,
                                   InpXIPAtrMaxRatio))
      {
         m_status = "Falha ao inicializar Volatility Engine";
         return false;
      }

      if(!m_liquidity_engine.Init(_Symbol,
                                  InpXIPLiquidityTimeframe,
                                  InpXIPLiquidityLookbackBars,
                                  InpXIPEqualLevelTolerancePoints,
                                  InpXIPLiquidityUseClosedBar))
      {
         m_status = "Falha ao inicializar Liquidity Engine";
         return false;
      }

      if(!m_order_block_engine.Init(_Symbol,
                                    InpXIPOrderBlockTimeframe,
                                    InpXIPOrderBlockLookbackBars,
                                    InpXIPOrderBlockMaxDistancePoints,
                                    InpXIPOrderBlockUseClosedBar))
      {
         m_status = "Falha ao inicializar Order Block Engine";
         return false;
      }

      if(!m_fvg_engine.Init(_Symbol,
                            InpXIPFVGTimeframe,
                            InpXIPFVGLookbackBars,
                            InpXIPFVGMinGapPoints,
                            InpXIPFVGMaxDistancePoints,
                            InpXIPFVGUseClosedBar))
      {
         m_status = "Falha ao inicializar FVG Engine";
         return false;
      }

      if(!m_regime_engine.Init(InpXIPBlockRangeSignals,
                               InpXIPRangeAdxLevel,
                               InpXIPHighVolatilityAtrRatio))
      {
         m_status = "Falha ao inicializar Market Regime Engine";
         return false;
      }

      if(!m_news_engine.Init(InpXIPNewsFilterEnabled,
                             InpXIPNewsBlockFrom,
                             InpXIPNewsBlockTo))
      {
         m_status = "Falha ao inicializar News Engine";
         return false;
      }

      if(!m_adaptive_engine.Init())
      {
         m_status = "Falha ao inicializar Adaptive Engine";
         return false;
      }

      if(!m_score_engine.Init())
      {
         m_status = "Falha ao inicializar Score Engine";
         return false;
      }

      if(!m_confidence_engine.Init())
      {
         m_status = "Falha ao inicializar Confidence Engine";
         return false;
      }

      if(!m_decision_engine.Init(InpXIPStrongSignalScore, InpXIPPossibleSignalScore))
      {
         m_status = "Falha ao inicializar Decision Engine";
         return false;
      }

      if(!m_risk_engine.Init(InpXIPRiskPercent,
                             InpXIPMaxSuggestedLot,
                             InpXIPEnableSpreadFilter,
                             InpXIPMaxSpreadPoints,
                             InpXIPEnableSessionFilter,
                             InpXIPSessionStartHour,
                             InpXIPSessionEndHour))
      {
         m_status = "Falha ao inicializar Risk Engine";
         return false;
      }

      if(!m_alert_engine.Init())
      {
         m_status = "Falha ao inicializar Alert Engine";
         return false;
      }

      if(!m_visual_engine.Init("XIP_VIS_"))
      {
         m_status = "Falha ao inicializar Visual Engine";
         return false;
      }

      if(!m_performance_engine.Init())
      {
         m_status = "Falha ao inicializar Performance Engine";
         return false;
      }

      return true;
   }

   void UpdateEngines(const bool allow_alert)
   {
      if(!m_engines_ready)
      {
         ResetResults("Modo diagnostico");
         m_status = "Painel ativo | motores aguardando inicializacao";
         return;
      }

      bool trend_ready = m_trend_engine.Update(m_trend_result);
      bool momentum_ready = m_momentum_engine.Update(m_momentum_result);
      bool structure_ready = m_structure_engine.Update(m_structure_result);
      bool sr_ready = m_sr_engine.Update(m_sr_result);
      bool volatility_ready = m_volatility_engine.Update(m_volatility_result);
      bool liquidity_ready = m_liquidity_engine.Update(m_liquidity_result);
      bool order_block_ready = m_order_block_engine.Update(m_order_block_result);
      bool fvg_ready = m_fvg_engine.Update(m_fvg_result);
      bool regime_ready = m_regime_engine.Update(m_momentum_result,
                                                 m_volatility_result,
                                                 m_trend_result,
                                                 m_regime_result);
      bool news_ready = m_news_engine.Update(m_snapshot, m_news_result);
      bool adaptive_ready = m_adaptive_engine.Update(m_volatility_result,
                                                     m_regime_result,
                                                     m_adaptive_result);

      bool score_ready = m_score_engine.Update(m_trend_result,
                                               m_momentum_result,
                                               m_structure_result,
                                               m_volatility_result,
                                               m_liquidity_result,
                                               m_order_block_result,
                                               m_fvg_result,
                                               m_regime_result,
                                               m_news_result,
                                               m_score_result);

      bool confidence_ready = m_confidence_engine.Update(m_score_result,
                                                         m_trend_result,
                                                         m_momentum_result,
                                                         m_structure_result,
                                                         m_liquidity_result,
                                                         m_order_block_result,
                                                         m_fvg_result,
                                                         m_confidence_result);

      bool decision_ready = m_decision_engine.Update(m_snapshot,
                                                     m_score_result,
                                                     m_volatility_result,
                                                     m_decision_result);

      bool risk_ready = m_risk_engine.Update(m_snapshot,
                                             m_decision_result,
                                             m_risk_result);

      if(news_ready && m_news_result.blocked)
      {
         m_risk_result.signal_allowed = false;
         m_risk_result.message = m_news_result.message;
      }

      if(regime_ready && !m_regime_result.allow_signals)
      {
         m_risk_result.signal_allowed = false;
         m_risk_result.message = m_regime_result.message;
      }

      bool performance_ready = m_performance_engine.Update(m_snapshot,
                                                           m_decision_result,
                                                           m_risk_result,
                                                           m_performance_result);

      if(trend_ready &&
         momentum_ready &&
         structure_ready &&
         sr_ready &&
         volatility_ready &&
         liquidity_ready &&
         order_block_ready &&
         fvg_ready &&
         regime_ready &&
         news_ready &&
         adaptive_ready &&
         score_ready &&
         confidence_ready &&
         decision_ready &&
         risk_ready &&
         performance_ready)
         m_status = "PRO ativo | Calculos: " + IntegerToString(m_calculation_count);
      else
         m_status = "Aguardando historico | Calculos: " + IntegerToString(m_calculation_count);

      if(allow_alert && m_risk_result.signal_allowed)
      {
         m_visual_engine.Update(m_snapshot, m_decision_result, m_risk_result);
         m_alert_engine.Process(m_snapshot, m_decision_result);
      }
   }

public:
   CXIPCore()
   {
      m_initialized       = false;
      m_engines_ready     = false;
      m_calculation_count = 0;
      m_status            = "Aguardando inicializacao";
   }

   bool Init()
   {
      if(!InpXIPAllowNonXauSymbols && !XIP_IsXauSymbol(_Symbol))
      {
         Print(InpXIPIndicatorName + " | Ativo bloqueado pela configuracao: " + _Symbol);
         return false;
      }

      m_initialized       = true;
      m_engines_ready     = false;
      m_calculation_count = 0;
      m_status            = "Sprint PRO inicializado";

      RefreshSnapshot(0);
      ResetResults("Inicializando");

      if(InpXIPShowDashboard)
      {
         m_dashboard.Init("XIP_",
                          InpXIPDashboardCorner,
                          InpXIPDashboardX,
                          InpXIPDashboardY,
                          InpXIPDashboardLineH,
                          InpXIPDashboardWidth,
                          InpXIPDashboardHeight,
                          InpXIPDashboardTitle,
                          InpXIPDashboardText,
                          InpXIPDashboardMuted,
                          InpXIPDashboardBack,
                          InpXIPDashboardBorder,
                          InpXIPDashboardAccent);
      }

      RefreshDashboard();

      m_engines_ready = InitEngines();

      if(!m_engines_ready)
      {
         ResetResults("Falha nos motores");
         m_status = "Painel ativo | confira a aba Experts";
         RefreshDashboard();
         Print(InpXIPIndicatorName + " | Painel carregado em modo diagnostico. Motivo: " + m_status);
         return true;
      }

      UpdateEngines(false);
      RefreshDashboard();

      Print(InpXIPIndicatorName + " | Inicializado em " + _Symbol + " " + XIP_TimeframeToString((ENUM_TIMEFRAMES)_Period));

      return true;
   }

   void Deinit(const int reason)
   {
      if(InpXIPShowDashboard)
         m_dashboard.Clear();

      m_visual_engine.Deinit();
      m_alert_engine.Deinit();
      m_performance_engine.Deinit();
      m_risk_engine.Deinit();
      m_decision_engine.Deinit();
      m_confidence_engine.Deinit();
      m_score_engine.Deinit();
      m_adaptive_engine.Deinit();
      m_news_engine.Deinit();
      m_regime_engine.Deinit();
      m_fvg_engine.Deinit();
      m_order_block_engine.Deinit();
      m_liquidity_engine.Deinit();
      m_volatility_engine.Deinit();
      m_sr_engine.Deinit();
      m_structure_engine.Deinit();
      m_momentum_engine.Deinit();
      m_trend_engine.Deinit();

      Print(InpXIPIndicatorName + " | Finalizado. Motivo: " + IntegerToString(reason));
   }

   int OnCalculate(const int rates_total,
                   const int prev_calculated,
                   const datetime &time[],
                   const double &open[],
                   const double &high[],
                   const double &low[],
                   const double &close[],
                   const long &tick_volume[],
                   const long &volume[],
                   const int &spread[])
   {
      if(!m_initialized)
         return rates_total;

      m_calculation_count++;
      RefreshSnapshot(rates_total);
      UpdateEngines(true);
      RefreshDashboard();

      return rates_total;
   }
};

#endif
