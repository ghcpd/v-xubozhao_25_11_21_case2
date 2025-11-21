#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
cd "$SCRIPT_DIR"

START_TIME=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
echo "[tests] Started at ${START_TIME}"

if [ ! -d .venv ]; then
  echo "[tests] Missing .venv. Run ./setup.sh first." >&2
  exit 1
fi

activate_venv() {
  if [ -f .venv/bin/activate ]; then
    # shellcheck disable=SC1091
    source .venv/bin/activate
  elif [ -f .venv/Scripts/activate ]; then
    # shellcheck disable=SC1091
    source .venv/Scripts/activate
  else
    echo "[tests] Cannot find activation script for .venv" >&2
    exit 1
  fi
}

activate_venv

pytest -v --cov=app --cov-report=term-missing --cov-report=xml

END_TIME=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
echo "[tests] Completed at ${END_TIME}"
DURATION=$(python - "$START_TIME" "$END_TIME" <<'PYCODE'
from datetime import datetime
import sys
start, end = sys.argv[1:3]
fmt = "%Y-%m-%dT%H:%M:%SZ"
print(datetime.strptime(end, fmt) - datetime.strptime(start, fmt))
PYCODE
)
echo "[tests] Duration: ${DURATION}"
