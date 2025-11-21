#!/usr/bin/env bash
# setup.sh - reproducible environment setup
set -euo pipefail

START_TIME=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
echo "[setup] Start: $START_TIME"

PYTHON=${PYTHON:-python3}
VENV_DIR=".venv"

echo "Creating virtual environment in $VENV_DIR using $PYTHON"
$PYTHON -m venv "$VENV_DIR"
source "$VENV_DIR/bin/activate"
pip install --upgrade pip setuptools wheel
pip install -r requirements.txt

END_TIME=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
echo "[setup] End:   $END_TIME"

echo "Environment prepared. Activate with: source $VENV_DIR/bin/activate"
