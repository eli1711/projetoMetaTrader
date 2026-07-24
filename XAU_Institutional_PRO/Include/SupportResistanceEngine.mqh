#ifndef XIP_SUPPORT_RESISTANCE_ENGINE_MQH
#define XIP_SUPPORT_RESISTANCE_ENGINE_MQH

#include "Types.mqh"
#include "Utils.mqh"

class CXIPSupportResistanceEngine
{
private:
   string          m_symbol;
   ENUM_TIMEFRAMES m_timeframe;
   int             m_lookback_bars;
   double          m_near_level_points;

   void ResetResult(XIPSupportResistanceResult &result)
   {
      result.ready                         = false;
      result.support                       = 0.0;
      result.resistance                    = 0.0;
      result.distance_to_support_points    = 0.0;
      result.distance_to_resistance_points = 0.0;
      result.near_support                  = false;
      result.near_resistance               = false;
      result.message                       = "Aguardando dados";
   }

public:
   CXIPSupportResistanceEngine()
   {
      m_symbol            = "";
      m_timeframe         = PERIOD_M15;
      m_lookback_bars     = 180;
      m_near_level_points = 250.0;
   }

   bool Init(const string symbol,
             const ENUM_TIMEFRAMES timeframe,
             const int lookback_bars,
             const double near_level_points)
   {
      m_symbol            = symbol;
      m_timeframe         = timeframe;
      m_lookback_bars     = lookback_bars;
      m_near_level_points = near_level_points;

      if(m_lookback_bars < 20 || m_near_level_points < 0.0)
      {
         Print("SupportResistanceEngine | Parametros invalidos.");
         return false;
      }

      Print("SupportResistanceEngine | Inicializado em " + XIP_TimeframeToString(m_timeframe));
      return true;
   }

   void Deinit()
   {
   }

   bool Update(XIPSupportResistanceResult &result)
   {
      ResetResult(result);

      int available_bars = Bars(m_symbol, m_timeframe);

      if(available_bars < m_lookback_bars + 2)
      {
         result.message = "Historico insuficiente";
         return false;
      }

      int end_bar = m_lookback_bars;

      if(end_bar > available_bars - 1)
         end_bar = available_bars - 1;

      double support = 1.0e100;
      double resistance = 0.0;

      for(int bar = 1; bar <= end_bar; bar++)
      {
         double high = iHigh(m_symbol, m_timeframe, bar);
         double low = iLow(m_symbol, m_timeframe, bar);

         if(high > resistance)
            resistance = high;

         if(low > 0.0 && low < support)
            support = low;
      }

      if(support >= 1.0e99 || resistance <= 0.0)
      {
         result.message = "Niveis indisponiveis";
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

      double price = iClose(m_symbol, m_timeframe, 1);

      if(price <= 0.0)
         price = SymbolInfoDouble(m_symbol, SYMBOL_BID);

      if(price <= 0.0)
      {
         result.message = "Preco indisponivel";
         return false;
      }

      result.support                       = support;
      result.resistance                    = resistance;
      result.distance_to_support_points    = MathAbs(price - support) / point;
      result.distance_to_resistance_points = MathAbs(resistance - price) / point;
      result.near_support                  = result.distance_to_support_points <= m_near_level_points;
      result.near_resistance               = result.distance_to_resistance_points <= m_near_level_points;

      if(result.near_support && result.near_resistance)
         result.message = "Preco comprimido";
      else if(result.near_support)
         result.message = "Perto do suporte";
      else if(result.near_resistance)
         result.message = "Perto da resistencia";
      else
         result.message = "Niveis mapeados";

      result.ready = true;
      return true;
   }
};

#endif
