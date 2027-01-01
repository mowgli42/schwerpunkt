#!/usr/bin/env bash
# Stop checkout-started processes (uvicorn and its process group).
set -euo pipefail
: "${CHECKOUT_ARTIFACTS:?CHECKOUT_ARTIFACTS required}"

kill_pidfile() {
  local pid="$1"
  [[ -n "$pid" ]] || return 0
  if kill -0 "$pid" 2>/dev/null; then
    kill -TERM -- "-${pid}" 2>/dev/null || kill -TERM "$pid" 2>/dev/null || true
    for _ in 1 2 3 4 5; do
      kill -0 "$pid" 2>/dev/null || return 0
      sleep 0.2
    done
    kill -KILL -- "-${pid}" 2>/dev/null || kill -KILL "$pid" 2>/dev/null || true
  fi
}

if [[ -f "${CHECKOUT_ARTIFACTS}/pids.txt" ]]; then
  while read -r pid; do
    kill_pidfile "$pid"
  done <"${CHECKOUT_ARTIFACTS}/pids.txt"
  rm -f "${CHECKOUT_ARTIFACTS}/pids.txt"
fi

if [[ -n "${PORT:-}" ]]; then
  if command -v fuser >/dev/null 2>&1; then
    fuser -k "${PORT}/tcp" 2>/dev/null || true
  fi
fi