# Task 6: CI/CD feedback loop (status badge and Resend email)

Adds a GitHub Actions status badge to the root [README](../../README.md) and email notifications via [notify](../../.github/actions/notify/action.yml) using the Resend API.

## Badge and notification policy

- **Badge interpretation**: reflects [p2-04-ci.yml](../../.github/workflows/p2-04-ci.yml) on `branch=main` (CI + Dev deploy workflow status). Green means the latest `main` run passed, red means it failed, and grey means no run or in progress. `evidence/badge-failing.png` was captured against `?branch=p2-06` during PR #7's failing test run.
- **Channel and frequency**: plain-text emails sent via Resend (`onboarding@resend.dev`). PR CI notifies only on failure (`notify_pr_fail`); Dev deploys (`notify_dev`) and Prod deploys ([p2-04-deploy-prod.yml](../../.github/workflows/p2-04-deploy-prod.yml)) notify on both success and failure. Success notification evidence (`evidence/cd-success-notify.png`) is shown for `deploy_dev` because green PRs do not send mail.
- **Subscribe and manage**: update `NOTIFY_TO` or rotate `RESEND_API_KEY` with `gh secret set <NAME>`. Because `onboarding@resend.dev` is Resend's sandbox sender, it delivers only to the Resend account owner's verified email; adding external subscribers requires verifying a domain in Resend and updating `from` in `action.yml`.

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
