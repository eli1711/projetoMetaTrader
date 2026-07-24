#ifndef XIP_UTILS_MQH
#define XIP_UTILS_MQH

#include "Types.mqh"

string XIP_TimeframeToString(const ENUM_TIMEFRAMES timeframe)
{
   switch(timeframe)
   {
      case PERIOD_CURRENT: return "CURRENT";
      case PERIOD_M1:      return "M1";
      case PERIOD_M5:      return "M5";
      case PERIOD_M15:     return "M15";
      case PERIOD_M30:     return "M30";
      case PERIOD_H1:      return "H1";
      case PERIOD_H4:      return "H4";
      case PERIOD_D1:      return "D1";
      case PERIOD_W1:      return "W1";
      case PERIOD_MN1:     return "MN1";
      default:             return EnumToString(timeframe);
   }
}

string XIP_SignalToString(const XIPSignalState signal)
{
   switch(signal)
   {
      case XIP_SIGNAL_BUY:           return "BUY";
      case XIP_SIGNAL_SELL:          return "SELL";
      case XIP_SIGNAL_POSSIBLE_BUY:  return "POSSIBLE BUY";
      case XIP_SIGNAL_POSSIBLE_SELL: return "POSSIBLE SELL";
      default:                       return "WAIT";
   }
}

string XIP_DirectionToString(const XIPDirection direction)
{
   switch(direction)
   {
      case XIP_DIRECTION_BUY:  return "BUY";
      case XIP_DIRECTION_SELL: return "SELL";
      default:                 return "NONE";
   }
}

string XIP_TrendToString(const XIPTrendState trend)
{
   switch(trend)
   {
      case XIP_TREND_BULLISH: return "BULLISH";
      case XIP_TREND_BEARISH: return "BEARISH";
      default:                return "NEUTRAL";
   }
}

string XIP_MomentumToString(const XIPMomentumState momentum)
{
   switch(momentum)
   {
      case XIP_MOMENTUM_BULLISH: return "BULLISH";
      case XIP_MOMENTUM_BEARISH: return "BEARISH";
      default:                   return "NEUTRAL";
   }
}

string XIP_StructureToString(const XIPStructureState structure)
{
   switch(structure)
   {
      case XIP_STRUCTURE_BULLISH: return "BULLISH";
      case XIP_STRUCTURE_BEARISH: return "BEARISH";
      default:                    return "NEUTRAL";
   }
}

string XIP_VolatilityToString(const XIPVolatilityState volatility)
{
   switch(volatility)
   {
      case XIP_VOLATILITY_LOW:      return "LOW";
      case XIP_VOLATILITY_HIGH:     return "HIGH";
      case XIP_VOLATILITY_ADEQUATE: return "ADEQUATE";
      default:                      return "UNKNOWN";
   }
}

string XIP_RegimeToString(const XIPMarketRegimeState regime)
{
   switch(regime)
   {
      case XIP_REGIME_TRENDING: return "TREND";
      case XIP_REGIME_RANGING:  return "RANGE";
      case XIP_REGIME_VOLATILE: return "VOLATILE";
      default:                  return "UNKNOWN";
   }
}

color XIP_SignalColor(const XIPSignalState signal)
{
   switch(signal)
   {
      case XIP_SIGNAL_BUY:
      case XIP_SIGNAL_POSSIBLE_BUY:
         return clrLime;

      case XIP_SIGNAL_SELL:
      case XIP_SIGNAL_POSSIBLE_SELL:
         return clrRed;

      default:
         return clrSilver;
   }
}

color XIP_DirectionColor(const XIPDirection direction)
{
   switch(direction)
   {
      case XIP_DIRECTION_BUY:  return clrLime;
      case XIP_DIRECTION_SELL: return clrRed;
      default:                 return clrSilver;
   }
}

color XIP_TrendColor(const XIPTrendState trend)
{
   switch(trend)
   {
      case XIP_TREND_BULLISH: return clrLime;
      case XIP_TREND_BEARISH: return clrRed;
      default:                return clrSilver;
   }
}

color XIP_MomentumColor(const XIPMomentumState momentum)
{
   switch(momentum)
   {
      case XIP_MOMENTUM_BULLISH: return clrLime;
      case XIP_MOMENTUM_BEARISH: return clrRed;
      default:                   return clrSilver;
   }
}

color XIP_StructureColor(const XIPStructureState structure)
{
   switch(structure)
   {
      case XIP_STRUCTURE_BULLISH: return clrLime;
      case XIP_STRUCTURE_BEARISH: return clrRed;
      default:                    return clrSilver;
   }
}

color XIP_VolatilityColor(const XIPVolatilityState volatility)
{
   switch(volatility)
   {
      case XIP_VOLATILITY_ADEQUATE: return clrLime;
      case XIP_VOLATILITY_HIGH:     return clrOrange;
      case XIP_VOLATILITY_LOW:      return clrSilver;
      default:                      return clrSilver;
   }
}

bool XIP_IsXauSymbol(const string symbol)
{
   if(StringFind(symbol, "XAU") >= 0)
      return true;

   if(StringFind(symbol, "GOLD") >= 0)
      return true;

   if(StringFind(symbol, "Gold") >= 0)
      return true;

   return false;
}

string XIP_FormatPrice(const double value)
{
   return DoubleToString(value, _Digits);
}

string XIP_FormatPoints(const double value)
{
   return DoubleToString(value, 1) + " pts";
}

string XIP_FormatMoney(const double value)
{
   return DoubleToString(value, 2);
}

string XIP_FormatLot(const double value)
{
   if(value <= 0.0)
      return "-";

   return DoubleToString(value, 2);
}

string XIP_YesNo(const bool value)
{
   return value ? "OK" : "BLOQUEADO";
}

double XIP_NormalizePrice(const double value)
{
   return NormalizeDouble(value, _Digits);
}

string XIP_FormatOptionalPrice(const double value)
{
   if(value <= 0.0)
      return "-";

   return XIP_FormatPrice(value);
}

#endif
