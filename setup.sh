#!/usr/bin/env bash
set -euo pipefail

START_TIME=$(date +%s)
echo "Setup started at: $(date -u -d @${START_TIME} 2>/dev/null || date -u)"

python -m venv .venv
source .venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt

END_TIME=$(date +%s)
echo "Setup completed at: $(date -u -d @${END_TIME} 2>/dev/null || date -u)"
echo "Total elapsed: $((END_TIME - START_TIME)) seconds"

echo "To activate the virtualenv: source .venv/bin/activate"