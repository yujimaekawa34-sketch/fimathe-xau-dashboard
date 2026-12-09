# Sprint report 02 — accelerated work

## Deliverables
- Experimental MQL5 EA baseline source (`Fimathe_XAU_Prototype.mq5`).
- Test and validation checklist (`EA_TEST_PLAN.md`).
- Dashboard PWA files from MVP 0.1 retained in this package.

## Prototype signal (hypothesis, not official Fimathe)
H1 24-bar channel, M15 EMA50 directional filter, M5 closed-bar breakout, ATR14 stop, 1.5R target. Risk budget 0.50% equity, daily loss block at 1.50%, max two entries/day, max spread 20 points, one position at a time. No grid/martingale.

## Not yet done / limitations
No MetaEditor compiler run or MT5 Strategy Tester run is available in this environment. No EA runtime validation, Exness symbol-spec verification, bridge, API, VPS, authenticated remote commands, or live data integration. Treat the source as an uncompiled experimental draft until validated on Windows/MT5.
