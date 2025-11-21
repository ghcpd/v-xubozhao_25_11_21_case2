from importlib import metadata

import app


def test_index_returns_sum():
    client = app.app.test_client()
    response = client.get("/")
    assert response.status_code == 200
    payload = response.get_json()
    assert payload == {"sum": 6}


def test_dependency_versions():
    expected_versions = {
        "flask": "3.1.2",
        "requests": "2.32.5",
        "pandas": "2.3.3",
        "numpy": "2.3.5",
    }
    actual_versions = {pkg: metadata.version(pkg) for pkg in expected_versions}
    assert actual_versions == expected_versions
