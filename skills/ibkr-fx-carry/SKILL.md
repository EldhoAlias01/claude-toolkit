---
name: ibkr-fx-carry
description: Evaluate an FX carry trade with Interactive Brokers data. Estimates carry from CME currency futures against spot, checks it with central bank rates, and compares it with realized and implied volatility to get a carry-to-vol ratio. Use when the user asks about carry trades, interest rate differentials between currencies, or which currency pair pays the best risk-adjusted carry. Read-only.
---

# FX Carry Trade (Interactive Brokers)

A carry trade earns the interest rate difference between two currencies but carries the risk that the exchange rate moves against it. The key number is the carry-to-vol ratio: annualized carry divided by volatility. Interpret the data; do not invent numbers. If something is unavailable, say so.

## Read-only

This skill only reads market data. It never calls create_order_instruction, create_alert, or any tool that creates or edits watchlists, alerts or orders. If the user wants to act on a result, show the idea and let them decide and place it themselves.

## Steps

1. **Spot.** search_contracts for the pair (for example "EUR.USD") and pick the CASH row. get_price_snapshot with `last`, `bid_ask`, `misc_statistics`. Note the bid-ask spread as a liquidity sign.
2. **Carry from futures.** search_futures for the CME currency future (for example 6E for EUR, 6J for JPY, 6B for GBP, 6A for AUD, 6C for CAD, 6S for CHF, 6M for MXN). Quote the next two or three quarterly contracts with get_price_snapshot, passing their native exchange. Compare each with spot in US dollars per foreign unit (invert spot for pairs like USD.JPY): annualized carry = (future / spot - 1) x 365 / days to expiry. A future above spot means the foreign currency has the lower interest rate, so being long US dollars earns the carry; a future below spot means being long the foreign currency earns it.
3. **Check with policy rates.** Use web search for the two central banks' current policy rates. The rate difference should roughly match step 2; if not, say so and trust the futures.
4. **Realized vol.** get_price_history on the CASH pair, `ONE_YEAR`, `ONE_DAY` bars. Compute 20, 60 and 90 day realized vol (standard deviation of daily log returns times the square root of 252). Also note the 52-week range, the trend, and where spot sits in the range.
5. **Implied vol (if available).** get_option_parameters with option_sec_type FOP on the front future, then get_option_data around the at-the-money strike, and get_price_snapshot with `option_midpoint_iv` for the ATM call and put and one put and one call about 3 to 5 percent out of the money. Skip this step if no options come back.
6. **Synthesize** into the output below.

## Output

**Carry profile**

| Contract | Days | Future | Annualized carry | Realized vol (60d) | Implied vol | Carry-to-vol |
|---|---|---|---|---|---|---|

Use implied vol for carry-to-vol when you have it, otherwise realized vol, and say which.

**Risk signals.** Skew (OTM put IV minus OTM call IV: which way the market fears a sharp move), whether vol is rising, and the trend and 52-week position of spot.

**Assessment.** Which side earns carry, the best tenor, the carry-to-vol ratio (above about 0.5 is usually seen as attractive, below 0.2 as poor), the main risks (a sudden rate change, risk-off unwinds, rising vol), and conviction: high, medium or low. End with: "Analysis only, not investment advice."

## Notes

- CME currency futures are quoted in US dollars per unit of foreign currency; invert them for pairs quoted the other way, such as USD.JPY.
- Never show contract ids or expiration ids to the user; use symbol, expiry date and strike.

---
Adapted from the fx-carry-trade skill in anthropics/financial-services (commit 18162e3, Copyright Anthropic, Apache License 2.0).
Changed: uses Interactive Brokers tools instead of LSEG; estimates carry from CME currency futures and checks it against central bank rates instead of an FX forward curve; uses futures options for implied vol when available; read-only.
