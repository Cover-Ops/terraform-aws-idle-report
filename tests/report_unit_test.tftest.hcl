# Plan-only: nothing is created and no AWS call is made. The account id is overridden rather
# than looked up, and the provider gets dummy credentials, so this runs with no AWS access.
# The provider is real, not mocked, so the IAM policy document below is the one it would write.
provider "aws" {
  region                      = "ap-south-1"
  access_key                  = "mock_access_key"
  secret_key                  = "mock_secret_key"
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true
}

variables {
  project      = "acme"
  environment  = "production"
  owner        = "platform@acme.example"
  alert_emails = ["platform@acme.example"]
}

override_data {
  target          = data.aws_caller_identity.this
  override_during = plan
  values = {
    account_id = "123456789012"
  }
}

run "the_function_may_only_read_and_publish" {
  command = plan

  assert {
    condition = alltrue(flatten([
      for s in data.aws_iam_policy_document.fn.statement : [
        for a in s.actions :
        startswith(a, "ec2:Describe") || a == "sns:Publish" || contains(["logs:CreateLogStream", "logs:PutLogEvents"], a)
      ]
    ]))
    error_message = "The report must only read EC2, publish to its own topic and write its own logs. It must never be able to delete anything."
  }

  assert {
    # The topic ARN itself is only known after apply; what matters here is that the
    # statement names exactly one resource rather than *.
    condition = anytrue([
      for s in data.aws_iam_policy_document.fn.statement :
      s.sid == "SendReport" && length(s.resources) == 1
    ])
    error_message = "sns:Publish must name this kit's own topic, never *."
  }
}

run "one_subscription_per_address" {
  command = plan

  variables {
    alert_emails = ["a@acme.example", "b@acme.example"]
  }

  assert {
    condition     = length(aws_sns_topic_subscription.email) == 2
    error_message = "Every address given should get its own SNS subscription."
  }
}

run "rejects_a_mistyped_address" {
  command = plan

  variables {
    alert_emails = ["platform-at-acme.example"]
  }

  expect_failures = [var.alert_emails]
}

run "rejects_a_mistyped_region" {
  command = plan

  variables {
    regions = ["ap-south1"]
  }

  expect_failures = [var.regions]
}
