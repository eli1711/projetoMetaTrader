#ifndef XIP_VISUAL_ENGINE_MQH
#define XIP_VISUAL_ENGINE_MQH

#include "Config.mqh"
#include "Types.mqh"
#include "Utils.mqh"

class CXIPVisualEngine
{
private:
   string m_prefix;
   string m_last_signal_key;

   bool IsSignal(const XIPSignalState signal)
   {
      return signal == XIP_SIGNAL_BUY ||
             signal == XIP_SIGNAL_SELL ||
             signal == XIP_SIGNAL_POSSIBLE_BUY ||
             signal == XIP_SIGNAL_POSSIBLE_SELL;
   }

   bool IsBuySignal(const XIPSignalState signal)
   {
      return signal == XIP_SIGNAL_BUY || signal == XIP_SIGNAL_POSSIBLE_BUY;
   }

   void SetHLine(const string name, const double price, const color line_color, const ENUM_LINE_STYLE style, const int width)
   {
      if(price <= 0.0)
         return;

      if(ObjectFind(0, name) < 0)
      {
         if(!ObjectCreate(0, name, OBJ_HLINE, 0, 0, price))
            return;

         ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      }

      ObjectSetDouble(0, name, OBJPROP_PRICE, price);
      ObjectSetInteger(0, name, OBJPROP_COLOR, line_color);
      ObjectSetInteger(0, name, OBJPROP_STYLE, style);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, width);
   }

   void SetArrow(const string name, const datetime time, const double price, const bool buy, const color arrow_color)
   {
      if(price <= 0.0 || time <= 0)
         return;

      if(ObjectFind(0, name) < 0)
      {
         if(!ObjectCreate(0, name, OBJ_ARROW, 0, time, price))
            return;

         ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      }

      ObjectMove(0, name, 0, time, price);
      ObjectSetInteger(0, name, OBJPROP_ARROWCODE, buy ? 233 : 234);
      ObjectSetInteger(0, name, OBJPROP_COLOR, arrow_color);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, 2);
   }

   void SetText(const string name, const datetime time, const double price, const string text, const color text_color)
   {
      if(price <= 0.0 || time <= 0)
         return;

      if(ObjectFind(0, name) < 0)
      {
         if(!ObjectCreate(0, name, OBJ_TEXT, 0, time, price))
            return;

         ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      }

      ObjectMove(0, name, 0, time, price);
      ObjectSetInteger(0, name, OBJPROP_COLOR, text_color);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 8);
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
      ObjectSetString(0, name, OBJPROP_TEXT, text);
   }

public:
   CXIPVisualEngine()
   {
      m_prefix = "XIP_VIS_";
      m_last_signal_key = "";
   }

   bool Init(const string prefix)
   {
      m_prefix = prefix;
      Print("VisualEngine | Inicializado.");
      return true;
   }

   void Clear()
   {
      int total = ObjectsTotal(0, -1, -1);

      for(int index = total - 1; index >= 0; index--)
      {
         string object_name = ObjectName(0, index, -1, -1);

         if(StringFind(object_name, m_prefix) == 0)
            ObjectDelete(0, object_name);
      }

      ChartRedraw(0);
   }

   void Deinit()
   {
      Clear();
   }

   void Update(const XIPMarketSnapshot &snapshot,
               const XIPDecisionResult &decision,
               const XIPRiskResult &risk)
   {
      if(!risk.signal_allowed || !IsSignal(decision.signal))
         return;

      string key = snapshot.symbol + "_" +
                   XIP_TimeframeToString(snapshot.timeframe) + "_" +
                   XIP_SignalToString(decision.signal) + "_" +
                   TimeToString(decision.signal_bar_time, TIME_DATE | TIME_MINUTES);

      if(key == m_last_signal_key)
         return;

      m_last_signal_key = key;

      if(InpXIPShowOnlyLatestSignal)
         Clear();

      bool buy = IsBuySignal(decision.signal);
      color signal_color = buy ? InpXIPBuyColor : InpXIPSellColor;
      string suffix = TimeToString(decision.signal_bar_time, TIME_DATE | TIME_MINUTES);
      StringReplace(suffix, ".", "");
      StringReplace(suffix, ":", "");
      StringReplace(suffix, " ", "_");

      if(InpXIPShowSignalArrows)
      {
         SetArrow(m_prefix + "arrow_" + suffix,
                  decision.signal_bar_time,
                  decision.entry,
                  buy,
                  signal_color);

         SetText(m_prefix + "text_" + suffix,
                 decision.signal_bar_time,
                 decision.entry,
                 XIP_SignalToString(decision.signal) + " " + IntegerToString(decision.score),
                 signal_color);
      }

      if(InpXIPShowTradeLevels)
      {
         SetHLine(m_prefix + "entry", decision.entry, InpXIPEntryColor, STYLE_SOLID, 1);
         SetHLine(m_prefix + "stop", decision.stop_loss, InpXIPStopColor, STYLE_DASH, 1);
         SetHLine(m_prefix + "take", decision.take_profit, InpXIPTakeColor, STYLE_DASH, 1);
      }

      ChartRedraw(0);
   }
};

#endif
