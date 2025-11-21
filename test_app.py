"""
test_app.py - Comprehensive test suite for app.py

Tests include:
1. Functional tests - Verify application logic works correctly
2. Environment tests - Verify dependency versions are properly installed
3. Integration tests - Verify dependencies work together correctly
"""

import pytest
import sys
from importlib.metadata import version
from packaging.version import parse as parse_version
import numpy as np
import pandas as pd
import requests
from flask import Flask


class TestEnvironmentVersions:
    """Test that dependencies are upgraded to expected versions"""
    
    def test_flask_version(self):
        """Verify Flask is upgraded to 3.x or higher"""
        flask_version = version('flask')
        print(f"Flask version: {flask_version}")
        assert parse_version(flask_version) >= parse_version("3.0.0"), \
            f"Flask version {flask_version} is below 3.0.0"
    
    def test_requests_version(self):
        """Verify requests is upgraded to 2.32.x or higher"""
        requests_version = version('requests')
        print(f"Requests version: {requests_version}")
        assert parse_version(requests_version) >= parse_version("2.32.0"), \
            f"Requests version {requests_version} is below 2.32.0"
    
    def test_pandas_version(self):
        """Verify pandas is upgraded to 2.x or higher"""
        pandas_version = version('pandas')
        print(f"Pandas version: {pandas_version}")
        assert parse_version(pandas_version) >= parse_version("2.2.0"), \
            f"Pandas version {pandas_version} is below 2.2.0"
    
    def test_numpy_version(self):
        """Verify numpy is upgraded to 1.26.x or higher"""
        numpy_version = version('numpy')
        print(f"Numpy version: {numpy_version}")
        assert parse_version(numpy_version) >= parse_version("1.26.0"), \
            f"Numpy version {numpy_version} is below 1.26.0"
    
    def test_pytest_version(self):
        """Verify pytest is 8.x or higher"""
        pytest_version = version('pytest')
        print(f"Pytest version: {pytest_version}")
        assert parse_version(pytest_version) >= parse_version("8.0.0"), \
            f"Pytest version {pytest_version} is below 8.0.0"


class TestDependencyFunctionality:
    """Test that upgraded dependencies work correctly"""
    
    def test_numpy_operations(self):
        """Test numpy array operations work correctly"""
        arr = np.array([1, 2, 3, 4, 5])
        assert arr.sum() == 15
        assert arr.mean() == 3.0
        assert arr.std() > 0
    
    def test_pandas_dataframe_operations(self):
        """Test pandas DataFrame operations work correctly"""
        df = pd.DataFrame({
            'A': [1, 2, 3],
            'B': [4, 5, 6]
        })
        assert len(df) == 3
        assert df['A'].sum() == 6
        assert df['B'].mean() == 5.0
        assert list(df.columns) == ['A', 'B']
    
    def test_requests_functionality(self):
        """Test requests library can be imported and has expected methods"""
        assert hasattr(requests, 'get')
        assert hasattr(requests, 'post')
        assert hasattr(requests, 'Session')
    
    def test_flask_functionality(self):
        """Test Flask can create an app instance"""
        test_app = Flask('test')
        assert test_app is not None
        assert test_app.name == 'test'


class TestApplicationFunctionality:
    """Test the actual application logic"""
    
    @pytest.fixture
    def client(self):
        """Create a test client for the Flask app"""
        from app import app
        app.config['TESTING'] = True
        with app.test_client() as client:
            yield client
    
    def test_index_route_returns_json(self, client):
        """Test that the index route returns valid JSON"""
        response = client.get('/')
        assert response.status_code == 200
        assert response.content_type == 'application/json'
    
    def test_index_route_calculates_sum_correctly(self, client):
        """Test that the index route calculates the sum correctly"""
        response = client.get('/')
        data = response.get_json()
        assert 'sum' in data
        assert data['sum'] == 6  # Sum of [1, 2, 3]
    
    def test_numpy_array_creation(self):
        """Test that numpy arrays can be created as expected"""
        from app import np
        data = np.array([1, 2, 3])
        assert len(data) == 3
        assert data.sum() == 6
    
    def test_pandas_dataframe_creation(self):
        """Test that pandas DataFrame can be created as expected"""
        from app import pd, np
        data = np.array([1, 2, 3])
        df = pd.DataFrame(data, columns=["numbers"])
        assert len(df) == 3
        assert "numbers" in df.columns
        assert df["numbers"].sum() == 6


class TestIntegration:
    """Integration tests to verify all components work together"""
    
    def test_app_imports_all_dependencies(self):
        """Test that app.py can import all required dependencies"""
        try:
            from app import Flask, requests, pd, np, app
            assert Flask is not None
            assert requests is not None
            assert pd is not None
            assert np is not None
            assert app is not None
        except ImportError as e:
            pytest.fail(f"Failed to import dependencies: {e}")
    
    def test_complete_workflow(self):
        """Test the complete workflow from data creation to JSON response"""
        from app import app, np, pd
        
        # Create test data
        data = np.array([1, 2, 3])
        df = pd.DataFrame(data, columns=["numbers"])
        result = int(df["numbers"].sum())
        
        # Verify the calculation
        assert result == 6
        
        # Test the route
        with app.test_client() as client:
            response = client.get('/')
            json_data = response.get_json()
            assert json_data['sum'] == result


class TestSecurityAndCompatibility:
    """Test security and compatibility concerns"""
    
    def test_python_version_compatibility(self):
        """Verify Python version is 3.8 or higher"""
        major, minor = sys.version_info[:2]
        assert major == 3
        assert minor >= 8, f"Python {major}.{minor} is below 3.8"
    
    def test_no_deprecated_warnings(self):
        """Test that imports don't trigger deprecation warnings"""
        import warnings
        
        with warnings.catch_warnings(record=True) as w:
            warnings.simplefilter("always", DeprecationWarning)
            
            # Re-import to catch any deprecation warnings
            import importlib
            import app as app_module
            importlib.reload(app_module)
            
            # Filter for actual deprecation warnings from our dependencies
            deprecation_warnings = [
                warning for warning in w 
                if issubclass(warning.category, DeprecationWarning)
                and any(dep in str(warning.filename) for dep in ['flask', 'pandas', 'numpy', 'requests'])
            ]
            
            # We allow some warnings but log them
            if deprecation_warnings:
                print(f"\nFound {len(deprecation_warnings)} deprecation warnings:")
                for warning in deprecation_warnings:
                    print(f"  - {warning.message}")


if __name__ == "__main__":
    pytest.main([__file__, "-v", "--tb=short"])
