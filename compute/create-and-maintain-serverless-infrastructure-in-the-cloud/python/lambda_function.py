from concurrent.futures import ThreadPoolExecutor
import json
import os
import time
import urllib.error
import urllib.parse
import urllib.request

import boto3
from botocore.exceptions import ClientError

ssm = boto3.client("ssm")
cloudwatch = boto3.client("cloudwatch")

ENDPOINTS_PARAM = os.environ.get("ENDPOINTS_PARAM", "/nebo-task3/endpoints")
METRIC_NAMESPACE = os.environ.get("METRIC_NAMESPACE", "Nebo/ServerlessMonitor")


def check_endpoint(url, timeout=5):
    start = time.monotonic()
    try:
        parsed = urllib.parse.urlsplit(url)
        if parsed.scheme not in ("http", "https") or not parsed.netloc:
            raise ValueError(f"invalid URL: {url}")
        req = urllib.request.Request(url, method="GET", headers={"User-Agent": "nebo-monitor/1.0"})
        with urllib.request.urlopen(req, timeout=timeout) as resp:  # nosec B310 - scheme validated to http/https above
            latency_ms = round((time.monotonic() - start) * 1000, 2)
            return {"url": url, "status": resp.status, "latency_ms": latency_ms, "healthy": True}
    except urllib.error.HTTPError as err:
        latency_ms = round((time.monotonic() - start) * 1000, 2)
        return {"url": url, "status": err.code, "latency_ms": latency_ms, "healthy": False}
    except Exception as err:
        latency_ms = round((time.monotonic() - start) * 1000, 2)
        return {"url": url, "status": 0, "latency_ms": latency_ms, "healthy": False, "error": str(err)}


def publish_metrics(results):
    unhealthy_count = sum(1 for item in results if not item["healthy"])
    metric_data = [
        {"MetricName": "EndpointsChecked", "Value": len(results), "Unit": "Count"},
        {"MetricName": "EndpointsUnhealthy", "Value": unhealthy_count, "Unit": "Count"},
    ]
    for item in results:
        dims = [{"Name": "Endpoint", "Value": item["url"][:250]}]
        metric_data.append({
            "MetricName": "EndpointHealthy",
            "Dimensions": dims,
            "Value": 1 if item["healthy"] else 0,
            "Unit": "Count",
        })
        metric_data.append({
            "MetricName": "EndpointLatencyMs",
            "Dimensions": dims,
            "Value": item["latency_ms"],
            "Unit": "Milliseconds",
        })

    for i in range(0, len(metric_data), 20):
        cloudwatch.put_metric_data(
            Namespace=METRIC_NAMESPACE,
            MetricData=metric_data[i:i + 20],
        )


def lambda_handler(event, context):
    try:
        param = ssm.get_parameter(Name=ENDPOINTS_PARAM)
        endpoints = json.loads(param["Parameter"]["Value"])
        if not isinstance(endpoints, list) or not all(isinstance(u, str) for u in endpoints):
            raise ValueError("SSM endpoints parameter must be a JSON list of URLs")
    except (ClientError, json.JSONDecodeError, ValueError) as err:
        print(json.dumps({"level": "ERROR", "msg": "failed to load endpoints", "error": str(err)}))
        raise

    with ThreadPoolExecutor(max_workers=5) as pool:
        results = list(pool.map(check_endpoint, endpoints))

    for item in results:
        level = "INFO" if item["healthy"] else "WARN"
        print(json.dumps({"level": level, **item}))

    publish_metrics(results)

    return {
        "checked": len(results),
        "healthy": sum(1 for r in results if r["healthy"]),
        "unhealthy": sum(1 for r in results if not r["healthy"]),
    }
