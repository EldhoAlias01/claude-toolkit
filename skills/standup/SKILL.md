---
name: standup
description: Read-only comparison of the user's git branches, worktrees or open pull requests that ends in one plan for consolidating the work. Use when the user asks for a standup, wants to compare branches, or needs to decide how to merge scattered work.
allowed-tools: Bash, Read, Glob, Grep
---

# Standup

Look at several lines of work side by side and recommend how to bring them together. This skill only reads. It never changes the repository.

## Allowed commands

Use Bash only for these read-only commands:
- `git worktree list`, `git branch -a`, `git log`, `git status`, `git show`, `git diff` (including `--stat`), `git merge-base`, `git merge-tree --write-tree` (checks for conflicts without touching any files)
- `gh pr list`, `gh pr view`, `gh pr diff` (skip pull requests if `gh` isn't available)

Never run checkout, switch, merge, rebase, commit, push, reset, stash, cherry-pick, branch deletion, or anything that writes files. Merging happens afterward, only if the user asks.

## 1. Pick what to compare

List the worktrees, local branches and open pull requests, with their last commit date and title. If the user didn't say which, suggest the ones active recently and ask. One or none isn't a standup; say so and stop.

## 2. One summary per branch

For each: what it changes (from the log and `diff --stat` against the main branch), whether it has uncommitted work, whether it is ahead of or behind main, and anything unfinished.

## 3. Find the overlaps

- Files changed in more than one branch.
- Real conflicts between pairs, using `git merge-tree --write-tree`.
- Work that duplicates or contradicts other work.

## 4. Recommend one plan

- **Target:** the branch to consolidate into, and why.
- **Order:** which branches to merge, in what order.
- **Conflicts:** how to resolve each one.
- **Drop:** anything that should be abandoned, with the reason.

Ask whether to carry the plan out. If yes, hand it to the `do` skill, which makes git changes only when the user has asked for them.

---
Adapted from the standup skill in claude-mem 17.0.2 (thedotmack/claude-mem, Copyright 2026 Alex Newman, Apache License 2.0).
Changed: rewritten as a single-agent, read-only review; removed the standup.mjs script, the shared ~/.claude-mem/STANDUP.md chat file and the per-branch agents; Bash limited to listed read-only git and gh commands.
