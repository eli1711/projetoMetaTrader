#ifndef XIP_SCORE_ENGINE_MQH
#define XIP_SCORE_ENGINE_MQH

#include "Config.mqh"
#include "Types.mqh"
#include "Utils.mqh"

class CXIPScoreEngine
{
private:
   int WeightedScore(const int raw_score, const int max_score, const int weight)
   {
      if(raw_score <= 0 || max_score <= 0 || weight <= 0)
         return 0;

      int value = (raw_score * weight) / max_score;

      if(value > weight)
         value = weight;

      return value;
   }

   int ClampScore(const int value)
   {
      if(value < 0)
         return 0;

      if(value > 100)
         return 100;

      return value;
   }

   void ResetResult(XIPScoreResult &result)
   {
      result.ready       = false;
      result.direction   = XIP_DIRECTION_NONE;
      result.buy_score   = 0;
      result.sell_score  = 0;
      result.final_score = 0;
      result.conflict    = false;
      result.message     = "Aguardando motores";
   }

public:
   bool Init()
   {
      Print("ScoreEngine | Inicializado.");
      return true;
   }

   void Deinit()
   {
   }

   bool Update(const XIPTrendResult &trend,
               const XIPMomentumResult &momentum,
               const XIPStructureResult &structure,
               const XIPVolatilityResult &volatility,
               const XIPLiquidityResult &liquidity,
               const XIPOrderBlockResult &order_block,
               const XIPFVGResult &fvg,
               const XIPMarketRegimeResult &regime,
               const XIPNewsResult &news,
               XIPScoreResult &result)
   {
      ResetResult(result);

      if(!trend.ready ||
         !momentum.ready ||
         !structure.ready ||
         !volatility.ready ||
         !liquidity.ready ||
         !order_block.ready ||
         !fvg.ready ||
         !regime.ready ||
         !news.ready)
      {
         result.message = "Aguardando motores";
         return false;
      }

      if(news.blocked)
      {
         result.ready = true;
         result.message = "Bloqueado por noticia";
         return true;
      }

      if(!regime.allow_signals)
      {
         result.ready = true;
         result.message = "Bloqueado por regime";
         return true;
      }

      int buy_score = 0;
      int sell_score = 0;

      buy_score += WeightedScore(trend.buy_score, 30, InpXIPTrendWeight);
      sell_score += WeightedScore(trend.sell_score, 30, InpXIPTrendWeight);

      buy_score += WeightedScore(structure.buy_score, 30, InpXIPStructureWeight);
      sell_score += WeightedScore(structure.sell_score, 30, InpXIPStructureWeight);

      buy_score += WeightedScore(momentum.buy_score, 25, InpXIPMomentumWeight);
      sell_score += WeightedScore(momentum.sell_score, 25, InpXIPMomentumWeight);

      buy_score += WeightedScore(liquidity.buy_score, 20, InpXIPLiquidityWeight);
      sell_score += WeightedScore(liquidity.sell_score, 20, InpXIPLiquidityWeight);

      buy_score += WeightedScore(order_block.buy_score, 10, InpXIPOrderBlockWeight);
      sell_score += WeightedScore(order_block.sell_score, 10, InpXIPOrderBlockWeight);

      buy_score += WeightedScore(fvg.buy_score, 10, InpXIPFVGWeight);
      sell_score += WeightedScore(fvg.sell_score, 10, InpXIPFVGWeight);

      if(buy_score > sell_score)
         buy_score += WeightedScore(volatility.score, 15, InpXIPVolatilityWeight);
      else if(sell_score > buy_score)
         sell_score += WeightedScore(volatility.score, 15, InpXIPVolatilityWeight);
      else if(volatility.state == XIP_VOLATILITY_ADEQUATE)
      {
         buy_score += InpXIPVolatilityWeight / 2;
         sell_score += InpXIPVolatilityWeight / 2;
      }

      result.buy_score = ClampScore(buy_score);
      result.sell_score = ClampScore(sell_score);

      int score_diff = result.buy_score - result.sell_score;

      if(score_diff < 0)
         score_diff = -score_diff;

      result.conflict = result.buy_score > 0 &&
                        result.sell_score > 0 &&
                        score_diff <= 8;

      if(result.buy_score > result.sell_score)
      {
         result.direction = result.conflict ? XIP_DIRECTION_NONE : XIP_DIRECTION_BUY;
      }
      else if(result.sell_score > result.buy_score)
      {
         result.direction = result.conflict ? XIP_DIRECTION_NONE : XIP_DIRECTION_SELL;
      }

      if(result.buy_score > result.sell_score)
         result.final_score = result.buy_score;
      else
         result.final_score = result.sell_score;

      if(result.conflict)
      {
         result.message = "Motores em conflito";
      }
      else if(result.direction == XIP_DIRECTION_BUY)
      {
         result.message = "Score comprador";
      }
      else if(result.direction == XIP_DIRECTION_SELL)
      {
         result.message = "Score vendedor";
      }
      else
      {
         result.message = "Sem vantagem estatistica";
      }

      result.ready = true;
      return true;
   }
};

#endif
