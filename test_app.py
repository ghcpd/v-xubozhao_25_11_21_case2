import requests
import pandas as pd
import numpy as np
from importlib.metadata import version as pkg_version

from app import app


def _read_pinned_versions(path: str = "requirements.txt") -> dict:
    versions = {}
    with open(path, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith("#"):
                continue
            if "==" in line:
                pkg, ver = line.split("==", 1)
                versions[pkg.lower()] = ver
    return versions


def test_index_route_sum():
    client = app.test_client()
    resp = client.get("/")
    assert resp.status_code == 200
    data = resp.get_json()
    assert data == {"sum": 6}


def test_dependency_versions_match_requirements():
    req_versions = _read_pinned_versions()
    pkg_map = {"flask", "requests", "pandas", "numpy"}
    for pkg in pkg_map:
        expected_ver = req_versions.get(pkg)
        assert expected_ver is not None, f"{pkg} is not pinned in requirements.txt"
        actual_ver = pkg_version(pkg)
        assert actual_ver == expected_ver, f"{pkg} version {actual_ver} != expected {expected_ver}"


def test_requests_can_prepare_request():
    req = requests.Request("GET", "http://example.com")
    prepared = req.prepare()
    assert prepared.method == "GET"
    assert prepared.url.startswith("http://example.com")


def test_pandas_numpy_integration():
    arr = np.array([1, 2, 3], dtype=np.int64)
    df = pd.DataFrame(arr, columns=["numbers"])
    assert df["numbers"].sum() == 6
