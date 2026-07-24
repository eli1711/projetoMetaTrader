#ifndef XIP_STRUCTURE_ENGINE_MQH
#define XIP_STRUCTURE_ENGINE_MQH

#include "Types.mqh"
#include "Utils.mqh"

class CXIPStructureEngine
{
private:
   string          m_symbol;
   ENUM_TIMEFRAMES m_timeframe;
   int             m_swing_depth;
   int             m_lookback_bars;
   bool            m_use_closed_bar;

   void ResetResult(XIPStructureResult &result)
   {
      result.ready               = false;
      result.state               = XIP_STRUCTURE_NEUTRAL;
      result.last_swing_high     = 0.0;
      result.previous_swing_high = 0.0;
      result.last_swing_low      = 0.0;
      result.previous_swing_low  = 0.0;
      result.bullish_bos         = false;
      result.bearish_bos         = false;
      result.buy_score           = 0;
      result.sell_score          = 0;
      result.message             = "Aguardando dados";
   }

   bool IsSwingHigh(const int bar)
   {
      double value = iHigh(m_symbol, m_timeframe, bar);

      if(value <= 0.0)
         return false;

      for(int offset = 1; offset <= m_swing_depth; offset++)
      {
         if(value <= iHigh(m_symbol, m_timeframe, bar - offset))
            return false;

         if(value <= iHigh(m_symbol, m_timeframe, bar + offset))
            return false;
      }

      return true;
   }

   bool IsSwingLow(const int bar)
   {
      double value = iLow(m_symbol, m_timeframe, bar);

      if(value <= 0.0)
         return false;

      for(int offset = 1; offset <= m_swing_depth; offset++)
      {
         if(value >= iLow(m_symbol, m_timeframe, bar - offset))
            return false;

         if(value >= iLow(m_symbol, m_timeframe, bar + offset))
            return false;
      }

      return true;
   }

   bool FindTwoSwingHighs(double &last_value, double &previous_value)
   {
      int found = 0;
      int shift = m_use_closed_bar ? 1 : 0;
      int start_bar = shift + m_swing_depth;
      int available_bars = Bars(m_symbol, m_timeframe);
      int history_end_bar = available_bars - m_swing_depth - 1;
      int end_bar = m_lookback_bars < history_end_bar ? m_lookback_bars : history_end_bar;

      for(int bar = start_bar; bar <= end_bar; bar++)
      {
         if(IsSwingHigh(bar))
         {
            if(found == 0)
               last_value = iHigh(m_symbol, m_timeframe, bar);
            else if(found == 1)
            {
               previous_value = iHigh(m_symbol, m_timeframe, bar);
               return true;
            }

            found++;
         }
      }

      return false;
   }

   bool FindTwoSwingLows(double &last_value, double &previous_value)
   {
      int found = 0;
      int shift = m_use_closed_bar ? 1 : 0;
      int start_bar = shift + m_swing_depth;
      int available_bars = Bars(m_symbol, m_timeframe);
      int history_end_bar = available_bars - m_swing_depth - 1;
      int end_bar = m_lookback_bars < history_end_bar ? m_lookback_bars : history_end_bar;

      for(int bar = start_bar; bar <= end_bar; bar++)
      {
         if(IsSwingLow(bar))
         {
            if(found == 0)
               last_value = iLow(m_symbol, m_timeframe, bar);
            else if(found == 1)
            {
               previous_value = iLow(m_symbol, m_timeframe, bar);
               return true;
            }

            found++;
         }
      }

      return false;
   }

public:
   CXIPStructureEngine()
   {
      m_symbol         = "";
      m_timeframe      = PERIOD_M15;
      m_swing_depth    = 3;
      m_lookback_bars  = 160;
      m_use_closed_bar = true;
   }

   bool Init(const string symbol,
             const ENUM_TIMEFRAMES timeframe,
             const int swing_depth,
             const int lookback_bars,
             const bool use_closed_bar)
   {
      m_symbol         = symbol;
      m_timeframe      = timeframe;
      m_swing_depth    = swing_depth;
      m_lookback_bars  = lookback_bars;
      m_use_closed_bar = use_closed_bar;

      if(m_swing_depth < 1 || m_lookback_bars < (m_swing_depth * 4 + 10))
      {
         Print("StructureEngine | Parametros invalidos.");
         return false;
      }

      Print("StructureEngine | Inicializado em " + XIP_TimeframeToString(m_timeframe));
      return true;
   }

   void Deinit()
   {
   }

   bool Update(XIPStructureResult &result)
   {
      ResetResult(result);

      int available_bars = Bars(m_symbol, m_timeframe);

      if(available_bars < m_lookback_bars)
      {
         result.message = "Historico insuficiente";
         return false;
      }

      bool has_highs = FindTwoSwingHighs(result.last_swing_high, result.previous_swing_high);
      bool has_lows  = FindTwoSwingLows(result.last_swing_low, result.previous_swing_low);

      if(!has_highs || !has_lows)
      {
         result.message = "Swings insuficientes";
         return false;
      }

      int shift = m_use_closed_bar ? 1 : 0;
      double close_price = iClose(m_symbol, m_timeframe, shift);

      result.bullish_bos = close_price > result.last_swing_high;
      result.bearish_bos = close_price < result.last_swing_low;

      bool bullish_structure = result.last_swing_high > result.previous_swing_high &&
                               result.last_swing_low  > result.previous_swing_low;

      bool bearish_structure = result.last_swing_high < result.previous_swing_high &&
                               result.last_swing_low  < result.previous_swing_low;

      if(bullish_structure)
         result.buy_score += 20;

      if(bearish_structure)
         result.sell_score += 20;

      if(result.bullish_bos)
         result.buy_score += 10;

      if(result.bearish_bos)
         result.sell_score += 10;

      if(result.buy_score > result.sell_score)
      {
         result.state   = XIP_STRUCTURE_BULLISH;
         result.message = result.bullish_bos ? "Estrutura compradora com BOS" : "Estrutura compradora";
      }
      else if(result.sell_score > result.buy_score)
      {
         result.state   = XIP_STRUCTURE_BEARISH;
         result.message = result.bearish_bos ? "Estrutura vendedora com BOS" : "Estrutura vendedora";
      }
      else
      {
         result.state   = XIP_STRUCTURE_NEUTRAL;
         result.message = "Estrutura neutra";
      }

      result.ready = true;
      return true;
   }
};

#endif
