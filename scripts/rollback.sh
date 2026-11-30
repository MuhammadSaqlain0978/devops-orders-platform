#!/usr/bin/env bash
# Roll back to a previous Helm revision (re-deploys the previous image tags; nothing is rebuilt).
# Usage: scripts/rollback.sh [revision]     (no revision = the release before the current one)
# Required env: AWS_REGION, EKS_CLUSTER_NAME
set -euo pipefail

REVISION="${1:-}"
: "${AWS_REGION:?}" "${EKS_CLUSTER_NAME:?}"
NAMESPACE=apps
RELEASE=orders-platform

aws eks update-kubeconfig --name "$EKS_CLUSTER_NAME" --region "$AWS_REGION"

echo "Release history (the 'deployed'/'superseded' rows are previous working versions):"
helm -n "$NAMESPACE" history "$RELEASE" --max 10

# shellcheck disable=SC2086
helm -n "$NAMESPACE" rollback "$RELEASE" $REVISION --wait --timeout 5m

kubectl -n "$NAMESPACE" rollout status deployment/orders-api --timeout=120s
kubectl -n "$NAMESPACE" rollout status deployment/notify-svc --timeout=120s

echo "Now running images:"
kubectl -n "$NAMESPACE" get deployments -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.spec.template.spec.containers[0].image}{"\n"}{end}'
