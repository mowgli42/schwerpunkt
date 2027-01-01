#!/usr/bin/env bash
# Start Schwerpunkt operator API for laptop checkout (manual/local, SQLite).
set -euo pipefail
: "${CHECKOUT_ARTIFACTS:?CHECKOUT_ARTIFACTS required}"
: "${PORT:?PORT required}"
: "${LOOP_ROOT:?LOOP_ROOT required}"

# shellcheck source=/dev/null
source "${LOOP_ROOT}/scripts/checkout/_lib.sh"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if [[ -x .venv/bin/python ]]; then
  # shellcheck disable=SC1091
  source .venv/bin/activate
elif ! python3 -c "import schwerpunkt" 2>/dev/null; then
  python3 -m pip install -q -e ".[dev]"
fi

mkdir -p "${CHECKOUT_ARTIFACTS}/data"
export SCHWERKPUNKT_MODE=manual
export SCHWERKPUNKT_PROFILE=local
export SCHWERKPUNKT_HOST=127.0.0.1
export SCHWERKPUNKT_PORT="${PORT}"
export SCHWERKPUNKT_DATA_DIR="${CHECKOUT_ARTIFACTS}/data"

: >"${CHECKOUT_ARTIFACTS}/pids.txt"
setsid python3 -m uvicorn schwerpunkt.api.app:app \
  --host 127.0.0.1 \
  --port "${PORT}" \
  --log-level warning \
  >>"${CHECKOUT_ARTIFACTS}/uvicorn.log" 2>&1 &
echo "$!" >>"${CHECKOUT_ARTIFACTS}/pids.txt"

wait_for_port "${PORT}" 30