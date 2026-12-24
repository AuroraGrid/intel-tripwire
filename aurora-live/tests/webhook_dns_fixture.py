"""Webhook test DNS fixture isolated from the global socket module (DB-safe)."""
import socket
from types import SimpleNamespace
from unittest.mock import Mock, patch

def mock_public_webhook_dns():
    proxy = SimpleNamespace(
        getaddrinfo=Mock(return_value=[(socket.AF_INET, socket.SOCK_STREAM, 0, "", ("93.184.216.34", 443))]),
        SOCK_STREAM=socket.SOCK_STREAM,
        gaierror=socket.gaierror,
    )
    # Patch only the reference inside webhook_security: never socket.getaddrinfo globally.
    return patch("webhook_security.socket", new=proxy)
