#ifndef XIP_DASHBOARD_MQH
#define XIP_DASHBOARD_MQH

#include "Config.mqh"
#include "Types.mqh"
#include "Utils.mqh"

class CXIPDashboard
{
private:
   string           m_prefix;
   ENUM_BASE_CORNER m_corner;
   int              m_x;
   int              m_y;
   int              m_line_height;
   int              m_width;
   int              m_height;
   color            m_title_color;
   color            m_text_color;
   color            m_muted_color;
   color            m_back_color;
   color            m_border_color;
   color            m_accent_color;

   color m_card_color;
   color m_header_color;
   color m_bar_track_color;

   void SetRect(const string key,
                const int x,
                const int y,
                const int width,
                const int height,
                const color back_color,
                const color border_color,
                const int z_order)
   {
      string object_name = m_prefix + key;

      if(ObjectFind(0, object_name) < 0)
      {
         if(!ObjectCreate(0, object_name, OBJ_RECTANGLE_LABEL, 0, 0, 0))
            return;

         ObjectSetInteger(0, object_name, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, object_name, OBJPROP_HIDDEN, true);
      }

      ObjectSetInteger(0, object_name, OBJPROP_CORNER, m_corner);
      ObjectSetInteger(0, object_name, OBJPROP_XDISTANCE, m_x + x);
      ObjectSetInteger(0, object_name, OBJPROP_YDISTANCE, m_y + y);
      ObjectSetInteger(0, object_name, OBJPROP_XSIZE, width);
      ObjectSetInteger(0, object_name, OBJPROP_YSIZE, height);
      ObjectSetInteger(0, object_name, OBJPROP_BGCOLOR, back_color);
      ObjectSetInteger(0, object_name, OBJPROP_COLOR, border_color);
      ObjectSetInteger(0, object_name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, object_name, OBJPROP_STYLE, STYLE_SOLID);
      ObjectSetInteger(0, object_name, OBJPROP_WIDTH, 1);
      ObjectSetInteger(0, object_name, OBJPROP_BACK, false);
      ObjectSetInteger(0, object_name, OBJPROP_ZORDER, z_order);
   }

   void SetLabel(const string key,
                 const int x,
                 const int y,
                 const string text,
                 const color text_color,
                 const int font_size,
                 const string font_name = "Segoe UI")
   {
      string object_name = m_prefix + key;

      if(ObjectFind(0, object_name) < 0)
      {
         if(!ObjectCreate(0, object_name, OBJ_LABEL, 0, 0, 0))
            return;

         ObjectSetInteger(0, object_name, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, object_name, OBJPROP_HIDDEN, true);
      }

      ObjectSetInteger(0, object_name, OBJPROP_CORNER, m_corner);
      ObjectSetInteger(0, object_name, OBJPROP_XDISTANCE, m_x + x);
      ObjectSetInteger(0, object_name, OBJPROP_YDISTANCE, m_y + y);
      ObjectSetInteger(0, object_name, OBJPROP_COLOR, text_color);
      ObjectSetInteger(0, object_name, OBJPROP_FONTSIZE, font_size);
      ObjectSetInteger(0, object_name, OBJPROP_ZORDER, 20);
      ObjectSetString(0, object_name, OBJPROP_FONT, font_name);
      ObjectSetString(0, object_name, OBJPROP_TEXT, text);
   }

   void SetBar(const string key,
               const int x,
               const int y,
               const int width,
               const int height,
               const int value,
               const int max_value,
               const color fill_color)
   {
      int safe_value = value;

      if(safe_value < 0)
         safe_value = 0;

      if(safe_value > max_value)
         safe_value = max_value;

      int fill_width = 0;

      if(max_value > 0)
         fill_width = (width * safe_value) / max_value;

      SetRect(key + "_track", x, y, width, height, m_bar_track_color, m_bar_track_color, 4);

      if(fill_width < 2)
         fill_width = 2;

      SetRect(key + "_fill", x, y, fill_width, height, fill_color, fill_color, 5);
   }

   void SetBadge(const string key,
                 const int x,
                 const int y,
                 const int width,
                 const string text,
                 const color badge_color)
   {
      SetRect(key + "_back", x, y, width, 20, badge_color, badge_color, 8);
      SetLabel(key + "_text", x + 8, y + 3, text, clrWhite, 8);
   }

   int StrongSideScore(const int buy_score, const int sell_score)
   {
      return buy_score > sell_score ? buy_score : sell_score;
   }

   color StrongSideColor(const int buy_score, const int sell_score)
   {
      if(buy_score > sell_score)
         return InpXIPBuyColor;

      if(sell_score > buy_score)
         return InpXIPSellColor;

      return m_muted_color;
   }

   string CompactState(const string label, const string value)
   {
      return label + " " + value;
   }

   string OperationalText(const XIPRiskResult &risk)
   {
      if(!risk.ready)
         return "CARREG.";

      if(risk.signal_allowed)
         return "PRONTO";

      if(!risk.spread_ok)
         return "SPREAD";

      if(!risk.session_ok)
         return "SESSION";

      return "AGUARDE";
   }

   string SignalDisplayText(const XIPSignalState signal)
   {
      switch(signal)
      {
         case XIP_SIGNAL_BUY:           return "BUY";
         case XIP_SIGNAL_SELL:          return "SELL";
         case XIP_SIGNAL_POSSIBLE_BUY:  return "POSS BUY";
         case XIP_SIGNAL_POSSIBLE_SELL: return "POSS SELL";
         default:                       return "WAIT";
      }
   }

   color OperationalColor(const XIPRiskResult &risk)
   {
      if(!risk.ready)
         return m_muted_color;

      if(risk.signal_allowed)
         return C'46,160,67';

      if(!risk.spread_ok || !risk.session_ok)
         return C'217,119,6';

      return C'71,85,105';
   }

   color SignalBadgeColor(const XIPDecisionResult &decision)
   {
      if(decision.signal == XIP_SIGNAL_BUY || decision.signal == XIP_SIGNAL_POSSIBLE_BUY)
         return C'46,160,67';

      if(decision.signal == XIP_SIGNAL_SELL || decision.signal == XIP_SIGNAL_POSSIBLE_SELL)
         return C'185,28,28';

      return C'71,85,105';
   }

   color BlockStatusColor(const bool blocked)
   {
      return blocked ? C'185,28,28' : C'46,160,67';
   }

   string ModuleSummary(const string state, const int buy_score, const int sell_score, const int max_score)
   {
      return state + " | B " + IntegerToString(buy_score) + "/" + IntegerToString(max_score) +
             "  S " + IntegerToString(sell_score) + "/" + IntegerToString(max_score);
   }

   void DrawModuleCard(const string key,
                       const int x,
                       const int y,
                       const int width,
                       const string title,
                       const string state,
                       const string detail,
                       const int buy_score,
                       const int sell_score,
                       const int max_score,
                       const color state_color)
   {
      SetRect(key + "_card", x, y, width, 54, m_card_color, C'31,42,56', 2);
      SetLabel(key + "_title", x + 10, y + 7, title, m_muted_color, 7);
      SetLabel(key + "_state", x + 10, y + 20, ModuleSummary(state, buy_score, sell_score, max_score), state_color, 7);
      SetBar(key + "_bar", x + 10, y + 36, width - 20, 6, StrongSideScore(buy_score, sell_score), max_score, StrongSideColor(buy_score, sell_score));
      SetLabel(key + "_detail", x + 10, y + 42, detail, m_muted_color, 7);
   }

public:
   CXIPDashboard()
   {
      m_prefix          = "XIP_";
      m_corner          = CORNER_LEFT_UPPER;
      m_x               = 12;
      m_y               = 18;
      m_line_height     = 18;
      m_width           = 520;
      m_height          = 372;
      m_title_color     = clrGold;
      m_text_color      = clrWhite;
      m_muted_color     = clrSilver;
      m_back_color      = C'8,12,18';
      m_border_color    = clrDimGray;
      m_accent_color    = clrDodgerBlue;
      m_card_color      = C'14,21,31';
      m_header_color    = C'15,23,34';
      m_bar_track_color = C'34,45,58';
   }

   void Init(const string prefix,
             const ENUM_BASE_CORNER corner,
             const int x,
             const int y,
             const int line_height,
             const int width,
             const int height,
             const color title_color,
             const color text_color,
             const color muted_color,
             const color back_color,
             const color border_color,
             const color accent_color)
   {
      m_prefix       = prefix;
      m_corner       = corner;
      m_x            = x;
      m_y            = y;
      m_line_height  = line_height;
      m_width        = width;
      m_height       = height;
      m_title_color  = title_color;
      m_text_color   = text_color;
      m_muted_color  = muted_color;
      m_back_color   = back_color;
      m_border_color = border_color;
      m_accent_color = accent_color;
   }

   void Update(const XIPMarketSnapshot &snapshot,
               const XIPTrendResult &trend,
               const XIPMomentumResult &momentum,
               const XIPStructureResult &structure,
               const XIPSupportResistanceResult &sr,
               const XIPVolatilityResult &volatility,
               const XIPLiquidityResult &liquidity,
               const XIPOrderBlockResult &order_block,
               const XIPFVGResult &fvg,
               const XIPMarketRegimeResult &regime,
               const XIPNewsResult &news,
               const XIPAdaptiveResult &adaptive,
               const XIPScoreResult &score,
               const XIPConfidenceResult &confidence,
               const XIPDecisionResult &decision,
               const XIPRiskResult &risk,
               const XIPPerformanceResult &performance,
               const string status)
   {
      SetRect("panel", 0, 0, m_width, m_height, m_back_color, m_border_color, 0);
      SetRect("header", 0, 0, m_width, 42, m_header_color, m_header_color, 1);
      SetRect("accent", 0, 0, 4, m_height, m_accent_color, m_accent_color, 3);

      SetLabel("title", 14, 8, "XAU Institutional PRO v2.00", m_title_color, 10, "Segoe UI Semibold");
      SetLabel("symbol", 14, 25, snapshot.symbol + "  " + XIP_TimeframeToString(snapshot.timeframe) + "  Bid " + XIP_FormatPrice(snapshot.bid) + "  Ask " + XIP_FormatPrice(snapshot.ask), m_muted_color, 7);
      SetBadge("op_badge", m_width - 96, 10, 78, OperationalText(risk), OperationalColor(risk));

      SetRect("signal_card", 14, 54, 238, 78, m_card_color, C'31,42,56', 2);
      SetLabel("signal_title", 26, 65, "SINAL", m_muted_color, 7);
      SetLabel("signal_value", 26, 83, SignalDisplayText(decision.signal), XIP_SignalColor(decision.signal), 14, "Segoe UI Semibold");
      SetBadge("signal_badge", 172, 66, 64, IntegerToString(decision.score) + "/100", SignalBadgeColor(decision));
      SetLabel("signal_message", 26, 110, decision.message + " | " + confidence.grade, m_text_color, 7);

      SetRect("score_card", 266, 54, 240, 78, m_card_color, C'31,42,56', 2);
      SetLabel("score_title", 278, 65, "DIRECAO", m_muted_color, 7);
      SetLabel("score_side", 278, 83, XIP_DirectionToString(score.direction), XIP_DirectionColor(score.direction), 14, "Segoe UI Semibold");
      SetLabel("score_values", 386, 87, "B " + IntegerToString(score.buy_score) + "  S " + IntegerToString(score.sell_score), m_text_color, 7);
      SetBar("score_bar", 278, 113, 210, 7, score.final_score, 100, XIP_DirectionColor(score.direction));
      SetLabel("quality", 386, 103, "Qual " + confidence.grade + " " + IntegerToString(confidence.confidence) + "%", m_muted_color, 7);

      DrawModuleCard("trend", 14, 144, 238, "TENDENCIA", XIP_TrendToString(trend.state),
                     CompactState("H1", XIP_TrendToString(trend.fast_tf.state)) + " | " + CompactState("H4", XIP_TrendToString(trend.slow_tf.state)),
                     trend.buy_score, trend.sell_score, 30, XIP_TrendColor(trend.state));

      DrawModuleCard("momentum", 266, 144, 240, "MOMENTUM", XIP_MomentumToString(momentum.state),
                     "RSI " + DoubleToString(momentum.rsi, 1) + " | ADX " + DoubleToString(momentum.adx, 1),
                     momentum.buy_score, momentum.sell_score, 25, XIP_MomentumColor(momentum.state));

      DrawModuleCard("structure", 14, 206, 238, "ESTRUTURA", XIP_StructureToString(structure.state),
                     structure.message,
                     structure.buy_score, structure.sell_score, 30, XIP_StructureColor(structure.state));

      DrawModuleCard("volatility", 266, 206, 240, "VOLATILIDADE", XIP_VolatilityToString(volatility.state),
                     "ATR " + XIP_FormatPoints(volatility.atr_points) + " | R " + DoubleToString(volatility.atr_ratio, 2),
                     volatility.score, 0, 15, XIP_VolatilityColor(volatility.state));

      SetRect("smc_card", 14, 268, 238, 54, m_card_color, C'31,42,56', 2);
      SetLabel("smc_title", 26, 275, "SMART MONEY", m_muted_color, 7);
      SetLabel("smc_state", 26, 289,
               "LQ B" + IntegerToString(liquidity.buy_score) + " S" + IntegerToString(liquidity.sell_score) +
               " | OB B" + IntegerToString(order_block.buy_score) + " S" + IntegerToString(order_block.sell_score) +
               " | FVG B" + IntegerToString(fvg.buy_score) + " S" + IntegerToString(fvg.sell_score),
               StrongSideColor(liquidity.buy_score + order_block.buy_score + fvg.buy_score,
                               liquidity.sell_score + order_block.sell_score + fvg.sell_score),
               7);
      SetLabel("smc_detail", 26, 306, liquidity.message + " | " + order_block.message + " | " + fvg.message, m_muted_color, 7);

      SetRect("context_card", 266, 268, 240, 54, m_card_color, C'31,42,56', 2);
      SetLabel("context_title", 278, 275, "CONTEXTO", m_muted_color, 7);
      SetLabel("context_state", 278, 289,
               "REG " + XIP_RegimeToString(regime.state) + " | ADAPT " + adaptive.mode,
               regime.allow_signals ? m_text_color : C'217,119,6',
               7);
      SetLabel("context_detail", 278, 306,
               "SR " + sr.message + " | NEWS " + (news.blocked ? "BLOQ" : "OK"),
               BlockStatusColor(news.blocked),
               7);

      SetRect("trade_card", 14, 330, 492, 32, C'11,18,27', C'31,42,56', 2);
      SetLabel("trade_left", 26, 337, "Entrada " + XIP_FormatOptionalPrice(decision.entry) + "   SL " + XIP_FormatOptionalPrice(decision.stop_loss) + "   TP " + XIP_FormatOptionalPrice(decision.take_profit), m_text_color, 7);
      SetLabel("trade_right", 308, 337, "Risco $" + XIP_FormatMoney(risk.risk_money) + "   Lote " + XIP_FormatLot(risk.suggested_lot), m_text_color, 7);
      SetLabel("footer", 26, 351,
               "WR " + DoubleToString(performance.win_rate, 1) + "% | PF " + DoubleToString(performance.profit_factor, 2) +
               " | DD " + DoubleToString(performance.max_drawdown_r, 1) + "R | " +
               "Spread " + XIP_FormatPoints(snapshot.spread_points) + " | " + risk.message + " | " + status,
               m_muted_color,
               7);

      ChartRedraw(0);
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
};

#endif
