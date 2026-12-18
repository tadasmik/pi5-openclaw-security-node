#!/usr/bin/env bash
set -euo pipefail

WINDOW="${1:-24 hours ago}"
LOGS=$(journalctl -u ssh --since "$WINDOW" --no-pager -o short-iso 2>/dev/null || true)

ACCEPTED=$(printf '%s\n' "$LOGS" | grep -E "Accepted publickey" || true)
FAILED=$(printf '%s\n' "$LOGS" | grep -E "Failed password|Invalid user|Connection closed by authenticating user|maximum authentication attempts" || true)

ACCEPTED_CNT=$(printf '%s\n' "$ACCEPTED" | grep -c . || true)
FAILED_CNT=$(printf '%s\n' "$FAILED" | grep -c . || true)

echo "=== SSH Log Triage (since: ${WINDOW}) ==="
echo "Accepted publickey logins: ${ACCEPTED_CNT}"
echo "Failed / suspicious auth events: ${FAILED_CNT}"

if [ "$ACCEPTED_CNT" -gt 0 ]; then
  echo "--- Recent Accepted Logins (last 5) ---"
  printf '%s\n' "$ACCEPTED" | tail -n 5
fi

if [ "$FAILED_CNT" -gt 0 ]; then
  echo "--- Failed / Suspicious Events (last 10) ---"
  printf '%s\n' "$FAILED" | tail -n 10
fi
