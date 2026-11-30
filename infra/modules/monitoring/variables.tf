variable "name" {
  type = string
}

variable "services" {
  type    = list(string)
  default = ["orders-api", "notify-svc"]
}

variable "log_retention_days" {
  type = number
}

variable "alarm_email" {
  description = "Optional e-mail subscribed to the alert topic (must confirm the subscription)."
  type        = string
  default     = ""
}

variable "alb_arn_suffix" {
  type = string
}

variable "target_group_arn_suffixes" {
  type = map(string)
}

variable "node_autoscaling_group_name" {
  type = string
}

variable "db_instance_identifier" {
  type = string
}

variable "error_rate_threshold" {
  description = "5xx error-rate alarm threshold in percent."
  type        = number
  default     = 5
}

variable "cpu_threshold" {
  type    = number
  default = 80
}
