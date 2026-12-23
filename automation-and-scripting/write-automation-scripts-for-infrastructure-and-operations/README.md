# Task 24: Infrastructure automation script (OOP Python + boto3)

Provides an OOP Python read-only AWS inventory utility (`AwsInventory`) using `boto3` with standard retries, paginators, timestamped logging (start, steps, errors, end), region validation, and a `--dry-run` / `--no-dry-run` flag.

## Prerequisites and usage

Requires Python 3, `boto3`, and active AWS credentials (`AWS_PROFILE` / `AWS_REGION`).

```bash
python3 aws_inventory.py --region eu-central-1 --dry-run
python3 aws_inventory.py --help
```

Import as a module:

```python
from aws_inventory import AwsInventory
report = AwsInventory("eu-central-1").snapshot(dry_run=True)
```

## Outcome Artifacts checklist

- OOP Python automation script using `boto3` (retries, paginators, logging, `--dry-run`): [aws_inventory.py](aws_inventory.py)
- Real execution stdout evidence: [evidence/inventory-output.png](evidence/inventory-output.png)
- Short README documenting usage and design: this file
