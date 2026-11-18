output "tags" {
  description = "The mandatory tags. Pass them to your provider's default_tags so everything you build carries them."
  value       = local.tags
}

output "function_name" {
  description = "The report function. Run it once by hand (Test in the Lambda console) to get this week's email now."
  value       = aws_lambda_function.fn.function_name
}

output "topic_arn" {
  description = "The SNS topic the report goes to. Subscribe Slack or more addresses to it if you like."
  value       = aws_sns_topic.report.arn
}
