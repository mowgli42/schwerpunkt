#!/usr/bin/env bash
# Fast functional check: API health, operator console HTML, unit tests (no Docker).
set -euo pipefail
: "${PORT:?PORT required}"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if [[ -x .venv/bin/python ]]; then
  # shellcheck disable=SC1091
  source .venv/bin/activate
fi

health_json="$(curl -fsS "http://127.0.0.1:${PORT}/health")"
python3 -c 'import json,sys; h=json.loads(sys.argv[1]); assert h.get("status")=="ok" and h.get("mode")=="manual", h' "$health_json"

console_html="$(curl -fsS "http://127.0.0.1:${PORT}/console")"
grep -q 'Schwerpunkt Operator Console' <<<"$console_html"

pytest tests/ -q -m "not integration"