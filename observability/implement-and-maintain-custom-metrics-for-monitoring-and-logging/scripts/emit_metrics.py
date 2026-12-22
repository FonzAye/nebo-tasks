#!/usr/bin/env python3
"""Emit custom CloudWatch metrics and structured JSON logs for Task 19."""

import argparse
import json
import logging
import os
import random
import time

import boto3
from botocore.config import Config

NAMESPACE = "NeboP619/App"
LOG_GROUP = "/nebo/p6-19/app"
LOG_STREAM = "menu-api-prod"
BOTO_CFG = Config(retries={"max_attempts": 5, "mode": "standard"})


def emit(region: str, events: int) -> None:
    cw = boto3.client("cloudwatch", region_name=region, config=BOTO_CFG)
    logs = boto3.client("logs", region_name=region, config=BOTO_CFG)

    try:
        logs.create_log_stream(logGroupName=LOG_GROUP, logStreamName=LOG_STREAM)
    except logs.exceptions.ResourceAlreadyExistsException:
        pass

    rng = random.SystemRandom()
    now_ms = int(time.time() * 1000)
    log_events = []
    metric_data = []

    for i in range(events):
        is_error = (i % 4 == 0)
        latency = rng.randint(180, 420) if is_error else rng.randint(25, 95)
        level = "ERROR" if is_error else "INFO"
        status = 500 if is_error else 200
        payload = {
            "ts": now_ms + i * 100,
            "service": "menu-api",
            "env": "prod",
            "level": level,
            "status": status,
            "latency_ms": latency,
            "path": "/items",
            "msg": "upstream timeout" if is_error else "request ok",
        }
        log_events.append({"timestamp": now_ms + i * 100, "message": json.dumps(payload)})
        metric_data.extend([
            {
                "MetricName": "RequestCount",
                "Dimensions": [
                    {"Name": "Service", "Value": "menu-api"},
                    {"Name": "Env", "Value": "prod"},
                ],
                "Value": 1,
                "Unit": "Count",
            },
            {
                "MetricName": "LatencyMs",
                "Dimensions": [
                    {"Name": "Service", "Value": "menu-api"},
                    {"Name": "Env", "Value": "prod"},
                ],
                "Value": latency,
                "Unit": "Milliseconds",
            },
        ])

    logs.put_log_events(logGroupName=LOG_GROUP, logStreamName=LOG_STREAM, logEvents=log_events)
    for idx in range(0, len(metric_data), 20):
        cw.put_metric_data(Namespace=NAMESPACE, MetricData=metric_data[idx : idx + 20])

    logging.info("Published %d log events and %d metric points to %s", len(log_events), len(metric_data), NAMESPACE)


def main() -> None:
    logging.basicConfig(level=logging.INFO, format="%(levelname)s %(message)s")
    parser = argparse.ArgumentParser()
    parser.add_argument("--events", type=int, default=12)
    parser.add_argument("--region", default=os.environ.get("AWS_REGION", "eu-central-1"))
    args = parser.parse_args()
    emit(args.region, args.events)


if __name__ == "__main__":
    main()
