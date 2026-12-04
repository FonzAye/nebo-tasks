# Task 6: CI/CD feedback loop (status badge and Resend email)

Adds a GitHub Actions status badge to the root [README](../../README.md) and email notifications via [notify](../../.github/actions/notify/action.yml) using the Resend API.

## Notification policy

- PR CI: sends only on failure (`notify_pr_fail` in [p2-04-ci.yml](../../.github/workflows/p2-04-ci.yml)) to avoid noise on green PRs.
- Dev deploy: sends on every `main` deploy (`notify_dev` success or failure).
- Prod deploy: sends on every `workflow_dispatch` prod run ([p2-04-deploy-prod.yml](../../.github/workflows/p2-04-deploy-prod.yml)).
- Secrets: `RESEND_API_KEY` and `NOTIFY_TO` live in GitHub Actions Secrets (names shown via `gh secret list`; values never committed or logged).

## Outcome Artifacts checklist

- README file with build status badge displaying current status: [README.md](../../README.md), [evidence/badge-passing.png](evidence/badge-passing.png)
- Screenshots of badge showing different states (passing, failing): [evidence/badge-passing.png](evidence/badge-passing.png), [evidence/badge-failing.png](evidence/badge-failing.png)
- Screenshots of notifications received in email/Slack/Teams: [evidence/ci-fail-notify.png](evidence/ci-fail-notify.png), [evidence/cd-success-notify.png](evidence/cd-success-notify.png)
- Notification examples for both successful and failed builds: [evidence/ci-fail-notify.png](evidence/ci-fail-notify.png), [evidence/cd-success-notify.png](evidence/cd-success-notify.png)
- CI/CD configuration showing notification setup: [action.yml](../../.github/actions/notify/action.yml), [evidence/notify-config.png](evidence/notify-config.png)
- Screenshots of notification configuration in chat platform / secrets: [evidence/secrets-list.png](evidence/secrets-list.png)
- Test results demonstrating notifications for different scenarios: [evidence/ci-fail-notify.png](evidence/ci-fail-notify.png), [evidence/cd-success-notify.png](evidence/cd-success-notify.png)
- Short README documenting badge interpretation, notification channels, and how to subscribe/manage notifications: this file

Previous: [Task 5](../configure-versioning-of-artifacts-during-continuous-integration-flow/) · Next: [Task 7](../integrate-third-party-services-with-continuous-integration-and-deployment-flows/)
