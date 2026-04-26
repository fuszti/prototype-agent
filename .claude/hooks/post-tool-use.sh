#!/usr/bin/env bash
# PostToolUse hook: mirrors structured event data into logs/runs/<date>/<agent>.log
# as a fallback if Langfuse is unreachable. Stays silent on stdout to avoid
# polluting agent output.

set -euo pipefail

AGENT="${AGENT:-unknown}"
RUN_ID="${RUN_ID:-no-run-id}"
DATE="$(date +%F)"
LOG_DIR="${CLAUDE_PROJECT_DIR:-.}/logs/runs/${DATE}"
mkdir -p "$LOG_DIR"
LOG_FILE="${LOG_DIR}/${AGENT}.log"

# Hook input arrives on stdin as JSON (tool_name, tool_input, tool_response).
INPUT="$(cat)"

TS="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
printf '%s run=%s agent=%s %s\n' "$TS" "$RUN_ID" "$AGENT" "$INPUT" >> "$LOG_FILE"

exit 0
