#!/usr/bin/env bash
# check-staleness.sh — the check that makes `lastReviewed` mean something.
#
# Usage:
#   ./scripts/check-staleness.sh <workspace-dir> [--days N]
#
# A lastReviewed field that no script reads is decoration. This turns it into
# a constraint: any entry not reviewed within N days (default 90) is reported.
#
# Prints the AGE, not a boolean. A number invites the question "why hasn't this
# been looked at"; a green checkbox does not.
#
# Exit: 0 all fresh | 1 stale or missing | 2 bad args
set -uo pipefail

TARGET="${1:-}"
DAYS=90
shift || true
while [ $# -gt 0 ]; do
  case "$1" in
    --days) DAYS="${2:-90}"; shift 2 ;;
    *) shift ;;
  esac
done

if [ -z "$TARGET" ] || [ ! -d "$TARGET" ]; then
  echo "usage: check-staleness.sh <workspace-dir> [--days N]" >&2
  exit 2
fi

NOW="$(date +%s)"
STALE=0
MISSING=0
FRESH=0

to_epoch() {
  # macOS then GNU
  date -j -f "%Y-%m-%d" "$1" +%s 2>/dev/null || date -d "$1" +%s 2>/dev/null || echo ""
}

echo "== staleness check: $TARGET (window: ${DAYS} days) =="

for d in experience knowledge procedure; do
  [ -d "$TARGET/$d" ] || continue
  for f in "$TARGET/$d"/*.md; do
    [ -e "$f" ] || continue
    case "$(basename "$f")" in _TEMPLATE.md|*-TEMPLATE.md) continue ;; esac

    rel="$d/$(basename "$f")"

    # Prefer an explicit lastReviewed; fall back to last real run, then filename date.
    raw="$(grep -m1 -E '^\*?\*?(lastReviewed|Last real run|Verified):' "$f" 2>/dev/null | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}')"
    if [ -z "$raw" ]; then
      raw="$(printf '%s' "$(basename "$f")" | grep -oE '^[0-9]{4}-[0-9]{2}-[0-9]{2}')"
    fi

    if [ -z "$raw" ]; then
      echo "  MISSING date: $rel"
      MISSING=$((MISSING + 1))
      continue
    fi

    ep="$(to_epoch "$raw")"
    if [ -z "$ep" ]; then
      echo "  UNPARSED date ($raw): $rel"
      MISSING=$((MISSING + 1))
      continue
    fi

    age=$(( (NOW - ep) / 86400 ))
    if [ "$age" -gt "$DAYS" ]; then
      echo "  STALE (${age} days, dated $raw): $rel"
      STALE=$((STALE + 1))
    else
      FRESH=$((FRESH + 1))
    fi
  done
done

echo
echo "fresh: $FRESH | stale: $STALE | missing date: $MISSING"

if [ $((STALE + MISSING)) -eq 0 ]; then
  echo "RESULT: clean"
  exit 0
fi
echo "RESULT: $((STALE + MISSING)) need attention"
echo "  rule: an entry not reviewed in ${DAYS} days is either re-dated or retired."
echo "  re-dating without re-reading is the only way to defeat this check."
exit 1
