#!/usr/bin/env bash
# Deploy both services to an environment with Helm. Used by CI and for manual deploys.
# Usage: scripts/deploy.sh <staging|production> <image-tag>
# Required env: AWS_REGION, EKS_CLUSTER_NAME, ECR_REGISTRY, DB_HOST, DB_SECRET_ARN
set -euo pipefail

ENVIRONMENT="${1:?usage: deploy.sh <staging|production> <image-tag>}"
IMAGE_TAG="${2:?usage: deploy.sh <staging|production> <image-tag>}"
: "${AWS_REGION:?}" "${EKS_CLUSTER_NAME:?}" "${ECR_REGISTRY:?}" "${DB_HOST:?}" "${DB_SECRET_ARN:?}"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CHART="$ROOT/helm/orders-platform"
NAMESPACE=apps
RELEASE=orders-platform

aws eks update-kubeconfig --name "$EKS_CLUSTER_NAME" --region "$AWS_REGION"

echo "Deploying image tag $IMAGE_TAG to $ENVIRONMENT"
# --atomic: if the rolling update fails (pods never become Ready within --timeout),
# Helm automatically rolls back to the previous release.
helm upgrade --install "$RELEASE" "$CHART" \
  --namespace "$NAMESPACE" \
  --values "$CHART/values-$ENVIRONMENT.yaml" \
  --set image.registry="$ECR_REGISTRY/orders-platform" \
  --set image.tag="$IMAGE_TAG" \
  --set awsRegion="$AWS_REGION" \
  --set ordersApi.dbHost="$DB_HOST" \
  --set ordersApi.dbSecretArn="$DB_SECRET_ARN" \
  --atomic --wait --timeout 10m --history-max 20

kubectl -n "$NAMESPACE" rollout status deployment/orders-api --timeout=120s
kubectl -n "$NAMESPACE" rollout status deployment/notify-svc --timeout=120s

# Database migrations (schema + sample data), run once inside one running orders-api pod.
# Migrations must be backward compatible with the previous version (see README, rollback).
kubectl -n "$NAMESPACE" exec deployment/orders-api -- python manage.py migrate --noinput

helm -n "$NAMESPACE" history "$RELEASE" --max 5
