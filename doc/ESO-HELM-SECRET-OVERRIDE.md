# ESO + Helm Secret Management: Issues, Solutions & Patterns

This document captures the problems encountered when trying to have
**External Secrets Operator (ESO)** manage secrets that a **Helm chart**
also creates, and the solutions applied in this project (Harbor v2.12.0).

---

## The Core Problem

When a Helm chart installs, it:
1. Creates a Kubernetes namespace
2. Creates secrets with **hardcoded default values** (e.g. `changeit`)
3. Starts pods that read those secrets

ESO runs **after** Helm and patches the secrets too late — the database has
already initialized with the wrong password.

---

## Issue 1 — ESO namespace does not exist yet

### What happened

`module.harbor_vault` tried to create an `ExternalSecret` in the `harbor`
namespace, but the namespace did not exist yet because it was created by
`module.harbor` (the Helm release). Terraform failed with:

```
Error: API response status: Failure
namespaces "harbor" not found
```

### Why

The dependency graph was circular:
```
module.harbor_vault  →  needs harbor namespace
                               ↑
module.harbor        →  creates harbor namespace
       ↑
module.harbor_database_vault  →  depends_on module.harbor_vault
```

### Solution

Pre-create the namespace as an explicit Terraform `kubernetes_namespace`
resource **before** anything else, and pass `skip_namespace_creation = true`
to the Helm module so it does not try to create it again.

```hcl
# In root main.tf — create namespace first
resource "kubernetes_namespace" "harbor" {
  count = var.harbor_enable_deployment ? 1 : 0
  metadata {
    name = var.harbor_namespace
  }
}

# All ESO modules depend on the namespace
module "harbor_vault" {
  source = "../../../modules/vault-service-secret"
  # ...
  depends_on = [kubernetes_namespace.harbor]
}

# Helm module skips creating namespace (already exists) and waits for ESO secrets
module "harbor" {
  source                  = "../../../modules/harbor"
  skip_namespace_creation = true           # NEW — do not create namespace again
  depends_on              = [module.harbor_database_vault, kubernetes_namespace.harbor]
}
```

```hcl
# In modules/harbor/main.tf — make namespace creation conditional
resource "kubernetes_namespace" "harbor" {
  count = var.skip_namespace_creation ? 0 : 1   # skip when pre-created externally
  metadata {
    name = var.namespace
  }
}
```

---

## Issue 2 — `creationPolicy: Merge` silently skips secret creation

### What happened

`harbor-database` ESO was configured with `creationPolicy: Merge`. When
Terraform ran and the secret did not exist yet, ESO logged:

```
secret will not be created due to CreationPolicy=Merge
```

Helm then created `harbor-database` with `POSTGRES_PASSWORD: changeit`.
The ESO merge never fired because there was nothing to merge into at the
right time.

### Why

`Merge` means: **patch an existing secret, never create a new one**.  
If the secret does not exist when ESO first syncs, Merge is a no-op.

| Policy  | Secret exists | Secret missing |
|---------|---------------|----------------|
| `Owner` | Overwrites    | Creates        |
| `Merge` | Patches keys  | **Skips**      |

### Solution

Use `creationPolicy: Owner` for any secret that must exist **before** Helm
runs, so ESO creates it from scratch with the Vault value. Then add Helm
adoption labels so Helm does not reject the pre-existing secret.

```hcl
module "harbor_database_vault" {
  source = "../../../modules/vault-service-secret"
  # ...
  creation_policy        = "Owner"          # ESO creates the secret proactively
  helm_release_name      = "harbor"         # Helm adoption label
  helm_release_namespace = var.harbor_namespace
  secret_keys = [
    { secret_key = "POSTGRES_PASSWORD", property = "POSTGRES_PASSWORD" },
  ]
  depends_on = [module.harbor_vault, kubernetes_namespace.harbor]
}
```

---

## Issue 3 — Helm refuses to adopt a secret it did not create

### What happened

After switching `harbor_database_vault` to `Owner`, ESO created
`harbor-database`. When Helm install ran next, it saw the secret already
existed and did not have its own ownership annotations. Helm refused with:

```
Error: INSTALLATION FAILED: rendered manifests contain a resource that
already exists. Unable to continue with install:
Secret "harbor-database" in namespace "harbor": invalid ownership metadata;
label validation error: ...
```

### Why

Helm tracks ownership via two annotations and one label on every resource it
manages:

| Field | Value |
|-------|-------|
| label `app.kubernetes.io/managed-by` | `Helm` |
| annotation `meta.helm.sh/release-name` | `<release>` |
| annotation `meta.helm.sh/release-namespace` | `<namespace>` |

If a secret exists without these, Helm refuses to adopt it.

### Solution

Inject Helm's ownership metadata into the ESO `ExternalSecret` template so
the secret is created with the correct labels/annotations from the start.

```hcl
# In modules/vault-service-secret/variables.tf
variable "helm_release_name" {
  description = "Helm release name — when set, adds Helm adoption labels to the target secret"
  type        = string
  default     = ""
}

variable "helm_release_namespace" {
  description = "Helm release namespace for adoption annotations"
  type        = string
  default     = ""
}
```

```hcl
# In modules/vault-service-secret/main.tf — ExternalSecret target block
target = {
  name           = var.target_secret_name
  creationPolicy = var.creation_policy
  template = {
    engineVersion = "v2"
    mergePolicy   = "Replace"
    metadata = var.helm_release_name != "" ? {
      labels = {
        "app.kubernetes.io/managed-by" = "Helm"
      }
      annotations = {
        "meta.helm.sh/release-name"      = var.helm_release_name
        "meta.helm.sh/release-namespace" = var.helm_release_namespace
      }
    } : null
  }
}
```

The resulting secret looks like this to Helm — it treats it as its own:

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: harbor-database
  namespace: harbor
  labels:
    app.kubernetes.io/managed-by: Helm
  annotations:
    meta.helm.sh/release-name: harbor
    meta.helm.sh/release-namespace: harbor
data:
  POSTGRES_PASSWORD: <vault-value-base64>
```

---

## Issue 4 — Kubernetes provider injects default values causing drift

### What happened

After adding a `template` block to the ExternalSecret manifest, Terraform
reported a "Provider produced inconsistent result" error on every apply:

```
Error: Provider produced inconsistent result after apply
module.harbor_vault.kubernetes_manifest.external_secret[0]
.object.spec.target.template.engineVersion: was null, but now cty.StringVal("v2")
.object.spec.target.template.mergePolicy: was null, but now cty.StringVal("Replace")
```

### Why

The `hashicorp/kubernetes` provider (v3+) auto-injects default values
(`engineVersion: v2`, `mergePolicy: Replace`) on any `template` object in a
manifest. When Terraform compares its plan (where those fields were `null`)
with what the API returned, it sees a diff and errors.

### Solution

Always declare `engineVersion` and `mergePolicy` explicitly in the template
so Terraform's desired state matches what the provider sets:

```hcl
template = {
  engineVersion = "v2"       # explicit — matches what provider injects
  mergePolicy   = "Replace"  # explicit — matches what provider injects
  metadata      = ...        # conditional Helm labels
}
```

---

## Issue 5 — Helm-generated secrets override ESO Merge patches on restart

### What happened

Even after ESO patched `harbor-core` and `harbor-exporter` with the correct
Vault password (Merge policy), a pod restart caused Helm to re-render and
re-apply those secrets, reverting `POSTGRESQL_PASSWORD` back to `changeit`.

### Why

Helm re-applies all its managed secrets on `helm upgrade`. Merge policy only
patches — it does not block Helm from overwriting the field on the next
upgrade cycle.

### Solution (applied for harbor-core and harbor-exporter)

Use `Merge` with a short `refreshInterval` (e.g. `1m0s`) so ESO
continuously re-patches the value. Any Helm upgrade that reverts the
password will be corrected within 1 minute:

```hcl
module "harbor_core_vault" {
  source          = "../../../modules/vault-service-secret"
  creation_policy = "Merge"
  refresh_interval = "1m0s"   # keeps re-patching after any Helm upgrade
  secret_keys = [
    { secret_key = "POSTGRESQL_PASSWORD", property = "POSTGRES_PASSWORD" },
  ]
}
```

---

## Final Architecture

```
Terraform apply order (via depends_on):
─────────────────────────────────────────────────────────────────────────────
1. kubernetes_namespace.harbor          ← created first (no dependencies)
       │
       ▼
2. module.harbor_vault                  ← ESO creates harbor-vault-credentials
       │                                   (Owner, all 4 Vault keys)
       ▼
3. module.harbor_database_vault         ← ESO creates harbor-database
       │                                   (Owner + Helm adoption labels)
       │                                   POSTGRES_PASSWORD = <vault value>
       ▼
4. module.harbor (Helm install)         ← finds harbor-database pre-existing
                                           with correct labels → adopts it
                                           PostgreSQL initializes with correct password ✅
                                           Helm generates harbor-core / harbor-exporter
                                           with POSTGRESQL_PASSWORD = changeit
                                                │
                                                ▼
5. module.harbor_core_vault             ← ESO patches harbor-core.POSTGRESQL_PASSWORD
   module.harbor_exporter_vault            ESO patches harbor-exporter.HARBOR_DATABASE_PASSWORD
                                           (Merge, 1m refresh — survives upgrades) ✅
```

---

## Quick Reference

| Scenario | Policy | Notes |
|----------|--------|-------|
| Secret must exist BEFORE Helm (e.g. DB init password) | `Owner` + Helm adoption labels | ESO creates, Helm adopts |
| Secret is Helm-generated, just patch a few keys | `Merge` + short `refreshInterval` | ESO keeps re-patching after upgrades |
| Secret is fully ESO-managed, Helm does not touch it | `Owner` | Default — no Helm labels needed |
