# Thin wrapper around the community VPC module.
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.19"

  name = var.name
  cidr = var.vpc_cidr
  azs  = var.azs

  public_subnets   = [for i, az in var.azs : cidrsubnet(var.vpc_cidr, 4, i)]
  private_subnets  = [for i, az in var.azs : cidrsubnet(var.vpc_cidr, 4, i + 4)]
  database_subnets = [for i, az in var.azs : cidrsubnet(var.vpc_cidr, 4, i + 8)]

  create_database_subnet_group       = true
  create_database_subnet_route_table = true 

  enable_nat_gateway     = true
  single_nat_gateway     = var.single_nat_gateway
  one_nat_gateway_per_az = !var.single_nat_gateway

  enable_dns_hostnames = true
  enable_dns_support   = true

  map_public_ip_on_launch = false

  public_subnet_tags = {
    "kubernetes.io/role/elb" = 1
  }
  private_subnet_tags = {
    "kubernetes.io/role/internal-elb" = 1
  }
}
