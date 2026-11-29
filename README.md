# claude-toolkit

My vetted Claude Code skills and tools, and the guard that keeps unvetted ones out.

## What's here

| Path | What it is |
|---|---|
| `catalog.md` | The list new Claude sessions read: what each tool is for, where it comes from, and what's blocked. |
| `skills/lesson-log/` | A skill that logs my corrections and turns repeated ones into skill improvements I approve. |
| `gate/skillspector_gate.py` | Claude Code hook that scans every skill with [SkillSpector](https://github.com/NVIDIA/SkillSpector) before it is added, and blocks anything with findings. Also an installer: `skillspector_gate.py install <dir \| .zip \| git URL \| SKILL.md>`. |
| `gate/tests/gate_cases.py` | 33 allow/block cases for the hook's shell-command check. |
| `setup/environment-setup.sh` | Copy of the setup script on my Default cloud environment: installs SkillSpector, downloads the gate from this repo at a pinned commit (checked by SHA-256), installs the pinned plugins, and adds the Toolkit note to `~/.claude/CLAUDE.md`. |

## How it works in a new session

1. The environment setup script installs SkillSpector and the gate, and adds a short note to `~/.claude/CLAUDE.md`.
2. When a tool in `catalog.md` would help a task, Claude names it, says why, and asks before adding it.
3. Approved skills go in through the gate's installer, so they are scanned again on the way in.

## Rules

- Any SkillSpector finding blocks a skill unless I make an explicit exception.
- Pin versions: record the exact version or commit that was scanned.
- The setup script on the environment must stay under 100 lines; this repo's copy is the reference.
- This repo is public so the setup script can download the gate. The script pins the gate to a commit and checks its SHA-256, so a later change here can't replace the gate in new sessions unnoticed. If the download or check fails, a fallback blocks all changes to skills folders.

## Updating the gate

1. Change `gate/skillspector_gate.py` and keep `python3 gate/tests/gate_cases.py gate/skillspector_gate.py` passing.
2. Commit and push, then put the new commit in `GC` and the file's `sha256sum` in `GS` in `setup/environment-setup.sh`.
3. Save the updated script to the environment.

## Testing the gate

```bash
python3 gate/tests/gate_cases.py gate/skillspector_gate.py
```
