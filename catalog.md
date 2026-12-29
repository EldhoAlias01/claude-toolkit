# Toolkit catalog

Tools the user has vetted and may want in a session. For each new task, check whether one of these would clearly help.
If one would, ask the user first: name the tool, say in one line why it helps this task, and wait for a yes.
Never add anything without that yes. Do not offer the same tool twice in a session after a no.
Add skills only through `~/.claude/hooks/skillspector_gate.py install <source>`, which scans with SkillSpector and refuses anything with findings.

## Getting this repo in a session
If `EldhoAlias01/claude-toolkit` is not already checked out, attach it with the `add_repo` tool (read access is enough),
then clone it as that tool's result says. Skill sources below are paths inside this repo.

## Always present (no action needed)
- SkillSpector + skill gate: installed by the environment setup script (`setup/environment-setup.sh` here is a copy).
  If missing, tell the user the setup script did not run.
- egm plugin: installed by the same setup script at a pinned commit (see "Plugins" below). Use it for coding tasks without asking.
- claude-code-setup plugin: installed by the same setup script, checked against a pinned commit (see "Plugins" below).
- unslop plugin: installed by the same setup script at a pinned commit (see "Plugins" below).
- Five coding skills: code-security-audit, lesson-log, make-plan, do (this repo at 2122bc4) and karpathy-guidelines (at 2c60614), installed by step 8 of the setup script through the gate. Coding tools only.
- Explore agent (`~/.claude/agents/explore.md`): written by the setup script. A read-only search agent on Haiku (Read, Glob, Grep, WebFetch, WebSearch) that replaces the built-in Explore agent. The same step sets `model` to sonnet and `advisorModel` to opus (the user's advisor strategy).

## Skills (install on request)

### lesson-log
- Use when: the user corrects how something was done, says "remember this", or repeats a workflow.
- Source: `skills/lesson-log/` in this repo. Install: `~/.claude/hooks/skillspector_gate.py install <repo>/skills/lesson-log`
- Scan result when vetted: 0 findings.

### claude-mem skills (16 that scanned clean)
- Use when: coding workflow help is useful (PR babysitting, planning, handoffs, codebase mapping, design audits, decks, plain-English explanations).
- Standalone and usable: babysit, build, handoff, learn-codebase, pathfinder, design-is, what-the, wowerpoint. `build` needs this toolkit's make-plan and do (below).
- Not usable: release and build-and-release (they need version-bump, which only works on claude-mem's own repo, and childhood). Do not offer them.
- Need the claude-mem worker (not installed, so mostly useless): childhood, knowledge-agent, mem-search, oh-my-issues, smart-explore, weekly-digests. Do not offer these unless the user asks.
- Source: npm package `claude-mem@17.0.2` (pinned). Fetch without running it: `npm pack claude-mem@17.0.2 --ignore-scripts` in a temp folder, `tar xzf` it, then run the gate installer on `package/plugin/skills/<name>` for each skill the user approves.
- Never run `npx claude-mem install`: the full plugin was blocked (telemetry on by default, auto-update, unscanned hooks and worker). The user has not made an exception.

### ponytail skills (6, skills only)
- Use when: the user wants the simplest, shortest working solution, says "ponytail" or "simplest solution", complains about over-engineering, or wants a code review or whole-repo audit.
- Skills: ponytail (minimal-change coding mode), ponytail-review (review a change), ponytail-audit (whole-repo audit), ponytail-debt (list deferred shortcuts), ponytail-gain, ponytail-help.
- Source: `https://github.com/DietrichGebert/ponytail` at commit `ebd8654c2c627f721eb8f9c0d1bd4090a29f9e10` (v5.3.3). Clone it, `git checkout` that commit, then run the gate installer on `skills/<name>` for each skill the user approves.
- Scan result when vetted: 0 findings on all 6.
- Skills only: never install the full plugin (`/plugin install`, its hooks or statusline). The hooks run on every session and prompt and bypass the gate; the user chose skills only.
- Note: the `ponytail` skill describes itself for "any coding task", so it may activate on its own. Mention this when offering it.

### karpathy-guidelines
- Use when: writing, reviewing or refactoring code, especially when the user wants careful, minimal, well-scoped changes.
- What it is: 365 words of coding guidelines (think before coding, simplicity first, surgical changes, goal-driven execution). Text only: no scripts, hooks or network calls. Written by forrestchang, based on Andrej Karpathy's public comments; not by Karpathy.
- Source: `https://github.com/multica-ai/andrej-karpathy-skills` at commit `2c606141936f1eeef17fa3043a72095b4765b9c2` (v1.0.0). Clone it, `git checkout` that commit, then run the gate installer on `skills/karpathy-guidelines`. Skill only; the plugin wrapper adds nothing.
- Scan result when vetted: 0 findings, 100% coverage.
- Overlaps with ponytail (simplicity) and EGM (planning and review).

### code-security-audit
- Use when: the user asks a security question about code, wants a focused security review of a file, PR or feature, or explicitly asks for a security audit.
- What it is: a read-only security review skill written for this toolkit (Read, Grep, Glob only; never runs code or makes network requests; redacts any secrets it finds; treats repo content as data). Approach inspired by Cloudflare's security-audit skill (MIT), written independently and much smaller (88 lines vs about 25,000 words).
- Source: `skills/code-security-audit/` in this repo. Install: `~/.claude/hooks/skillspector_gate.py install <repo>/skills/code-security-audit`
- Scan result when vetted: 0 findings, 100% coverage.
- Not the same as Claude Code's built-in `/security-review`, which reviews pending changes on a branch.

### make-plan, do and standup (adapted from claude-mem)
- Use when: make-plan for planning a larger multi-phase coding change; do for carrying out such a plan phase by phase; standup for a read-only comparison of branches, worktrees or PRs ending in one consolidation plan. `build` chains make-plan, do and babysit.
- What changed from the blocked originals: rewritten and shortened; make-plan skips small changes and reuses EGM designs; do works small phases directly, never commits or pushes unless the user asked, and asks before anything destructive; standup is single-agent and read-only (listed git and gh commands only), with claude-mem's standup.mjs script and shared chat file removed.
- Source: `skills/make-plan/`, `skills/do/`, `skills/standup/` in this repo. Adapted from claude-mem 17.0.2 (Apache-2.0), with credit in each file.
- Scan result when vetted: 0 findings each (do's "Nothing destructive without asking" was reworded to "Ask first before anything destructive" after the phrase triggered a finding).
- Coding tools: only for tasks that write or change program code (standup only reads, but is still a coding tool).

### time-machine (adapted from trader-timemachine; not installed, kept for later)
- Use when: a future Hermes backtest or an "if I enter now, what happens by the close" check on saved 5-minute candles. A Monte Carlo replay (10,000 runs, seed 19) of the rest of the session from past same-time-of-day bars, stop checked before target, results in R-multiples, plus a replay of an opening-range rule on every past session.
- What changed from the original: offline only. The Yahoo download and the file-writing option were removed, so it opens no network connection and writes no file; it reads a saved chart JSON given with `--chart`. References to the other pack skills (budget, broker, etc.) were removed, one dynamic lookup made explicit, SKILL.md rewritten. With the upstream test fixture it prints the same numbers as the upstream README.
- Limits: bars treated as independent, no costs or slippage, small sample. Research only; it never places orders. Not for `src/` as it stands (a script), the idea is for a future backtest module.
- Source: `skills/time-machine/` in this repo. Adapted from `Jakeschincariol/day-trader-skill` `trader-timemachine` at commit `3d0f4ef` (MIT), credit in `NOTICE`.
- Scan result when vetted: SkillSpector 0 findings, risk 0 (the original had 1 HIGH false positive, 1 MEDIUM and 1 LOW; the first cleaned copy had 2 HIGH for undeclared network and file writes, fixed by removing those features rather than widening `allowed-tools`).
- Coding tool (research code): only for tasks that write or change program code. Install on request via the gate.

### ECC skills (4, picked from the 152 that scanned clean)
- llm-trading-agent-security: security review for agents with wallet or trade authority (spend limits, pre-send simulation, circuit breakers, key handling). Use on trading-bot code such as hermes-trading.
- latency-critical-systems: measure and fix p50/p95/p99 latency and data freshness in market-data feeds, dashboards, queues and caches.
- error-handling: typed errors, retries, circuit breakers and user-facing error messages in TypeScript, Python and Go.
- conventional-commit-review: reviews staged changes and drafts a Conventional Commits message.
- Source: `affaan-m/ECC` at commit `4adeee6732a12d1540f49a4d50a38ce8c97f9a53`, `skills/<name>`. Clone it, `git checkout` that commit, then run the gate installer on each. Single files, no ECC scripts or MCP needed.
- Scan result when vetted: 0 findings each. Coding tools only.

### Financial-services skills (6, picked from the 55 that scanned clean)
- thesis-tracker: keep and update the reasons for each position or watchlist name; checks if a thesis still holds.
- catalyst-calendar: upcoming earnings dates, conferences, launches, regulatory and macro events for a list of stocks.
- idea-generation: stock screens and thematic sweeps for new long and short ideas.
- earnings-preview: before a company reports, bull and bear scenarios and the numbers to watch.
- morning-note: a short daily note on overnight news, key events and trade ideas.
- sector-overview: an industry landscape report with key players and trends.
- Source: `anthropics/financial-services` at commit `18162e3` (Apache-2.0); thesis-tracker and catalyst-calendar from `plugins/vertical-plugins/equity-research/skills/`, idea-generation and sector-overview from `plugins/agent-plugins/market-researcher/skills/`, earnings-preview and morning-note from `plugins/agent-plugins/earnings-reviewer/skills/`. Clone, check out that commit, then run the gate installer on each. Single instruction files, no scripts; they need no paid data service and work with web search, the user's Interactive Brokers and Quiver Quant connectors, and what the user provides.
- Scan result when vetted: 0 findings each. Research tools, not coding tools. Analysis only; they never place orders.

### ibkr-option-vol and ibkr-fx-carry (adapted from anthropics/financial-services)
- ibkr-option-vol: implied vs realized volatility, skew, term structure and Greeks for one underlying, using Interactive Brokers data.
- ibkr-fx-carry: FX carry from CME currency futures against spot, checked with central bank rates, and a carry-to-vol ratio from realized and futures-option implied vol.
- What changed from the originals (option-vol-analysis and fx-carry-trade, which need a paid LSEG subscription): use Interactive Brokers tools instead of LSEG; read-only, never call order, alert or watchlist tools.
- Source: `skills/ibkr-option-vol/`, `skills/ibkr-fx-carry/` in this repo, with credit in each file.
- Scan result when vetted: 0 findings each. Research tools, not coding tools. Need the Interactive Brokers connector.

### finance_skills risk and performance skills (6, picked from the 64 that scanned clean)
- bet-sizing: Kelly criterion, fractional Kelly and volatility-scaled position sizing.
- historical-risk: realized volatility estimators, drawdowns, historical VaR and downside risk.
- volatility-modeling: EWMA and GARCH volatility forecasts, implied vs realized, term structure.
- forward-risk: parametric and Monte Carlo VaR, Expected Shortfall, stress tests.
- performance-metrics: Sharpe, Sortino, Calmar, Omega, Information Ratio, capture ratios.
- return-calculations: time-weighted and money-weighted returns, CAGR, annualizing (performance-metrics refers to it).
- Source: `JoelLewis/finance_skills` at commit `90a62e2` (MIT); `plugins/wealth-management/skills/<name>` for the first five, `plugins/core/skills/return-calculations`. Clone, check out that commit, then run the gate installer on each. Do not use its `install.sh`: it links skills straight into `.claude/skills/`, past the gate.
- Each comes with a Python calculator script (numpy; volatility-modeling and forward-risk also need scipy, so `pip install scipy` first after asking). The scripts were checked: no network, no subprocesses, no file writes.
- Scan result when vetted: 0 findings each. Research tools, not coding tools. Use with Interactive Brokers price history and positions.

### ml4t trading-code skills (13, picked from the 60 that scanned clean)
- Traps: ml4t-lookahead-bias, ml4t-data-leakage, ml4t-backtest-overfitting, ml4t-transaction-costs.
- Honest testing: ml4t-walk-forward-cv, ml4t-purging-embargo, ml4t-deflated-sharpe.
- Backtesting: ml4t-cost-model, ml4t-run-backtest.
- Risk: ml4t-kill-switch, ml4t-position-sizing.
- Going live: ml4t-live-trading, ml4t-monitoring-alerting.
- Use when: writing or reviewing trading-strategy, backtest or live-trading code, such as hermes-trading. General patterns; they mention the book's ml4t libraries only as examples.
- Source: `ml4t/skills` at commit `649077d` (Apache-2.0), companion to Stefan Jansen's Machine Learning for Trading, 3rd edition. Folders: `concepts/`, `validation/`, `backtest/`, `portfolio/`, `production/` + skill name. Clone, check out that commit, then run the gate installer on each. Do not use its `scripts/install.sh`: it copies every skill into `~/.claude/skills`, past the gate. Plain Markdown, no scripts. Each lists file patterns (`paths:`) that can switch it on while editing matching files.
- Scan result when vetted: 0 findings each. Coding tools: only for tasks that write or change program code.

## Plugins (install on request)

### egm: Elephant-Goldfish Model (Google, full plugin, user exception)
- Use when: the user writes or reviews software design specs, wants fresh-eyes reviews of a document, or asks for EGM.
- Contents: 8 skills (egm-bootstrap, egm-brainstorm, egm-draft, egm-drift-report, egm-lite, egm-resolve, egm-review, egm-review-loop). No hooks, no MCP servers. About 800 tokens added to every session.
- Source: `google/elephant-goldfish-model` at commit `46933754e63c0424daa9c270d7e0734245d79560` (v0.1.1). "Not an officially supported Google product."
- Scan result when vetted: 4 skills clean; egm-bootstrap (39), egm-review (32), egm-draft (30), egm-lite (7) flagged, all judged false positives (template comments, a config-path lookup, `disable-model-invocation`). The 10 agent prompt files were checked by hand: clean.
- The user made an explicit exception to install the full plugin, because the clean skills don't work without the plugin's files.
- Always installed: the environment setup script fetches exactly the commit above into `/opt/egm` and installs it, so it is present in every new session. The user wants it used whenever a task involves coding, without asking first:
  - Bigger changes: the full EGM flow (design draft, then the fresh-eyes reviewer agents).
  - Small, simple tasks: egm-lite. It has `disable-model-invocation: true`, so the Skill tool can't start it; read its `SKILL.md` from the plugin folder (`~/.claude/plugins/cache/egm/egm/0.1.1/skills/egm-lite/`) and follow it. It costs about 4-5k tokens plus two reviewer agents, and it starts with a pause for the user's go-ahead.
  - When the conversation's context is running low (for example after it has been condensed): skip EGM and do a short self-check instead. Claude can't see the user's plan usage limits, only the conversation's context.
- If it is missing (the setup script prints "EGM install failed"), tell the user. Reinstall only when the user asks, from the pinned commit, never from the latest version.
- Its 10 reviewer agents load as `egm:egm-*` subagents once Claude Code restarts. `claude plugin details` reports Agents (0) for them; that count is wrong.

### claude-code-setup (Anthropic, official plugin, user exception)
- Use when: the user wants recommendations for Claude Code automations (hooks, skills, MCP servers, subagents) for a codebase, or asks to optimize their Claude Code setup.
- Contents: 1 skill, `claude-automation-recommender`. Read-only by its own instructions, but it may use Bash for analysis. No hooks, no MCP servers. About 140 tokens added to every session.
- Source: `anthropics/claude-plugins-official` at commit `0fbfda5a91f4adc311daca25acc99132f40f0b6e`, plugin `claude-code-setup` v1.0.0.
- Scan result when vetted: 13 findings (score 100), all judged false positives: a table recommending that `.env` and secret files be protected, a heading, `claude -p` documentation examples, and example tools it recommends.
- The user made an explicit exception and asked for the install.
- Always installed: the environment setup script adds the official marketplace from GitHub (the name `claude-plugins-official` can't be used from a local copy), fetches the commit above, and installs only if `plugins/claude-code-setup` is identical to it. If the plugin changed, it prints "claude-code-setup not installed": tell the user it needs a new scan.

### unslop (Damir Sokolovsky, full plugin, user exception)
- Use when: the user wants AI-looking UI (purple gradients, glows, emoji labels, generic layouts) redesigned with its own character, or asks to "unslop" a page or app.
- Contents: 1 skill with about 12,000 words of reference notes, 5 example images and 3 scripts: `snapshot.mjs` saves a live site the user names into one local HTML file; `story.mjs` serves a story page on 127.0.0.1 and runs ffmpeg to render a before/after video. No hooks, no MCP servers. About 250 tokens added to every session. Site capture and video need Playwright and ffmpeg.
- Source: `heydamir/unslop` at commit `620163eedb3529d9cd23a3994ed8d287d06f760d` (CC-BY-4.0).
- Scan result when vetted: score 45, 4 findings, all judged false positives (an image that can't be text-scanned, no declared tool scope, the scripts' unpinned `npx playwright` hint).
- The user made an explicit exception to install the full plugin.
- Always installed: the environment setup script fetches exactly the commit above into `/opt/unslop` and installs it as `unslop@heydamir`. If it prints "unslop install failed", tell the user. Never install from the latest version.

## Command-line tools (install on request)

### headroom
- Use when: the user wants to compress large logs or JSON for their own LLM apps, or asks for headroom. Not useful for Claude Code sessions on a subscription.
- Install: `uv tool install --python 3.13 "headroom-ai[all]==0.45.0"`. Contains no skills or Claude Code hooks.
- Never run `headroom init`, `headroom install` or `headroom deploy` without asking: they reroute Claude Code's model traffic.

## Blocked (do not offer)
- Full claude-mem plugin (`npx claude-mem install`): see above.
- Full ponytail plugin with hooks: see above. Its skills are fine; its hooks were not approved.
- task-observer (rebelytics/one-skill-to-rule-them-all): 114 SkillSpector findings. lesson-log replaces it.
- Agent Reach (Panniantong/Agent-Reach at 8d9ecc1, v1.6.1): skipped by the user. Its skill scans clean, but the tool copies site logins (cookies) from the user's Chrome, installs a stealth browser and other unvetted tools, installs from the unpinned latest release, and its target sites are unreachable from cloud sessions. Use built-in web search and fetching for public pages instead.
- ECC full plugin (affaan-m/ECC at 4adeee6, v2.2.3): blocked. 328 skills (about 25,000 tokens of descriptions per session, crowding the user's own skills), 28 hooks on by default, a Chrome DevTools MCP server. SkillSpector reached 224 skills: 153 clean, 70 flagged (4 critical, 8 high), 104 not scanned (safety limit). Individual clean skills can be vetted and installed one at a time on request.
- anthropics/financial-services plugins (at 18162e3): not installed as plugins. 19 plugins, 64 distinct skills: 55 clean, 9 flagged (high: initiating-coverage, ppt-template-creator, skill-creator; medium or low: dcf-model, lbo-model, 3-statement-model, audit-xls, ib-check-deck, earnings-analysis), so 8 plugins that contain them are blocked. No active hooks. About 13 MCP servers for paid data services (FactSet, LSEG, S&P/Kensho, PitchBook, Morningstar, Moody's and others). Clean skills can be installed one at a time on request (see above).
- JoelLewis/finance_skills plugins (at 90a62e2, MIT): not installed as plugins. 91 skills in 7 plugins, aimed mostly at advisory firms and broker back offices: 64 clean, 27 flagged (10 high, mostly AE1, where the scanner could not fully read a long bundled script). Every plugin but data-integration has flagged skills, including core, which the others depend on. No hooks or MCP servers; its install.sh skips the gate. Clean skills can be installed one at a time on request (see above).
- FinceptTerminal (Fincept-Corporation/FinceptTerminal at cb5f4c7, v4.5.4, AGPL-3.0): skipped by the user. A C++/Qt desktop trading terminal, not Claude skills, so nothing to scan. Its built-in MCP server listens only on 127.0.0.1 on the user's own computer while the app is open, so cloud sessions can't reach it. The server can click and type in the app, run its Python scripts and reach a connected broker; its Auto mode turns off the confirmations for orders, money moves and deletions. If ever used locally: look-only mode, no Auto mode, no live broker. The IBKR and Quiver connectors plus the finance skills above cover the same research.
- stefan-jansen/machine-learning-for-trading (at a6b773e, MIT): skipped. Book code (27 chapters of notebooks, nine case studies), no skills, plugins or MCP. Its companion `ml4t/skills` is listed above.
- ml4t/skills `data/fetch-data` (at 649077d): blocked, 1 HIGH (AR2) and 1 MEDIUM (EA2) finding. The other 47 clean ml4t skills were not picked (agent design, feature stores, factor research) and can be vetted on request.
- security-audit (cloudflare/security-audit-skill at c1c8a8c): 14 findings (score 100), all judged false positives (security terms it must mention), but plain skills can't pass the gate with findings. code-security-audit replaces it.
- The 11 claude-mem skills with findings that can't be made usable here: agent-cost-report, request-progress, owner-goals, mode-creator, ccs-align, cloud-sync, backup-setup, how-it-works, timeline-report (all manage or read claude-mem's own memory or worker), screenpipe (needs the Screenpipe desktop app) and version-bump (claude-mem's own repo only). make-plan, do and standup were adapted instead (see above).

## Adding a tool to this catalog
Scan it first (skills: `skillspector scan <dir> --no-llm --fail-on-findings`). Only tools the user approved go here.
Record the version or commit that was scanned, so later sessions install exactly that.
