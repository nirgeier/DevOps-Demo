#!/usr/bin/env bash
# Start a port-forward to the ArgoCD server and print the login details.
#
# Usage:
#   ./argocd/start-argocd.sh            # https://localhost:8080
#   ARGOCD_PORT=9090 ./argocd/start-argocd.sh
#
# Ctrl+C stops the port-forward.
set -euo pipefail

NAMESPACE="${ARGOCD_NAMESPACE:-argocd}"
PORT="${ARGOCD_PORT:-8080}"
LOCAL_URL="https://localhost:${PORT}"

echo ">> ArgoCD access"
echo "   URL:      ${LOCAL_URL}"
echo "   username: admin"
echo "   CLI:      argocd login localhost:${PORT} --username admin --insecure"

# The initial admin password lives in a secret. Once you change the password
# the secret is deleted, so fall back to a hint in that case.
if kubectl -n "${NAMESPACE}" get secret argocd-initial-admin-secret >/dev/null 2>&1; then
  password="$(kubectl -n "${NAMESPACE}" get secret argocd-initial-admin-secret \
    -o jsonpath='{.data.password}' | base64 -d)"
  echo "   password: ${password}"
else
  echo "   password: (initial admin secret not found - it was changed; use your own password)"
fi
echo

# Port-forward in the background, cleaned up when this script exits.
kubectl -n "${NAMESPACE}" port-forward svc/argocd-server "${PORT}:443" &
PF_PID=$!
trap 'kill "${PF_PID}" 2>/dev/null || true' EXIT INT TERM

echo ">> Port-forward running on ${LOCAL_URL} (Ctrl+C to stop) ..."
wait "${PF_PID}" || true
