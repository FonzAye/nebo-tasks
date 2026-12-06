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

    def log_message(self, fmt, *args):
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

    def test_lambda_handler_and_metrics(self):
        with (
            patch.object(lambda_function.ssm, "get_parameter", return_value={
                "Parameter": {"Value": f'["http://127.0.0.1:{self.port}/ok", "http://127.0.0.1:{self.port}/fail"]'}
            }),
            patch.object(lambda_function.cloudwatch, "put_metric_data") as mock_cw,
        ):
            out = lambda_function.lambda_handler({}, None)
            self.assertEqual(out, {"checked": 2, "healthy": 1, "unhealthy": 1})
            mock_cw.assert_called_once()
            metric_names = [m["MetricName"] for m in mock_cw.call_args.kwargs["MetricData"]]
            self.assertIn("EndpointsChecked", metric_names)
            self.assertIn("EndpointsUnhealthy", metric_names)

    def test_publish_metrics_chunks_over_20(self):
        results = [
            {"url": f"https://example.com/{i}", "healthy": True, "latency_ms": 10.0}
            for i in range(11)
        ]
        with patch.object(lambda_function.cloudwatch, "put_metric_data") as mock_cw:
            lambda_function.publish_metrics(results)
            self.assertEqual(mock_cw.call_count, 2)
            sizes = [len(c.kwargs["MetricData"]) for c in mock_cw.call_args_list]
            self.assertEqual(sizes, [20, 4])


if __name__ == "__main__":
    unittest.main()
