#!/usr/bin/env bash
# Hourly. Mines Reddit and creates Plane issues in `Scouted`.
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export AGENT="scout"
export PROMPT="Use the @scout subagent. Read config/subreddits.yml and process the latest window. Stop after creating issues; do not advance any state beyond Scouted."
exec "$DIR/scripts/lib/claude-headless.sh"
