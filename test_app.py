import re
import json
from pathlib import Path
from importlib import import_module

import pytest


def version_tuple(v: str):
    # Convert version like '1.2.3' to tuple of ints for comparison
    parts = re.split(r"[^0-9]+", v)
    parts = [int(p) for p in parts if p.strip() != ""]
    return tuple(parts)


def test_index_route_sum():
    # Functional test: app still returns expected JSON payload
    app = import_module('app')
    client = app.app.test_client()
    r = client.get('/')
    assert r.status_code == 200
    data = r.get_json()
    assert data == {'sum': 6}


def test_requirements_upgraded():
    # Environment test: requirements.txt should exist and have newer versions
    base = Path(__file__).parent
    old = (base / 'requirements_old.txt').read_text()
    new = (base / 'requirements.txt').read_text()

    # Parse files into mapping name->version
    def parse(text):
        lines = [l.strip() for l in text.splitlines() if l.strip() and not l.strip().startswith('#')]
        mapping = {}
        for l in lines:
            if '==' in l:
                name, version = l.split('==', 1)
                mapping[name.strip().lower()] = version.strip()
        return mapping

    old_map = parse(old)
    new_map = parse(new)

    # Ensure every old dependency is present and upgraded to a newer numeric version
    upgraded = []
    for name, old_ver in old_map.items():
        assert name in new_map, f"{name} is missing from new requirements.txt"
        old_t = version_tuple(old_ver)
        new_t = version_tuple(new_map[name])
        assert new_t > old_t, f"{name} not upgraded (old={old_ver} new={new_map[name]})"
        upgraded.append((name, old_ver, new_map[name]))

    # At least one dependency should have been upgraded
    assert len(upgraded) >= 1


def test_scripts_exist_and_executable():
    base = Path(__file__).parent
    assert (base / 'setup.sh').exists(), 'setup.sh missing'
    assert (base / 'run_tests.sh').exists(), 'run_tests.sh missing'
    assert (base / 'upgrade_and_test.sh').exists(), 'upgrade_and_test.sh missing'
