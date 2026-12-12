---
name: time-machine
description: Replay a planned day trade before any money is at risk. Takes an entry, a stop and a target, rebuilds the rest of the session 10,000 times from the stock's own recent 5-minute bars, and re-runs the same opening-range rule on every past session in the data. Prints the odds of target first, stop first or neither, the average R, the real history and one plain verdict. Use when the user asks to simulate or replay a trade, run a Monte Carlo, check the odds of a setup, or asks whether a setup is a coin flip.
argument-hint: "[TICKER, or path to a plan JSON file]"
allowed-tools: Read, Bash
license: MIT
---

# Time Machine

A reality check for one planned day trade. It asks: if today plays out like this stock's own last 60 sessions, how often does this plan hit the target first, the stop first, or neither? It answers with 10,000 simulated replays and with the real record of the same rule on every past session. It is a simulation, not a prediction, and most people who day trade lose money.

Adapted from `trader-timemachine` in Jakeschincariol/day-trader-skill (MIT). See `NOTICE`. This version is offline only: the script opens no network connection and writes no file. It reads a saved chart file and prints its answer. Getting the chart file is a separate, visible step.

`${CLAUDE_SKILL_DIR}` is the folder that holds this file.

## Step 1: get the chart file

The data is 60 days of 5-minute bars from Yahoo's unofficial chart API. Save it to a file, for example in a scratch folder:

```bash
curl -sS -A "Mozilla/5.0" -o TSLA-60d5m.json "https://query2.finance.yahoo.com/v8/finance/chart/TSLA?range=60d&interval=5m"
```

The data is free, unofficial and can lag or be rate-limited, and the host may be blocked in a restricted environment. If the user already has a saved chart (`.json` or `.json.gz`), use that. For a ticker with a dot, such as BRK.B, write it with a dash in the URL (BRK-B).

## Step 2: run it

```bash
python3 "${CLAUDE_SKILL_DIR}/timemachine.py" run --chart TSLA-60d5m.json --symbol TSLA --date 2026-10-19 \
    --entry 364.18 --stop 358.32 --target 370.04 --entry-time "10:15 AM"
python3 "${CLAUDE_SKILL_DIR}/timemachine.py" run --chart TSLA-60d5m.json --plan plan.json
python3 "${CLAUDE_SKILL_DIR}/timemachine.py" run --chart ... --until 15:55          # end each replay at the user's flat-by time
python3 "${CLAUDE_SKILL_DIR}/timemachine.py" run --chart ... --json > result.json   # machine-readable result
python3 "${CLAUDE_SKILL_DIR}/timemachine.py" chart --from result.json               # ASCII fan chart of a saved run
```

Other flags: `--side sell`, `--replays N` (default 10,000), `--seed N` (default 19), `--window N` (default 2 bars), `--or-minutes N` (opening range, default 15), `--stop-rule`, `--now "2026-10-19 10:15"` (New York time) to pin the clock. `--chart` also accepts a folder holding `<SYMBOL>-60d5m.json(.gz)`.

A plan file is JSON with `symbol`, `date`, `entry`, `stop`, `target`, and `entry_time` (the entry bar's close, such as "10:15 AM") or `entry_bar`.

The script refuses, in one plain line, when there are fewer than 20 full sessions, when the entry bar is not in the data (wrong date, not closed yet, a future day), or when the plan makes no sense (a stop on the wrong side of the entry, an entry off the 5-minute grid). It uses 5-minute bars only.

## How it works

1. **The pool.** Only full sessions before the plan's date count: all 78 five-minute bars, 9:30 to 16:00 New York time. Half days, gaps and the plan's own day are left out. Each bar becomes ratios of open, high, low and close to the previous close.
2. **One replay.** Start at the entry. For each remaining bar, draw one past bar from the same time of day (plus or minus the window) and scale it to the current price. Check the stop first, then the target, so a bar that touches both counts as the stop.
3. **The odds.** Over all replays: target first, stop first, neither (still open at `--until`, default the close, or 13:00 on an NYSE early-close day), and green (target first, or above the entry at `--until`). R is +target-R at the target, -1 at the stop, and otherwise the distance from the entry divided by the risk. A gap through the stop still counts as -1R here; a real fill can be worse.
4. **The history.** The plan's own rule (same opening range, stop rule and target R) runs again on each past session. That is what happened, not a simulation. It knows the opening-range breakout setup only; for any other setup it says so and skips.
5. **The verdict.** One line from the numbers. It looks only at replays that hit one side and compares the target's share with the break-even share, 1 / (1 + R): 50 % at 1R, 33 % at 2R, 25 % at 3R. Within 5 points: a coin flip (1R) or close to break-even (other R). 5 to 15 points: leans toward one side. 15 or more: strongly toward one side.

The seed makes a run repeatable: same plan, same data, same seed, same numbers on any machine. The early-close list inside the script covers 2026 and 2027 only.

## Steps

1. Get the plan: the entry, stop, target, entry-bar time and date. If the user gave only a rough idea, ask for the missing numbers; do not invent them.
2. Do step 1 above to get the chart file, then run the script, with `--until` set to the user's flat-by time if there is one.
3. Tell the user, in this order: the four odds, the median and the 5 to 95 range of the price at the close, the average R, the history line, then the verdict and any line under it. Quote the tool's verdict lines as printed. State the seed.
4. If the verdict is a coin flip or close to break-even, say so plainly. If the history and the replays disagree, say that too.
5. Say once that the run is built from the last 60 sessions and is not a prediction. Earnings, news and halts can do things those sessions never did.

## Rules

- Every number comes from the run. A coin flip is not an edge.
- Judge a 2R or 3R plan with the verdict line, not with target first against stop first alone: the verdict already weighs the target's R.
- Simulated odds are not promises. Bars are 5-minute bars checked bar by bar, never tick by tick and never real time.
- One plan per run. A changed entry, stop, target or date is a new run.
- This skill never places an order, sizes a position, or changes the plan. Education and tooling, not financial advice.
