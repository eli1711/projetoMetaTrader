#ifndef XIP_CONFIDENCE_ENGINE_MQH
#define XIP_CONFIDENCE_ENGINE_MQH

#include "Types.mqh"
#include "Utils.mqh"

class CXIPConfidenceEngine
{
private:
   void ResetResult(XIPConfidenceResult &result)
   {
      result.ready      = false;
      result.confidence = 0;
      result.grade      = "D";
      result.message    = "Aguardando score";
   }

   string GradeFromConfidence(const int confidence)
   {
      if(confidence >= 90)
         return "A+";

      if(confidence >= 80)
         return "A";

      if(confidence >= 65)
         return "B";

      if(confidence >= 50)
         return "C";

      return "D";
   }

public:
   bool Init()
   {
      Print("ConfidenceEngine | Inicializado.");
      return true;
   }

   void Deinit()
   {
   }

   bool Update(const XIPScoreResult &score,
               const XIPTrendResult &trend,
               const XIPMomentumResult &momentum,
               const XIPStructureResult &structure,
               const XIPLiquidityResult &liquidity,
               const XIPOrderBlockResult &order_block,
               const XIPFVGResult &fvg,
               XIPConfidenceResult &result)
   {
      ResetResult(result);

      if(!score.ready)
      {
         result.message = "Aguardando score";
         return false;
      }

      if(score.direction == XIP_DIRECTION_NONE)
      {
         result.ready = true;
         result.message = score.message;
         return true;
      }

      int confluences = 0;

      if(score.direction == XIP_DIRECTION_BUY)
      {
         if(trend.state == XIP_TREND_BULLISH)
            confluences++;

         if(momentum.state == XIP_MOMENTUM_BULLISH)
            confluences++;

         if(structure.state == XIP_STRUCTURE_BULLISH)
            confluences++;

         if(liquidity.buy_score > liquidity.sell_score && liquidity.buy_score > 0)
            confluences++;

         if(order_block.buy_score > order_block.sell_score && order_block.buy_score > 0)
            confluences++;

         if(fvg.buy_score > fvg.sell_score && fvg.buy_score > 0)
            confluences++;
      }
      else if(score.direction == XIP_DIRECTION_SELL)
      {
         if(trend.state == XIP_TREND_BEARISH)
            confluences++;

         if(momentum.state == XIP_MOMENTUM_BEARISH)
            confluences++;

         if(structure.state == XIP_STRUCTURE_BEARISH)
            confluences++;

         if(liquidity.sell_score > liquidity.buy_score && liquidity.sell_score > 0)
            confluences++;

         if(order_block.sell_score > order_block.buy_score && order_block.sell_score > 0)
            confluences++;

         if(fvg.sell_score > fvg.buy_score && fvg.sell_score > 0)
            confluences++;
      }

      result.confidence = score.final_score;

      if(confluences >= 5)
         result.confidence += 5;
      else if(confluences <= 2)
         result.confidence -= 8;

      if(score.conflict)
         result.confidence -= 15;

      if(result.confidence < 0)
         result.confidence = 0;

      if(result.confidence > 100)
         result.confidence = 100;

      result.grade = GradeFromConfidence(result.confidence);
      result.message = "Confluencias " + IntegerToString(confluences) + "/6";
      result.ready = true;

      return true;
   }
};

#endif
