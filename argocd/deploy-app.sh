#!/usr/bin/env bash
# Register the DevOps-Demo ArgoCD Application and wait until it is
# Synced + Healthy on the local cluster.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NAMESPACE="${ARGOCD_NAMESPACE:-argocd}"
APP_NAME="devops-demo"

echo ">> Applying ArgoCD Application '${APP_NAME}' ..."
kubectl apply -f "${SCRIPT_DIR}/application.yaml"

echo ">> Waiting for the Application to become Synced/Healthy ..."
for _ in $(seq 1 60); do
  sync="$(kubectl -n "${NAMESPACE}" get application "${APP_NAME}" -o jsonpath='{.status.sync.status}' 2>/dev/null || true)"
  health="$(kubectl -n "${NAMESPACE}" get application "${APP_NAME}" -o jsonpath='{.status.health.status}' 2>/dev/null || true)"
  echo "   sync=${sync:-?} health=${health:-?}"
  if [ "${sync}" = "Synced" ] && [ "${health}" = "Healthy" ]; then
    break
  fi
  sleep 5
done

echo
kubectl -n "${NAMESPACE}" get application "${APP_NAME}"
kubectl -n devops-demo get pods,svc 2>/dev/null || true
