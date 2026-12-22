#!/usr/bin/env python3
"""OOP AWS inventory and dry-run hygiene helper for Task 24."""

import argparse
import json
import logging
import os

import boto3
from botocore.config import Config

BOTO_CFG = Config(retries={"max_attempts": 5, "mode": "standard"})


class AwsInventory:
    def __init__(self, region: str) -> None:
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
        buckets = [b["Name"] for b in self.s3.list_buckets().get("Buckets", [])]
        return {
            "region": self.region,
            "dry_run": dry_run,
            "running_ec2_count": len(self.running_instances()),
            "nebo_log_groups": self.log_groups(),
            "bucket_count": len(buckets),
        }


def main() -> None:
    logging.basicConfig(level=logging.INFO, format="%(levelname)s %(message)s")
    parser = argparse.ArgumentParser()
    parser.add_argument("--region", default=os.environ.get("AWS_REGION", "eu-central-1"))
    parser.add_argument("--dry-run", action="store_true", default=True)
    args = parser.parse_args()

    inv = AwsInventory(args.region)
    report = inv.snapshot(dry_run=args.dry_run)
    logging.info("Inventory complete for %s (dry_run=%s)", args.region, args.dry_run)
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()
