#property copyright "XAU Institutional PRO"
#property version   "2.00"
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

#include "Include/Core.mqh"

CXIPCore XIP_Core;

int OnInit()
{
   if(XIP_Core.Init())
      return(INIT_SUCCEEDED);

   return(INIT_FAILED);
}

void OnDeinit(const int reason)
{
   XIP_Core.Deinit(reason);
}

int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
   return XIP_Core.OnCalculate(rates_total,
                               prev_calculated,
                               time,
                               open,
                               high,
                               low,
                               close,
                               tick_volume,
                               volume,
                               spread);
}
