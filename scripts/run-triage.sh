#!/usr/bin/env bash
# Every 4h. Scores Scouted issues and advances them to Triaged or Archived.
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export AGENT="triage"
export PROMPT="Use the @triage subagent. Process up to 30 Plane issues currently in state Scouted."
exec "$DIR/scripts/lib/claude-headless.sh"
