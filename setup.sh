#!/usr/bin/env bash
set -euo pipefail
# Setup script: Create venv, install upgraded dependencies, and freeze them into requirements.txt
# Prints start and end timestamps

START_TIME=$(date --iso-8601=seconds || date -u +%Y-%m-%dT%H:%M:%SZ)
echo "Setup started at: ${START_TIME}"

# Use python -m venv; create .venv
python -m venv .venv

# Activate venv; detect shell
if [ -f ".venv/bin/activate" ]; then
  source .venv/bin/activate
else
  # Bash: fallback
  source .venv/Scripts/activate
fi

python -m pip install --upgrade pip setuptools wheel
# Upgrade from the old requirements, this will pick latest compatible versions
# We want to upgrade to latest versions, so install by package name (strip pinned versions)
while IFS= read -r line; do
  pkg=$(echo "$line" | sed -E 's/[[:space:]]*(#.*)?$//' | sed -E 's/(==|>=|<=).*//')
  if [ -z "$pkg" ]; then
    continue
  fi
  echo "Upgrading $pkg"
  python -m pip install --upgrade "$pkg"
done < requirements_old.txt
# Ensure test tools are installed
python -m pip install --upgrade pytest coverage packaging

# Freeze installed versions into requirements.txt
python -m pip freeze | grep -E "^(flask|requests|pandas|numpy|pytest|coverage|packaging)==" > requirements.txt

END_TIME=$(date --iso-8601=seconds || date -u +%Y-%m-%dT%H:%M:%SZ)
echo "Setup completed at: ${END_TIME}"

# Print summary
cat requirements.txt

# Generate upgrade diff
python generate_diff.py requirements_old.txt requirements.txt upgrade_report.md

echo "Upgrade report generated at upgrade_report.md"

echo "Start: ${START_TIME}"
echo "End:   ${END_TIME}"
