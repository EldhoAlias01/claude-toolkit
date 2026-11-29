export PATH="$HOME/.local/bin:/opt/node22/bin:$PATH"  # SkillSpector skill gate: every skill is scanned before it is added; any finding blocks it.
if [ ! -x /opt/skillspector/.venv/bin/skillspector ]; then
  command -v uv >/dev/null || pip install -q uv; rm -rf /opt/skillspector; git clone -q --depth 1 https://github.com/NVIDIA/SkillSpector.git /opt/skillspector || true
  (cd /opt/skillspector && uv venv -q .venv && uv sync -q) || echo "SkillSpector install failed; skills will be blocked"; fi
mkdir -p "$HOME/.claude/hooks" && cat > "$HOME/.claude/hooks/skillspector_gate.py" <<'EOF'
#!/usr/bin/env python3
import json, os, re, shlex, shutil, subprocess, sys, tempfile
SS, ME = os.environ.get("SKILLSPECTOR_BIN", "/opt/skillspector/.venv/bin/skillspector"), os.path.abspath(__file__)
SKRE = re.compile(r"^(.*?/\.claude/skills)/([^/]+)(/.+)$")
RO = set("ls cat head tail find grep egrep rg stat wc tree file du df diff cmp realpath readlink test [ true false cd pwd rm rmdir jq echo "
         "printf ps sort uniq cut tr which type basename dirname nl column sha256sum md5sum date id whoami uname sed git".split())
GIT_RO, BAD_FIND = set("status log diff show ls-files rev-parse branch remote blame".split()), {"-exec", "-execdir", "-delete", "-ok", "-fprint", "-fls"}
def out(d, w): print(json.dumps({"hookSpecificOutput": {"hookEventName": "PreToolUse", "permissionDecision": d, "permissionDecisionReason": w}, "systemMessage": w.splitlines()[0]})); sys.exit(0)
def scan(path):
  if not os.path.exists(SS): return False, f"SkillSpector not found at {SS}; refusing to add skill unscanned."
  rep = tempfile.mktemp(suffix=".json"); llm = [] if os.environ.get("SKILLSPECTOR_PROVIDER") else ["--no-llm"]
  cmd = [SS, "scan", path, "--fail-on-findings", "--format", "json", "-o", rep] + llm
  try: p = subprocess.run(cmd, capture_output=True, text=True, timeout=280)
  except subprocess.TimeoutExpired: return False, "SkillSpector scan timed out; refusing to add skill unscanned."
  d = json.load(open(rep)) if os.path.exists(rep) and os.path.getsize(rep) else None; os.path.exists(rep) and os.unlink(rep)
  if d is None: return False, f"SkillSpector scan failed (exit {p.returncode}); blocked.\n{(p.stderr or p.stdout)[-500:]}"
  iss, ra = d.get("issues") or [], d.get("risk_assessment") or {}
  if p.returncode == 0 and not iss: return True, "SkillSpector: no issues found."
  L = [f"SkillSpector blocked this skill: {len(iss)} issue(s), risk {ra.get('score')} {ra.get('severity')}."]
  L += [f"- [{i.get('severity')}] {i.get('id')} {i.get('pattern') or i.get('category')} @ {(i.get('location') or {}).get('file')}:"
        f"{(i.get('location') or {}).get('start_line')} -- {(i.get('explanation') or '')[:150]}" for i in iss[:12]]
  return False, "\n".join(L + ["Per the user's standing rule, do NOT add this skill. Report the findings."])
def staged(tool, ti):
  m = SKRE.match(os.path.abspath(os.path.expanduser(ti.get("file_path") or ti.get("notebook_path") or ""))); m or sys.exit(0)
  root, name, rest = m.groups(); tmp = tempfile.mkdtemp(); st = os.path.join(tmp, name)
  try:
    src = os.path.join(root, name); shutil.copytree(src, st, symlinks=True) if os.path.isdir(src) else os.makedirs(st)
    t = st + rest; os.makedirs(os.path.dirname(t), exist_ok=True)
    if tool == "Write": open(t, "w").write(ti.get("content", ""))
    elif tool in ("Edit", "MultiEdit"):
      s = open(t).read() if os.path.exists(t) else ""
      for e in (ti.get("edits") or []) if tool == "MultiEdit" else [ti]:
        s = s.replace(e.get("old_string", ""), e.get("new_string", ""), -1 if e.get("replace_all") else 1)
      open(t, "w").write(s)
    else: out("deny", f"{tool} into a skills folder is not supported by the SkillSpector gate.")
    if not any(os.path.exists(os.path.join(st, f)) for f in ("SKILL.md", "skill.md")): sys.exit(0)
    ok, msg = scan(st)
  finally: shutil.rmtree(tmp, ignore_errors=True)
  out("allow", f"SkillSpector scanned skill '{name}': no issues found.") if ok else out("deny", msg)
def ro_ok(cmd, depth=0):
  if depth > 3 or any(not ro_ok(a or b, depth + 1) for a, b in re.findall(r"\$\(([^()]*)\)|`([^`]*)`", cmd)): return False
  try: lx = shlex.shlex(cmd.replace("\n", " ; "), posix=True, punctuation_chars=True); lx.whitespace_split = True; t = list(lx); segs, seg, i = [], [], 0
  except ValueError: return False
  while i < len(t):
    x, nxt = t[i], (t[i + 1] if i + 1 < len(t) else ""); i += 1
    if x in (">", ">>", "&>", "&>>") and nxt == "/dev/null" or x in ("<", "<<<", ">&", "<&"): i += 1; continue
    if "<" in x or ">" in x: return False  # any other redirect may write a file
    if set(x) <= set(";&|()"): segs.append(seg); seg = []
    else: seg.append(x)
  for w in segs + [seg]:
    w = [a for a in w if not re.match(r"^[A-Za-z_]\w*=", a)]; h = os.path.basename(w[0]) if w else "true"
    if h not in RO or h == "find" and BAD_FIND & set(w) or h == "git" and w[1:2] and w[1] not in GIT_RO: return False
    if h == "sed" and any(a.startswith(("-i", "--in-place")) or re.search(r"(^|[;}])\s*[wW]\s", a) for a in w[1:]): return False
  return True
def bash(cmd):
  if not re.search(r"\.claude/skills\b", cmd) or ro_ok(cmd): sys.exit(0)
  a = [] if re.search(r"[;&|`$<>()\n'\"]", cmd) else cmd.split()
  if a and (os.path.basename(a[0]) == "skillspector" or os.path.basename(a[0]) == "skillspector_gate.py" and a[1:2] == ["install"]): sys.exit(0)
  out("deny", f"Blocked: this command may add files to a skills folder without a SkillSpector scan. Install skills with:\n  {ME} install <dir|.zip|git URL|SKILL.md>")
def install(src, dest="~/.claude/skills"):
  w = tempfile.mkdtemp(); s = os.path.join(w, "src")
  try:
    if re.match(r"(https?://|git@)", src): subprocess.run(["git", "clone", "--depth", "1", "-q", src, s], check=True)
    elif src.endswith(".zip"): shutil.unpack_archive(src, s, "zip")
    elif src.endswith(".md"): os.makedirs(s); shutil.copy(src, os.path.join(s, "SKILL.md"))
    else: shutil.copytree(src, s, symlinks=True)
    shutil.rmtree(os.path.join(s, ".git"), ignore_errors=True)
    man = sorted((os.path.join(r, f) for r, _, fs in os.walk(s) for f in fs if f.lower() == "skill.md"), key=len)
    if not man or os.path.dirname(man[0]).count(os.sep) > s.count(os.sep) + 1: sys.exit(f"No SKILL.md in {src}")
    nm = re.search(r"^name:\s*['\"]?([\w.-]+)", open(man[0]).read(), re.M)
    name = nm.group(1) if nm else re.sub(r"\.(git|zip)$", "", os.path.basename(src.rstrip("/"))); name.strip(".") or sys.exit("No safe skill name.")
    print(f"Scanning '{name}' with SkillSpector..."); ok, msg = scan(os.path.dirname(man[0])); print(msg)
    if not ok: sys.exit(f"BLOCKED: skill '{name}' was NOT installed.")
    t = os.path.join(os.path.expanduser(dest), name); os.path.exists(t) and sys.exit(f"{t} already exists; not overwriting.")
    shutil.copytree(os.path.dirname(man[0]), t, symlinks=True); print(f"Installed '{name}' to {t}")
  finally: shutil.rmtree(w, ignore_errors=True)
if __name__ == "__main__":
  if sys.argv[1:2] == ["install"]: install(*sys.argv[2:4]); sys.exit(0)  # installer: skillspector_gate.py install <src> [skills dir]
  d = json.loads(sys.stdin.read() or "{}"); t, ti = d.get("tool_name", ""), d.get("tool_input") or {}
  t in ("Write", "Edit", "MultiEdit", "NotebookEdit") and staged(t, ti); t == "Bash" and bash(ti.get("command", ""))
EOF
chmod +x "$HOME/.claude/hooks/skillspector_gate.py"; F="$HOME/.claude/settings.json"; [ -s "$F" ] || echo '{}' > "$F"
H='[{"matcher":"Write|Edit|MultiEdit|NotebookEdit|Bash","hooks":[{"type":"command","timeout":300,"onFailure":"block",''"command":"python3 ~/.claude/hooks/skillspector_gate.py"}]}]'
jq --argjson h "$H" '.hooks.PreToolUse = ([(.hooks.PreToolUse // [])[] | select(tostring | test("skillspector") | not)] + $h)' "$F" > "$F.tmp" && mv "$F.tmp" "$F"
E=46933754e63c0424daa9c270d7e0734245d79560; claude plugin list 2>/dev/null | grep -q egm@egm || { rm -rf /opt/egm; git init -q /opt/egm && \
  git -C /opt/egm fetch -q --depth 1 https://github.com/google/elephant-goldfish-model $E && git -C /opt/egm checkout -q FETCH_HEAD && \
  claude plugin marketplace add /opt/egm >/dev/null && claude plugin install egm@egm >/dev/null || echo "EGM install failed"; }
C=0fbfda5a91f4adc311daca25acc99132f40f0b6e; M="$HOME/.claude/plugins/marketplaces/claude-plugins-official"; claude plugin list 2>/dev/null | grep -q claude-code-setup@ || \
  { claude plugin marketplace add anthropics/claude-plugins-official >/dev/null 2>&1; git -C "$M" fetch -q --depth 1 origin $C 2>/dev/null && \
  git -C "$M" diff --quiet $C HEAD -- plugins/claude-code-setup && claude plugin install claude-code-setup@claude-plugins-official >/dev/null || echo "claude-code-setup not installed"; }
T='\n## Vetted Toolkit\nMy vetted skills and tools (lesson-log, claude-mem and ponytail skills, headroom) are in catalog.md of my private repo EldhoAlias01/claude-toolkit (attach it with add_repo)\n'
T="$T"'When one would clearly help a task, ask me first (name it, say why) and add nothing without my yes. Install skills only via ~/.claude/hooks/skillspector_gate.py install\n'
T="$T"'Whenever we add or vet a skill or tool, update catalog.md in that repo and the Toolkit page https://claude.ai/artifact/MmStELMg6nf9yitzGuQgBk\n'
T="$T"'egm is preinstalled; use it for coding without asking: bigger changes get design+review, small simple ones follow egm-lite SKILL.md; if context runs low, skip egm, self-check\n'
grep -qs "Vetted Toolkit" "$HOME/.claude/CLAUDE.md" || printf "$T" >> "$HOME/.claude/CLAUDE.md"
