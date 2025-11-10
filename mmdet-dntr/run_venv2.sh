#!/usr/bin/env bash

set -euo pipefail

# Directory setup
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DNTR_ROOT="$(cd "$REPO_ROOT/.." && pwd)"
WORK_ROOT="$(cd "$DNTR_ROOT/.." && pwd)"
VENV_DIR="$WORK_ROOT/venv2"

usage() {
  cat <<'EOF'
run_venv2.sh <command...>

Ensures venv2 exists (Python 3.10), activates it, and runs the provided command.
Use this when you want to run DNTR tools inside the alternate virtualenv.

Example:
  ./run_venv2.sh ./run.sh subset --limit 50
  ./run_venv2.sh python tools/test.py ...
EOF
}

if [[ $# -lt 1 ]]; then
  usage
  exit 1
fi

if [[ ! -d "$VENV_DIR" ]]; then
  echo "[run_venv2] Creating venv at $VENV_DIR"
  python3 -m venv "$VENV_DIR"
fi

ACTIVATE="$VENV_DIR/bin/activate"
if [[ ! -f "$ACTIVATE" ]]; then
  echo "[run_venv2] Virtualenv activate script not found: $ACTIVATE" >&2
  exit 1
fi

source "$ACTIVATE"
cd "$REPO_ROOT"
exec "$@"
