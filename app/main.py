import json
import os
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

APP_VERSION = os.getenv("APP_VERSION", "0.1.0-dev")
PORT = int(os.getenv("PORT", "8080"))


class HealthHandler(BaseHTTPRequestHandler):
    def _send_json(self, status_code: int, payload: dict) -> None:
        body = json.dumps(payload).encode("utf-8")
        self.send_response(status_code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self) -> None:
        if self.path == "/health":
            self._send_json(200, {"status": "ok"})
        elif self.path == "/ready":
            # Stateless check; expand if downstream readiness checks are added
            self._send_json(200, {"status": "ready"})
        elif self.path == "/version":
            self._send_json(200, {"version": APP_VERSION})
        else:
            self._send_json(404, {"error": "not found"})

    def log_message(self, format: str, *args) -> None:
        # Keep container stdout clean and structured for platform logs
        print(json.dumps({"level": "info", "message": format % args}), flush=True)


def run_server(port: int = PORT) -> ThreadingHTTPServer:
    server = ThreadingHTTPServer(("0.0.0.0", port), HealthHandler)
    return server


if __name__ == "__main__":
    srv = run_server(PORT)
    print(json.dumps({"level": "info", "message": f"Starting server on port {PORT}"}), flush=True)
    srv.serve_forever()
