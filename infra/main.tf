locals {
  name = "${var.project}-${var.environment}"
}

data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_caller_identity" "current" {}

locals {
  github_oidc_provider_arn = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/token.actions.githubusercontent.com"
}

module "networking" {
  source = "./modules/networking"

  name               = local.name
  vpc_cidr           = var.vpc_cidr
  azs                = slice(data.aws_availability_zones.available.names, 0, 2)
  single_nat_gateway = var.single_nat_gateway
}

module "alb" {
  source = "./modules/alb"

  name                = local.name
  environment         = var.environment
  vpc_id              = module.networking.vpc_id
  vpc_cidr            = module.networking.vpc_cidr
  public_subnet_ids   = module.networking.public_subnet_ids
  domain_name         = var.domain_name
  route53_zone_id     = var.route53_zone_id
  deletion_protection = var.deletion_protection
  orders_node_port    = var.orders_node_port
  notify_node_port    = var.notify_node_port
}

module "compute" {
  source = "./modules/compute"

  name                = local.name
  environment         = var.environment
  kubernetes_version  = var.kubernetes_version
  vpc_id              = module.networking.vpc_id
  private_subnet_ids  = module.networking.private_subnet_ids
  api_allowed_cidrs   = var.api_allowed_cidrs
  node_instance_types = var.node_instance_types
  node_min_size       = var.node_min_size
  node_max_size       = var.node_max_size
  node_desired_size   = var.node_desired_size
  log_retention_days  = var.log_retention_days

  alb_security_group_id = module.alb.security_group_id
  target_group_arns = {
    orders-api = module.alb.target_group_arns["orders-api"]
    notify-svc = module.alb.target_group_arns["notify-svc"]
  }
  orders_node_port = var.orders_node_port
  notify_node_port = var.notify_node_port

  app_namespace            = var.app_namespace
  github_repo              = var.github_repo
  github_oidc_provider_arn = local.github_oidc_provider_arn
}

module "database" {
  source = "./modules/database"

  name                  = local.name
  vpc_id                = module.networking.vpc_id
  db_subnet_group_name  = module.networking.database_subnet_group_name
  app_security_group_id = module.compute.node_security_group_id
  instance_class        = var.db_instance_class
  allocated_storage     = var.db_allocated_storage
  multi_az              = var.db_multi_az
  backup_retention_days = var.db_backup_retention_days
  deletion_protection   = var.deletion_protection
  log_retention_days    = var.log_retention_days
}

module "monitoring" {
  source = "./modules/monitoring"

  name                        = local.name
  log_retention_days          = var.log_retention_days
  alarm_email                 = var.alarm_email
  alb_arn_suffix              = module.alb.arn_suffix
  target_group_arn_suffixes   = module.alb.target_group_arn_suffixes
  node_autoscaling_group_name = module.compute.node_autoscaling_group_name
  db_instance_identifier      = module.database.identifier
}
