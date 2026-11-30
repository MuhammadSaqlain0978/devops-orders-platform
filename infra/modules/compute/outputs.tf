output "cluster_name" {
  value = module.eks.cluster_name
}

output "cluster_arn" {
  value = module.eks.cluster_arn
}

output "node_security_group_id" {
  value = module.eks.node_security_group_id
}

output "node_autoscaling_group_name" {
  value = module.eks.eks_managed_node_groups_autoscaling_group_names[0]
}

output "github_deploy_role_arn" {
  value = aws_iam_role.github_deploy.arn
}
