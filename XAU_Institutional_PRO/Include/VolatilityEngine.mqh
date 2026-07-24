#ifndef XIP_VOLATILITY_ENGINE_MQH
#define XIP_VOLATILITY_ENGINE_MQH

#include "Types.mqh"
#include "Utils.mqh"

class CXIPVolatilityEngine
{
private:
   string          m_symbol;
   ENUM_TIMEFRAMES m_timeframe;
   int             m_atr_period;
   double          m_min_atr_points;
   double          m_max_atr_points;
   double          m_stop_multiplier;
   double          m_risk_reward;
   bool            m_use_closed_bar;
   bool            m_use_dynamic_filter;
   int             m_atr_average_period;
   double          m_min_atr_ratio;
   double          m_max_atr_ratio;
   int             m_atr_handle;

   bool ReadValue(const int shift, double &value)
   {
      if(m_atr_handle == INVALID_HANDLE)
         return false;

      double buffer[];
      ArraySetAsSeries(buffer, true);

      if(CopyBuffer(m_atr_handle, 0, shift, 1, buffer) != 1)
         return false;

      value = buffer[0];
      return value != EMPTY_VALUE;
   }

   bool ReadAverageAtr(const int shift, double &average)
   {
      average = 0.0;

      if(m_atr_handle == INVALID_HANDLE || m_atr_average_period <= 1)
         return false;

      double buffer[];
      ArraySetAsSeries(buffer, true);

      int copied = CopyBuffer(m_atr_handle, 0, shift, m_atr_average_period, buffer);

      if(copied <= 0)
         return false;

      double total = 0.0;
      int count = 0;

      for(int index = 0; index < copied; index++)
      {
         if(buffer[index] != EMPTY_VALUE && buffer[index] > 0.0)
         {
            total += buffer[index];
            count++;
         }
      }

      if(count <= 0)
         return false;

      average = total / (double)count;
      return true;
   }

   void ResetResult(XIPVolatilityResult &result)
   {
      result.ready       = false;
      result.state       = XIP_VOLATILITY_LOW;
      result.atr         = 0.0;
      result.atr_points  = 0.0;
      result.atr_average_points = 0.0;
      result.atr_ratio   = 0.0;
      result.stop_points = 0.0;
      result.take_points = 0.0;
      result.score       = 0;
      result.message     = "Aguardando dados";
   }

public:
   CXIPVolatilityEngine()
   {
      m_symbol          = "";
      m_timeframe       = PERIOD_M15;
      m_atr_period      = 14;
      m_min_atr_points  = 80.0;
      m_max_atr_points  = 5000.0;
      m_stop_multiplier = 1.5;
      m_risk_reward     = 2.0;
      m_use_closed_bar  = true;
      m_use_dynamic_filter = true;
      m_atr_average_period = 50;
      m_min_atr_ratio = 0.65;
      m_max_atr_ratio = 2.20;
      m_atr_handle      = INVALID_HANDLE;
   }

   bool Init(const string symbol,
             const ENUM_TIMEFRAMES timeframe,
             const int atr_period,
             const double min_atr_points,
             const double max_atr_points,
             const double stop_multiplier,
             const double risk_reward,
             const bool use_closed_bar,
             const bool use_dynamic_filter,
             const int atr_average_period,
             const double min_atr_ratio,
             const double max_atr_ratio)
   {
      m_symbol          = symbol;
      m_timeframe       = timeframe;
      m_atr_period      = atr_period;
      m_min_atr_points  = min_atr_points;
      m_max_atr_points  = max_atr_points;
      m_stop_multiplier = stop_multiplier;
      m_risk_reward     = risk_reward;
      m_use_closed_bar  = use_closed_bar;
      m_use_dynamic_filter = use_dynamic_filter;
      m_atr_average_period = atr_average_period;
      m_min_atr_ratio = min_atr_ratio;
      m_max_atr_ratio = max_atr_ratio;

      if(m_atr_period <= 1 ||
         m_min_atr_points < 0.0 ||
         m_max_atr_points <= m_min_atr_points ||
         m_stop_multiplier <= 0.0 ||
         m_risk_reward <= 0.0 ||
         m_atr_average_period <= 1 ||
         m_min_atr_ratio <= 0.0 ||
         m_max_atr_ratio <= m_min_atr_ratio)
      {
         Print("VolatilityEngine | Parametros invalidos.");
         return false;
      }

      m_atr_handle = iATR(m_symbol, m_timeframe, m_atr_period);

      if(m_atr_handle == INVALID_HANDLE)
      {
         Print("VolatilityEngine | Falha ao criar handle de ATR.");
         return false;
      }

      Print("VolatilityEngine | Inicializado em " + XIP_TimeframeToString(m_timeframe));
      return true;
   }

   void Deinit()
   {
      if(m_atr_handle != INVALID_HANDLE)
      {
         IndicatorRelease(m_atr_handle);
         m_atr_handle = INVALID_HANDLE;
      }
   }

   bool Update(XIPVolatilityResult &result)
   {
      ResetResult(result);

      int required_bars = m_atr_period + 10;

      if(m_use_dynamic_filter)
         required_bars += m_atr_average_period;

      int available_bars = Bars(m_symbol, m_timeframe);

      if(available_bars < required_bars)
      {
         result.message = "Historico insuficiente";
         return false;
      }

      int shift = m_use_closed_bar ? 1 : 0;

      if(!ReadValue(shift, result.atr))
      {
         result.message = "ATR indisponivel";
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

      result.atr_points = result.atr / point;

      double average_atr = 0.0;
      bool has_dynamic_atr = m_use_dynamic_filter && ReadAverageAtr(shift, average_atr);

      if(has_dynamic_atr && average_atr > 0.0)
      {
         result.atr_average_points = average_atr / point;
         result.atr_ratio = result.atr / average_atr;
      }

      if(has_dynamic_atr && result.atr_ratio < m_min_atr_ratio)
      {
         result.state   = XIP_VOLATILITY_LOW;
         result.score   = 5;
         result.message = "ATR abaixo da media";
      }
      else if(has_dynamic_atr && result.atr_ratio > m_max_atr_ratio)
      {
         result.state   = XIP_VOLATILITY_HIGH;
         result.score   = 5;
         result.message = "ATR acima da media";
      }
      else if(!has_dynamic_atr && result.atr_points < m_min_atr_points)
      {
         result.state   = XIP_VOLATILITY_LOW;
         result.score   = 5;
         result.message = "Volatilidade baixa";
      }
      else if(!has_dynamic_atr && result.atr_points > m_max_atr_points)
      {
         result.state   = XIP_VOLATILITY_HIGH;
         result.score   = 5;
         result.message = "Volatilidade alta";
      }
      else
      {
         result.state   = XIP_VOLATILITY_ADEQUATE;
         result.score   = 15;
         result.message = "Volatilidade adequada";
      }

      double minimum_stop = (double)SymbolInfoInteger(m_symbol, SYMBOL_TRADE_STOPS_LEVEL);
      result.stop_points = result.atr_points * m_stop_multiplier;

      if(result.stop_points < minimum_stop)
         result.stop_points = minimum_stop;

      result.take_points = result.stop_points * m_risk_reward;
      result.ready       = true;

      return true;
   }
};

#endif
