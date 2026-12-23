#!/usr/bin/env python3
"""OOP AWS inventory and dry-run hygiene helper for Task 24."""

import argparse
import json
import logging
import os
import re
import sys

import boto3
from botocore.config import Config
from botocore.exceptions import BotoCoreError, ClientError

BOTO_CFG = Config(retries={"max_attempts": 5, "mode": "standard"})
REGION_RE = re.compile(r"^[a-z]{2}(?:-[a-z]+)+-\d+$")


class AwsInventory:
    def __init__(self, region: str) -> None:
        if not REGION_RE.match(region):
            raise ValueError(f"invalid AWS region: {region}")
        self.region = region
        self.ec2 = boto3.client("ec2", region_name=region, config=BOTO_CFG)
        self.logs = boto3.client("logs", region_name=region, config=BOTO_CFG)
        self.s3 = boto3.client("s3", region_name=region, config=BOTO_CFG)

    def running_instances(self) -> list[str]:
        ids: list[str] = []
        paginator = self.ec2.get_paginator("describe_instances")
        for page in paginator.paginate(Filters=[{"Name": "instance-state-name", "Values": ["running"]}]):
            for res in page.get("Reservations", []):
                for inst in res.get("Instances", []):
                    ids.append(inst["InstanceId"])
        return ids

    def log_groups(self) -> list[str]:
        names: list[str] = []
        paginator = self.logs.get_paginator("describe_log_groups")
        for page in paginator.paginate(logGroupNamePrefix="/nebo/"):
            for lg in page.get("logGroups", []):
                names.append(lg["logGroupName"])
        return names

    def snapshot(self, dry_run: bool) -> dict:
        logging.info("listing running EC2 instances in %s", self.region)
        ec2_ids = self.running_instances()
        logging.info("listing /nebo/ log groups in %s", self.region)
        groups = self.log_groups()
        logging.info("listing S3 buckets")
        buckets = [b["Name"] for b in self.s3.list_buckets().get("Buckets", [])]
        return {
            "region": self.region,
            "dry_run": dry_run,
            "running_ec2_count": len(ec2_ids),
            "nebo_log_groups": groups,
            "bucket_count": len(buckets),
        }


def main() -> int:
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
    parser = argparse.ArgumentParser(description="Read-only AWS inventory helper for nebo-tasks.")
    parser.add_argument("--region", default=os.environ.get("AWS_REGION", "eu-central-1"))
    parser.add_argument(
        "--dry-run",
        action=argparse.BooleanOptionalAction,
        default=True,
        help="report only (default: true); pass --no-dry-run to mark an active run",
    )
    args = parser.parse_args()

    logging.info("starting inventory for %s (dry_run=%s)", args.region, args.dry_run)
    try:
        inv = AwsInventory(args.region)
        report = inv.snapshot(dry_run=args.dry_run)
    except (ValueError, BotoCoreError, ClientError) as err:
        logging.error("inventory failed: %s", err)
        return 1

    logging.info("inventory complete for %s", args.region)
    print(json.dumps(report, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
