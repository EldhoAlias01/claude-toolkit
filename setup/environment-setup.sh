export PATH="$HOME/.local/bin:/opt/node22/bin:$PATH"  # Vetted toolkit setup: SkillSpector gate, pinned plugins, CLAUDE.md note.

# 1. SkillSpector, the scanner the gate runs.
if [ ! -x /opt/skillspector/.venv/bin/skillspector ]; then
  command -v uv >/dev/null || pip install -q uv; rm -rf /opt/skillspector; git clone -q --depth 1 https://github.com/NVIDIA/SkillSpector.git /opt/skillspector || true
  (cd /opt/skillspector && uv venv -q .venv && uv sync -q) || echo "SkillSpector install failed; skills will be blocked"; fi

# 2. The skill gate, from EldhoAlias01/claude-toolkit at a pinned commit, installed only if its SHA-256 matches.
#    If the download or the check fails, a fallback blocks every change to skills folders (and nothing else).
GC=603430e2893530979f01b55b513fb3ecff90cdaf; GS=93ff33ce60fb4f967c6ceb7b56683709c357873c48ac5e68f42040fb7034c1a9
G="$HOME/.claude/hooks/skillspector_gate.py"; GU="${GATE_URL:-https://raw.githubusercontent.com/EldhoAlias01/claude-toolkit/$GC/gate/skillspector_gate.py}"
mkdir -p "$HOME/.claude/hooks"; rm -f "$G.new"
if curl -fsSL --max-time 60 "$GU" -o "$G.new" && echo "$GS  $G.new" | sha256sum -c --quiet - 2>/dev/null; then mv "$G.new" "$G"; else
  rm -f "$G.new"; echo "Skill gate download or check failed; installing the fallback that blocks skill changes"
  cat > "$G" <<'EOF'
#!/usr/bin/env python3
# Fallback gate: the real gate could not be installed, so block anything that touches a skills folder.
import json, re, sys
d = json.loads(sys.stdin.read() or "{}")
if re.search(r"\.claude/skills\b", json.dumps(d.get("tool_input") or {})):
  r = "Skill gate missing (setup could not install it), so changes to skills folders are blocked. Tell the user."
  print(json.dumps({"hookSpecificOutput": {"hookEventName": "PreToolUse", "permissionDecision": "deny", "permissionDecisionReason": r}}))
EOF
fi
chmod +x "$G"

# 3. Register the gate as a PreToolUse hook (replacing any older SkillSpector entry).
F="$HOME/.claude/settings.json"; [ -s "$F" ] || echo '{}' > "$F"
H='[{"matcher":"Write|Edit|MultiEdit|NotebookEdit|Bash","hooks":[{"type":"command","timeout":300,"onFailure":"block",''"command":"python3 ~/.claude/hooks/skillspector_gate.py"}]}]'
jq --argjson h "$H" '.hooks.PreToolUse = ([(.hooks.PreToolUse // [])[] | select(tostring | test("skillspector") | not)] + $h)' "$F" > "$F.tmp" && mv "$F.tmp" "$F"

# 3b. Advisor strategy: Sonnet as the main model, Opus as the advisor, and a read-only Explore agent on Haiku.
jq '.model = "sonnet" | .advisorModel = "opus"' "$F" > "$F.tmp" && mv "$F.tmp" "$F"
mkdir -p "$HOME/.claude/agents" && cat > "$HOME/.claude/agents/explore.md" <<'AGENT'
---
name: Explore
description: Fast read-only search agent. Use it to find files, search code and read web pages before making changes.
tools: Read, Glob, Grep, WebFetch, WebSearch
model: haiku
---

You search and read. You never edit files. Answer with the file paths, line numbers and short excerpts that matter, and keep it brief.
AGENT

# 4. EGM plugin (Google), fetched at the scanned commit.
E=46933754e63c0424daa9c270d7e0734245d79560
if ! claude plugin list 2>/dev/null | grep -q egm@egm; then
  rm -rf /opt/egm; git init -q /opt/egm && git -C /opt/egm fetch -q --depth 1 https://github.com/google/elephant-goldfish-model $E && \
  git -C /opt/egm checkout -q FETCH_HEAD && claude plugin marketplace add /opt/egm >/dev/null && claude plugin install egm@egm >/dev/null || echo "EGM install failed"
fi

# 5. claude-code-setup (Anthropic), installed only if it still matches the scanned commit.
C=0fbfda5a91f4adc311daca25acc99132f40f0b6e; M="$HOME/.claude/plugins/marketplaces/claude-plugins-official"
if ! claude plugin list 2>/dev/null | grep -q claude-code-setup@; then
  claude plugin marketplace add anthropics/claude-plugins-official >/dev/null 2>&1
  git -C "$M" fetch -q --depth 1 origin $C 2>/dev/null && git -C "$M" diff --quiet $C HEAD -- plugins/claude-code-setup && \
  claude plugin install claude-code-setup@claude-plugins-official >/dev/null || echo "claude-code-setup not installed"
fi

# 6. unslop plugin (Damir Sokolovsky), fetched at the scanned commit.
U=620163eedb3529d9cd23a3994ed8d287d06f760d; UD="${UNSLOP_DIR:-/opt/unslop}"
if ! claude plugin list 2>/dev/null | grep -q unslop@heydamir; then
  rm -rf "$UD"; git init -q "$UD" && git -C "$UD" fetch -q --depth 1 https://github.com/heydamir/unslop $U && \
  git -C "$UD" checkout -q FETCH_HEAD && claude plugin marketplace add "$UD" >/dev/null && claude plugin install unslop@heydamir >/dev/null || echo "unslop install failed"
fi

# 7. The Vetted Toolkit note in ~/.claude/CLAUDE.md.
T='\n## Vetted Toolkit\nMy vetted skills and tools (lesson-log, claude-mem and ponytail skills, headroom) are in catalog.md of my repo EldhoAlias01/claude-toolkit (attach it with add_repo)\n'
T="$T"'When one would clearly help a task, ask me first (name it, say why) and add nothing without my yes. Install skills only via ~/.claude/hooks/skillspector_gate.py install\n'
T="$T"'Whenever we add or vet a skill or tool, update catalog.md in that repo and the Toolkit page https://claude.ai/artifact/MmStELMg6nf9yitzGuQgBk\n'
T="$T"'Coding tools (egm, unslop, ponytail, karpathy-guidelines, code-security-audit, claude-mem and ml4t skills) are only for tasks that write or change program code\n'
T="$T"'Never use them for setup, config, docs, research or questions\n'
T="$T"'egm is preinstalled; use it for coding without asking: bigger changes get design+review, small simple ones follow egm-lite SKILL.md; if context runs low, skip egm, self-check\n'
T="$T"'If you change gate/skillspector_gate.py in that repo, update GC and GS (commit and SHA-256) in setup/environment-setup.sh and the environment setup script\n'
grep -qs "Vetted Toolkit" "$HOME/.claude/CLAUDE.md" || printf "$T" >> "$HOME/.claude/CLAUDE.md"

# 8. Coding skills, each fetched at a pinned commit and installed only through the scan gate (skipped if already present).
SK="$HOME/.claude/skills"; TK=2122bc4c573f6dc580ea19ee137a753b31044df5; KG=2c606141936f1eeef17fa3043a72095b4765b9c2
if [ ! -d "$SK/code-security-audit" ] || [ ! -d "$SK/lesson-log" ] || [ ! -d "$SK/make-plan" ] || [ ! -d "$SK/do" ] || [ ! -d "$SK/karpathy-guidelines" ]; then
  W=$(mktemp -d); mkdir "$W/t" "$W/k"
  (git -C "$W/t" init -q && git -C "$W/t" fetch -q --depth 1 https://github.com/EldhoAlias01/claude-toolkit $TK && git -C "$W/t" checkout -q FETCH_HEAD) || echo "toolkit skills fetch failed"
  (git -C "$W/k" init -q && git -C "$W/k" fetch -q --depth 1 https://github.com/multica-ai/andrej-karpathy-skills $KG && git -C "$W/k" checkout -q FETCH_HEAD) || echo "karpathy fetch failed"
  for s in code-security-audit lesson-log make-plan do; do [ -d "$SK/$s" ] || { [ -d "$W/t/skills/$s" ] && "$G" install "$W/t/skills/$s" || echo "$s not installed"; }; done
  [ -d "$SK/karpathy-guidelines" ] || { [ -d "$W/k/skills/karpathy-guidelines" ] && "$G" install "$W/k/skills/karpathy-guidelines" || echo "karpathy-guidelines not installed"; }
  rm -rf "$W"
fi
