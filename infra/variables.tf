variable "project" {
  type    = string
  default = "orders-platform"
}

variable "environment" {
  description = "staging or production."
  type        = string

  validation {
    condition     = contains(["staging", "production"], var.environment)
    error_message = "environment must be staging or production."
  }
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "github_repo" {
  description = "GitHub repository (owner/name) allowed to deploy to this environment."
  type        = string
}

variable "vpc_cidr" {
  type = string
}

variable "single_nat_gateway" {
  type    = bool
  default = true
}

variable "kubernetes_version" {
  type    = string
  default = "1.34"
}

variable "api_allowed_cidrs" {
  description = "CIDRs allowed to reach the public EKS API endpoint."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "node_instance_types" {
  type    = list(string)
  default = ["t3.medium"]
}

variable "node_min_size" {
  type    = number
  default = 1
}

variable "node_max_size" {
  type    = number
  default = 3
}

variable "node_desired_size" {
  type    = number
  default = 2
}

variable "app_namespace" {
  description = "Kubernetes namespace the applications are deployed into."
  type        = string
  default     = "apps"
}

variable "orders_node_port" {
  type    = number
  default = 30080
}

variable "notify_node_port" {
  type    = number
  default = 30081
}

variable "db_instance_class" {
  type    = string
  default = "db.t4g.micro"
}

variable "db_allocated_storage" {
  type    = number
  default = 20
}

variable "db_multi_az" {
  type    = bool
  default = false
}

variable "db_backup_retention_days" {
  type    = number
  default = 7
}

variable "deletion_protection" {
  description = "Protects the ALB and RDS instance from accidental deletion."
  type        = bool
  default     = false
}

variable "domain_name" {
  type = string
}

variable "route53_zone_id" {
  type = string
}

variable "log_retention_days" {
  type    = number
  default = 14
}

variable "alarm_email" {
  type    = string
  default = ""
}
