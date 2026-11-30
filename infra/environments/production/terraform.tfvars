environment = "production"
aws_region  = "us-east-1"

github_repo     = "https://github.com/MuhammadSaqlain0978/devops-orders-platform"
domain_name     = "app.orders-platform.com"
route53_zone_id = "Z0000000000000000000"

# Networking 
vpc_cidr           = "10.20.0.0/16"
single_nat_gateway = false

# EKS
node_instance_types = ["t3.medium"]
node_min_size       = 2
node_desired_size   = 3
node_max_size       = 5

# RDS 
db_instance_class        = "db.t4g.small"
db_allocated_storage     = 50
db_multi_az              = true
db_backup_retention_days = 14
deletion_protection      = true

# Monitoring
log_retention_days = 30
alarm_email        = ""
