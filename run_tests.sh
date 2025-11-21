#!/usr/bin/env bash
set -euo pipefail

START_TIME=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
echo "[tests] Start: $START_TIME"

PYTHON=${PYTHON:-python3}
VENV_DIR=".venv"

if [ -d "$VENV_DIR" ]; then
  source "$VENV_DIR/bin/activate"
else
  echo "Virtualenv not found, creating one and installing requirements"
  $PYTHON -m venv "$VENV_DIR"
  source "$VENV_DIR/bin/activate"
  pip install --upgrade pip setuptools wheel
  pip install -r requirements.txt
fi

echo "Running pytest with coverage..."
pytest -q --maxfail=1 --cov=./ --cov-report=term-missing --cov-report=xml

END_TIME=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
echo "[tests] End:   $END_TIME"
