#!/bin/bash

# run_tests.sh - Execute all tests with coverage reporting
# This script runs pytest with verbose output and generates coverage reports

set -e  # Exit on error

echo "=========================================="
echo "Running Test Suite"
echo "=========================================="
echo ""

# Display pytest version
echo "Pytest version:"
python -m pytest --version
echo ""

# Run tests with coverage
echo "Running tests with coverage..."
python -m pytest test_app.py \
    -v \
    --tb=short \
    --cov=app \
    --cov-report=term-missing \
    --cov-report=html \
    --cov-report=json

echo ""
echo "=========================================="
echo "Test Summary"
echo "=========================================="
echo ""

# Display coverage summary
if [ -f coverage.json ]; then
    echo "Coverage report generated: coverage.json"
    echo "HTML coverage report: htmlcov/index.html"
fi

echo ""
echo "All tests completed!"
