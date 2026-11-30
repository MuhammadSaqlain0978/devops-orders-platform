variable "name" {
  type = string
}

variable "environment" {
  type = string
}

variable "kubernetes_version" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "api_allowed_cidrs" {
  type = list(string)
}

variable "node_instance_types" {
  type = list(string)
}

variable "node_min_size" {
  type = number
}

variable "node_max_size" {
  type = number
}

variable "node_desired_size" {
  type = number
}

variable "log_retention_days" {
  type = number
}

variable "alb_security_group_id" {
  type = string
}

variable "target_group_arns" {
  description = "Map of app name => ALB target group ARN to attach to the node group."
  type        = map(string)
}

variable "orders_node_port" {
  type = number
}

variable "notify_node_port" {
  type = number
}

variable "app_namespace" {
  type = string
}

variable "github_repo" {
  type = string
}

variable "github_oidc_provider_arn" {
  type = string
}
