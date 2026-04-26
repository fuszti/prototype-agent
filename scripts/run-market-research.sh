#!/usr/bin/env bash
# Daily. Adds market analysis to top-scored Triaged issues.
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export AGENT="market-research"
export PROMPT="Use the @market-research subagent. Take the top 10 Triaged issues by score and add a structured market analysis comment, then move them to Researched."
exec "$DIR/scripts/lib/claude-headless.sh"
