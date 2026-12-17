#!/usr/bin/env bash
# smoke.sh — prove each check can pass on a clean tree AND fail on a seeded violation.
# Usage: bash tests/smoke.sh
# Exit: 0 all assertions pass | 1 an assertion failed
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
PASS=0

ok()   { echo "ok   $*"; PASS=$((PASS + 1)); }
fail() { echo "FAIL $*" >&2; exit 1; }

run_ok() {
  local name="$1"; shift
  if "$@" >"$TMP/last.log" 2>&1; then ok "$name"; else cat "$TMP/last.log" >&2; fail "$name (expected exit 0)"; fi
}

run_fail() {
  local name="$1"; shift
  set +e
  "$@" >"$TMP/last.log" 2>&1
  local rc=$?
  set -e
  if [ "$rc" -ne 0 ]; then ok "$name (exit $rc)"; else cat "$TMP/last.log" >&2; fail "$name (expected non-zero exit)"; fi
}

new_ws() {
  local dir="$1"
  bash "$ROOT/scripts/init.sh" "$dir" >/dev/null
}

# --- init: creates a workspace; refuses a non-empty target -------------------
run_ok   "init creates a workspace"            bash "$ROOT/scripts/init.sh" "$TMP/ws"
run_fail "init refuses a non-empty target"     bash "$ROOT/scripts/init.sh" "$TMP/ws"

# --- clean tree passes all checks -------------------------------------------
run_ok "lint passes on a clean tree"           bash "$ROOT/scripts/lint-discipline.sh" "$TMP/ws"
run_ok "promotion passes on a clean tree"      bash "$ROOT/scripts/check-promotion.sh" "$TMP/ws"
run_ok "staleness passes on a clean tree"      bash "$ROOT/scripts/check-staleness.sh" "$TMP/ws"

# --- lint must fail: over budget --------------------------------------------
cp -r "$TMP/ws" "$TMP/over"
awk 'BEGIN{for(i=0;i<100;i++) print "- filler rule " i}' >> "$TMP/over/DISCIPLINE.md"
run_fail "lint fails when over the line budget" bash "$ROOT/scripts/lint-discipline.sh" "$TMP/over"

# --- lint must fail: knowledge entry without Scope --------------------------
cp -r "$TMP/ws" "$TMP/noscope"
printf '# Bad fact\n\n**Fact:** x\n' > "$TMP/noscope/knowledge/2026-01-01-bad.md"
run_fail "lint fails on knowledge without **Scope:**" bash "$ROOT/scripts/lint-discipline.sh" "$TMP/noscope"

# --- lint must fail: undated experience case --------------------------------
cp -r "$TMP/ws" "$TMP/undated"
printf '# undated case\n' > "$TMP/undated/experience/undated.md"
run_fail "lint fails on an undated case" bash "$ROOT/scripts/lint-discipline.sh" "$TMP/undated"

# --- lint must fail: credential pattern -------------------------------------
cp -r "$TMP/ws" "$TMP/secret"
python3 - "$TMP/secret/LEAK.md" <<'PY'
import sys
open(sys.argv[1], "w").write("# oops\n\ntoken " + "ghp" + "_" + "A" * 24 + "\n")
PY
run_fail "lint fails on a credential pattern" bash "$ROOT/scripts/lint-discipline.sh" "$TMP/secret"

# --- promotion must fail: untriaged case / fact without expiry ---------------
cp -r "$TMP/ws" "$TMP/untriaged"
printf '# 2026-01-01 — case\n\n**Task:** x\n' > "$TMP/untriaged/experience/2026-01-01-case.md"
run_fail "promotion flags an untriaged case" bash "$ROOT/scripts/check-promotion.sh" "$TMP/untriaged"

cp -r "$TMP/ws" "$TMP/noexpiry"
printf '# fact\n\n**Fact:** x\n\n**Scope:** everywhere\n' > "$TMP/noexpiry/knowledge/fact.md"
run_fail "promotion flags a fact with no expiry trigger" bash "$ROOT/scripts/check-promotion.sh" "$TMP/noexpiry"

# --- staleness must fail: old entry -----------------------------------------
cp -r "$TMP/ws" "$TMP/stale"
printf '# old fact\n\n**Scope:** x\n\n**Supersedes when:** never\n' > "$TMP/stale/knowledge/2020-01-01-old.md"
run_fail "staleness flags an old entry" bash "$ROOT/scripts/check-staleness.sh" "$TMP/stale"

# --- staleness must fail: entry with no date --------------------------------
cp -r "$TMP/ws" "$TMP/nodate"
printf '# no date\n\n**Scope:** x\n' > "$TMP/nodate/knowledge/no-date.md"
run_fail "staleness flags an entry with no date" bash "$ROOT/scripts/check-staleness.sh" "$TMP/nodate"

# --- trace ledger: lock self-test under concurrency -------------------------
run_ok "trace ledger survives 20 concurrent writers" bash "$ROOT/scripts/trace-ledger.sh" stress "$TMP/ledger.md" 20

echo
echo "PASS: $PASS assertions"
