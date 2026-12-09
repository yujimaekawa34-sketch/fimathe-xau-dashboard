// Fimathe XAU Auto - experimental baseline, NOT an official Fimathe implementation.
// Hypothesis: H1 range breakout + M15 EMA direction + M5 close confirmation + ATR stop.
// Demo/backtest only. No martingale, grid, averaging, or multi-position stacking.
#property strict
#include <Trade/Trade.mqh>
CTrade trade;

input ulong  MagicNumber             = 26112501;
input ENUM_TIMEFRAMES ContextTF       = PERIOD_H1;
input int    ContextBars              = 24;
input ENUM_TIMEFRAMES TrendTF          = PERIOD_M15;
input int    TrendEMA                 = 50;
input ENUM_TIMEFRAMES SignalTF         = PERIOD_M5;
input int    ATRPeriod                = 14;
input double ATRStopMultiplier         = 1.5;
input double RewardRisk               = 1.5;
input double RiskPercent              = 0.50;
input double DailyLossLimitPercent    = 1.50;
input int    MaxEntriesPerDay         = 2;
input int    MaxSpreadPoints          = 20;
input double NeutralZonePercent       = 10.0; // half-width as % of H1 range around midpoint
input bool   AllowLong               = true;
input bool   AllowShort              = true;

int hEMA=INVALID_HANDLE, hATR=INVALID_HANDLE;
datetime lastSignalBar=0;

int OnInit(){
  trade.SetExpertMagicNumber(MagicNumber);
  hEMA=iMA(_Symbol,TrendTF,TrendEMA,0,MODE_EMA,PRICE_CLOSE);
  hATR=iATR(_Symbol,SignalTF,ATRPeriod);
  if(hEMA==INVALID_HANDLE || hATR==INVALID_HANDLE){ Print("Indicator init failed"); return INIT_FAILED; }
  return INIT_SUCCEEDED;
}
void OnDeinit(const int reason){ if(hEMA!=INVALID_HANDLE) IndicatorRelease(hEMA); if(hATR!=INVALID_HANDLE) IndicatorRelease(hATR); }

bool NewBar(){ datetime t=iTime(_Symbol,SignalTF,0); if(t==0 || t==lastSignalBar) return false; lastSignalBar=t; return true; }
bool HasOurPosition(){ for(int i=PositionsTotal()-1;i>=0;i--){ ulong ticket=PositionGetTicket(i); if(ticket>0 && PositionGetString(POSITION_SYMBOL)==_Symbol && (ulong)PositionGetInteger(POSITION_MAGIC)==MagicNumber) return true; } return false; }
datetime DayStart(){ MqlDateTime d; TimeToStruct(TimeCurrent(),d); d.hour=0; d.min=0; d.sec=0; return StructToTime(d); }
double TodayClosedPnL(){ double total=0; HistorySelect(DayStart(),TimeCurrent()); for(int i=HistoryDealsTotal()-1;i>=0;i--){ ulong deal=HistoryDealGetTicket(i); if(deal==0) continue; if(HistoryDealGetString(deal,DEAL_SYMBOL)!=_Symbol || (ulong)HistoryDealGetInteger(deal,DEAL_MAGIC)!=MagicNumber) continue; total+=HistoryDealGetDouble(deal,DEAL_PROFIT)+HistoryDealGetDouble(deal,DEAL_SWAP)+HistoryDealGetDouble(deal,DEAL_COMMISSION); } return total; }
int EntriesToday(){ int n=0; HistorySelect(DayStart(),TimeCurrent()); for(int i=HistoryDealsTotal()-1;i>=0;i--){ ulong deal=HistoryDealGetTicket(i); if(deal==0) continue; if(HistoryDealGetString(deal,DEAL_SYMBOL)==_Symbol && (ulong)HistoryDealGetInteger(deal,DEAL_MAGIC)==MagicNumber && HistoryDealGetInteger(deal,DEAL_ENTRY)==DEAL_ENTRY_IN) n++; } return n; }
double TodayFloating(){ double f=0; for(int i=PositionsTotal()-1;i>=0;i--){ ulong t=PositionGetTicket(i); if(t>0 && PositionGetString(POSITION_SYMBOL)==_Symbol && (ulong)PositionGetInteger(POSITION_MAGIC)==MagicNumber) f+=PositionGetDouble(POSITION_PROFIT)+PositionGetDouble(POSITION_SWAP); } return f; }
double NormalizeVolume(double v){ double minv=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN), maxv=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MAX), step=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP); if(step<=0) return 0; v=MathFloor(v/step)*step; v=MathMax(minv,MathMin(maxv,v)); return NormalizeDouble(v,2); }
double RiskVolume(double entry,double sl){ double riskMoney=AccountInfoDouble(ACCOUNT_EQUITY)*RiskPercent/100.0; double dist=MathAbs(entry-sl); double tickSize=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE), tickValue=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_VALUE); if(dist<=0 || tickSize<=0 || tickValue<=0) return 0; double lossPerLot=(dist/tickSize)*tickValue; return NormalizeVolume(riskMoney/lossPerLot); }
bool RiskBlocked(){ double equity=AccountInfoDouble(ACCOUNT_EQUITY); if(equity<=0) return true; double limit=equity*DailyLossLimitPercent/100.0; return (TodayClosedPnL()+TodayFloating()<=-limit); }

void OnTick(){
 if(!NewBar()) return;
 if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED) || !MQLInfoInteger(MQL_TRADE_ALLOWED)) return;
 if(HasOurPosition() || RiskBlocked() || EntriesToday()>=MaxEntriesPerDay) return;
 int spread=(int)SymbolInfoInteger(_Symbol,SYMBOL_SPREAD); if(spread>MaxSpreadPoints) return;
 MqlRates ctx[], sig[]; ArraySetAsSeries(ctx,true); ArraySetAsSeries(sig,true);
 if(CopyRates(_Symbol,ContextTF,1,ContextBars,ctx)<ContextBars || CopyRates(_Symbol,SignalTF,0,3,sig)<3) return;
 double hi=ctx[0].high, lo=ctx[0].low; for(int j=1;j<ContextBars;j++){ hi=MathMax(hi,ctx[j].high); lo=MathMin(lo,ctx[j].low); }
 double width=hi-lo; if(width<=0) return; double mid=(hi+lo)/2.0; double neutralHalf=width*NeutralZonePercent/100.0;
 double ema[],atr[]; ArraySetAsSeries(ema,true); ArraySetAsSeries(atr,true); if(CopyBuffer(hEMA,0,1,1,ema)<1 || CopyBuffer(hATR,0,1,1,atr)<1) return; if(atr[0]<=0) return;
 double prevClose=sig[2].close, close1=sig[1].close; // closed bars only
 bool up=close1>hi && prevClose<=hi && close1>mid+neutralHalf && close1>ema[0];
 bool down=close1<lo && prevClose>=lo && close1<mid-neutralHalf && close1<ema[0];
 double ask=SymbolInfoDouble(_Symbol,SYMBOL_ASK), bid=SymbolInfoDouble(_Symbol,SYMBOL_BID), sl,tp,vol;
 if(up && AllowLong){ sl=ask-atr[0]*ATRStopMultiplier; tp=ask+(ask-sl)*RewardRisk; vol=RiskVolume(ask,sl); if(vol>0) trade.Buy(vol,_Symbol,0,sl,tp,"Prototype H1 break long"); }
 else if(down && AllowShort){ sl=bid+atr[0]*ATRStopMultiplier; tp=bid-(sl-bid)*RewardRisk; vol=RiskVolume(bid,sl); if(vol>0) trade.Sell(vol,_Symbol,0,sl,tp,"Prototype H1 break short"); }
}
