variable "project" {
  description = "Short name of the product or company, used in names and the Project tag (lowercase, digits, hyphens)."
  type        = string
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,30}$", var.project))
    error_message = "Use 2-31 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "environment" {
  description = "Which environment this is: production, staging or development."
  type        = string
  validation {
    condition     = contains(["production", "staging", "development"], var.environment)
    error_message = "Use production, staging or development."
  }
}

variable "owner" {
  description = "Who answers for spend on what this kit manages: a team or a person's email. Goes in the Owner tag."
  type        = string
}

variable "cost_centre" {
  description = "Cost centre or budget line for the CostCentre tag, e.g. engineering."
  type        = string
  default     = "engineering"
}

variable "alert_emails" {
  description = "Who gets the weekly email. Each address must confirm the SNS subscription email once."
  type        = list(string)
  validation {
    condition     = length(var.alert_emails) > 0
    error_message = "Give at least one email address."
  }
  validation {
    # A typo here fails silently: SNS never delivers the confirmation, and no report arrives.
    condition     = alltrue([for e in var.alert_emails : can(regex("^[^@[:space:]]+@[^@[:space:]]+\\.[^@[:space:]]+$", e))])
    error_message = "Each entry must be an email address, e.g. platform@acme.example."
  }
}

variable "regions" {
  description = "Regions to check. Leave empty for the region the kit is applied in."
  type        = list(string)
  default     = []
  validation {
    condition     = alltrue([for r in var.regions : can(regex("^[a-z]{2}(-gov|-iso[a-z]?)?-[a-z]+-[0-9]+$", r))])
    error_message = "Use region codes, e.g. ap-south-1. Leave the list empty for the region the kit is applied in."
  }
}

variable "snapshot_days" {
  description = "Report snapshots older than this many days."
  type        = number
  default     = 90
  validation {
    condition     = var.snapshot_days >= 1
    error_message = "Use 1 or more days."
  }
}

variable "schedule" {
  description = "When the report is sent (EventBridge Scheduler expression, Asia/Kolkata time). Default: Monday 09:00."
  type        = string
  default     = "cron(0 9 ? * MON *)"
  validation {
    condition     = can(regex("^(cron|rate|at)\\(.+\\)$", var.schedule))
    error_message = "Use an EventBridge Scheduler expression: cron(...), rate(...) or at(...)."
  }
}

variable "extra_tags" {
  description = "More tags to add to everything this kit creates."
  type        = map(string)
  default     = {}
}
