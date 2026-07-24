#ifndef XIP_MARKET_REGIME_ENGINE_MQH
#define XIP_MARKET_REGIME_ENGINE_MQH

#include "Types.mqh"
#include "Utils.mqh"

class CXIPMarketRegimeEngine
{
private:
   bool   m_block_range_signals;
   double m_range_adx_level;
   double m_high_volatility_atr_ratio;

   void ResetResult(XIPMarketRegimeResult &result)
   {
      result.ready         = false;
      result.state         = XIP_REGIME_UNKNOWN;
      result.allow_signals = true;
      result.message       = "Aguardando dados";
   }

public:
   CXIPMarketRegimeEngine()
   {
      m_block_range_signals = false;
      m_range_adx_level = 18.0;
      m_high_volatility_atr_ratio = 2.20;
   }

   bool Init(const bool block_range_signals,
             const double range_adx_level,
             const double high_volatility_atr_ratio)
   {
      m_block_range_signals = block_range_signals;
      m_range_adx_level = range_adx_level;
      m_high_volatility_atr_ratio = high_volatility_atr_ratio;

      if(m_range_adx_level < 1.0 || m_high_volatility_atr_ratio <= 0.0)
      {
         Print("MarketRegimeEngine | Parametros invalidos.");
         return false;
      }

      Print("MarketRegimeEngine | Inicializado.");
      return true;
   }

   void Deinit()
   {
   }

   bool Update(const XIPMomentumResult &momentum,
               const XIPVolatilityResult &volatility,
               const XIPTrendResult &trend,
               XIPMarketRegimeResult &result)
   {
      ResetResult(result);

      if(!momentum.ready || !volatility.ready || !trend.ready)
      {
         result.message = "Aguardando motores";
         return false;
      }

      bool high_volatility = volatility.state == XIP_VOLATILITY_HIGH;

      if(volatility.atr_ratio > 0.0 && volatility.atr_ratio >= m_high_volatility_atr_ratio)
         high_volatility = true;

      if(high_volatility)
      {
         result.state = XIP_REGIME_VOLATILE;
         result.message = "Mercado volatil";
      }
      else if(momentum.adx < m_range_adx_level || (trend.state == XIP_TREND_NEUTRAL && momentum.state == XIP_MOMENTUM_NEUTRAL))
      {
         result.state = XIP_REGIME_RANGING;
         result.message = "Mercado lateral";
      }
      else
      {
         result.state = XIP_REGIME_TRENDING;
         result.message = "Mercado direcional";
      }

      result.allow_signals = !(m_block_range_signals && result.state == XIP_REGIME_RANGING);

      if(!result.allow_signals)
         result.message = "Range bloqueado";

      result.ready = true;
      return true;
   }
};

#endif
