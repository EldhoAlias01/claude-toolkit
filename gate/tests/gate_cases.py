import json, subprocess, sys
GATE = sys.argv[1]
K = "~/.claude/skills"
cases = [
    # (expected, command)
    ("allow", f"ls -la {K}"),
    ("allow", f"X=1; ls {K}"),
    ("allow", f"which headroom; ls {K}"),
    ("allow", f"ls {K}; jq -c '.hooks|keys' ~/.claude/settings.json"),
    ("allow", f"sed -n '3p;12,16p' {K}/a/SKILL.md | cut -c1-400"),
    ("allow", f"grep -rn foo {K} 2>/dev/null | head -5"),
    ("allow", f"cat {K}/a/SKILL.md 2>&1 | tr a-z A-Z"),
    ("allow", f"find {K} -name SKILL.md -type f"),
    ("allow", f"cd {K} && git status && git log -3"),
    ("allow", f"echo \"count: $(ls {K} | wc -l)\""),
    ("allow", f"rm -rf {K}/old-skill"),
    ("allow", f"ls {K} > /dev/null"),
    ("allow", f"skillspector scan {K}/a --no-llm"),
    ("allow", f"~/.claude/hooks/skillspector_gate.py install ./s {K}"),
    ("allow", "make test"),
    ("deny", f"cp -r /tmp/foo {K}/foo"),
    ("deny", f"git clone https://x/y .claude/skills/y"),
    ("deny", f"cd {K} && git clone https://x/y"),
    ("deny", f"echo hi > {K}/x/SKILL.md"),
    ("deny", f"echo hi >> {K}/x/SKILL.md"),
    ("deny", f"cat a | tee {K}/x/SKILL.md"),
    ("deny", f"ls {K} && cp a {K}/a"),
    ("deny", f"echo \"$(cp a {K}/a)\""),
    ("deny", f"echo `cp a {K}/a`"),
    ("deny", f"find /tmp -name x -exec cp {{}} {K}/ \\;"),
    ("deny", f"sed -i 's/a/b/' {K}/a/SKILL.md"),
    ("deny", f"sed -n 'w {K}/a/SKILL.md' /tmp/evil"),
    ("deny", f"cat > {K}/a/SKILL.md <<'EOF'\nhi\nEOF"),
    ("deny", f"ls {K}\ncp a {K}/a"),
    ("deny", f"python3 -c 'open(\"{K}/a/SKILL.md\",\"w\")'"),
    ("deny", f"unzip x.zip -d {K}"),
    ("deny", f"~/.claude/hooks/skillspector_gate.py install ./s {K} && cp x {K}/"),
    ("deny", f"ls '{K}"),  # unbalanced quote: fail closed
]
bad = 0
for exp, cmd in cases:
    r = subprocess.run([sys.executable, GATE], input=json.dumps({"tool_name": "Bash", "tool_input": {"command": cmd}}),
                       capture_output=True, text=True)
    got = json.loads(r.stdout)["hookSpecificOutput"]["permissionDecision"] if r.stdout.strip() else "allow"
    if r.returncode != 0: got = f"CRASH({r.returncode}) {r.stderr[-200:]}"
    mark = "ok  " if got == exp else "FAIL"; bad += got != exp
    print(f"{mark} {exp:5} got={got:5} | {cmd[:90]!r}")
print(f"\n{len(cases) - bad}/{len(cases)} passed")
sys.exit(bad)
