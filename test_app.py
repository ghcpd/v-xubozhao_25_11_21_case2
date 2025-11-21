import importlib
from packaging.version import parse as parse_version
from app import app
import os

import pytest


def test_index_sum():
    client = app.test_client()
    resp = client.get('/')
    assert resp.status_code == 200
    data = resp.get_json()
    assert data['sum'] == 6


@pytest.mark.parametrize(
    "module_name,min_version",
    [
        ("flask", "2.0.0"),
        ("requests", "2.20.0"),
        ("pandas", "1.3.0"),
        ("numpy", "1.21.0"),
    ],
)
def test_package_versions(module_name, min_version):
    module = importlib.import_module(module_name)
    # some modules have __version__ or version
    version = getattr(module, "__version__", None) or getattr(module, "version", None)
    assert version is not None, f"{module_name} module has no version attribute"
    v = parse_version(str(version))
    assert v >= parse_version(min_version), f"{module_name} {v} is less than {min_version}"


def test_requirements_pinned():
    assert os.path.exists('requirements.txt'), "requirements.txt not found"
    with open('requirements.txt') as f:
        reqs = f.read()
    # Ensure main packages are pinned
    for pkg in ['flask==', 'requests==', 'pandas==', 'numpy==']:
        # Case-insensitive check to handle capitalization in pip freeze
        assert any(line.lower().startswith(pkg) for line in reqs.splitlines()), f"{pkg} not pinned in requirements.txt"
