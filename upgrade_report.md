# Dependency Upgrade Report

Old -> New

- flask: 1.0.2 -> 2.3.3
- requests: 2.19.1 -> 2.31.0
- pandas: 0.24.2 -> 2.2.3
- numpy: 1.16.0 -> 1.26.4

Notes:

- Upgraded to latest compatible stable releases as of Nov 2025 to ensure security, performance, and API compatibility.
- Tests check for minimum required versions and app behavior (index route sum).
- setup.sh creates a venv and installs pinned versions for reproducibility.
- run_tests.sh runs pytest and reports start/end times.
