# Module Index

One-line descriptions of every Terraform module. Use this to find the right module without reading every `main.tf`.

## OpenStack Infrastructure

| Module | Description |
|---|---|
| `infra` | VPC network, router with external gateway, public/private subnets, router interfaces. Stale — uses `~> 1.53.0`, actual deployment uses `~> 3.4.0`. |
| `cluster` | OpenStack VKE (Magnum) cluster provisioning. Legacy/comment-only — cluster template reference is commented out. |

## Core Platform

| Module | Description |
|---|---|
| `argocd` | ArgoCD via Helm chart with configurable hostname, cert-issuer, ServiceMonitors, and ClusterIP metrics services. |
| `cert-manager` | cert-manager via Helm with CRD installation and optional Prometheus ServiceMonitor. |
| `eso` | External Secrets Operator via Helm with dedicated namespace and ServiceAccount. Templates Helm values with environment context. |
| `nginx-lb` | LoadBalancer Kubernetes Service for nginx-ingress controller pods, with lifecycle ignore on annotations and optional ServiceMonitor. |
| `vault` | HashiCorp Vault via Helm with configurable HA, auto-unseal, ingress, storage, and optional ServiceMonitor. |
| `vault-service-secret` | Vault policy + Kubernetes auth role + ESO ClusterSecretStore + ExternalSecret. Central ESO integration — creates four resources per invocation. Supports `creation_policy = "Owner"` (adopted by Helm) and `"Merge"` (standalone). |

## Applications

| Module | Description |
|---|---|
| `harbor` | Harbor container registry via Helm with dedicated namespace, ServiceAccount, and RBAC for secret/pod management. |
| `jenkins` | Jenkins via Helm with pre-created PVC, cross-namespace agent RBAC (ClusterRole), AWS credentials secret, agent token secret, and optional ServiceMonitor. |
| `jenkins-jobs` | Per-job submodules (e.g. `magic-ai`, `academy-platform`). Each creates an ECR repo with lifecycle/IAM policies, optional pipeline trigger, and optional Helm app release. |
| `keycloak-opt` | Keycloak via Helm with bundled PostgreSQL. Optional ServiceMonitor and PG backup CronJob to OpenStack Swift. |
| `minio` | MinIO object storage via Helm with separate API/console ingress hosts and cert-manager TLS. |
| `redis` | Bitnami Redis via Helm in standalone or replication mode with persistence, ESO-managed password, and optional ServiceMonitor. |
| `sonarqube` | SonarQube via Helm with embedded PostgreSQL. Optional PG backup CronJob to OpenStack Swift. |

## Observability

| Module | Description |
|---|---|
| `monitoring` | kube-prometheus-stack (Prometheus, Alertmanager, Grafana) via Helm with persistent storage, Grafana ingress, pre-built dashboard ConfigMaps, MS Teams alerting, and Grafana user provisioning Job. |
| `blackbox-exporter` | Prometheus Blackbox Exporter via OCI Helm chart for endpoint/SSL probing. Conditionally deployed, depends on Prometheus stack. |
| `loki` | Loki (log aggregation) + Promtail (log shipper) via Helm with optional ServiceMonitors. |
| `opencost` | OpenCost cost monitoring via Helm with namespace, ServiceAccount, and optional ingress. |

## Access

| Module | Description |
|---|---|
| `dev-db-access` | Kubernetes RBAC: ServiceAccount + Role (pod/port-forward) + RoleBinding for developer DB access on VKE clusters. |
