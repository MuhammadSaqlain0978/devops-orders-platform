environment = "staging"
aws_region  = "us-east-1"

github_repo     = "https://github.com/MuhammadSaqlain0978/devops-orders-platform" 
domain_name     = "staging.orders-platform.com"
route53_zone_id = "Z0000000000000000000"

vpc_cidr           = "10.10.0.0/16"
single_nat_gateway = true

# EKS
node_instance_types = ["t3.medium"]
node_min_size       = 1
node_desired_size   = 2
node_max_size       = 3

# RDS 
db_instance_class        = "db.t4g.micro"
db_allocated_storage     = 20
db_multi_az              = false
db_backup_retention_days = 7
deletion_protection      = false

# Monitoring
log_retention_days = 14
alarm_email        = ""
