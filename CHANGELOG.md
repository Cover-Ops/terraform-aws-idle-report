# Changelog

Semantic versions. Every release lists its sandbox test result.

## 0.1.0 (2026-11-18)
- First release: Every Monday, one email listing unattached EBS volumes, unused Elastic IPs and snapshots older than 90 days, per region. It only reads: nothing is stopped or deleted.
- Sandbox test: **passed 2026-11-18** (AWS ap-south-1: apply, re-plan with no changes, destroy, nothing left).
