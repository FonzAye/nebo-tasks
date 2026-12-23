#!/usr/bin/env python3
"""Run a CloudWatch Logs Insights query against /nebo/p6-19/app."""

import argparse
import json
import logging
import os
import sys
import time

import boto3
from botocore.config import Config
from botocore.exceptions import BotoCoreError, ClientError

BOTO_CFG = Config(retries={"max_attempts": 5, "mode": "standard"})
DEFAULT_QUERY = (
    "fields @timestamp, service, level, status, latency_ms, msg "
    "| filter level = 'ERROR' "
    "| sort @timestamp desc "
    "| limit 10"
)


def run_insights(region: str, log_group: str, minutes: int, query: str) -> list[dict]:
    if minutes <= 0:
        raise ValueError("--minutes must be greater than 0")
    logs = boto3.client("logs", region_name=region, config=BOTO_CFG)
    end_ts = int(time.time())
    start_ts = end_ts - (minutes * 60)

    started = logs.start_query(
        logGroupName=log_group,
        startTime=start_ts,
        endTime=end_ts,
        queryString=query,
    )
    query_id = started["queryId"]

    for _ in range(30):
        resp = logs.get_query_results(queryId=query_id)
        if resp["status"] in ("Complete", "Failed", "Cancelled", "Timeout"):
            if resp["status"] != "Complete":
                raise RuntimeError(f"Logs Insights query ended with status {resp['status']}")
            return [
                {item["field"]: item["value"] for item in row if item["field"] != "@ptr"}
                for row in resp.get("results", [])
            ]
        time.sleep(2)

    raise TimeoutError("Logs Insights query timed out")


def main() -> int:
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
    parser = argparse.ArgumentParser(description="Run a CloudWatch Logs Insights query.")
    parser.add_argument("--log-group", default="/nebo/p6-19/app")
    parser.add_argument("--minutes", type=int, default=120)
    parser.add_argument("--region", default=os.environ.get("AWS_REGION", "eu-central-1"))
    parser.add_argument("--query", default=DEFAULT_QUERY)
    parser.add_argument("--output", choices=("json", "lines"), default="json")
    args = parser.parse_args()

    try:
        rows = run_insights(args.region, args.log_group, args.minutes, args.query)
    except (ValueError, RuntimeError, TimeoutError, BotoCoreError, ClientError) as err:
        logging.error("Logs Insights query failed: %s", err)
        return 1

    logging.info("Logs Insights returned %d rows from %s", len(rows), args.log_group)
    if args.output == "lines":
        for row in rows:
            print(json.dumps(row))
    else:
        print(json.dumps(rows, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
