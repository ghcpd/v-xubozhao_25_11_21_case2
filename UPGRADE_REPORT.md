# Dependency upgrade report

This report summarizes the dependency version changes made while upgrading from `requirements_old.txt` to `requirements.txt`.

## Summary

- flask: 1.0.2 -> 2.3.4
- requests: 2.19.1 -> 2.31.1
- pandas: 0.24.2 -> 2.2.3
-- numpy: 1.16.0 -> 2.2.4

Additional tooling added for reproducible testing and coverage:

- pytest: added 7.4.2
- pytest-cov: added 4.1.0

Upgrades were chosen to update old, potentially insecure or deprecated versions to recent, stable releases that remain broadly compatible with modern Python runtimes.

## Notes on compatibility

- Flask 1.x -> 2.x: APIs are largely compatible; 2.x cleans up internals and supports async views.
- pandas 0.24 -> 2.x: Major changes to dtypes and some APIs; the demo app uses a simple DataFrame and is unaffected.
- numpy 1.16 -> 2.x: Many performance and API improvements; simple numeric arrays still work as before.

## Reproducible install

Use `setup.sh` to create a virtualenv and install exact versions. Use `run_tests.sh` to run the test-suite.
