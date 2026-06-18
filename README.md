# vmind-terraform

Terraform infrastructure for VoltaMind VKE clusters on OpenStack, deploying Helm-managed applications on Kubernetes with Vault-backed secrets via External Secrets Operator.

See [`AGENTS.md`](AGENTS.md) for operational instructions (workspace order, backend setup, known issues).

## Structure

```
environments/
├── dev/
│   ├── global/          # Networking + VKE cluster (apply first)
│   ├── helm/            # All Helm apps via ArgoCD
│   └── jenkins-jobs/    # Jenkins pipeline jobs
└── prod/
    ├── helm/            # Helm apps (Contabo cluster, local backend)
    └── jenkins-jobs/    # Jenkins pipeline jobs
modules/                 # 20 Terraform modules (one per app)
helm_values/             # Helm values YAML files per app
```

## Modules

| Module | Description |
|---|---|
| `argocd` | ArgoCD via Helm with ServiceMonitors and ingress |
| `blackbox-exporter` | Prometheus Blackbox Exporter for endpoint probing |
| `cert-manager` | cert-manager via Helm with CRD install and ServiceMonitor |
| `cluster` | OpenStack VKE (Magnum) cluster provisioning (legacy/comment-only) |
| `dev-db-access` | Kubernetes RBAC for developer port-forward to database pods |
| `eso` | External Secrets Operator via Helm with namespace |
| `harbor` | Harbor container registry via Helm with dedicated RBAC |
| `infra` | OpenStack networking: VPC, router, public/private subnets (stale — uses old provider) |
| `jenkins` | Jenkins via Helm with PVC, agent RBAC, AWS creds, ServiceMonitor |
| `jenkins-jobs` | ECR repos, pipeline triggers, and app Helm releases per job |
| `keycloak-opt` | Keycloak via Helm (with PostgreSQL backup CronJob to Swift) |
| `loki` | Loki + Promtail for log aggregation with ServiceMonitors |
| `minio` | MinIO object storage via Helm with cert-manager TLS |
| `monitoring` | kube-prometheus-stack (Prometheus, Alertmanager, Grafana) with dashboards |
| `nginx-lb` | LoadBalancer Service for nginx-ingress with lifecycle ignore |
| `opencost` | OpenCost cost monitoring via Helm |
| `redis` | Bitnami Redis via Helm with ESO-managed password |
| `sonarqube` | SonarQube via Helm with PostgreSQL backup CronJob to Swift |
| `vault` | HashiCorp Vault via Helm with HA, auto-unseal, ingress |
| `vault-service-secret` | Vault policy + ESO ClusterSecretStore + ExternalSecret for syncing secrets |

Modules `infra/` and `cluster/` are **stale** — they pin old provider versions. The actual deployment uses different code.

See [`doc/MODULES.md`](doc/MODULES.md) for detailed descriptions with dependencies.

## Prerequisites

- Source credentials before any Terraform command:
  ```bash
  source environments/dev/vmind-creds.env
  ```
- Terraform >= 1.13.0
- OpenStack access (VoltaMind cloud) for the `dev/global` workspace
- Kubernetes cluster access via kubeconfig:
  - **dev**: `~/.kube/vke-cluster-dev-kubeconfig.yaml`
  - **prod**: `~/.kube/contabo-kubeconfig.yaml`
- Vault root token for `terraform plan/apply`

## Usage

```bash
source environments/dev/vmind-creds.env
cd environments/dev/global   # or helm / jenkins-jobs
terraform init
terraform validate
terraform plan -var='vault_root_token=hvs.xxxxx'
terraform apply -var='vault_root_token=hvs.xxxxx'
```

Workspaces must be applied in order: **global → helm → jenkins-jobs**.

See [`AGENTS.md`](AGENTS.md) for full workspace details, backend gotchas, and known issues.

---

## Remote State Backend (Shared via Ceph S3)

### Overview

State is stored remotely in a Ceph Object Gateway (S3-compatible) bucket so that all team members share the same Terraform state.

- **Bucket**: `vmind-terraform-state`
- **Endpoint**: `https://pvos-tr-ist-01.portvmind.com`
- **State keys**:
  | Workspace | State Key |
  |-----------|-----------|
  | `dev/global` | `dev/global/terraform.tfstate` |
  | `dev/helm` | `dev/helm/terraform.tfstate` |
  | `dev/jenkins-jobs` | `dev/jenkins-jobs/terraform.tfstate` |

### Setup for New Team Members

1. Get the credentials file `vmind-creds.env` from a teammate (shared via secure channel — never committed to git).

2. Source the credentials before every Terraform session:
   ```bash
   source environments/dev/vmind-creds.env
   ```

3. Initialize the workspace:
   ```bash
   cd environments/dev/global   # or helm / jenkins-jobs
   terraform init
   ```

### Challenges & Solutions

#### ❌ Challenge 1: Swift backend removed in Terraform v1.3+
The OpenStack `swift` backend was deprecated and removed in Terraform v1.3 due to lack of a maintainer.

**Solution**: Use the `s3` backend pointing to the Ceph Object Gateway S3-compatible endpoint. Ceph RGW serves both Swift and S3 protocols on the same host (`pvos-tr-ist-01.portvmind.com`), confirmed by the `ListAllMyBucketsResult` XML response on the root path.

#### ❌ Challenge 2: EC2 credentials endpoint not reachable
`openstack ec2 credentials create` failed because the direct Keystone identity port (`tr-ist-01.portvmind.com:5000`) is not publicly exposed.

**Solution**: Created EC2/S3 credentials manually via the API gateway using a raw HTTP POST to `https://tr-ist-01-apigw.portvmind.com/v3/users/{user_id}/credentials/OS-EC2`.

#### ❌ Challenge 3: Terraform S3 backend tries to call AWS STS
When using the S3 backend with non-AWS endpoints, Terraform attempts to validate credentials via AWS STS (`sts.amazonaws.com`), which fails.

**Solution**: Added `skip_requesting_account_id = true` to the backend config alongside the existing `skip_credentials_validation`, `skip_metadata_api_check`, and `skip_region_validation` flags.

#### ❌ Challenge 4: Credentials exposed in backend.tf
Hardcoding `access_key` and `secret_key` in `backend.tf` would expose credentials in git history.

**Solution**: Removed credentials from all `backend.tf` files. Terraform's S3 backend automatically reads `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY` environment variables. Credentials are stored only in the gitignored `environments/dev/vmind-creds.env` file.

#### ❌ Challenge 5: `helm` workspace lost remote state reference
The `helm/main.tf` had a `terraform_remote_state` data source still pointing to `backend = "local"` with a relative path to the global state file.

**Solution**: Updated the data source to use `backend = "s3"` with the same Ceph endpoint and bucket, pointing to the `dev/global/terraform.tfstate` key.
- For production use, create a new environment directory following the dev structure