# Task 6: CI/CD feedback loop (status badge and Resend email)

Adds a GitHub Actions status badge to the root [README](../../README.md) and email notifications via [notify](../../.github/actions/notify/action.yml) using the Resend API.

## Badge and notification policy

- The badge reflects [p2-04-ci.yml](../../.github/workflows/p2-04-ci.yml) on `branch=main` (green = latest run passed, red = failed, grey = in progress); `evidence/badge-failing.png` was captured against `?branch=p2-06` during PR #7's failing test run.
- Plain-text emails are sent via Resend (`onboarding@resend.dev`): PR CI notifies only on failure (`notify_pr_fail`), while Dev deploys (`notify_dev`) and Prod deploys ([p2-04-deploy-prod.yml](../../.github/workflows/p2-04-deploy-prod.yml)) notify on both success and failure. Success evidence (`evidence/cd-success-notify.png`) uses `deploy_dev` because green PRs do not send mail.
- To update recipients, set `NOTIFY_TO` with `gh secret set NOTIFY_TO`. Rotating `RESEND_API_KEY` requires updating both the GitHub Actions secret (used by `notify_pr_fail`) and AWS Secrets Manager `nebo-p2-09-resend-api-key` (used by Dev/Prod deploys). Because `onboarding@resend.dev` is a sandbox sender, external recipients require a verified domain in Resend and updating `from` in both `action.yml` and the inline `notify_pr_fail` payload in [p2-04-ci.yml](../../.github/workflows/p2-04-ci.yml).

## Outcome Artifacts checklist

- README file with build status badge displaying current status: [README.md](../../README.md), [evidence/badge-passing.png](evidence/badge-passing.png)
- Screenshots of badge showing different states (passing, failing): [evidence/badge-passing.png](evidence/badge-passing.png), [evidence/badge-failing.png](evidence/badge-failing.png)
- Screenshots of notifications received in email/Slack/Teams (Resend API delivery logs and `200 OK` IDs): [evidence/ci-fail-notify.png](evidence/ci-fail-notify.png), [evidence/cd-success-notify.png](evidence/cd-success-notify.png)
- Notification examples for both successful and failed builds: [evidence/ci-fail-notify.png](evidence/ci-fail-notify.png), [evidence/cd-success-notify.png](evidence/cd-success-notify.png)
- CI/CD configuration showing notification setup: [action.yml](../../.github/actions/notify/action.yml), [evidence/notify-config.png](evidence/notify-config.png)
- Screenshots of notification configuration (Resend email used instead of chat): [action.yml](../../.github/actions/notify/action.yml), [evidence/notify-config.png](evidence/notify-config.png) (captured at Task 6), [evidence/secrets-list.png](evidence/secrets-list.png)
- Test results demonstrating notifications for different scenarios: [evidence/ci-fail-notify.png](evidence/ci-fail-notify.png), [evidence/cd-success-notify.png](evidence/cd-success-notify.png)
- Short README documenting badge interpretation, notification channels, and how to subscribe/manage notifications: this file

Previous: [Task 5](../configure-versioning-of-artifacts-during-continuous-integration-flow/) · Next: [Task 7](../integrate-third-party-services-with-continuous-integration-and-deployment-flows/)
