# Changelog

Semantic versions. Every release lists its sandbox test result.

## Unreleased

- Addresses in `alert_emails` and codes in `regions` are now checked. A typo used to apply cleanly and then fail silently: SNS never sent a confirmation, or the function threw on an unknown region.
- `snapshot_days` must be 1 or more; `schedule` must be a `cron(...)`, `rate(...)` or `at(...)` expression.
- `terraform test`: plan-only checks that the function's policy only reads EC2, publishes to its own topic and writes its own logs, and that each address gets a subscription. No AWS account needed.
- Not sandbox-tested since 0.1.0; no resource arguments changed.

## 0.1.0 (2026-11-18)
- First release: Every Monday, one email listing unattached EBS volumes, unused Elastic IPs and snapshots older than 90 days, per region. It only reads: nothing is stopped or deleted.
- Sandbox test: **passed 2026-11-18** (AWS ap-south-1: apply, re-plan with no changes, destroy, nothing left).
