#ifndef XIP_PERFORMANCE_ENGINE_MQH
#define XIP_PERFORMANCE_ENGINE_MQH

#include "Types.mqh"
#include "Utils.mqh"

class CXIPPerformanceEngine
{
private:
   int          m_total_signals;
   int          m_wins;
   int          m_losses;
   bool         m_has_open_signal;
   XIPDirection m_open_direction;
   double       m_open_entry;
   double       m_open_stop;
   double       m_open_take;
   double       m_open_reward_r;
   datetime     m_open_bar_time;
   datetime     m_last_signal_bar_time;
   double       m_gross_win_r;
   double       m_gross_loss_r;
   double       m_equity_r;
   double       m_peak_equity_r;
   double       m_max_drawdown_r;

   bool IsTradeSignal(const XIPSignalState signal)
   {
      return signal == XIP_SIGNAL_BUY ||
             signal == XIP_SIGNAL_SELL ||
             signal == XIP_SIGNAL_POSSIBLE_BUY ||
             signal == XIP_SIGNAL_POSSIBLE_SELL;
   }

   void FillResult(XIPPerformanceResult &result)
   {
      result.ready          = true;
      result.total_signals  = m_total_signals;
      result.wins           = m_wins;
      result.losses         = m_losses;
      result.open_signals   = m_has_open_signal ? 1 : 0;
      result.win_rate       = m_total_signals > 0 ? ((double)m_wins / (double)m_total_signals) * 100.0 : 0.0;
      result.profit_factor  = m_gross_loss_r > 0.0 ? m_gross_win_r / m_gross_loss_r : (m_gross_win_r > 0.0 ? 999.0 : 0.0);
      result.max_drawdown_r = m_max_drawdown_r;
      result.expectancy_r   = m_total_signals > 0 ? (m_gross_win_r - m_gross_loss_r) / (double)m_total_signals : 0.0;

      if(m_has_open_signal)
         result.message = "Sinal aberto";
      else if(m_total_signals > 0)
         result.message = "Metricas ativas";
      else
         result.message = "Sem historico interno";
   }

   void CloseWin()
   {
      m_wins++;
      m_gross_win_r += m_open_reward_r;
      m_equity_r += m_open_reward_r;
      m_has_open_signal = false;
   }

   void CloseLoss()
   {
      m_losses++;
      m_gross_loss_r += 1.0;
      m_equity_r -= 1.0;
      m_has_open_signal = false;
   }

   void UpdateDrawdown()
   {
      if(m_equity_r > m_peak_equity_r)
         m_peak_equity_r = m_equity_r;

      double drawdown = m_peak_equity_r - m_equity_r;

      if(drawdown > m_max_drawdown_r)
         m_max_drawdown_r = drawdown;
   }

public:
   CXIPPerformanceEngine()
   {
      m_total_signals = 0;
      m_wins = 0;
      m_losses = 0;
      m_has_open_signal = false;
      m_open_direction = XIP_DIRECTION_NONE;
      m_open_entry = 0.0;
      m_open_stop = 0.0;
      m_open_take = 0.0;
      m_open_reward_r = 0.0;
      m_open_bar_time = 0;
      m_last_signal_bar_time = 0;
      m_gross_win_r = 0.0;
      m_gross_loss_r = 0.0;
      m_equity_r = 0.0;
      m_peak_equity_r = 0.0;
      m_max_drawdown_r = 0.0;
   }

   bool Init()
   {
      Print("PerformanceEngine | Inicializado.");
      return true;
   }

   void Deinit()
   {
   }

   bool Update(const XIPMarketSnapshot &snapshot,
               const XIPDecisionResult &decision,
               const XIPRiskResult &risk,
               XIPPerformanceResult &result)
   {
      if(m_has_open_signal)
      {
         double bid = snapshot.bid;
         double ask = snapshot.ask;

         if(m_open_direction == XIP_DIRECTION_BUY)
         {
            if(bid >= m_open_take)
               CloseWin();
            else if(bid <= m_open_stop)
               CloseLoss();
         }
         else if(m_open_direction == XIP_DIRECTION_SELL)
         {
            if(ask <= m_open_take)
               CloseWin();
            else if(ask >= m_open_stop)
               CloseLoss();
         }

         UpdateDrawdown();
      }

      if(risk.signal_allowed &&
         decision.ready &&
         IsTradeSignal(decision.signal) &&
         decision.signal_bar_time != m_last_signal_bar_time &&
         !m_has_open_signal)
      {
         m_total_signals++;
         m_has_open_signal = true;
         m_open_direction = decision.direction;
         m_open_entry = decision.entry;
         m_open_stop = decision.stop_loss;
         m_open_take = decision.take_profit;
         m_open_bar_time = decision.signal_bar_time;
         m_last_signal_bar_time = decision.signal_bar_time;

         if(decision.risk_points > 0.0)
            m_open_reward_r = decision.reward_points / decision.risk_points;
         else
            m_open_reward_r = 2.0;
      }

      FillResult(result);
      return true;
   }
};

#endif
