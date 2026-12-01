import json
import os
import time
import urllib.error
import urllib.request

import boto3
from botocore.exceptions import ClientError

ssm = boto3.client("ssm")
cloudwatch = boto3.client("cloudwatch")

ENDPOINTS_PARAM = os.environ.get("ENDPOINTS_PARAM", "/nebo-task3/endpoints")
METRIC_NAMESPACE = os.environ.get("METRIC_NAMESPACE", "Nebo/ServerlessMonitor")


def check_endpoint(url, timeout_sec=5):
    start = time.monotonic()
    req = urllib.request.Request(url, method="GET", headers={"User-Agent": "nebo-monitor/1.0"})
    try:
        with urllib.request.urlopen(req, timeout=timeout_sec) as resp:
            latency_ms = round((time.monotonic() - start) * 1000, 2)
            healthy = 200 <= resp.status < 400
            return {"url": url, "status": resp.status, "latency_ms": latency_ms, "healthy": healthy}
    except urllib.error.HTTPError as err:
        latency_ms = round((time.monotonic() - start) * 1000, 2)
        return {"url": url, "status": err.code, "latency_ms": latency_ms, "healthy": False}
    except (urllib.error.URLError, TimeoutError) as err:
        latency_ms = round((time.monotonic() - start) * 1000, 2)
        return {"url": url, "status": 0, "latency_ms": latency_ms, "healthy": False, "error": str(err)}


def publish_metrics(results):
    metric_data = [
        {
            "MetricName": "EndpointsChecked",
            "Value": len(results),
            "Unit": "Count",
        }
    ]
    for item in results:
        dims = [{"Name": "Endpoint", "Value": item["url"]}]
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

    cloudwatch.put_metric_data(Namespace=METRIC_NAMESPACE, MetricData=metric_data)


def lambda_handler(event, context):
    try:
        param = ssm.get_parameter(Name=ENDPOINTS_PARAM)
        endpoints = json.loads(param["Parameter"]["Value"])
    except (ClientError, json.JSONDecodeError) as err:
        print(json.dumps({"level": "ERROR", "msg": "failed to load endpoints", "error": str(err)}))
        raise

    results = [check_endpoint(url) for url in endpoints]
    publish_metrics(results)

    for item in results:
        print(json.dumps({"level": "INFO", **item}))

    return {
        "statusCode": 200,
        "checked": len(results),
        "healthy": sum(1 for r in results if r["healthy"]),
    }
