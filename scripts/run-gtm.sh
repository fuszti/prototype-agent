#!/usr/bin/env bash
# Weekly (Mon 10:00). Drafts GTM kits for Deployed MVPs.
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export AGENT="gtm"
export PROMPT="Use the @gtm subagent. Draft GTM kits for up to 5 Plane issues currently in state Deployed and advance them to GTM."
exec "$DIR/scripts/lib/claude-headless.sh"
