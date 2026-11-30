variable "aws_region" {
  description = "AWS region for shared resources."
  type        = string
  default     = "us-east-1"
}

variable "project" {
  description = "Project name used as a prefix for all resources."
  type        = string
  default     = "orders-platform"
}

variable "github_repo" {
  description = "GitHub repository allowed to assume the CI roles, in owner/name form."
  type        = string
}

variable "apps" {
  description = "Applications that get an ECR repository."
  type        = list(string)
  default     = ["orders-api", "notify-svc"]
}
