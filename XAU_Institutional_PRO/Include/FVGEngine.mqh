#ifndef XIP_FVG_ENGINE_MQH
#define XIP_FVG_ENGINE_MQH

#include "Types.mqh"
#include "Utils.mqh"

class CXIPFVGEngine
{
private:
   string          m_symbol;
   ENUM_TIMEFRAMES m_timeframe;
   int             m_lookback_bars;
   double          m_min_gap_points;
   double          m_max_distance_points;
   bool            m_use_closed_bar;

   void ResetResult(XIPFVGResult &result)
   {
      result.ready         = false;
      result.bullish_found = false;
      result.bearish_found = false;
      result.bullish_low   = 0.0;
      result.bullish_high  = 0.0;
      result.bearish_low   = 0.0;
      result.bearish_high  = 0.0;
      result.buy_score     = 0;
      result.sell_score    = 0;
      result.message       = "Aguardando dados";
   }

   double DistanceToZonePoints(const double price,
                               const double zone_low,
                               const double zone_high,
                               const double point)
   {
      if(price >= zone_low && price <= zone_high)
         return 0.0;

      double distance_low = MathAbs(price - zone_low) / point;
      double distance_high = MathAbs(price - zone_high) / point;

      return distance_low < distance_high ? distance_low : distance_high;
   }

public:
   CXIPFVGEngine()
   {
      m_symbol              = "";
      m_timeframe           = PERIOD_M15;
      m_lookback_bars       = 120;
      m_min_gap_points      = 80.0;
      m_max_distance_points = 900.0;
      m_use_closed_bar      = true;
   }

   bool Init(const string symbol,
             const ENUM_TIMEFRAMES timeframe,
             const int lookback_bars,
             const double min_gap_points,
             const double max_distance_points,
             const bool use_closed_bar)
   {
      m_symbol              = symbol;
      m_timeframe           = timeframe;
      m_lookback_bars       = lookback_bars;
      m_min_gap_points      = min_gap_points;
      m_max_distance_points = max_distance_points;
      m_use_closed_bar      = use_closed_bar;

      if(m_lookback_bars < 20 || m_min_gap_points < 0.0 || m_max_distance_points < 0.0)
      {
         Print("FVGEngine | Parametros invalidos.");
         return false;
      }

      Print("FVGEngine | Inicializado em " + XIP_TimeframeToString(m_timeframe));
      return true;
   }

   void Deinit()
   {
   }

   bool Update(XIPFVGResult &result)
   {
      ResetResult(result);

      int available_bars = Bars(m_symbol, m_timeframe);

      if(available_bars < m_lookback_bars + 5)
      {
         result.message = "Historico insuficiente";
         return false;
      }

      double point = SymbolInfoDouble(m_symbol, SYMBOL_POINT);

      if(point <= 0.0)
         point = _Point;

      if(point <= 0.0)
      {
         result.message = "Point indisponivel";
         return false;
      }

      int shift = m_use_closed_bar ? 1 : 0;
      int start_bar = shift + 1;
      int end_bar = m_lookback_bars;

      if(end_bar > available_bars - 2)
         end_bar = available_bars - 2;

      for(int bar = start_bar; bar <= end_bar; bar++)
      {
         double older_high = iHigh(m_symbol, m_timeframe, bar + 1);
         double older_low = iLow(m_symbol, m_timeframe, bar + 1);
         double newer_high = iHigh(m_symbol, m_timeframe, bar - 1);
         double newer_low = iLow(m_symbol, m_timeframe, bar - 1);

         double bullish_gap_points = (newer_low - older_high) / point;
         double bearish_gap_points = (older_low - newer_high) / point;

         if(!result.bullish_found && bullish_gap_points >= m_min_gap_points)
         {
            result.bullish_found = true;
            result.bullish_low   = older_high;
            result.bullish_high  = newer_low;
         }

         if(!result.bearish_found && bearish_gap_points >= m_min_gap_points)
         {
            result.bearish_found = true;
            result.bearish_low   = newer_high;
            result.bearish_high  = older_low;
         }

         if(result.bullish_found && result.bearish_found)
            break;
      }

      double price = iClose(m_symbol, m_timeframe, shift);

      if(price <= 0.0)
         price = SymbolInfoDouble(m_symbol, SYMBOL_BID);

      if(result.bullish_found)
      {
         double distance = DistanceToZonePoints(price, result.bullish_low, result.bullish_high, point);
         result.buy_score = distance <= m_max_distance_points ? 10 : 4;
      }

      if(result.bearish_found)
      {
         double distance = DistanceToZonePoints(price, result.bearish_low, result.bearish_high, point);
         result.sell_score = distance <= m_max_distance_points ? 10 : 4;
      }

      if(result.buy_score > result.sell_score)
         result.message = "Bullish FVG";
      else if(result.sell_score > result.buy_score)
         result.message = "Bearish FVG";
      else if(result.bullish_found || result.bearish_found)
         result.message = "FVG mapeado";
      else
         result.message = "Sem FVG valido";

      result.ready = true;
      return true;
   }
};

#endif
