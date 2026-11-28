"""Resolve the database password at runtime.

Order of precedence:
1. DB_PASSWORD environment variable (local docker-compose / tests).
2. DB_SECRET_ARN -> fetched from AWS Secrets Manager using the pod's IAM role
   (EKS Pod Identity). The secret is the RDS-managed master user secret, so the
   password never appears in Terraform code, Git or Kubernetes manifests.
"""

import json
import os


def get_db_credentials():
    user = os.getenv("DB_USER", "orders")
    password = os.getenv("DB_PASSWORD")
    if password:
        return user, password

    secret_arn = os.getenv("DB_SECRET_ARN")
    if not secret_arn:
        return user, ""

    import boto3  # imported lazily so local runs don't need AWS libraries loaded

    client = boto3.client("secretsmanager", region_name=os.getenv("AWS_REGION"))
    secret = json.loads(client.get_secret_value(SecretId=secret_arn)["SecretString"])
    return secret.get("username", user), secret["password"]
