# claude-toolkit

- Before committing a new or changed skill under `skills/`, scan it: `/opt/skillspector/.venv/bin/skillspector scan skills/<name> --no-llm --fail-on-findings`. Do not commit a skill with findings unless the user explicitly makes an exception.
- Keep `catalog.md` in sync with `skills/` and with what the user has approved. Record the scanned version or commit for every entry.
- Whenever a skill or tool is added or vetted, also update the Toolkit page https://claude.ai/artifact/MmStELMg6nf9yitzGuQgBk: read it with the Artifact tool first, add or change that tool's row, and republish its `catalog.md` from this repo's copy so both match.
- After changing `gate/skillspector_gate.py`, run `python3 gate/tests/gate_cases.py gate/skillspector_gate.py` and keep all cases passing. Then commit and push it, and set `GC` (that commit) and `GS` (the file's SHA-256) in `setup/environment-setup.sh`; new sessions only install a gate that matches both.
- This repo is public. Never commit secrets, personal details or anything the user hasn't approved for publishing.
- `setup/environment-setup.sh` mirrors the Default environment's setup script, which is limited to 100 lines of at most 200 characters. Check both limits before saving it to the environment.
