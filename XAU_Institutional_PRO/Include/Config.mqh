#ifndef XIP_CONFIG_MQH
#define XIP_CONFIG_MQH

input group "XAU Institutional PRO - Geral"
input string InpXIPIndicatorName       = "XAU Institutional PRO";
input bool   InpXIPAllowNonXauSymbols = true;
input bool   InpXIPShowDashboard      = true;
input bool   InpXIPEnableAlerts       = true;

input group "Timeframes"
input ENUM_TIMEFRAMES InpXIPOperationalTimeframe = PERIOD_M15;
input ENUM_TIMEFRAMES InpXIPTrendTimeframeFast   = PERIOD_H1;
input ENUM_TIMEFRAMES InpXIPTrendTimeframeSlow   = PERIOD_H4;

input group "Trend Engine"
input int  InpXIPTrendEmaFastPeriod = 20;
input int  InpXIPTrendEmaMidPeriod  = 50;
input int  InpXIPTrendEmaSlowPeriod = 200;
input bool InpXIPTrendUseClosedBar  = true;

input group "Momentum Engine"
input ENUM_TIMEFRAMES InpXIPMomentumTimeframe = PERIOD_M15;
input int             InpXIPRsiPeriod         = 14;
input double          InpXIPRsiBullLevel      = 55.0;
input double          InpXIPRsiBearLevel      = 45.0;
input int             InpXIPMacdFastPeriod    = 12;
input int             InpXIPMacdSlowPeriod    = 26;
input int             InpXIPMacdSignalPeriod  = 9;
input int             InpXIPAdxPeriod         = 14;
input double          InpXIPAdxTrendLevel     = 20.0;
input bool            InpXIPMomentumUseClosedBar = true;

input group "Structure Engine"
input ENUM_TIMEFRAMES InpXIPStructureTimeframe = PERIOD_M15;
input int             InpXIPStructureSwingDepth = 3;
input int             InpXIPStructureLookbackBars = 160;
input bool            InpXIPStructureUseClosedBar = true;

input group "Support Resistance Engine"
input ENUM_TIMEFRAMES InpXIPSRTimeframe = PERIOD_M15;
input int             InpXIPSRLookbackBars = 180;
input double          InpXIPSRNearLevelPoints = 250.0;

input group "Liquidity Engine"
input ENUM_TIMEFRAMES InpXIPLiquidityTimeframe = PERIOD_M15;
input int             InpXIPLiquidityLookbackBars = 120;
input double          InpXIPEqualLevelTolerancePoints = 120.0;
input bool            InpXIPLiquidityUseClosedBar = true;

input group "Order Block Engine"
input ENUM_TIMEFRAMES InpXIPOrderBlockTimeframe = PERIOD_M15;
input int             InpXIPOrderBlockLookbackBars = 120;
input double          InpXIPOrderBlockMaxDistancePoints = 900.0;
input bool            InpXIPOrderBlockUseClosedBar = true;

input group "FVG Engine"
input ENUM_TIMEFRAMES InpXIPFVGTimeframe = PERIOD_M15;
input int             InpXIPFVGLookbackBars = 120;
input double          InpXIPFVGMinGapPoints = 80.0;
input double          InpXIPFVGMaxDistancePoints = 900.0;
input bool            InpXIPFVGUseClosedBar = true;

input group "Volatility Engine"
input ENUM_TIMEFRAMES InpXIPVolatilityTimeframe = PERIOD_M15;
input int             InpXIPAtrPeriod = 14;
input double          InpXIPMinAtrPoints = 80.0;
input double          InpXIPMaxAtrPoints = 5000.0;
input bool            InpXIPVolatilityUseClosedBar = true;
input bool            InpXIPUseDynamicAtrFilter = true;
input int             InpXIPAtrAveragePeriod = 50;
input double          InpXIPAtrMinRatio = 0.65;
input double          InpXIPAtrMaxRatio = 2.20;

input group "Market Regime"
input bool   InpXIPBlockRangeSignals = false;
input double InpXIPRangeAdxLevel = 18.0;
input double InpXIPHighVolatilityAtrRatio = 2.20;

input group "News Filter"
input bool     InpXIPNewsFilterEnabled = false;
input datetime InpXIPNewsBlockFrom = D'1970.01.01 00:00';
input datetime InpXIPNewsBlockTo   = D'1970.01.01 00:00';

input group "Score"
input int InpXIPStrongSignalScore   = 75;
input int InpXIPPossibleSignalScore = 50;
input int InpXIPTrendWeight          = 22;
input int InpXIPStructureWeight      = 18;
input int InpXIPMomentumWeight       = 18;
input int InpXIPVolatilityWeight     = 10;
input int InpXIPLiquidityWeight      = 12;
input int InpXIPOrderBlockWeight     = 10;
input int InpXIPFVGWeight            = 10;

input group "Risco e filtros profissionais"
input double InpXIPDefaultRiskReward = 2.0;
input double InpXIPAtrStopMultiplier = 1.5;
input double InpXIPRiskPercent       = 1.0;
input double InpXIPMaxSuggestedLot   = 10.0;
input bool   InpXIPEnableSpreadFilter = true;
input double InpXIPMaxSpreadPoints    = 350.0;
input bool   InpXIPEnableSessionFilter = false;
input int    InpXIPSessionStartHour    = 7;
input int    InpXIPSessionEndHour      = 20;

input group "Dashboard"
input ENUM_BASE_CORNER InpXIPDashboardCorner = CORNER_LEFT_UPPER;
input int              InpXIPDashboardX      = 12;
input int              InpXIPDashboardY      = 18;
input int              InpXIPDashboardLineH  = 18;
input int              InpXIPDashboardWidth  = 520;
input int              InpXIPDashboardHeight = 372;
input color            InpXIPDashboardTitle  = clrGold;
input color            InpXIPDashboardText   = clrWhite;
input color            InpXIPDashboardMuted  = clrSilver;
input color            InpXIPDashboardBack   = C'8,12,18';
input color            InpXIPDashboardBorder = clrDimGray;
input color            InpXIPDashboardAccent = clrDodgerBlue;

input group "Visual no grafico"
input bool  InpXIPShowSignalArrows = true;
input bool  InpXIPShowTradeLevels  = true;
input bool  InpXIPShowOnlyLatestSignal = true;
input color InpXIPBuyColor         = clrLime;
input color InpXIPSellColor        = clrRed;
input color InpXIPEntryColor       = clrDodgerBlue;
input color InpXIPStopColor        = clrTomato;
input color InpXIPTakeColor        = clrLimeGreen;

input group "Alertas"
input bool   InpXIPAlertPopup      = true;
input bool   InpXIPAlertSound      = false;
input bool   InpXIPAlertPush       = false;
input bool   InpXIPAlertEmail      = false;
input bool   InpXIPAlertStrongOnly = true;
input bool   InpXIPAlertOncePerBar = true;
input string InpXIPAlertSoundFile  = "alert.wav";

#endif
