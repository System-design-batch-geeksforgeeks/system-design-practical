#!/usr/bin/env python3
"""Tiny backend: JSON identity so the load balancer choice is visible."""
from __future__ import annotations

import json
import os
import socket
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, urlparse

NAME = os.environ.get("BACKEND_NAME", socket.gethostname())
HITS = 0
LOCK = threading.Lock()


class Handler(BaseHTTPRequestHandler):
    def log_message(self, fmt: str, *args) -> None:
        return

    def _send(self, code: int, payload: dict) -> None:
        body = json.dumps(payload).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("X-Backend", NAME)
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self) -> None:  # noqa: N802
        global HITS
        parsed = urlparse(self.path)
        path = parsed.path
        qs = parse_qs(parsed.query)
        if path in ("/health", "/nginx-health"):
            self._send(200, {"ok": True, "server": NAME})
            return
        if path == "/slow":
            ms = int(qs.get("ms", ["1500"])[0])
            time.sleep(ms / 1000.0)
        with LOCK:
            HITS += 1
            n = HITS
        self._send(
            200,
            {
                "server": NAME,
                "hits": n,
                "path": path,
                "user": (qs.get("user") or [None])[0],
            },
        )

    def do_POST(self) -> None:  # noqa: N802
        self.do_GET()


def main() -> None:
    port = int(os.environ.get("PORT", "8080"))
    httpd = ThreadingHTTPServer(("0.0.0.0", port), Handler)
    print(f"{NAME} listening on {port}", flush=True)
    httpd.serve_forever()


if __name__ == "__main__":
    main()
