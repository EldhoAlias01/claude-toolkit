---
name: make-plan
description: Write a phased implementation plan for a larger, multi-step coding change, grounded in the project's real code and documentation. Use when the user asks to plan a feature or a multi-phase change, or when the build skill calls it. Small changes don't need a plan; just make them.
allowed-tools: Read, Glob, Grep, Write, Agent
---

# Make Plan

Write a plan that someone, or a fresh session, can carry out phase by phase without the original conversation. Only for tasks that write or change program code.

## Before you start

- If the change is small (one or two files, one obvious approach), say a plan isn't needed and stop.
- If an EGM design document already exists for this work, build the plan on it instead of repeating the design.

## Phase 0: discovery

Find out what actually exists before planning anything.
- Use the Explore agent (or Read, Glob and Grep directly for a small codebase) to find the relevant files, existing patterns, and the real functions and APIs the change will use.
- Every finding needs a source: a file path and line, or a documentation page. Drop anything you can't point to.
- Write a short "Allowed APIs" list (what exists, with sources) and an "Avoid" list (things that look plausible but don't exist, or are deprecated).

## Write the plan

Save it to `plans/<short-name>.md` in the project (create the folder if needed), with:

1. **Primary goal:** one or two sentences on the user-visible outcome, so a reader knows what "done" looks like.
2. **Phases,** each with:
   - **Serves the goal by:** one line. If you can't write it honestly, cut the phase.
   - **What to change:** concrete files and steps, copying existing patterns from the code or docs rather than inventing new ones.
   - **References:** the files, lines or docs to follow.
   - **Verify:** how to prove the phase worked (a test, a command and its expected output, a check).
   - **Don't:** the specific mistakes to avoid in this phase.
3. **Final phase, verification:** run the tests, check every phase's result against the goal, and look for the "Don't" items.
4. **Not now:** anything deliberately left out.

Keep phases small enough to finish and verify one at a time.

## Show it to the user

After saving the file, reply with:

- **Goal:** one sentence.
- **Now:** the current state, one sentence.
- **Approach:** the design, one sentence.
- **Steps:** one line per phase, ending with the verification phase.
- **Not now:** one line.

Then ask whether to carry it out (the `do` skill) or change it. Don't start the work without a yes.

---
Adapted from the make-plan skill in claude-mem 17.0.2 (thedotmack/claude-mem, Copyright 2026 Alex Newman, Apache License 2.0).
Changed: rewritten and shortened; discovery uses the Explore agent or direct reads instead of several subagents; skips small changes and reuses EGM designs; plain summary format; asks before carrying out the plan.
