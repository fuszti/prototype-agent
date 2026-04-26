#!/usr/bin/env bash
# Kill-switch: stop all in-flight headless claude runs and disarm cron.
# Used by the human if the system goes haywire.
set -euo pipefail

echo "Disarming crontab..."
crontab -l > /tmp/prototype-agent.crontab.bak || true
crontab -r || true

echo "Killing in-flight claude processes..."
pkill -f "claude --print" || true

echo "Backed up old crontab to /tmp/prototype-agent.crontab.bak"
echo "Restore with: crontab /tmp/prototype-agent.crontab.bak"
