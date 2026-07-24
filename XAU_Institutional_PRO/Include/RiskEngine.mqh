#ifndef XIP_RISK_ENGINE_MQH
#define XIP_RISK_ENGINE_MQH

#include "Types.mqh"
#include "Utils.mqh"

class CXIPRiskEngine
{
private:
   double m_risk_percent;
   double m_max_suggested_lot;
   bool   m_enable_spread_filter;
   double m_max_spread_points;
   bool   m_enable_session_filter;
   int    m_session_start_hour;
   int    m_session_end_hour;

   void ResetResult(XIPRiskResult &result)
   {
      result.ready           = false;
      result.spread_ok       = true;
      result.session_ok      = true;
      result.signal_allowed  = false;
      result.account_balance = 0.0;
      result.risk_money      = 0.0;
      result.suggested_lot   = 0.0;
      result.min_lot         = 0.0;
      result.max_lot         = 0.0;
      result.lot_step        = 0.0;
      result.message         = "Aguardando decisao";
   }

   bool IsSessionOpen(const datetime server_time)
   {
      if(!m_enable_session_filter)
         return true;

      MqlDateTime time_data;
      TimeToStruct(server_time, time_data);

      int hour = time_data.hour;

      if(m_session_start_hour == m_session_end_hour)
         return true;

      if(m_session_start_hour < m_session_end_hour)
         return hour >= m_session_start_hour && hour < m_session_end_hour;

      return hour >= m_session_start_hour || hour < m_session_end_hour;
   }

   int VolumeDigits(const double step)
   {
      int digits = 0;
      double value = step;

      while(value > 0.0 && value < 1.0 && digits < 8)
      {
         value *= 10.0;
         digits++;
      }

      return digits;
   }

   double NormalizeVolume(const double volume, const double min_lot, const double max_lot, const double step)
   {
      if(volume <= 0.0 || step <= 0.0)
         return 0.0;

      double normalized = MathFloor(volume / step) * step;

      if(normalized < min_lot)
         normalized = min_lot;

      if(normalized > max_lot)
         normalized = max_lot;

      if(m_max_suggested_lot > 0.0 && normalized > m_max_suggested_lot)
         normalized = m_max_suggested_lot;

      return NormalizeDouble(normalized, VolumeDigits(step));
   }

public:
   CXIPRiskEngine()
   {
      m_risk_percent         = 1.0;
      m_max_suggested_lot    = 10.0;
      m_enable_spread_filter = true;
      m_max_spread_points    = 350.0;
      m_enable_session_filter = false;
      m_session_start_hour    = 7;
      m_session_end_hour      = 20;
   }

   bool Init(const double risk_percent,
             const double max_suggested_lot,
             const bool enable_spread_filter,
             const double max_spread_points,
             const bool enable_session_filter,
             const int session_start_hour,
             const int session_end_hour)
   {
      m_risk_percent          = risk_percent;
      m_max_suggested_lot     = max_suggested_lot;
      m_enable_spread_filter  = enable_spread_filter;
      m_max_spread_points     = max_spread_points;
      m_enable_session_filter = enable_session_filter;
      m_session_start_hour    = session_start_hour;
      m_session_end_hour      = session_end_hour;

      if(m_risk_percent <= 0.0 || m_max_spread_points < 0.0 || m_session_start_hour < 0 || m_session_start_hour > 23 || m_session_end_hour < 0 || m_session_end_hour > 23)
      {
         Print("RiskEngine | Parametros invalidos.");
         return false;
      }

      Print("RiskEngine | Inicializado.");
      return true;
   }

   void Deinit()
   {
   }

   bool Update(const XIPMarketSnapshot &snapshot,
               const XIPDecisionResult &decision,
               XIPRiskResult &result)
   {
      ResetResult(result);

      result.account_balance = AccountInfoDouble(ACCOUNT_BALANCE);
      result.risk_money      = result.account_balance * (m_risk_percent / 100.0);
      result.min_lot         = SymbolInfoDouble(snapshot.symbol, SYMBOL_VOLUME_MIN);
      result.max_lot         = SymbolInfoDouble(snapshot.symbol, SYMBOL_VOLUME_MAX);
      result.lot_step        = SymbolInfoDouble(snapshot.symbol, SYMBOL_VOLUME_STEP);

      result.spread_ok  = !m_enable_spread_filter || snapshot.spread_points <= m_max_spread_points;
      result.session_ok = IsSessionOpen(snapshot.server_time);

      if(!decision.ready || decision.signal == XIP_SIGNAL_WAIT)
      {
         result.ready   = true;
         result.message = "Sem sinal operacional";
         return true;
      }

      if(!result.spread_ok)
      {
         result.ready   = true;
         result.message = "Spread acima do limite";
         return true;
      }

      if(!result.session_ok)
      {
         result.ready   = true;
         result.message = "Fora da sessao configurada";
         return true;
      }

      double point = SymbolInfoDouble(snapshot.symbol, SYMBOL_POINT);
      double tick_size = SymbolInfoDouble(snapshot.symbol, SYMBOL_TRADE_TICK_SIZE);
      double tick_value = SymbolInfoDouble(snapshot.symbol, SYMBOL_TRADE_TICK_VALUE);

      if(point <= 0.0)
         point = _Point;

      double stop_distance = decision.risk_points * point;

      if(stop_distance <= 0.0 || tick_size <= 0.0 || tick_value <= 0.0 || result.risk_money <= 0.0)
      {
         result.ready   = true;
         result.message = "Lote indisponivel";
         return true;
      }

      double loss_per_lot = (stop_distance / tick_size) * tick_value;

      if(loss_per_lot <= 0.0)
      {
         result.ready   = true;
         result.message = "Valor por lote indisponivel";
         return true;
      }

      result.suggested_lot  = NormalizeVolume(result.risk_money / loss_per_lot, result.min_lot, result.max_lot, result.lot_step);
      result.signal_allowed = result.suggested_lot > 0.0;
      result.ready          = true;
      result.message        = result.signal_allowed ? "Operacional liberado" : "Lote nao calculado";

      return true;
   }
};

#endif
