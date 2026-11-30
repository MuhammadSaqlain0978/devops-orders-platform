#!/usr/bin/env bash
# One-time cluster setup, run by a cluster admin after `terraform apply`:
# creates the app namespace + service accounts and installs Fluent Bit.
# Usage: scripts/setup-cluster.sh <cluster-name> <aws-region>
set -euo pipefail

CLUSTER_NAME="${1:?usage: setup-cluster.sh <cluster-name> <aws-region>}"
AWS_REGION="${2:?usage: setup-cluster.sh <cluster-name> <aws-region>}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

aws eks update-kubeconfig --name "$CLUSTER_NAME" --region "$AWS_REGION"

# Application namespace and service accounts (bound to IAM roles via Pod Identity).
kubectl apply -f "$ROOT/k8s/platform/namespace.yml"
kubectl apply -f "$ROOT/k8s/platform/serviceaccount-orders-api.yml"
kubectl apply -f "$ROOT/k8s/platform/serviceaccount-notify-svc.yml"

# Logging: Fluent Bit needs to know which cluster/region it ships logs for.
kubectl apply -f "$ROOT/k8s/platform/logging/namespace.yml"
kubectl -n logging create configmap cluster-info \
  --from-literal=cluster_name="$CLUSTER_NAME" \
  --from-literal=aws_region="$AWS_REGION" \
  --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f "$ROOT/k8s/platform/logging/"
kubectl -n logging rollout status daemonset/fluent-bit --timeout=180s

echo "Cluster $CLUSTER_NAME is ready for application deployments."
