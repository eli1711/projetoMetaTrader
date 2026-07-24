#ifndef XIP_ADAPTIVE_ENGINE_MQH
#define XIP_ADAPTIVE_ENGINE_MQH

#include "Types.mqh"
#include "Utils.mqh"

class CXIPAdaptiveEngine
{
private:
   void ResetResult(XIPAdaptiveResult &result)
   {
      result.ready     = false;
      result.mode      = "WAIT";
      result.atr_ratio = 0.0;
      result.message   = "Aguardando dados";
   }

public:
   bool Init()
   {
      Print("AdaptiveEngine | Inicializado.");
      return true;
   }

   void Deinit()
   {
   }

   bool Update(const XIPVolatilityResult &volatility,
               const XIPMarketRegimeResult &regime,
               XIPAdaptiveResult &result)
   {
      ResetResult(result);

      if(!volatility.ready || !regime.ready)
      {
         result.message = "Aguardando motores";
         return false;
      }

      result.atr_ratio = volatility.atr_ratio;

      if(regime.state == XIP_REGIME_RANGING || volatility.state == XIP_VOLATILITY_LOW)
      {
         result.mode = "SELETIVO";
         result.message = "Filtro conservador";
      }
      else if(regime.state == XIP_REGIME_VOLATILE)
      {
         result.mode = "CAUTELOSO";
         result.message = "Volatilidade elevada";
      }
      else
      {
         result.mode = "NORMAL";
         result.message = "Parametros normais";
      }

      result.ready = true;
      return true;
   }
};

#endif
