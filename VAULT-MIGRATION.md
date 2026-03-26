# Vault Migration Guide

Migration of HashiCorp Vault from AWS EKS to OpenStack VKE cluster.

## Overview

| | Source | Destination |
|---|---|---|
| **URL** | https://vault-dev.dev.magicai-testing-domain.work | https://vault-dev.workspace.icsdev.net |
| **Version** | v1.20.4 | v1.20.4 |
| **Seal Type** | AWS KMS (auto-unseal) | Shamir (manual) |
| **Storage** | Raft (HA, 3 replicas) | File (standalone) |
| **Helm Chart** | vault-0.27.0+ | vault-0.31.0 |
| **Cluster** | AWS EKS (icsjo-dev-eks) | OpenStack VKE (vke-dev-cluster) |

## What Was Migrated

### Secrets (KV v2 at `secret/`)

| Path | Description |
|---|---|
| `secret/argocd/dev` | ArgoCD configuration secrets |
| `secret/be-academy/app` | Backend Academy Platform secrets |
| `secret/be-academy/demo/app` | Backend Academy demo environment secrets |
| `secret/grafana/dev` | Grafana admin credentials |
| `secret/jenkins/dev` | Jenkins configuration secrets |
| `secret/magic-ai/dev/all` | Magic AI application secrets |
| `secret/redis/dev` | Redis authentication secrets |
| `secret/secret/grafana/dev` | Grafana additional secrets |
| `secret/strapi/dev` | Strapi CMS secrets |

### Policies (12 custom policies)

| Policy | Purpose |
|---|---|
| `argocd-dev` | Read access to `secret/argocd/dev` |
| `be-academy-policy` | Read access to `secret/be-academy/*` |
| `be-academy-demo-policy` | Read access to `secret/be-academy/demo/app` |
| `fe-academy-dev` | Read access to `secret/fe-academy/dev/*` |
| `fe-academy-demo` | Read access to `secret/fe-academy/demo/all` |
| `grafana-dev` | Read access to `secret/grafana/dev` |
| `jenkins-dev` | Read access to `secret/jenkins/dev` |
| `magic-ai-dev` | Read access to `secret/magic-ai/dev/*` |
| `redis-dev` | Read access to `secret/redis/dev` |
| `strapi-dev-policy` | Read access to `secret/strapi/dev` |
| `read-all-secrets` | Read access to all secret paths |
| `vault-snapshot` | Raft snapshot and metadata access |

### Auth Methods

| Method | Details |
|---|---|
| **Kubernetes** | Enabled with in-cluster config. 11 roles migrated. |
| **Userpass** | Enabled. User `devops-reader` needs password reset. |
| **Token** | Default, always enabled. |

### Kubernetes Auth Roles (11 roles)

`argocd-dev`, `be-academy-role`, `be-academy-demo-role`, `fe-academy-dev`, `fe-academy-demo`, `grafana-dev`, `jenkins-dev`, `magic-ai-dev`, `redis-dev`, `strapi-dev-role`, `vault-snapshot`

## Migration Process

### Prerequisites

- `vault` CLI installed
- Access to both Vault instances
- Root tokens for both Vaults
- `jq` installed

### Step 1: Set Kubeconfig

```bash
export KUBECONFIG=/home/rakan/Bitbucket/vmind-terraform/vke-dev-cluster.yaml
```

### Step 2: Unseal Destination Vault (if sealed)

```bash
kubectl exec -n vault vault-0 -c vault -- vault operator unseal <key-1>
kubectl exec -n vault vault-0 -c vault -- vault operator unseal <key-2>
kubectl exec -n vault vault-0 -c vault -- vault operator unseal <key-3>
```

### Step 3: Export from Source

```bash
export VAULT_TOKEN="<source-root-token>"
bash vault-migrate.sh
```

This exports to `./vault-export/`:
- `policies/*.hcl` — All policy files
- `secrets/*.json` — All secret data (KV v2 JSON format)
- `k8s-auth-config.json` — Kubernetes auth configuration
- `k8s-role-*.json` — Each Kubernetes auth role
- `k8s-roles-list.json` — List of all Kubernetes roles
- `userpass-*.json` — Userpass user metadata (no passwords)

### Step 4: Import to Destination

```bash
bash vault-import.sh
```

This performs:
1. Enables KV v2 secret engine at `secret/`
2. Imports all policies
3. Imports all secrets
4. Enables and configures Kubernetes auth
5. Imports all Kubernetes auth roles
6. Enables userpass auth

### Step 5: Manual Post-Migration

Re-create userpass users (passwords cannot be exported):

```bash
export VAULT_ADDR=https://vault-dev.workspace.icsdev.net
export VAULT_TOKEN="<dest-root-token>"
vault write auth/userpass/users/devops-reader password=<NEW_PASSWORD> policies="read-all-secrets"
```

## Verification

```bash
export VAULT_ADDR=https://vault-dev.workspace.icsdev.net
export VAULT_TOKEN="<dest-root-token>"

# Verify secrets
vault kv list secret/

# Verify policies
vault policy list

# Verify Kubernetes auth roles
vault list auth/kubernetes/role

# Verify a specific secret
vault kv get secret/be-academy/app
```

## Key Differences Between Source and Destination

| Feature | Source (AWS) | Destination (VKE) |
|---|---|---|
| **Unsealing** | Automatic (AWS KMS) | Manual (3 of 5 Shamir keys) |
| **HA** | Yes (3 Raft replicas) | No (single standalone) |
| **Storage** | Raft integrated | File-based |
| **Backup** | Raft snapshots | PVC backup required |
| **Pod restart** | Auto-unseals | Must manually unseal |

## Scripts Reference

| Script | Purpose |
|---|---|
| `vault-migrate.sh` | Exports all data from the source Vault |
| `vault-import.sh` | Imports exported data into the destination Vault |

Both scripts are located in `environments/dev/`.

## Migration Date

**March 26, 2026**
