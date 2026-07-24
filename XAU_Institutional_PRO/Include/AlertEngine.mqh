#ifndef XIP_ALERT_ENGINE_MQH
#define XIP_ALERT_ENGINE_MQH

#include "Config.mqh"
#include "Types.mqh"
#include "Utils.mqh"

class CXIPAlertEngine
{
private:
   string m_last_alert_key;

   bool IsStrongSignal(const XIPSignalState signal)
   {
      return signal == XIP_SIGNAL_BUY || signal == XIP_SIGNAL_SELL;
   }

public:
   CXIPAlertEngine()
   {
      m_last_alert_key = "";
   }

   bool Init()
   {
      Print("AlertEngine | Inicializado.");
      return true;
   }

   void Deinit()
   {
   }

   void Process(const XIPMarketSnapshot &snapshot, const XIPDecisionResult &decision)
   {
      if(!InpXIPEnableAlerts || !decision.ready || decision.signal == XIP_SIGNAL_WAIT)
         return;

      if(InpXIPAlertStrongOnly && !IsStrongSignal(decision.signal))
         return;

      string key = snapshot.symbol + "|" +
                   XIP_TimeframeToString(snapshot.timeframe) + "|" +
                   XIP_SignalToString(decision.signal) + "|" +
                   TimeToString(decision.signal_bar_time, TIME_DATE | TIME_MINUTES);

      if(InpXIPAlertOncePerBar && key == m_last_alert_key)
         return;

      m_last_alert_key = key;

      string message = InpXIPIndicatorName + " | " +
                       snapshot.symbol + " " +
                       XIP_TimeframeToString(snapshot.timeframe) + " | " +
                       XIP_SignalToString(decision.signal) +
                       " | Score: " + IntegerToString(decision.score) +
                       " | Entrada: " + XIP_FormatOptionalPrice(decision.entry) +
                       " | SL: " + XIP_FormatOptionalPrice(decision.stop_loss) +
                       " | TP: " + XIP_FormatOptionalPrice(decision.take_profit);

      Print(message);

      if(InpXIPAlertPopup)
         Alert(message);

      if(InpXIPAlertSound)
         PlaySound(InpXIPAlertSoundFile);

      if(InpXIPAlertPush)
         SendNotification(message);

      if(InpXIPAlertEmail)
         SendMail(InpXIPIndicatorName, message);
   }
};

#endif
