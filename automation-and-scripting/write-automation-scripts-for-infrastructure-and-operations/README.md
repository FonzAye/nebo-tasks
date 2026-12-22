# Task 24: Infrastructure automation script (OOP Python + boto3)

Provides an OOP Python inventory and stale-snapshot audit utility using `boto3` with standard retries, paginators, structured logging, and `--dry-run` safety before any destructive action.

## Usage

```bash
python3 aws_inventory.py --region eu-central-1 --dry-run
```

## Outcome Artifacts checklist

- OOP Python automation script using `boto3` (retries, paginators, logging, `--dry-run`): [aws_inventory.py](aws_inventory.py)
- Real execution stdout evidence: [evidence/inventory-output.png](evidence/inventory-output.png)
- Short README documenting usage and design: this file
