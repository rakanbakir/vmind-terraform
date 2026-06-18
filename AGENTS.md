# AGENTS.md for vmind-terraform

## Before any Terraform command

```bash
source environments/dev/vmind-creds.env
```

This sets `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and `TF_VAR_*` vars for OpenStack auth. The file is gitignored (never commit it). Without this, `terraform init` won't reach the Ceph S3 backend and providers can't authenticate to OpenStack.

## Workspaces

The **dev** environment has three workspaces that must be applied in order:

| Order | Workspace | Dir | Purpose |
|-------|-----------|-----|---------|
| 1 | `dev/global` | `environments/dev/global/` | OpenStack networking + VKE cluster |
| 2 | `dev/helm` | `environments/dev/helm/` | All Helm apps (ArgoCD, Harbor, monitoring, etc.) |
| 3 | `dev/jenkins-jobs` | `environments/dev/jenkins-jobs/` | Jenkins pipeline jobs |

The **prod** environment has two workspaces under `environments/prod/helm/` and `environments/prod/jenkins-jobs/`. Prod points to a **different cluster** (Contabo, not OpenStack) and uses **local** backend (not S3). The prod `backend.tf` files are Terragrunt-generated — do not edit them directly.

## Backend gotchas

The S3 backend is actually **Ceph RGW**, not real AWS S3.
- **Bucket:** `vmind-terraform-state`
- **Endpoint:** `https://pvos-tr-ist-01.portvmind.com`
- **State keys:** `dev/global/terraform.tfstate`, `dev/helm/terraform.tfstate`, `dev/jenkins-jobs/terraform.tfstate`

Six flags are required and must never be removed:

```hcl
skip_credentials_validation = true
skip_metadata_api_check     = true
skip_region_validation      = true
skip_requesting_account_id  = true
force_path_style            = true
insecure                    = true
```

Credentials are read from env vars only — never hardcode `access_key` or `secret_key` in `backend.tf`.

## Lock files are gitignored

`.terraform.lock.hcl` is in `.gitignore`. After modifying provider versions in `providers.tf`, run `terraform init -upgrade` so downstream users get the new versions (otherwise they stay on whatever they last locked).

## tfstate files are committed

The `.gitignore` lines for `*.tfstate` are commented out — state files are tracked in git. This is unusual. Never add `terraform.tfstate` to `.gitignore` without also migrating to a new backend setup and coordinating with the team.

## Command order in each workspace

```bash
terraform init           # or terraform init -upgrade after provider changes
terraform validate       # always run before plan
terraform plan -var='vault_root_token=hvs.xxxxx'
terraform apply -var='vault_root_token=hvs.xxxxx'
```

Use an actual Vault root token; the `hvs.xxxxx` is a placeholder.

## Terraform and provider version constraints

Most workspaces have **no `required_version`** set (only `dev/jenkins-jobs` and `prod/jenkins-jobs` set `>= 1.13.0`).

Provider version pinning is inconsistent across workspaces:
- `dev/global` and `dev/helm`: OpenStack `~> 3.4.0`, PortVMind `~> 1.0.2`
- `dev/jenkins-jobs`: Kubernetes `= 2.33.0`, Helm `= 2.16.1` (exact pins)
- Prod workspaces: mixed — helm workspaces use loose constraints, jenkins-jobs use exact pins

The `dev/helm` workspace does **not** version-constrain its kubernetes/helm providers in `providers.tf`; they're only pinned by the lock file.

## Module structure conventions

- Modules put provider constraints in `version.tf`, workspaces put them in `providers.tf`
- Some modules have no `version.tf` and inherit constraints from the calling workspace
- Modules `infra/` and `cluster/` are **stale/legacy** — they pin `openstack ~> 1.53.0` but the actual deployment uses `~> 3.4.0`. Don't base new work on them.

## The `vault-service-secret` module

This is the central ESO integration module used in `environments/dev/helm/vault-services-secrets.tf`. Each invocation creates four resources: a Vault policy, a Kubernetes auth backend role, a ClusterSecretStore, and an ExternalSecret.

Key patterns to preserve:
- Use `creation_policy = "Owner"` + `helm_release_name` + `helm_release_namespace` when the Kubernetes secret will be adopted by a Helm chart's existing secret (e.g., Harbor database).
- Use `creation_policy = "Merge"` without Helm labels when the ESO-managed secret is separate from Helm-managed secrets (e.g., Harbor-core, Harbor-exporter).
- Always set `depends_on` on the namespace module when the namespace isn't created by the Helm chart itself.

## Known issues

1. **Typo in `environments/dev/jenkins-jobs/terraform.tfvars`**: `jenkons_admin_username = "admin"` — the correct variable name is `jenkins_admin_username`. This tfvar entry is silently ignored.

2. **Hardcoded password** in `environments/dev/jenkins-jobs/terraform.tfvars`: `magic_ai_dev_db_password` is stored in plaintext.

3. **No CI/CD pipeline**: There is no automated CI/CD. All apply/destroy operations are manual. See `STAKPAK-GUIDE.md` for experimental Stakpak integration if you need automation.

## Vault provider address pattern

The Vault provider address varies per workspace:
- **dev/helm** and **prod/helm**: uses `var.vault_enable_ingress ? "https://${var.vault_hostname}" : "http://localhost:8200"` (dynamically switches between ingress and port-forward)
- **dev/jenkins-jobs** and **prod/jenkins-jobs**: uses `"https://${var.vault_hostname}"` directly (always via ingress)

When running `terraform plan/apply` locally against Vault through port-forward, set `vault_enable_ingress = false`.

## Validation and health check scripts

- `./health-check.sh` — curls 8 dev endpoints (Harbor, Jenkins, Grafana, ArgoCD, Keycloak, MinIO, Vault, SonarQube). Exit 0 = all healthy.
- `./drift-check.sh` — runs `terraform plan --detailed-exitcode` in `environments/dev/helm/`. Exit 0 = no drift, 1 = drift detected.
- `environments/dev/vault-migrate.sh` / `vault-import.sh` / `vault-copy-dev-to-prod.sh` — Vault migration scripts (export/import/copy between clusters).

## Dual cluster architecture

- **dev** VKE cluster: kubeconfig at `~/.kube/vke-cluster-dev-kubeconfig.yaml`
- **prod** Contabo cluster: kubeconfig at `~/.kube/contabo-kubeconfig.yaml`

The two environments are entirely separate — different providers, different clusters, different backends.
