# DevOps-Demo

A small end-to-end DevOps demo:

- a static web app packaged as a **Docker** image,
- a **Helm** chart that deploys it,
- **ArgoCD** (GitOps) that watches this repo and syncs the chart to a local
  Kubernetes cluster.

## Branches

Each branch carries its own dedicated `Dockerfile`, so the same app is served
by a different web server on every branch. The CI workflow
(`.github/workflows/docker-build.yaml`) builds and pushes one image per branch
to GitHub Container Registry (GHCR), tagged with the branch name.

| Branch | Dockerfile base image | Image tag |
| ------ | --------------------- | --------- |
| `main` | `nginx:alpine`        | `main` |
| `httpd` | `httpd:alpine`       | `httpd` |
| `python` | `python:3.12-alpine` | `python` |
| `caddy` | `caddy:alpine`        | `caddy` |

Image: `ghcr.io/nirgeier/devops-demo:<branch>`

## Repository layout (main branch)

```
.
├── .github/workflows/docker-build.yaml   # build + push image on every branch push
├── Dockerfile                           # main branch image (nginx)
├── app/index.html                       # static site
├── chart/devops-demo/                   # Helm chart
│   ├── Chart.yaml
│   ├── values.yaml
│   └── templates/{_helpers.tpl,deployment.yaml,service.yaml}
└── argocd/
    ├── install-argocd.sh                # install ArgoCD into the local cluster
    ├── application.yaml                 # ArgoCD Application -> this repo + chart
    └── deploy-app.sh                    # apply the Application and wait for sync
```

## 1. Build the image locally

```bash
docker build -t ghcr.io/nirgeier/devops-demo:main .
```

The CI also pushes this image to GHCR on every push.

## 2. Helm chart

```bash
helm lint chart/devops-demo
helm template devops-demo chart/devops-demo
```

Key values (`chart/devops-demo/values.yaml`):

| Value | Default | Description |
| ----- | ------- | ----------- |
| `replicaCount` | `2` | Number of pods |
| `image.repository` | `ghcr.io/nirgeier/devops-demo` | Image repository |
| `image.tag` | `main` | Image tag (branch name) |
| `image.pullPolicy` | `IfNotPresent` | Pull policy |
| `service.type` | `ClusterIP` | Service type |
| `service.port` | `80` | Service port |

## 3. Install ArgoCD and deploy

```bash
# Install ArgoCD into the current kubectl context
./argocd/install-argocd.sh

# Register the Application (points at this repo, main branch, chart/devops-demo)
./argocd/deploy-app.sh
```

Then open the UI:

```bash
kubectl port-forward svc/argocd-server -n argocd 8080:443
# https://localhost:8080  user: admin
# password: kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d
```

Or use the CLI:

```bash
argocd login localhost:8080 --username admin --insecure
argocd app get devops-demo
```

Once synced, check the app:

```bash
kubectl -n devops-demo get pods,svc
kubectl -n devops-demo port-forward svc/devops-demo-devops-demo 8081:80
curl http://localhost:8081
```

## How the GitOps loop works

1. You push a change to this repo.
2. ArgoCD detects the new commit and renders the Helm chart.
3. ArgoCD applies the result to the `devops-demo` namespace of the local
   cluster (auto-sync, self-heal and prune are enabled).
