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

## Skills (install on request)

### lesson-log
- Use when: the user corrects how something was done, says "remember this", or repeats a workflow.
- Source: `skills/lesson-log/` in this repo. Install: `~/.claude/hooks/skillspector_gate.py install <repo>/skills/lesson-log`
- Scan result when vetted: 0 findings.

### claude-mem skills (16 that scanned clean)
- Use when: coding workflow help is useful (PR babysitting, planning, handoffs, codebase mapping, design audits, decks, plain-English explanations).
- Standalone: babysit, build, build-and-release, release, handoff, learn-codebase, pathfinder, design-is, what-the, wowerpoint.
- Need the claude-mem worker (not installed, so mostly useless): childhood, knowledge-agent, mem-search, oh-my-issues, smart-explore, weekly-digests. Do not offer these unless the user asks.
- Source: npm package `claude-mem@17.0.2` (pinned). Fetch without running it: `npm pack claude-mem@17.0.2 --ignore-scripts` in a temp folder, `tar xzf` it, then run the gate installer on `package/plugin/skills/<name>` for each skill the user approves.
- Never run `npx claude-mem install`: the full plugin was blocked (telemetry on by default, auto-update, unscanned hooks and worker). The user has not made an exception.

## Command-line tools (install on request)

### headroom
- Use when: the user wants to compress large logs or JSON for their own LLM apps, or asks for headroom. Not useful for Claude Code sessions on a subscription.
- Install: `uv tool install --python 3.13 "headroom-ai[all]==0.45.0"`. Contains no skills or Claude Code hooks.
- Never run `headroom init`, `headroom install` or `headroom deploy` without asking: they reroute Claude Code's model traffic.

## Blocked (do not offer)
- Full claude-mem plugin (`npx claude-mem install`): see above.
- task-observer (rebelytics/one-skill-to-rule-them-all): 114 SkillSpector findings. lesson-log replaces it.
- The 14 claude-mem skills with findings: agent-cost-report, request-progress, owner-goals, mode-creator, ccs-align, standup, cloud-sync, backup-setup, how-it-works, timeline-report, do, make-plan, screenpipe, version-bump.

## Adding a tool to this catalog
Scan it first (skills: `skillspector scan <dir> --no-llm --fail-on-findings`). Only tools the user approved go here.
Record the version or commit that was scanned, so later sessions install exactly that.
