# Déploiement Kubernetes & Helm — olympic-tracker

## 1. Manifestes bruts (`k8s/`) sur Minikube

```bash
minikube start --driver=docker

# (optionnel — l'image GHCR est publique)
kubectl create secret docker-registry ghcr-pull-secret \
  --docker-server=ghcr.io --docker-username=<user> --docker-password=<token>

kubectl apply -f k8s/
kubectl rollout status deploy/olympic-games-app-deployment
```

Ressources : un `Deployment` (front Angular servi par Nginx, port 80) et un `Service` de type
`LoadBalancer`. Accès local via `minikube service olympic-games-app-service` ou `kubectl port-forward`.

## 2. Chart Helm (`helm/olympic-tracker-chart/`)

Valeurs extraites dans `values.yaml` : image/tag, replicas, port, type de service, resources.

```bash
helm lint helm/olympic-tracker-chart
helm install olympic-tracker helm/olympic-tracker-chart --dry-run --debug
```

## 3. Multi-environnements (`dev` / `staging`)

```bash
# DEV
helm install olympic-tracker helm/olympic-tracker-chart \
  -f helm/olympic-tracker-chart/values-dev.yaml -n dev --create-namespace

# STAGING
helm install olympic-tracker helm/olympic-tracker-chart \
  -f helm/olympic-tracker-chart/values-staging.yaml -n staging --create-namespace
```

### Différences dev / staging

| Paramètre | `dev` | `staging` |
|---|---|---|
| Namespace | `dev` | `staging` |
| Replicas | **1** | **2** |
| Tag d'image | `latest` | **`1.0.0`** (version sémantique) |
| Resources | limitées (requests 25m/32Mi) | élargies (requests 100m/96Mi) |

### Validation réalisée

- `helm lint` : 0 échec.
- `helm install --dry-run --debug` : rendu conforme.
- `helm install` réel dans `dev` (1 pod) **et** `staging` (2 pods) : tous `Running`, front `HTTP 200`.
