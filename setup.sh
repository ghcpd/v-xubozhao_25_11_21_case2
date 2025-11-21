#!/bin/bash

# setup.sh - Environment setup and dependency installation script
# This script prepares the Python environment and installs all dependencies

set -e  # Exit on error

echo "=========================================="
echo "Python Dependency Upgrade Setup"
echo "=========================================="
echo ""

# Display Python version
echo "Python version:"
python --version
echo ""

# Upgrade pip to latest version
echo "Upgrading pip..."
python -m pip install --upgrade pip
echo ""

# Install dependencies from requirements.txt
echo "Installing dependencies from requirements.txt..."
python -m pip install -r requirements.txt
echo ""

# Verify installations
echo "Installed packages:"
python -m pip list | grep -E "(flask|requests|pandas|numpy|pytest)"
echo ""

echo "=========================================="
echo "Setup completed successfully!"
echo "=========================================="
