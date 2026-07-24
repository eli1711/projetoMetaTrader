#ifndef XIP_DECISION_ENGINE_MQH
#define XIP_DECISION_ENGINE_MQH

#include "Types.mqh"
#include "Utils.mqh"

class CXIPDecisionEngine
{
private:
   int m_strong_signal_score;
   int m_possible_signal_score;

   void ResetResult(XIPDecisionResult &result)
   {
      result.ready           = false;
      result.signal          = XIP_SIGNAL_WAIT;
      result.direction       = XIP_DIRECTION_NONE;
      result.score           = 0;
      result.entry           = 0.0;
      result.stop_loss       = 0.0;
      result.take_profit     = 0.0;
      result.risk_points     = 0.0;
      result.reward_points   = 0.0;
      result.signal_bar_time = 0;
      result.message         = "Aguardando score";
   }

public:
   CXIPDecisionEngine()
   {
      m_strong_signal_score   = 75;
      m_possible_signal_score = 50;
   }

   bool Init(const int strong_signal_score, const int possible_signal_score)
   {
      m_strong_signal_score   = strong_signal_score;
      m_possible_signal_score = possible_signal_score;

      if(m_possible_signal_score < 1 || m_strong_signal_score <= m_possible_signal_score || m_strong_signal_score > 100)
      {
         Print("DecisionEngine | Parametros invalidos.");
         return false;
      }

      Print("DecisionEngine | Inicializado.");
      return true;
   }

   void Deinit()
   {
   }

   bool Update(const XIPMarketSnapshot &snapshot,
               const XIPScoreResult &score,
               const XIPVolatilityResult &volatility,
               XIPDecisionResult &result)
   {
      ResetResult(result);

      if(!score.ready || !volatility.ready)
      {
         result.message = "Aguardando score";
         return false;
      }

      result.ready           = true;
      result.direction       = score.direction;
      result.score           = score.final_score;
      result.risk_points     = volatility.stop_points;
      result.reward_points   = volatility.take_points;
      result.signal_bar_time = snapshot.last_bar_time;

      if(score.direction == XIP_DIRECTION_BUY)
      {
         if(score.final_score >= m_strong_signal_score)
            result.signal = XIP_SIGNAL_BUY;
         else if(score.final_score >= m_possible_signal_score)
            result.signal = XIP_SIGNAL_POSSIBLE_BUY;
      }
      else if(score.direction == XIP_DIRECTION_SELL)
      {
         if(score.final_score >= m_strong_signal_score)
            result.signal = XIP_SIGNAL_SELL;
         else if(score.final_score >= m_possible_signal_score)
            result.signal = XIP_SIGNAL_POSSIBLE_SELL;
      }

      if(result.signal == XIP_SIGNAL_WAIT)
      {
         result.message = score.message;
         return true;
      }

      double point = SymbolInfoDouble(snapshot.symbol, SYMBOL_POINT);

      if(point <= 0.0)
         point = _Point;

      if(point <= 0.0)
      {
         result.message = "Point indisponivel";
         result.signal  = XIP_SIGNAL_WAIT;
         return false;
      }

      double stop_distance = result.risk_points * point;
      double take_distance = result.reward_points * point;

      if(result.direction == XIP_DIRECTION_BUY)
      {
         result.entry       = snapshot.ask > 0.0 ? snapshot.ask : snapshot.bid;
         result.stop_loss   = XIP_NormalizePrice(result.entry - stop_distance);
         result.take_profit = XIP_NormalizePrice(result.entry + take_distance);
      }
      else if(result.direction == XIP_DIRECTION_SELL)
      {
         result.entry       = snapshot.bid > 0.0 ? snapshot.bid : snapshot.ask;
         result.stop_loss   = XIP_NormalizePrice(result.entry + stop_distance);
         result.take_profit = XIP_NormalizePrice(result.entry - take_distance);
      }

      result.entry   = XIP_NormalizePrice(result.entry);
      result.message = XIP_SignalToString(result.signal) + " | Score " + IntegerToString(result.score);

      return true;
   }
};

#endif
