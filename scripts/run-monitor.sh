#!/usr/bin/env bash
# Every 30 minutes. Health, hygiene, daily digest, alerts.
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export AGENT="monitor"
export PROMPT="Use the @monitor subagent. Run the standard checklist (agent health, MVP healthchecks, Plane hygiene, mem0 hygiene). Post the daily digest only between 09:00 and 09:30 local time."
exec "$DIR/scripts/lib/claude-headless.sh"
