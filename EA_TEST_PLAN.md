# EA prototype test plan (demo only)

## What this prototype does
- H1 rolling high/low over the last 24 closed bars forms a channel.
- M15 EMA(50) provides a directional filter.
- M5 closed-bar breakout confirmation; no intrabar signal.
- ATR(14) stop multiplied by 1.5; fixed reward:risk target 1.5.
- Neutral-zone placeholder: excludes a configurable band around the channel midpoint. Entry still requires breakout beyond channel edges.
- Risk-sized volume from equity, tick size/value, and SL distance.
- Limits: 0.50% risk/trade; max 2 entries/day; 1.50% daily loss threshold including floating P/L; spread cap 20 points; one position per EA/symbol.

## Important
This is a developer-created test hypothesis inspired by publicly surfaced descriptions, NOT a faithful or verified implementation of Marcelo Ferreira's Fimathe method. It does not implement verified definitions of phases, subcycles, M, surfada, costurada, or official marking rules. Daily limit blocks new entries; it does not automatically close open trades. Broker symbol conventions, tick-value calculation, volume precision, trade retcodes, and spread units must be checked for the target Exness account/symbol.

## MT5 test sequence
1. Compile in MetaEditor. Fix compile warnings/errors before testing.
2. Select the exact Exness gold symbol (e.g. XAUUSD or suffix variant) and check contract/tick/volume specifications.
3. Strategy Tester: real ticks if available, initially 2022-2025 and separately 2026; split in/out-of-sample, don't optimize on the full period.
4. Repeat with spread caps 15/20/30 points and additional slippage scenarios; include commission and swaps.
5. Record: trade count, expectancy in R, profit factor, max equity drawdown, consecutive losses, time in market, and monthly breakdown.
6. Inspect trades manually, including rollover, news spikes, gaps, and low-liquidity periods.
7. Demo forward test for several weeks and verify daily-loss block, entry-count block, spread block, and no stacking.
8. No live deployment until review and independent validation.

## Known review items before meaningful testing
- Add fail-safe behavior for missing history / invalid prices and verify every trade result code.
- Test whether spread points match broker symbol point conventions.
- Validate daily-loss accounting and rollover behavior against account history.
- Consider server-side VPS supervision/heartbeat later; this prototype is local-only and has no bridge.
