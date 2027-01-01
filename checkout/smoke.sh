#!/usr/bin/env bash
# Fast functional check: API health, operator console HTML, unit tests (no Docker).
set -euo pipefail
: "${PORT:?PORT required}"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

VENV_PY="${ROOT}/.venv/bin/python"
[[ -x "$VENV_PY" ]] || { echo "smoke: run start.sh first (missing .venv)" >&2; exit 1; }

health_json="$(curl -fsS "http://127.0.0.1:${PORT}/health")"
"$VENV_PY" -c 'import json,sys; h=json.loads(sys.argv[1]); assert h.get("status")=="ok" and h.get("mode")=="manual", h' "$health_json"

console_html="$(curl -fsS "http://127.0.0.1:${PORT}/console")"
grep -q 'Schwerpunkt Operator Console' <<<"$console_html"

"$VENV_PY" -m pytest tests/ -q -m "not integration"