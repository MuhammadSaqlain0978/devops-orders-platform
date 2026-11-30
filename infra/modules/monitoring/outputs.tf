output "log_group_names" {
  value = { for svc, lg in aws_cloudwatch_log_group.app : svc => lg.name }
}

output "log_group_arns" {
  value = [for lg in aws_cloudwatch_log_group.app : lg.arn]
}

output "alerts_topic_arn" {
  value = aws_sns_topic.alerts.arn
}
