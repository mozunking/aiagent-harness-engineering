#!/usr/bin/env bash
# trace-ledger.sh — append-only task trace with race-free ID allocation.
#
# Usage:
#   ./scripts/trace-ledger.sh next   <ledger-file>
#   ./scripts/trace-ledger.sh add    <ledger-file> <note...>
#   ./scripts/trace-ledger.sh verify <ledger-file> <independent-list>
#   ./scripts/trace-ledger.sh stress <ledger-file> <N>      # self-test the lock
#
# Why this exists: "count the entries, add one" is a read-modify-write race.
# Two concurrent sessions read the same count, both write the same ID, and the
# audit trail for that day is silently corrupt. IDs must be allocated inside a
# critical section, with max+1 computed and written atomically.
#
# Why Python holds the lock: an mkdir/rmdir directory lock looks portable but
# deadlocks permanently wherever rmdir is denied (containers, restrictive
# ACLs, some sandboxes) -- the lock directory becomes unremovable and every
# later writer spins out. fcntl.flock exists on Linux and macOS, and releases
# on process exit even after a crash. `stress` proves it.
set -uo pipefail

MODE="${1:-}"
LEDGER="${2:-}"

if [ -z "$MODE" ] || [ -z "$LEDGER" ]; then
  echo "usage: trace-ledger.sh <next|add|verify|stress> <ledger-file> [args]" >&2
  exit 2
fi

PY="${PYTHON:-python3}"
command -v "$PY" >/dev/null 2>&1 || { echo "python3 required for locking" >&2; exit 2; }

case "$MODE" in
  next|add)
    shift 2
    exec "$PY" - "$MODE" "$LEDGER" "$@" <<'PYEOF'
import fcntl, os, re, sys, datetime

mode, ledger = sys.argv[1], sys.argv[2]
note = " ".join(sys.argv[3:])

today = datetime.date.today().strftime("%Y%m%d")
os.makedirs(os.path.dirname(os.path.abspath(ledger)), exist_ok=True)

fd = os.open(ledger, os.O_RDWR | os.O_APPEND | os.O_CREAT, 0o644)
try:
    fcntl.flock(fd, fcntl.LOCK_EX)
    with open(ledger, "r", encoding="utf-8", errors="replace") as f:
        text = f.read()
    pat = re.compile(r"^\[%s-(\d+)\]" % today, re.M)
    nums = [int(m.group(1)) for m in pat.finditer(text)]
    seq = (max(nums) + 1) if nums else 1
    tid = "[%s-%02d]" % (today, seq)
    if mode == "add":
        if not note:
            sys.stderr.write("usage: add <ledger> <note...>\n"); sys.exit(2)
        os.write(fd, ("%s %s\n" % (tid, note)).encode("utf-8"))
        print("appended %s %s" % (tid, note))
    else:
        print(tid)
finally:
    fcntl.flock(fd, fcntl.LOCK_UN)
    os.close(fd)
PYEOF
    ;;

  stress)
    N="${3:-10}"
    echo "== stress: $N concurrent writers =="
    tmp="$(mktemp -d)"
    for i in $(seq 1 "$N"); do
      ( bash "$0" add "$tmp/ledger.md" "writer$i" >/dev/null 2>&1 ) &
    done
    wait
    total=$(grep -cE '^\[' "$tmp/ledger.md" 2>/dev/null || echo 0)
    uniq=$(grep -oE '^\[[0-9]{8}-[0-9]+\]' "$tmp/ledger.md" 2>/dev/null | sort -u | wc -l | tr -d ' ')
    rm -f "$tmp/ledger.md"
    rmdir "$tmp" 2>/dev/null || true
    echo "  written: $total | distinct IDs: $uniq | expected: $N"
    if [ "$total" -eq "$N" ] && [ "$uniq" -eq "$N" ]; then
      echo "  PASS: no lost writes, no collisions"
      exit 0
    fi
    echo "  FAIL: lost writes or duplicate IDs"
    exit 1
    ;;

  verify)
    ACTUAL="${3:-}"
    if [ -z "$ACTUAL" ] || [ ! -f "$ACTUAL" ]; then
      echo "usage: trace-ledger.sh verify <ledger-file> <independent-list>" >&2
      exit 2
    fi
    echo "== trace verify =="
    TOTAL="$(grep -cE '^\[' "$LEDGER" || true)"
    DUPES="$(grep -oE '^\[[0-9]{8}-[0-9]+\]' "$LEDGER" | sort | uniq -d || true)"
    if [ -n "$DUPES" ]; then
      echo "  FAIL duplicate IDs:"; echo "$DUPES" | sed 's/^/    /'
      exit 1
    fi
    echo "  ok: $TOTAL entries, no duplicate IDs"

    # Independence check. Comparing content cannot distinguish "copied" from
    # "independently produced but identical", so we require a different SHAPE:
    # the actual list must be bare IDs, one per line, no notes. The ledger
    # carries notes, so a copy of it fails the format check by construction.
    if cmp -s <(sort "$LEDGER") <(sort "$ACTUAL"); then
      echo "  FAIL actual list is byte-identical to the ledger — a copy, not evidence"
      exit 1
    fi
    if grep -qvE '^\[[0-9]{8}-[0-9]+\][[:space:]]*$' "$ACTUAL"; then
      echo "  FAIL actual list must be bare IDs, one per line, with no notes."
      echo "       copying the ledger is not evidence; re-derive the list yourself."
      exit 1
    fi
    LIDS="$(grep -oE '^\[[0-9]{8}-[0-9]+\]' "$LEDGER" | sort -u)"
    AIDS="$(grep -oE '^\[[0-9]{8}-[0-9]+\]' "$ACTUAL" | sort -u)"
    MISSING="$(comm -23 <(printf '%s\n' "$LIDS") <(printf '%s\n' "$AIDS") | grep -c . || true)"
    EXTRA="$(comm -13 <(printf '%s\n' "$LIDS") <(printf '%s\n' "$AIDS") | grep -c . || true)"
    echo "  ledger IDs: $(printf '%s\n' "$LIDS" | grep -c .) | actual IDs: $(printf '%s\n' "$AIDS" | grep -c .)"
    if [ "$MISSING" -ne 0 ] || [ "$EXTRA" -ne 0 ]; then
      echo "  FAIL unaccounted: $MISSING in ledger but not actual, $EXTRA in actual but not ledger"
      exit 1
    fi
    echo "  ok: independent list accounts for every ledger entry"
    ;;

  *)
    echo "unknown mode: $MODE" >&2
    exit 2
    ;;
esac
