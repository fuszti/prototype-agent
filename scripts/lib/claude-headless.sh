#!/usr/bin/env bash
# Shared wrapper for headless `claude -p` invocations from cron.
#
# Usage:  AGENT=scout PROMPT="Run the @scout subagent." run_claude
#
# Behaviour:
#   - 20-minute watchdog (timeout).
#   - Per-agent log file under logs/runs/<date>/<agent>.log.
#   - Stable RUN_ID env var (used by the agent comment-prefix contract).
#   - Loads secrets from /etc/prototype-agent/secrets.env if present (cron
#     environments are minimal, so we source explicitly).
#   - Exits non-zero on timeout or claude error so cron's MAILTO surfaces it.

set -euo pipefail

: "${AGENT:?AGENT env var required}"
: "${PROMPT:?PROMPT env var required}"

PROJECT_DIR="${PROJECT_DIR:-/opt/prototype-agent}"
SECRETS_FILE="${SECRETS_FILE:-/etc/prototype-agent/secrets.env}"

# Pull in MCP/API secrets if a secrets file exists.
if [[ -f "$SECRETS_FILE" ]]; then
  set -a; . "$SECRETS_FILE"; set +a
fi

DATE="$(date +%F)"
LOG_DIR="${PROJECT_DIR}/logs/runs/${DATE}"
mkdir -p "$LOG_DIR"
LOG_FILE="${LOG_DIR}/${AGENT}.log"

export RUN_ID="run-$(date -u +%Y-%m-%dT%H:%M:%SZ)-${AGENT}-$$"
export AGENT
export CLAUDE_PROJECT_DIR="$PROJECT_DIR"

cd "$PROJECT_DIR"

{
  echo "=== ${RUN_ID} starting ==="
  timeout 20m claude \
    --print "$PROMPT" \
    --output-format stream-json \
    --permission-mode acceptEdits \
    --append-system-prompt "$(cat "$PROJECT_DIR/CLAUDE.md")"
  rc=$?
  echo "=== ${RUN_ID} exit=${rc} ==="
  exit "$rc"
} >> "$LOG_FILE" 2>&1
