import json
import logging

logger = logging.getLogger()
logger.setLevel(logging.INFO)


def handler(event, _context):
    for record in event.get("Records", []):
        msg = record.get("Sns", {}).get("Message", "{}")
        try:
            payload = json.loads(msg)
        except ValueError:
            payload = {"raw": msg}
        logger.info(
            json.dumps(
                {
                    "alarm": payload.get("AlarmName"),
                    "state": payload.get("NewStateValue"),
                    "reason": payload.get("NewStateReason"),
                    "runbook": "observability/set-up-alerts-for-monitoring-and-logging-services/README.md",
                }
            )
        )
    return {"ok": True}
