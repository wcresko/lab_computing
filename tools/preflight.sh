#!/bin/bash
# =============================================================================
# tools/preflight.sh - static checks on the handbook, before a commit or a PR.
#
# In plain words:
#   Checks the site's sources (shell and Python syntax, the generated glossary,
#   bash-block formatting, shellcheck) and, when docs/ has been rendered, that
#   every internal link resolves. No Quarto needed for the first four.
#
# Run from anywhere:   bash tools/preflight.sh
# 1. bash -n on every shell file;  python -m py_compile on every .py file
# 2. reference/_glossary.md is current (tools/glossary_build.py --check)
# 3. bash blocks on the site have a blank line between commands (format_code_blocks.py --check)
# 4. shellcheck (warning level) on every shell file, when installed
# 5. VERSION, _variables.yml and CHANGELOG.md agree on the version
# 6. every internal link of the last render resolves (tools/check_links.py docs), when docs/ exists
# 7. (informational) the files shared with ../lab_rnaseq_atacseq match (tools/shared_files.py)
# Exit 1 on any failure.
# =============================================================================
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
fail=0
ok()  { echo "  ok    $1"; }
bad() { echo "  FAIL  $1"; fail=1; }

echo "== 1. shell and Python syntax"
for f in tools/*.sh; do bash -n "$f" 2>/dev/null && ok "$f" || bad "$f (bash -n)"; done
for f in tools/*.py; do PYTHONDONTWRITEBYTECODE=1 python3 -I -B -m py_compile "$f" 2>/dev/null && ok "$f" || bad "$f (py_compile)"; done

echo "== 2. generated glossary is current"
if python3 -I tools/glossary_build.py --check; then ok "reference/_glossary.md matches config/glossary.tsv"; else bad "run: python3 tools/glossary_build.py --site core --out reference/_glossary.md"; fi

echo "== 3. bash code blocks are formatted"
if python3 -I tools/format_code_blocks.py --check >/tmp/codeblocks_check.txt 2>&1; then ok "every bash block has a blank line between commands"; else sed 's/^/  /' /tmp/codeblocks_check.txt; bad "run: python3 tools/format_code_blocks.py"; fi

echo "== 4. shellcheck"
if command -v shellcheck >/dev/null 2>&1; then
  if shellcheck -S warning tools/*.sh >/tmp/shellcheck_out.txt 2>&1; then ok "no warnings"; else head -40 /tmp/shellcheck_out.txt | sed 's/^/  /'; bad "shellcheck warnings"; fi
else echo "  (shellcheck not on PATH: skipped)"; fi

echo "== 5. version agreement"
v=$(tr -d '[:space:]' < VERSION)
vy=$(grep -E '^version:' _variables.yml | sed -E 's/.*"([^"]+)".*/\1/')
[ "$v" = "$vy" ] && ok "_variables.yml version $vy" || bad "_variables.yml version '$vy' != VERSION '$v'"
grep -qE "^## \[$v\]" CHANGELOG.md && ok "CHANGELOG.md has a [$v] entry" || bad "CHANGELOG.md has no '## [$v]' entry"

echo "== 6. links in the last render"
if [ -d docs ] && [ -e docs/index.html ]; then
  if python3 -I tools/check_links.py docs >/tmp/links_out.txt 2>&1; then ok "$(head -1 /tmp/links_out.txt)"; else sed 's/^/  /' /tmp/links_out.txt | head -40; bad "broken links in docs/ (re-render, then fix)"; fi
  python3 -I tools/anchors.py docs | sed 's/^/  /'
else echo "  (docs/ not rendered: skipped)"; fi

echo "== 7. files shared with the analysis repository (informational)"
if [ -d ../lab_rnaseq_atacseq ]; then python3 -I tools/shared_files.py --check ../lab_rnaseq_atacseq | sed 's/^/  /' || echo "  (differences above: run tools/shared_files.py --sync ../lab_rnaseq_atacseq when ready)"
else echo "  (../lab_rnaseq_atacseq not checked out next to this repository: skipped)"; fi

echo "== 8. glossary links and page reviews (informational)"
gl=$(python3 -I tools/glossary_links.py --check)
[ -z "$gl" ] && ok "first uses of key terms link to the glossary" || { echo "$gl" | sed 's/^/  unlinked: /'; echo "  (run python3 tools/glossary_links.py to add them)"; }
python3 -I - <<'PY'
import glob, re, datetime, zoneinfo
today = datetime.datetime.now(zoneinfo.ZoneInfo("America/Los_Angeles")).date()   # the lab's date, not UTC
cut = today - datetime.timedelta(days=365)
old = []
for p in sorted(glob.glob("*.qmd") + glob.glob("*/*.qmd")):
    if p.startswith("docs/"): continue
    m = re.search(r"^date:\s*\"?(\d{4}-\d{2}-\d{2})", open(p).read(), re.M)
    if not m: old.append(f"{p} (no date:)")
    elif datetime.date.fromisoformat(m.group(1)) > today: old.append(f"{p} (review date {m.group(1)} is in the future)")
    elif datetime.date.fromisoformat(m.group(1)) < cut: old.append(f"{p} (reviewed {m.group(1)})")
print("  every page reviewed in the last 12 months" if not old else "\n".join("  due for review: " + o for o in old))
PY

[ $fail -eq 0 ] && echo "PREFLIGHT OK" || { echo "PREFLIGHT FAILED (see FAIL lines)"; exit 1; }
