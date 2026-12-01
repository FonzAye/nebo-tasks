from http.server import BaseHTTPRequestHandler, HTTPServer
import pathlib
import sys
import threading
import unittest
from unittest.mock import patch

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "python"))

with patch("boto3.client"):
    import lambda_function


class _Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        code = 500 if self.path == "/fail" else 200
        self.send_response(code)
        self.end_headers()

    def log_message(self, format, *args):
        return


class TestEndpointMonitor(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.server = HTTPServer(("127.0.0.1", 0), _Handler)
        cls.port = cls.server.server_address[1]
        cls.thread = threading.Thread(target=cls.server.serve_forever, daemon=True)
        cls.thread.start()

    @classmethod
    def tearDownClass(cls):
        cls.server.shutdown()
        cls.server.server_close()

    def test_healthy_endpoint(self):
        res = lambda_function.check_endpoint(f"http://127.0.0.1:{self.port}/ok")
        self.assertTrue(res["healthy"])
        self.assertEqual(res["status"], 200)

    def test_http_500_endpoint(self):
        res = lambda_function.check_endpoint(f"http://127.0.0.1:{self.port}/fail")
        self.assertFalse(res["healthy"])
        self.assertEqual(res["status"], 500)

    def test_malformed_url_does_not_raise(self):
        res = lambda_function.check_endpoint("example.com")
        self.assertFalse(res["healthy"])
        self.assertEqual(res["status"], 0)
        self.assertIn("error", res)


if __name__ == "__main__":
    unittest.main()
