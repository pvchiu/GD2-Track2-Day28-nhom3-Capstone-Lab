from typing import Any

import requests


def login(base_url: str, username: str, password: str) -> str:
    response = requests.post(
        f"{base_url}/auth/login",
        json={"username": username, "password": password},
        timeout=30,
    )
    response.raise_for_status()
    return response.json()["access_token"]


def auth_headers(token: str) -> dict[str, str]:
    return {"Authorization": f"Bearer {token}"}


def chat(base_url: str, token: str, message: str, thread_id: str | None = None) -> dict[str, Any]:
    body: dict[str, Any] = {"message": message}
    if thread_id:
        body["thread_id"] = thread_id
    response = requests.post(
        f"{base_url}/chat",
        headers=auth_headers(token),
        json=body,
        timeout=120,
    )
    response.raise_for_status()
    return response.json()


def call_tool(base_url: str, token: str, tool: str, args: dict[str, Any]) -> dict[str, Any]:
    response = requests.post(
        f"{base_url}/tools/call",
        headers=auth_headers(token),
        json={"tool": tool, "args": args},
        timeout=60,
    )
    response.raise_for_status()
    return response.json()


def call_tool_response(base_url: str, token: str, tool: str, args: dict[str, Any]) -> requests.Response:
    return requests.post(
        f"{base_url}/tools/call",
        headers=auth_headers(token),
        json={"tool": tool, "args": args},
        timeout=60,
    )
