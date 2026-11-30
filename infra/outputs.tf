output "environment" {
  value = var.environment
}

output "aws_region" {
  value = var.aws_region
}

output "cluster_name" {
  value = module.compute.cluster_name
}

output "app_url" {
  value = "https://${var.domain_name}"
}

output "alb_dns_name" {
  value = module.alb.dns_name
}

output "db_host" {
  value = module.database.address
}

output "db_identifier" {
  value = module.database.identifier
}

output "db_secret_arn" {
  description = "ARN of the RDS-managed secret (the value itself is never in Terraform state)."
  value       = module.database.master_user_secret_arn
}

output "deploy_role_arn" {
  value = module.compute.github_deploy_role_arn
}

output "log_groups" {
  value = module.monitoring.log_group_names
}

output "alerts_topic_arn" {
  value = module.monitoring.alerts_topic_arn
}

output "ecr_registry" {
  value = "${data.aws_caller_identity.current.account_id}.dkr.ecr.${var.aws_region}.amazonaws.com"
}
