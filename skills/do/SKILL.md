---
name: do
description: Carry out an existing phased implementation plan, such as one written by make-plan, one phase at a time with a verification after each. Use when the user asks to execute or carry out a plan, or when the build skill calls it.
allowed-tools: Read, Glob, Grep, Edit, Write, Bash, Agent
---

# Do Plan

Work through a plan phase by phase, and prove each phase worked before starting the next. Only for tasks that write or change program code.

## Rules

1. **Follow the plan.** Make the changes each phase describes, copying the patterns and APIs it cites. If something the plan relies on doesn't exist, stop and tell the user instead of inventing a replacement.
2. **Right-size the work.** Do small phases yourself. Hand a phase to a subagent only when it is large or touches many files, and give it one clear objective plus the plan's references.
3. **Verify every phase.** Run the phase's checks (tests, commands, expected output). If a check fails, fix it within the phase's scope or stop and report what failed. Never start the next phase on a failed one.
4. **Git only when asked.** Don't commit, push, open pull requests or switch branches unless the user asked for that in this conversation. If they did, commit only phases that passed verification.
5. **Ask first before anything destructive.** No force pushes, hard resets, history rewrites, deleting branches, or deleting files outside the plan's scope unless the user explicitly agrees.
6. **Stay in scope.** Note anything outside the plan that looks wrong, but don't fix it unasked.

## After each phase

Report in two or three lines: what changed (files), how it was verified, and the result.

## At the end

Run the plan's final verification phase, then summarize: what was done, what was verified and how, anything skipped or left for later, and whether anything was committed.

---
Adapted from the do skill in claude-mem 17.0.2 (thedotmack/claude-mem, Copyright 2026 Alex Newman, Apache License 2.0).
Changed: rewritten; small phases are done directly instead of by several subagents per phase; no automatic commits or pushes (only when the user asks, and only verified phases); destructive git actions need the user's agreement.
