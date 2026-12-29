---
name: ibkr-option-vol
description: Analyze option volatility for a stock, ETF, index or future with Interactive Brokers data. Compares implied with realized volatility, reads skew and term structure from a few strikes and expiries, and shows Greeks. Use when the user asks whether options are cheap or expensive, about implied vs realized vol, skew, Greeks, or a volatility trade idea. Read-only.
---

# Option Volatility (Interactive Brokers)

Assess whether options on one underlying are rich or cheap, using the Interactive Brokers connector. Interpret the data; do not invent numbers. If a field comes back empty, say so and carry on with what you have.

## Read-only

This skill only reads market data. It never calls create_order_instruction, create_alert, or any tool that creates or edits watchlists, alerts or orders. If the user wants to act on a result, show the idea and let them decide and place it themselves.

## Steps

1. **Find the contract.** search_contracts with the ticker. Pick the row whose symbol matches exactly and whose sections include OPT (or FOP for futures options). Reuse the id for every later call.
2. **Underlying snapshot.** get_price_snapshot with `last`, `implied_vol_underlying`, `historical_vol`, `implied_volatility_percentile`, `misc_statistics`. Note whether data is realtime or delayed (`top_status`).
3. **Realized vol.** get_price_history, `ONE_YEAR`, `ONE_DAY` bars. Compute close-to-close realized vol over 20, 60 and 90 trading days: standard deviation of daily log returns times the square root of 252.
4. **Expiries.** get_option_parameters. Pick regular expiries near 1, 3 and 6 months (fewer if the user asks for less). Prefer rows without a separate trading_class.
5. **Strikes.** For each chosen expiry, get_option_data with a tight strike range around spot (about plus or minus 10 percent). Pick the at-the-money strike and one strike roughly 10 percent out of the money on each side.
6. **Quotes.** One batched get_price_snapshot over those contracts with `option_midpoint_iv`, `option_greeks`, `bid_ask`, `option_open_interest`. Stay within 100 data points per call.
7. **Synthesize** into the output below.

## Output

**Term structure and skew**

| Expiry | ATM IV | OTM put IV | OTM call IV | Skew (put minus call) |
|---|---|---|---|---|

**Implied vs realized**

| Window | Realized vol | Matching ATM IV | IV minus RV | Rich or cheap |
|---|---|---|---|---|
| 20d | | ~1M | | |
| 60d | | ~3M | | |
| 90d | | ~6M | | |

**Greeks** for the at-the-money call and put of the nearest chosen expiry: price, delta, gamma, vega, theta, IV.

**Assessment.** Vol regime (low, normal, elevated, crisis) using the IV percentile, whether implied is rich or cheap against realized, what the skew and term structure suggest, and two or three strategy ideas with their main Greek exposure and risk. Mention wide bid-ask spreads or low open interest. End with: "Analysis only, not investment advice."

## Notes

- IBKR returns volatility as fractions; show percentages.
- Never show contract ids or expiration ids to the user; use symbol, expiry date and strike.
- Earnings inside an expiry inflate its IV; check get_earnings_insight or the catalyst-calendar skill when the term structure has a bump.

---
Adapted from the option-vol-analysis skill in anthropics/financial-services (commit 18162e3, Copyright Anthropic, Apache License 2.0).
Changed: uses Interactive Brokers tools instead of LSEG; builds skew and term structure from a few quoted strikes instead of a full vol surface; adds IV percentile and open interest checks; read-only.
