# Weekly idle-resource report

A CoverOps Marketplace kit. Unattached disks, unused Elastic IPs and forgotten snapshots bill every hour and are easy to miss. This kit emails a list of them every Monday, per region, so someone can decide. It only reads. Terraform ≥ 1.6 or OpenTofu ≥ 1.6, AWS provider 6.x. Apache 2.0.

> Status: **v0.1.0, tested on 2026-11-18**: applied, re-planned with no changes and destroyed on a sandbox AWS account (ap-south-1), nothing left behind. Run `terraform plan` before you apply it to your account.

## What it creates

| Resource | Why | Cost |
|---|---|---|
| Lambda function (Python, arm64, 128 MB) with read-only EC2 permissions | Lists the idle resources in each region | Free tier |
| SNS topic with your email subscriptions | Delivers the report | Free (first 1,000 emails a month) |
| EventBridge Scheduler schedule, Mondays 09:00 IST | Runs it weekly | Free |
| IAM roles for the function and the schedule | Read and publish, nothing else | Free |

**Estimated monthly cost: ₹0** (estimate, at AWS list prices). Runs once a week for seconds.

## Mandatory tags
The kit's `tags` output is `Project`, `Environment`, `Owner`, `CostCentre`, `ManagedBy` and `Kit`. Put the same tags in your provider's `default_tags` (see the example) so everything you create carries them. The CoverOps Platform reads these tags to say who owns each rupee.

## Use

```hcl
module "idle_report" {
  source = "github.com/Cover-Ops/terraform-aws-idle-report?ref=v0.1.0"

  project      = "acme"
  environment  = "production"
  owner        = "platform@acme.example"
  alert_emails = ["platform@acme.example"]
  regions      = ["ap-south-1"]
}
```

Full example: [`examples/basic`](examples/basic).

## Inputs

| Name | Description | Default |
|---|---|---|
| `project` | Short name of the product or company, used in names and the Project tag (lowercase, digits, hyphens). | required |
| `environment` | Which environment this is: production, staging or development. | required |
| `owner` | Who answers for spend on what this kit manages: a team or a person's email. Goes in the Owner tag. | required |
| `cost_centre` | Cost centre or budget line for the CostCentre tag, e.g. engineering. | `engineering` |
| `alert_emails` | Who gets the weekly email. Each address must confirm the SNS subscription email once. | required |
| `regions` | Regions to check. Leave empty for the region the kit is applied in. | `[]` |
| `snapshot_days` | Report snapshots older than this many days. | `90` |
| `schedule` | When the report is sent (EventBridge Scheduler expression, Asia/Kolkata time). Default: Monday 09:00. | `cron(0 9 ? * MON *)` |
| `extra_tags` | More tags to add to everything this kit creates. | `{}` |

## Outputs

| Name | Description |
|---|---|
| `tags` | The mandatory tags. Pass them to your provider's `default_tags` so everything you build carries them. |
| `function_name` | The report function. Run it once by hand (Test in the Lambda console) to get this week's email now. |
| `topic_arn` | The SNS topic the report goes to. Subscribe Slack or more addresses to it if you like. |

## Tests

`terraform test` runs plan-only checks: no account, no credentials, nothing created. The AWS provider is real but gets dummy credentials and an overridden account id, so the IAM statements the tests assert on are the ones the provider would really write. The tests need Terraform 1.11 or later; the module itself needs only 1.6. `python test_idlereport.py` checks which resources count as idle.

## Good to know
- Each address gets an AWS confirmation email first; the report is sent only to confirmed addresses.
- It never changes anything. Check each item before you delete it: a detached volume may be someone's only copy.
- The CoverOps Platform finds the same waste and more, prices it in rupees and can fix it with approval; this kit is the free, do-it-yourself version.
- Get this week's report now: open the function in the Lambda console and press Test.

## Support
Open an issue on GitHub. Want CoverOps engineers to apply it for you? See the setup service on marketplace.coverops.dev.

## Trademarks
Not affiliated with, endorsed by or sponsored by the owners of AWS, Terraform, OpenTofu and GitHub. These names are used only to describe what the kit works with; any trademarks belong to their owners.
