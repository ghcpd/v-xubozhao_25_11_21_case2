#!/usr/bin/env bash
set -euo pipefail

OVERALL_START=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
echo "[overall] Start: $OVERALL_START"

./setup.sh
./run_tests.sh

OVERALL_END=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
echo "[overall] End:   $OVERALL_END"
