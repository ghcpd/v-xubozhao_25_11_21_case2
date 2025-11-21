#!/usr/bin/env bash
set -euo pipefail
# Run pytest tests and generate coverage report
START_TIME=$(date --iso-8601=seconds || date -u +%Y-%m-%dT%H:%M:%SZ)
echo "Tests started at: ${START_TIME}"

if [ -f ".venv/bin/activate" ]; then
  source .venv/bin/activate
else
  source .venv/Scripts/activate
fi

# Ensure tests dependencies
python -m pip install --upgrade -r requirements.txt

# Run pytest with coverage
coverage run -m pytest -v
coverage report -m

END_TIME=$(date --iso-8601=seconds || date -u +%Y-%m-%dT%H:%M:%SZ)
echo "Tests completed at: ${END_TIME}"
