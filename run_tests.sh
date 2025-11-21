#!/usr/bin/env bash
set -euo pipefail

START_TIME=$(date +%s)
echo "Tests started at: $(date -u -d @${START_TIME} 2>/dev/null || date -u)"

if [ -d ".venv" ]; then
  source .venv/bin/activate
fi

pytest -v --maxfail=1

END_TIME=$(date +%s)
echo "Tests completed at: $(date -u -d @${END_TIME} 2>/dev/null || date -u)"
echo "Test elapsed: $((END_TIME - START_TIME)) seconds"