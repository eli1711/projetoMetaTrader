#ifndef XIP_TREND_ENGINE_MQH
#define XIP_TREND_ENGINE_MQH

#include "Types.mqh"
#include "Utils.mqh"

class CXIPTrendEngine
{
private:
   string          m_symbol;
   ENUM_TIMEFRAMES m_fast_timeframe;
   ENUM_TIMEFRAMES m_slow_timeframe;
   int             m_ema_fast_period;
   int             m_ema_mid_period;
   int             m_ema_slow_period;
   bool            m_use_closed_bar;

   int m_fast_ema_fast_handle;
   int m_fast_ema_mid_handle;
   int m_fast_ema_slow_handle;
   int m_slow_ema_fast_handle;
   int m_slow_ema_mid_handle;
   int m_slow_ema_slow_handle;

   void ResetTimeframeData(XIPTrendTimeframeData &data, const ENUM_TIMEFRAMES timeframe)
   {
      data.timeframe = timeframe;
      data.ready     = false;
      data.state     = XIP_TREND_NEUTRAL;
      data.price     = 0.0;
      data.ema_fast  = 0.0;
      data.ema_mid   = 0.0;
      data.ema_slow  = 0.0;
      data.message   = "Aguardando dados";
   }

   bool ReadValue(const int handle, const int shift, double &value)
   {
      double buffer[];
      ArraySetAsSeries(buffer, true);

      if(CopyBuffer(handle, 0, shift, 1, buffer) != 1)
         return false;

      value = buffer[0];
      return value != EMPTY_VALUE;
   }

   bool BuildTimeframeData(const ENUM_TIMEFRAMES timeframe,
                           const int ema_fast_handle,
                           const int ema_mid_handle,
                           const int ema_slow_handle,
                           XIPTrendTimeframeData &data)
   {
      ResetTimeframeData(data, timeframe);

      int required_bars = m_ema_slow_period + 5;
      int available_bars = Bars(m_symbol, timeframe);

      if(available_bars < required_bars)
      {
         data.message = "Historico insuficiente";
         return false;
      }

      int shift = m_use_closed_bar ? 1 : 0;

      data.price = iClose(m_symbol, timeframe, shift);

      if(data.price <= 0.0)
      {
         data.message = "Preco indisponivel";
         return false;
      }

      if(!ReadValue(ema_fast_handle, shift, data.ema_fast) ||
         !ReadValue(ema_mid_handle, shift, data.ema_mid) ||
         !ReadValue(ema_slow_handle, shift, data.ema_slow))
      {
         data.message = "EMAs indisponiveis";
         return false;
      }

      bool bullish = data.price > data.ema_slow &&
                     data.ema_fast > data.ema_mid &&
                     data.ema_mid > data.ema_slow;

      bool bearish = data.price < data.ema_slow &&
                     data.ema_fast < data.ema_mid &&
                     data.ema_mid < data.ema_slow;

      if(bullish)
         data.state = XIP_TREND_BULLISH;
      else if(bearish)
         data.state = XIP_TREND_BEARISH;
      else
         data.state = XIP_TREND_NEUTRAL;

      data.ready   = true;
      data.message = XIP_TrendToString(data.state);

      return true;
   }

   bool CreateHandles()
   {
      m_fast_ema_fast_handle = iMA(m_symbol, m_fast_timeframe, m_ema_fast_period, 0, MODE_EMA, PRICE_CLOSE);
      m_fast_ema_mid_handle  = iMA(m_symbol, m_fast_timeframe, m_ema_mid_period, 0, MODE_EMA, PRICE_CLOSE);
      m_fast_ema_slow_handle = iMA(m_symbol, m_fast_timeframe, m_ema_slow_period, 0, MODE_EMA, PRICE_CLOSE);

      m_slow_ema_fast_handle = iMA(m_symbol, m_slow_timeframe, m_ema_fast_period, 0, MODE_EMA, PRICE_CLOSE);
      m_slow_ema_mid_handle  = iMA(m_symbol, m_slow_timeframe, m_ema_mid_period, 0, MODE_EMA, PRICE_CLOSE);
      m_slow_ema_slow_handle = iMA(m_symbol, m_slow_timeframe, m_ema_slow_period, 0, MODE_EMA, PRICE_CLOSE);

      return m_fast_ema_fast_handle != INVALID_HANDLE &&
             m_fast_ema_mid_handle  != INVALID_HANDLE &&
             m_fast_ema_slow_handle != INVALID_HANDLE &&
             m_slow_ema_fast_handle != INVALID_HANDLE &&
             m_slow_ema_mid_handle  != INVALID_HANDLE &&
             m_slow_ema_slow_handle != INVALID_HANDLE;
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
   CXIPTrendEngine()
   {
      m_symbol          = "";
      m_fast_timeframe  = PERIOD_H1;
      m_slow_timeframe  = PERIOD_H4;
      m_ema_fast_period = 20;
      m_ema_mid_period  = 50;
      m_ema_slow_period = 200;
      m_use_closed_bar  = true;

      m_fast_ema_fast_handle = INVALID_HANDLE;
      m_fast_ema_mid_handle  = INVALID_HANDLE;
      m_fast_ema_slow_handle = INVALID_HANDLE;
      m_slow_ema_fast_handle = INVALID_HANDLE;
      m_slow_ema_mid_handle  = INVALID_HANDLE;
      m_slow_ema_slow_handle = INVALID_HANDLE;
   }

   bool Init(const string symbol,
             const ENUM_TIMEFRAMES fast_timeframe,
             const ENUM_TIMEFRAMES slow_timeframe,
             const int ema_fast_period,
             const int ema_mid_period,
             const int ema_slow_period,
             const bool use_closed_bar)
   {
      m_symbol          = symbol;
      m_fast_timeframe  = fast_timeframe;
      m_slow_timeframe  = slow_timeframe;
      m_ema_fast_period = ema_fast_period;
      m_ema_mid_period  = ema_mid_period;
      m_ema_slow_period = ema_slow_period;
      m_use_closed_bar  = use_closed_bar;

      if(m_ema_fast_period <= 1 || m_ema_mid_period <= m_ema_fast_period || m_ema_slow_period <= m_ema_mid_period)
      {
         Print("TrendEngine | Periodos invalidos. Use EMA rapida < EMA media < EMA lenta.");
         return false;
      }

      if(!CreateHandles())
      {
         Print("TrendEngine | Falha ao criar handles de EMA.");
         Deinit();
         return false;
      }

      Print("TrendEngine | Inicializado com EMA " +
            IntegerToString(m_ema_fast_period) + "/" +
            IntegerToString(m_ema_mid_period) + "/" +
            IntegerToString(m_ema_slow_period) + " em " +
            XIP_TimeframeToString(m_fast_timeframe) + " e " +
            XIP_TimeframeToString(m_slow_timeframe));

      return true;
   }

   void Deinit()
   {
      ReleaseHandle(m_fast_ema_fast_handle);
      ReleaseHandle(m_fast_ema_mid_handle);
      ReleaseHandle(m_fast_ema_slow_handle);
      ReleaseHandle(m_slow_ema_fast_handle);
      ReleaseHandle(m_slow_ema_mid_handle);
      ReleaseHandle(m_slow_ema_slow_handle);
   }

   bool Update(XIPTrendResult &result)
   {
      result.ready      = false;
      result.state      = XIP_TREND_NEUTRAL;
      result.buy_score  = 0;
      result.sell_score = 0;
      result.message    = "Aguardando dados";

      bool fast_ready = BuildTimeframeData(m_fast_timeframe,
                                           m_fast_ema_fast_handle,
                                           m_fast_ema_mid_handle,
                                           m_fast_ema_slow_handle,
                                           result.fast_tf);

      bool slow_ready = BuildTimeframeData(m_slow_timeframe,
                                           m_slow_ema_fast_handle,
                                           m_slow_ema_mid_handle,
                                           m_slow_ema_slow_handle,
                                           result.slow_tf);

      if(!fast_ready || !slow_ready)
      {
         result.message = "Trend incompleto";
         return false;
      }

      result.ready = true;

      if(result.fast_tf.state == XIP_TREND_BULLISH && result.slow_tf.state == XIP_TREND_BULLISH)
      {
         result.state     = XIP_TREND_BULLISH;
         result.buy_score = 30;
         result.message   = "Alta confirmada";
      }
      else if(result.fast_tf.state == XIP_TREND_BEARISH && result.slow_tf.state == XIP_TREND_BEARISH)
      {
         result.state      = XIP_TREND_BEARISH;
         result.sell_score = 30;
         result.message    = "Baixa confirmada";
      }
      else if(result.fast_tf.state == XIP_TREND_BULLISH || result.slow_tf.state == XIP_TREND_BULLISH)
      {
         result.state     = XIP_TREND_NEUTRAL;
         result.buy_score = 10;
         result.message   = "Alta parcial";
      }
      else if(result.fast_tf.state == XIP_TREND_BEARISH || result.slow_tf.state == XIP_TREND_BEARISH)
      {
         result.state      = XIP_TREND_NEUTRAL;
         result.sell_score = 10;
         result.message    = "Baixa parcial";
      }
      else
      {
         result.message = "Sem tendencia clara";
      }

      return true;
   }
};

#endif
