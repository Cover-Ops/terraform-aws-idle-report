# A Monday email of idle volumes, Elastic IPs and old snapshots in Mumbai and Hyderabad.
locals {
  project     = "acme"
  environment = "production"
  owner       = "platform@acme.example"
}

provider "aws" {
  region = "ap-south-2"

  # The same mandatory tags on everything else you create with this provider.
  default_tags {
    tags = {
      Project     = local.project
      Environment = local.environment
      Owner       = local.owner
      CostCentre  = "engineering"
      ManagedBy   = "terraform"
    }
  }
}

module "idle_report" {
  source = "../.."
  # After publishing: source = "github.com/Cover-Ops/terraform-aws-idle-report?ref=v0.1.0"

  project      = local.project
  environment  = local.environment
  owner        = local.owner
  alert_emails = ["platform@acme.example"]
  regions      = ["ap-south-1", "ap-south-2"]
}
