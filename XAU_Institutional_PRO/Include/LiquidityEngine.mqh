#ifndef XIP_LIQUIDITY_ENGINE_MQH
#define XIP_LIQUIDITY_ENGINE_MQH

#include "Types.mqh"
#include "Utils.mqh"

class CXIPLiquidityEngine
{
private:
   string          m_symbol;
   ENUM_TIMEFRAMES m_timeframe;
   int             m_lookback_bars;
   double          m_equal_tolerance_points;
   bool            m_use_closed_bar;

   void ResetResult(XIPLiquidityResult &result)
   {
      result.ready         = false;
      result.bullish_sweep = false;
      result.bearish_sweep = false;
      result.equal_highs   = false;
      result.equal_lows    = false;
      result.reference_high = 0.0;
      result.reference_low = 0.0;
      result.buy_score     = 0;
      result.sell_score    = 0;
      result.message       = "Aguardando dados";
   }

public:
   CXIPLiquidityEngine()
   {
      m_symbol                 = "";
      m_timeframe              = PERIOD_M15;
      m_lookback_bars          = 120;
      m_equal_tolerance_points = 120.0;
      m_use_closed_bar         = true;
   }

   bool Init(const string symbol,
             const ENUM_TIMEFRAMES timeframe,
             const int lookback_bars,
             const double equal_tolerance_points,
             const bool use_closed_bar)
   {
      m_symbol                 = symbol;
      m_timeframe              = timeframe;
      m_lookback_bars          = lookback_bars;
      m_equal_tolerance_points = equal_tolerance_points;
      m_use_closed_bar         = use_closed_bar;

      if(m_lookback_bars < 20 || m_equal_tolerance_points < 0.0)
      {
         Print("LiquidityEngine | Parametros invalidos.");
         return false;
      }

      Print("LiquidityEngine | Inicializado em " + XIP_TimeframeToString(m_timeframe));
      return true;
   }

   void Deinit()
   {
   }

   bool Update(XIPLiquidityResult &result)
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

      if(end_bar > available_bars - 1)
         end_bar = available_bars - 1;

      double reference_high = 0.0;
      double reference_low = 1.0e100;

      for(int bar = start_bar; bar <= end_bar; bar++)
      {
         double high = iHigh(m_symbol, m_timeframe, bar);
         double low = iLow(m_symbol, m_timeframe, bar);

         if(high > reference_high)
            reference_high = high;

         if(low > 0.0 && low < reference_low)
            reference_low = low;
      }

      if(reference_high <= 0.0 || reference_low >= 1.0e99)
      {
         result.message = "Referencias indisponiveis";
         return false;
      }

      int equal_high_count = 0;
      int equal_low_count = 0;
      double tolerance_price = m_equal_tolerance_points * point;

      for(int bar = start_bar; bar <= end_bar; bar++)
      {
         if(MathAbs(iHigh(m_symbol, m_timeframe, bar) - reference_high) <= tolerance_price)
            equal_high_count++;

         if(MathAbs(iLow(m_symbol, m_timeframe, bar) - reference_low) <= tolerance_price)
            equal_low_count++;
      }

      double probe_high = iHigh(m_symbol, m_timeframe, shift);
      double probe_low = iLow(m_symbol, m_timeframe, shift);
      double probe_close = iClose(m_symbol, m_timeframe, shift);

      result.reference_high = reference_high;
      result.reference_low  = reference_low;
      result.equal_highs    = equal_high_count >= 2;
      result.equal_lows     = equal_low_count >= 2;
      result.bullish_sweep  = probe_low < reference_low && probe_close > reference_low;
      result.bearish_sweep  = probe_high > reference_high && probe_close < reference_high;

      if(result.bullish_sweep)
         result.buy_score += 14;

      if(result.bearish_sweep)
         result.sell_score += 14;

      if(result.equal_lows)
         result.buy_score += 6;

      if(result.equal_highs)
         result.sell_score += 6;

      if(result.buy_score > 20)
         result.buy_score = 20;

      if(result.sell_score > 20)
         result.sell_score = 20;

      if(result.bullish_sweep)
         result.message = "Sweep comprador";
      else if(result.bearish_sweep)
         result.message = "Sweep vendedor";
      else if(result.equal_highs || result.equal_lows)
         result.message = "Liquidez mapeada";
      else
         result.message = "Sem sweep";

      result.ready = true;
      return true;
   }
};

#endif
