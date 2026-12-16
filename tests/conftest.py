import os

import pytest


@pytest.fixture
def agent_url() -> str:
    return os.getenv("AGENT_URL", "http://127.0.0.1:28101")


@pytest.fixture
def credentials() -> dict[str, dict[str, str]]:
    return {
        "viewer": {
            "username": "viewer",
            "password": os.getenv("VIEWER_PASSWORD", ""),
        },
        "analyst": {
            "username": "analyst",
            "password": os.getenv("ANALYST_PASSWORD", ""),
        },
    }
