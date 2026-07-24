#ifndef XIP_MOMENTUM_ENGINE_MQH
#define XIP_MOMENTUM_ENGINE_MQH

#include "Types.mqh"
#include "Utils.mqh"

class CXIPMomentumEngine
{
private:
   string          m_symbol;
   ENUM_TIMEFRAMES m_timeframe;
   int             m_rsi_period;
   double          m_rsi_bull_level;
   double          m_rsi_bear_level;
   int             m_macd_fast_period;
   int             m_macd_slow_period;
   int             m_macd_signal_period;
   int             m_adx_period;
   double          m_adx_trend_level;
   bool            m_use_closed_bar;

   int m_rsi_handle;
   int m_macd_handle;
   int m_adx_handle;

   bool ReadValue(const int handle, const int buffer_index, const int shift, double &value)
   {
      if(handle == INVALID_HANDLE)
         return false;

      double buffer[];
      ArraySetAsSeries(buffer, true);

      if(CopyBuffer(handle, buffer_index, shift, 1, buffer) != 1)
         return false;

      value = buffer[0];
      return value != EMPTY_VALUE;
   }

   void ResetResult(XIPMomentumResult &result)
   {
      result.ready       = false;
      result.state       = XIP_MOMENTUM_NEUTRAL;
      result.rsi         = 0.0;
      result.macd_main   = 0.0;
      result.macd_signal = 0.0;
      result.adx         = 0.0;
      result.plus_di     = 0.0;
      result.minus_di    = 0.0;
      result.buy_score   = 0;
      result.sell_score  = 0;
      result.message     = "Aguardando dados";
   }

   int MaxPeriod()
   {
      int max_period = m_macd_slow_period;

      if(m_rsi_period > max_period)
         max_period = m_rsi_period;

      if(m_adx_period > max_period)
         max_period = m_adx_period;

      return max_period;
   }

   void ReleaseHandle(int &handle)
   {
      if(handle != INVALID_HANDLE)
      {
         IndicatorRelease(handle);
         handle = INVALID_HANDLE;
      }
   }

public:
   CXIPMomentumEngine()
   {
      m_symbol             = "";
      m_timeframe          = PERIOD_M15;
      m_rsi_period         = 14;
      m_rsi_bull_level     = 55.0;
      m_rsi_bear_level     = 45.0;
      m_macd_fast_period   = 12;
      m_macd_slow_period   = 26;
      m_macd_signal_period = 9;
      m_adx_period         = 14;
      m_adx_trend_level    = 20.0;
      m_use_closed_bar     = true;
      m_rsi_handle         = INVALID_HANDLE;
      m_macd_handle        = INVALID_HANDLE;
      m_adx_handle         = INVALID_HANDLE;
   }

   bool Init(const string symbol,
             const ENUM_TIMEFRAMES timeframe,
             const int rsi_period,
             const double rsi_bull_level,
             const double rsi_bear_level,
             const int macd_fast_period,
             const int macd_slow_period,
             const int macd_signal_period,
             const int adx_period,
             const double adx_trend_level,
             const bool use_closed_bar)
   {
      m_symbol             = symbol;
      m_timeframe          = timeframe;
      m_rsi_period         = rsi_period;
      m_rsi_bull_level     = rsi_bull_level;
      m_rsi_bear_level     = rsi_bear_level;
      m_macd_fast_period   = macd_fast_period;
      m_macd_slow_period   = macd_slow_period;
      m_macd_signal_period = macd_signal_period;
      m_adx_period         = adx_period;
      m_adx_trend_level    = adx_trend_level;
      m_use_closed_bar     = use_closed_bar;

      if(m_rsi_period <= 1 || m_macd_fast_period <= 1 || m_macd_slow_period <= m_macd_fast_period || m_macd_signal_period <= 1 || m_adx_period <= 1)
      {
         Print("MomentumEngine | Parametros invalidos.");
         return false;
      }

      m_rsi_handle  = iRSI(m_symbol, m_timeframe, m_rsi_period, PRICE_CLOSE);
      m_macd_handle = iMACD(m_symbol, m_timeframe, m_macd_fast_period, m_macd_slow_period, m_macd_signal_period, PRICE_CLOSE);
      m_adx_handle  = iADX(m_symbol, m_timeframe, m_adx_period);

      if(m_rsi_handle == INVALID_HANDLE || m_macd_handle == INVALID_HANDLE || m_adx_handle == INVALID_HANDLE)
      {
         Print("MomentumEngine | Falha ao criar handles.");
         Deinit();
         return false;
      }

      Print("MomentumEngine | Inicializado em " + XIP_TimeframeToString(m_timeframe));
      return true;
   }

   void Deinit()
   {
      ReleaseHandle(m_rsi_handle);
      ReleaseHandle(m_macd_handle);
      ReleaseHandle(m_adx_handle);
   }

   bool Update(XIPMomentumResult &result)
   {
      ResetResult(result);

      int required_bars = MaxPeriod() + m_macd_signal_period + 10;
      int available_bars = Bars(m_symbol, m_timeframe);

      if(available_bars < required_bars)
      {
         result.message = "Historico insuficiente";
         return false;
      }

      int shift = m_use_closed_bar ? 1 : 0;

      if(!ReadValue(m_rsi_handle, 0, shift, result.rsi) ||
         !ReadValue(m_macd_handle, 0, shift, result.macd_main) ||
         !ReadValue(m_macd_handle, 1, shift, result.macd_signal) ||
         !ReadValue(m_adx_handle, 0, shift, result.adx) ||
         !ReadValue(m_adx_handle, 1, shift, result.plus_di) ||
         !ReadValue(m_adx_handle, 2, shift, result.minus_di))
      {
         result.message = "Indicadores indisponiveis";
         return false;
      }

      if(result.rsi >= m_rsi_bull_level)
         result.buy_score += 8;
      else if(result.rsi <= m_rsi_bear_level)
         result.sell_score += 8;

      if(result.macd_main > result.macd_signal)
         result.buy_score += 6;
      else if(result.macd_main < result.macd_signal)
         result.sell_score += 6;

      if(result.macd_main > 0.0)
         result.buy_score += 3;
      else if(result.macd_main < 0.0)
         result.sell_score += 3;

      if(result.adx >= m_adx_trend_level)
      {
         if(result.plus_di > result.minus_di)
            result.buy_score += 8;
         else if(result.minus_di > result.plus_di)
            result.sell_score += 8;
      }

      if(result.buy_score > result.sell_score)
      {
         result.state   = XIP_MOMENTUM_BULLISH;
         result.message = "Momentum comprador";
      }
      else if(result.sell_score > result.buy_score)
      {
         result.state   = XIP_MOMENTUM_BEARISH;
         result.message = "Momentum vendedor";
      }
      else
      {
         result.state   = XIP_MOMENTUM_NEUTRAL;
         result.message = "Momentum neutro";
      }

      result.ready = true;
      return true;
   }
};

#endif
