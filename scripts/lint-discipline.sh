#!/usr/bin/env bash
# lint-discipline.sh — enforce the discipline line budget and structural rules.
# Usage: ./scripts/lint-discipline.sh <workspace-dir>
# Exit: 0 clean | 1 violations | 2 bad args
#
# This script must be able to fail. Test it: see --selftest.
set -uo pipefail

TARGET="${1:-}"
if [ -z "$TARGET" ] || [ ! -d "$TARGET" ]; then
  echo "usage: lint-discipline.sh <workspace-dir> [--selftest]" >&2
  exit 2
fi

BUDGET=145
if [ -f "$TARGET/.discipline-budget" ]; then
  BUDGET="$(tr -dc '0-9' < "$TARGET/.discipline-budget")"
  [ -n "$BUDGET" ] || BUDGET=145
fi

DISC="$TARGET/DISCIPLINE.md"
FAIL=0

fail() { echo "  VIOLATION: $*"; FAIL=1; }
ok()   { echo "  ok: $*"; }

echo "== discipline lint: $TARGET =="

if [ ! -f "$DISC" ]; then
  echo "  VIOLATION: DISCIPLINE.md not found" >&2
  exit 1
fi

LINES="$(wc -l < "$DISC" | tr -d ' ')"
echo "-- budget --"
if [ "$LINES" -le "$BUDGET" ]; then
  ok "DISCIPLINE.md: $LINES lines, budget $BUDGET"
else
  fail "DISCIPLINE.md: $LINES lines, budget $BUDGET (over by $((LINES - BUDGET)))"
  echo "         resolve: split a topic out first, then merge, then retire disproven."
  echo "         do not delete rules merely to hit the number."
fi

echo "-- structure --"
for d in experience knowledge procedure; do
  if [ -d "$TARGET/$d" ]; then
    ok "layer present: $d/"
  else
    fail "missing layer directory: $d/"
  fi
done

echo "-- experience cases --"
CASE_BAD=0
for f in "$TARGET"/experience/*.md; do
  [ -e "$f" ] || continue
  base="$(basename "$f")"
  case "$base" in _TEMPLATE.md|CASE-TEMPLATE.md) continue ;; esac
  if ! printf '%s' "$base" | grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2}-'; then
    fail "case not date-prefixed: experience/$base"
    CASE_BAD=1
  fi
done
[ "$CASE_BAD" -eq 0 ] && ok "all cases date-prefixed"

echo "-- knowledge entries --"
KN_BAD=0
for f in "$TARGET"/knowledge/*.md; do
  [ -e "$f" ] || continue
  base="$(basename "$f")"
  case "$base" in _TEMPLATE.md|ENTRY-TEMPLATE.md) continue ;; esac
  if [ -z "$(grep -l '^\*\*Scope:\*\*' "$f" 2>/dev/null)" ]; then
    fail "knowledge entry missing **Scope:** line: knowledge/$base"
    KN_BAD=1
  fi
done
[ "$KN_BAD" -eq 0 ] && ok "all knowledge entries state a scope"

echo "-- forbidden patterns --"
SECRET_HITS=0
if command -v grep >/dev/null 2>&1; then
  while IFS= read -r hit; do
    [ -n "$hit" ] || continue
    fail "possible secret: $hit"
    SECRET_HITS=1
  done < <(grep -rEn --include='*.md' --include='*.sh' \
      'ghp_[A-Za-z0-9]{16,}|gho_[A-Za-z0-9]{16,}|github_pat_|sk-[A-Za-z0-9]{20,}|AKIA[0-9A-Z]{16}|BEGIN [A-Z ]*PRIVATE KEY|/Users/[A-Za-z0-9._-]+/|/home/[A-Za-z0-9._-]+/' \
      "$TARGET" 2>/dev/null || true)
fi
[ "$SECRET_HITS" -eq 0 ] && ok "no credential or absolute-home-path patterns"

echo
if [ "$FAIL" -eq 0 ]; then
  echo "RESULT: clean"
  exit 0
fi
echo "RESULT: $LINES/$BUDGET lines, violations found"
exit 1
