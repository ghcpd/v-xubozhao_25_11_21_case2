#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
cd "$SCRIPT_DIR"

START_TIME=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
echo "[setup] Started at ${START_TIME}"

PYTHON_BIN=${PYTHON:-python3}

# Ensure Python is available
if ! command -v "$PYTHON_BIN" >/dev/null 2>&1; then
  echo "[setup] Python executable '$PYTHON_BIN' not found" >&2
  exit 1
fi

# Ensure Python >= 3.9
"$PYTHON_BIN" - <<'PYCODE'
import sys
req = (3, 9)
if sys.version_info < req:
    sys.stderr.write(f"Python {req[0]}.{req[1]}+ is required; found {sys.version}\n")
    sys.exit(1)
PYCODE

# Create virtual environment if missing
if [ ! -d .venv ]; then
  echo "[setup] Creating virtual environment (.venv)"
  "$PYTHON_BIN" -m venv .venv
fi

activate_venv() {
  if [ -f .venv/bin/activate ]; then
    # POSIX
    # shellcheck disable=SC1091
    source .venv/bin/activate
  elif [ -f .venv/Scripts/activate ]; then
    # Git Bash / Windows
    # shellcheck disable=SC1091
    source .venv/Scripts/activate
  else
    echo "[setup] Cannot find activation script for .venv" >&2
    exit 1
  fi
}

activate_venv

python -m pip install --upgrade pip setuptools wheel
python -m pip install -r requirements.txt
python -m pip check

# Generate upgrade report
python - <<'PYCODE'
from pathlib import Path
import re

old_req = Path('requirements_old.txt')
new_req = Path('requirements.txt')
out = Path('upgrade_report.md')

if not old_req.exists() or not new_req.exists():
    print('[setup] Skipping upgrade report; requirements file missing')
    raise SystemExit(0)

pattern = re.compile(r"^([A-Za-z0-9_.-]+)==([A-Za-z0-9_.-]+)$")

def parse(req_path):
    data = {}
    for line in req_path.read_text().splitlines():
        line = line.strip()
        if not line or line.startswith('#'):
            continue
        m = pattern.match(line)
        if m:
            data[m.group(1).lower()] = m.group(2)
    return data

old = parse(old_req)
new = parse(new_req)

rows = []
for pkg, old_ver in old.items():
    new_ver = new.get(pkg)
    if new_ver:
        status = 'upgraded' if new_ver != old_ver else 'unchanged'
    else:
        status = 'removed'
    rows.append((pkg, old_ver, new_ver or '-', status))

for pkg, new_ver in new.items():
    if pkg not in old:
        rows.append((pkg, '-', new_ver, 'added'))

lines = [
    '# Dependency Upgrade Report',
    '',
    '| Package | Old Version | New Version | Status |',
    '|---------|-------------|-------------|--------|',
]
for pkg, old_ver, new_ver, status in sorted(rows):
    lines.append(f"| {pkg} | {old_ver} | {new_ver} | {status} |")

out.write_text('\n'.join(lines) + '\n')
print(f"[setup] Wrote {out}")
PYCODE

END_TIME=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
echo "[setup] Completed at ${END_TIME}"
DURATION=$(python - "$START_TIME" "$END_TIME" <<'PYCODE'
from datetime import datetime
import sys
start, end = sys.argv[1:3]
fmt = "%Y-%m-%dT%H:%M:%SZ"
print(datetime.strptime(end, fmt) - datetime.strptime(start, fmt))
PYCODE
)
echo "[setup] Duration: ${DURATION}"
