import threading
import unittest
import urllib.error
import urllib.request

from app.main import run_server


class TestEndpoints(unittest.TestCase):
    def test_endpoints(self):
        server = run_server(0)
        port = server.server_address[1]
        thread = threading.Thread(target=server.serve_forever, daemon=True)
        thread.start()

        try:
            base_url = f"http://127.0.0.1:{port}"

            with urllib.request.urlopen(f"{base_url}/health", timeout=2) as resp:
                self.assertEqual(resp.status, 200)
                self.assertIn(b'"status": "ok"', resp.read())

            with urllib.request.urlopen(f"{base_url}/ready", timeout=2) as resp:
                self.assertEqual(resp.status, 200)
                self.assertIn(b'"status": "ready"', resp.read())

            with urllib.request.urlopen(f"{base_url}/version", timeout=2) as resp:
                self.assertEqual(resp.status, 200)
                self.assertIn(b'"version"', resp.read())

            with self.assertRaises(urllib.error.HTTPError) as ctx:
                urllib.request.urlopen(f"{base_url}/missing", timeout=2)
            self.assertEqual(ctx.exception.code, 404)
        finally:
            server.shutdown()
            server.server_close()


if __name__ == "__main__":
    unittest.main()
