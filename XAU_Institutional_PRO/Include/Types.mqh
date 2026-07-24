#ifndef XIP_TYPES_MQH
#define XIP_TYPES_MQH

enum XIPDirection
{
   XIP_DIRECTION_NONE = 0,
   XIP_DIRECTION_BUY  = 1,
   XIP_DIRECTION_SELL = -1
};

enum XIPTrendState
{
   XIP_TREND_NEUTRAL = 0,
   XIP_TREND_BULLISH = 1,
   XIP_TREND_BEARISH = -1
};

enum XIPSignalState
{
   XIP_SIGNAL_WAIT          = 0,
   XIP_SIGNAL_BUY           = 1,
   XIP_SIGNAL_SELL          = -1,
   XIP_SIGNAL_POSSIBLE_BUY  = 2,
   XIP_SIGNAL_POSSIBLE_SELL = -2
};

enum XIPMomentumState
{
   XIP_MOMENTUM_NEUTRAL = 0,
   XIP_MOMENTUM_BULLISH = 1,
   XIP_MOMENTUM_BEARISH = -1
};

enum XIPStructureState
{
   XIP_STRUCTURE_NEUTRAL = 0,
   XIP_STRUCTURE_BULLISH = 1,
   XIP_STRUCTURE_BEARISH = -1
};

enum XIPVolatilityState
{
   XIP_VOLATILITY_LOW      = 0,
   XIP_VOLATILITY_ADEQUATE = 1,
   XIP_VOLATILITY_HIGH     = 2
};

enum XIPMarketRegimeState
{
   XIP_REGIME_UNKNOWN  = 0,
   XIP_REGIME_TRENDING = 1,
   XIP_REGIME_RANGING  = 2,
   XIP_REGIME_VOLATILE = 3
};

struct XIPMarketSnapshot
{
   string          symbol;
   ENUM_TIMEFRAMES timeframe;
   datetime        server_time;
   datetime        last_bar_time;
   double          bid;
   double          ask;
   double          spread_points;
   int             bars;
};

struct XIPEngineStatus
{
   string name;
   bool   ready;
   string message;
   int    buy_score;
   int    sell_score;
};

struct XIPTrendTimeframeData
{
   ENUM_TIMEFRAMES timeframe;
   bool            ready;
   XIPTrendState   state;
   double          price;
   double          ema_fast;
   double          ema_mid;
   double          ema_slow;
   string          message;
};

struct XIPTrendResult
{
   bool                  ready;
   XIPTrendState         state;
   XIPTrendTimeframeData fast_tf;
   XIPTrendTimeframeData slow_tf;
   int                   buy_score;
   int                   sell_score;
   string                message;
};

struct XIPMomentumResult
{
   bool             ready;
   XIPMomentumState state;
   double           rsi;
   double           macd_main;
   double           macd_signal;
   double           adx;
   double           plus_di;
   double           minus_di;
   int              buy_score;
   int              sell_score;
   string           message;
};

struct XIPStructureResult
{
   bool              ready;
   XIPStructureState state;
   double            last_swing_high;
   double            previous_swing_high;
   double            last_swing_low;
   double            previous_swing_low;
   bool              bullish_bos;
   bool              bearish_bos;
   int               buy_score;
   int               sell_score;
   string            message;
};

struct XIPSupportResistanceResult
{
   bool   ready;
   double support;
   double resistance;
   double distance_to_support_points;
   double distance_to_resistance_points;
   bool   near_support;
   bool   near_resistance;
   string message;
};

struct XIPVolatilityResult
{
   bool               ready;
   XIPVolatilityState state;
   double             atr;
   double             atr_points;
   double             atr_average_points;
   double             atr_ratio;
   double             stop_points;
   double             take_points;
   int                score;
   string             message;
};

struct XIPLiquidityResult
{
   bool   ready;
   bool   bullish_sweep;
   bool   bearish_sweep;
   bool   equal_highs;
   bool   equal_lows;
   double reference_high;
   double reference_low;
   int    buy_score;
   int    sell_score;
   string message;
};

struct XIPOrderBlockResult
{
   bool   ready;
   bool   bullish_found;
   bool   bearish_found;
   double bullish_low;
   double bullish_high;
   double bearish_low;
   double bearish_high;
   int    buy_score;
   int    sell_score;
   string message;
};

struct XIPFVGResult
{
   bool   ready;
   bool   bullish_found;
   bool   bearish_found;
   double bullish_low;
   double bullish_high;
   double bearish_low;
   double bearish_high;
   int    buy_score;
   int    sell_score;
   string message;
};

struct XIPMarketRegimeResult
{
   bool                 ready;
   XIPMarketRegimeState state;
   bool                 allow_signals;
   string               message;
};

struct XIPNewsResult
{
   bool   ready;
   bool   blocked;
   string message;
};

struct XIPAdaptiveResult
{
   bool   ready;
   string mode;
   double atr_ratio;
   string message;
};

struct XIPScoreResult
{
   bool         ready;
   XIPDirection direction;
   int          buy_score;
   int          sell_score;
   int          final_score;
   bool         conflict;
   string       message;
};

struct XIPConfidenceResult
{
   bool   ready;
   int    confidence;
   string grade;
   string message;
};

struct XIPDecisionResult
{
   bool           ready;
   XIPSignalState signal;
   XIPDirection   direction;
   int            score;
   double         entry;
   double         stop_loss;
   double         take_profit;
   double         risk_points;
   double         reward_points;
   datetime       signal_bar_time;
   string         message;
};

struct XIPRiskResult
{
   bool   ready;
   bool   spread_ok;
   bool   session_ok;
   bool   signal_allowed;
   double account_balance;
   double risk_money;
   double suggested_lot;
   double min_lot;
   double max_lot;
   double lot_step;
   string message;
};

struct XIPPerformanceResult
{
   bool   ready;
   int    total_signals;
   int    wins;
   int    losses;
   int    open_signals;
   double win_rate;
   double profit_factor;
   double max_drawdown_r;
   double expectancy_r;
   string message;
};

#endif
