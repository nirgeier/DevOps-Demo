#!/usr/bin/env bash
# Install ArgoCD into the currently selected kubectl context (your local
# Kubernetes cluster) and print the admin credentials + UI access command.
set -euo pipefail

ARGOCD_VERSION="${ARGOCD_VERSION:-stable}"
NAMESPACE="${ARGOCD_NAMESPACE:-argocd}"

echo ">> Installing ArgoCD (${ARGOCD_VERSION}) into namespace '${NAMESPACE}' ..."
kubectl create namespace "${NAMESPACE}" --dry-run=client -o yaml | kubectl apply -f -
kubectl apply --server-side -n "${NAMESPACE}" \
  -f "https://raw.githubusercontent.com/argoproj/argo-cd/${ARGOCD_VERSION}/manifests/install.yaml"

echo ">> Waiting for the ArgoCD components to become ready ..."
for resource in \
  deploy/argocd-redis \
  deploy/argocd-repo-server \
  deploy/argocd-applicationset-controller \
  deploy/argocd-server \
  statefulset/argocd-application-controller
do
  kubectl -n "${NAMESPACE}" rollout status "${resource}" --timeout=600s
done

echo
echo ">> ArgoCD installed successfully."
echo ">> admin password:"
kubectl -n "${NAMESPACE}" get secret argocd-initial-admin-secret \
  -o jsonpath='{.data.password}' | base64 -d; echo
echo
echo ">> Open the UI:"
echo "   kubectl port-forward svc/argocd-server -n ${NAMESPACE} 8080:443"
echo "   then browse https://localhost:8080 (user: admin)"
