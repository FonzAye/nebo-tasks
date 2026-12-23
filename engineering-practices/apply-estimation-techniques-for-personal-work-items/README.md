# Task 28: Estimation for personal work items

Tracks Tasks 10–28 on the `nebo-tasks` GitHub Project board (`https://github.com/users/FonzAye/projects/2`) with consistent hour-based estimates (`Estimate (hrs)`) and phase iterations (`Phase 3`–`Phase 8`).

## Estimation breakdown

Unit: hours (`NUMBER` field `Estimate (hrs)`). Total from Project #2: **44 hours** (earlier README text had an off-by-one `43`).

| Issue | Phase | Task | Est. (hrs) | Confidence |
|---|---|---|---:|---|
| `#55` | Phase 3 | `p3-10` secret management | 2 | High |
| `#57` | Phase 3 | `p3-11` encryption & access controls | 3 | High |
| `#59` | Phase 3 | `p3-12` archiving & AWS Backup | 3 | Medium (initial S3 backup wait) |
| `#60` | Phase 4 | `p4-13` public DNS | 2 | High |
| `#61` | Phase 4 | `p4-14` VPC peering | 3 | High |
| `#62` | Phase 4 | `p4-15` CloudFront + OAC | 3 | Medium (distribution teardown time) |
| `#66` | Phase 5 | `p5-16` RDS PostgreSQL | 4 | High |
| `#67` | Phase 5 | `p5-17` DynamoDB | 2 | High |
| `#68` | Phase 5 | `p5-18` ElastiCache Redis | 3 | High |
| `#70` | Phase 6 | `p6-19` custom metrics & logs | 2 | High |
| `#71` | Phase 6 | `p6-20` CloudWatch alerts | 3 | Medium (alarm state transitions) |
| `#72` | Phase 6 | `p6-21` container observability | 3 | High |
| `#73` | Phase 6 | `p6-22` container troubleshooting | 2 | High |
| `#74` | Phase 7 | `p7-23` dev environment | 1 | High |
| `#75` | Phase 7 | `p7-24` automation script | 2 | High |
| `#76` | Phase 7 | `p7-25` query scripts | 2 | High |
| `#77` | Phase 7 | `p7-26` secure coding | 2 | High |
| `#78` | Phase 8 | `p8-27` formalized issues | 1 | High |
| `#79` | Phase 8 | `p8-28` estimation | 1 | High |

## Assumptions, calibration, and lessons learned

- Estimates assume pre-configured AWS CLI, Terraform, Docker, and local linters, with one teardown cycle per task.
- Medium-confidence items were the ones gated by asynchronous AWS timers (AWS Backup S3 initial backup ~26 min, CloudFront disable/delete, CloudWatch alarm evaluation buckets).
- Calibration: add explicit buffer time for async AWS operations and separate alarm datapoint buckets before estimating future cloud labs.

## Outcome Artifacts checklist

- Project board fields (`Status`, `Estimate (hrs)`, `Iteration`) and populated items: [evidence/project-board.png](evidence/project-board.png)
- Short README documenting estimation unit and rationale: this file
