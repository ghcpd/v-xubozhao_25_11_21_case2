import re
import importlib
from importlib.metadata import version

from app import app


def parse_version_tuple(v):
    parts = re.findall(r"\d+", v)
    return tuple(int(p) for p in parts)


def test_index_route():
    client = app.test_client()
    resp = client.get('/')
    assert resp.status_code == 200
    data = resp.get_json()
    assert data == {'sum': 6}


def test_dependency_versions():
    deps = {
        'numpy': (1, 20, 0),
        'pandas': (1, 5, 0),
        'flask': (2, 0, 0),
        'requests': (2, 28, 0),
    }

    for name, min_ver in deps.items():
        try:
            ver = version(name)
        except Exception:
            module = importlib.import_module(name)
            ver = getattr(module, '__version__', None)
        assert ver is not None, f"{name} has no version available"
        installed = parse_version_tuple(ver)
        assert installed >= tuple(min_ver), f"{name}=={ver} is older than required {min_ver}"
