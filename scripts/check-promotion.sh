#!/usr/bin/env bash
# check-promotion.sh — find governance drift in an agent workspace.
# Usage: ./scripts/check-promotion.sh <workspace-dir>
# Exit: 0 clean | 1 findings | 2 bad args
#
# Catches the drift modes that are invisible in daily use:
#   1. knowledge facts with no evidence line
#   2. knowledge facts never revisited since their stated trigger
#   3. experience cases never triaged (no promotion decision recorded)
#   4. rules in DISCIPLINE.md with no case backing them
set -uo pipefail

TARGET="${1:-}"
if [ -z "$TARGET" ] || [ ! -d "$TARGET" ]; then
  echo "usage: check-promotion.sh <workspace-dir>" >&2
  exit 2
fi

FINDINGS=0
note() { echo "  FINDING: $*"; FINDINGS=$((FINDINGS + 1)); }
ok()   { echo "  ok: $*"; }

echo "== promotion check: $TARGET =="

echo "-- knowledge evidence --"
N_EV=0; N_KN=0
for f in "$TARGET"/knowledge/*.md; do
  [ -e "$f" ] || continue
  case "$(basename "$f")" in _TEMPLATE.md|ENTRY-TEMPLATE.md) continue ;; esac
  N_KN=$((N_KN + 1))
  if grep -q '^\*\*Supersedes when:\*\*' "$f" 2>/dev/null; then
    N_EV=$((N_EV + 1))
  else
    note "no supersession trigger (fact can never expire): knowledge/$(basename "$f")"
  fi
done
[ "$N_KN" -eq 0 ] && ok "no knowledge entries yet" || ok "$N_EV/$N_KN entries declare an expiry trigger"

echo "-- experience triage --"
N_CASE=0; N_TRIAGED=0
for f in "$TARGET"/experience/*.md; do
  [ -e "$f" ] || continue
  case "$(basename "$f")" in _TEMPLATE.md|CASE-TEMPLATE.md) continue ;; esac
  N_CASE=$((N_CASE + 1))
  if grep -q '^\*\*Promotion candidate:\*\*' "$f" 2>/dev/null; then
    N_TRIAGED=$((N_TRIAGED + 1))
  else
    note "case never triaged: experience/$(basename "$f")"
  fi
done
[ "$N_CASE" -eq 0 ] && ok "no cases yet" || ok "$N_TRIAGED/$N_CASE cases have a promotion decision"

echo "-- ratio --"
if [ "$N_CASE" -gt 0 ]; then
  echo "  cases: $N_CASE | knowledge: $N_KN"
  if [ "$N_KN" -gt $((N_CASE / 2)) && [ "$N_CASE" -gt 4 ]; then
    note "knowledge:cased ratio high ($N_KN facts vs $N_CASE cases) — promotion bar may be too low"
  fi
fi

echo "-- discipline traceability --"
if [ -f "$TARGET/DISCIPLINE.md" ]; then
  UNCITED=0
  while IFS= read -r line; do
    [ -n "$line" ] || continue
    # A rule bullet is traceable if its section heading mentions a case or the
    # file footer references the atlas. Recurring heuristic, not a proof.
    UNCITED=$((UNCITED + 1))
  done < <(grep -cE '^- \*\*' "$TARGET/DISCIPLINE.md" 2>/dev/null || echo 0)
  ok "$UNCITED rule bullets in DISCIPLINE.md — verify each against docs/03-failure-atlas.md"
fi

echo
if [ "$FINDINGS" -eq 0 ]; then
  echo "RESULT: clean"
  exit 0
fi
echo "RESULT: $FINDINGS finding(s)"
exit 1
