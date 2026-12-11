#!/usr/bin/env bash
# init.sh — scaffold a five-layer agent workspace.
# Usage: ./scripts/init.sh <target-dir>
# Exit: 0 ok | 1 error | 2 bad args
set -euo pipefail

TARGET="${1:-}"
if [ -z "$TARGET" ]; then
  echo "usage: init.sh <target-dir>" >&2
  exit 2
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

if [ -e "$TARGET" ] && [ -n "$(ls -A "$TARGET" 2>/dev/null || true)" ]; then
  echo "refusing: $TARGET exists and is not empty" >&2
  echo "hint: pick a new path, or remove it first" >&2
  exit 1
fi

mkdir -p "$TARGET"/{experience,knowledge,procedure,projects}

cp "$REPO_ROOT/templates/DISCIPLINE.md"        "$TARGET/DISCIPLINE.md"
cp "$REPO_ROOT/templates/experience/CASE-TEMPLATE.md"     "$TARGET/experience/_TEMPLATE.md"
cp "$REPO_ROOT/templates/knowledge/ENTRY-TEMPLATE.md"     "$TARGET/knowledge/_TEMPLATE.md"
cp "$REPO_ROOT/templates/procedure/PROCEDURE-TEMPLATE.md" "$TARGET/procedure/_TEMPLATE.md"

cat > "$TARGET/README.md" <<'EOF'
# My agent workspace

Five layers. Read `DISCIPLINE.md` at the start of every task.

| Dir | What goes here | Who writes |
|---|---|---|
| `experience/` | Dated cases: what happened, what broke, what it cost | Agent, append-only |
| `knowledge/` | Stable facts, with scope and expiry | Human only |
| `procedure/` | Executable steps that ran twice | Human only |
| `projects/` | Physical artifacts and their registry | Human only |
| `DISCIPLINE.md` | Hard rules, 145-line budget | Human only |

Workflow: `../../docs/04-promotion-workflow.md` upstream.
EOF

cat > "$TARGET/.gitignore" <<'EOF'
.DS_Store
*.log
*.bak
*.bak-*
.env
.env.*
*.pem
*.key
.prepublish/
EOF

cat > "$TARGET/.discipline-budget" <<'EOF'
145
EOF

echo "created: $TARGET"
echo "  DISCIPLINE.md, experience/, knowledge/, procedure/, projects/"
echo
echo "next:"
echo "  $REPO_ROOT/scripts/lint-discipline.sh $TARGET"
exit 0
