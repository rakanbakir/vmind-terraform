# Harbor TLS Certificate Migration: HTTP-01 → DNS-01 Issuer & Rate Limit Recovery

## Overview

This document explains a real incident that occurred on **April 20, 2026** with Harbor's TLS certificate in the `new_dev` environment. It covers the root cause, why switching from `http-01` to `dns-01` did NOT help, and how the issue was ultimately resolved using a wildcard certificate — all managed through Terraform.

---

## Background: How cert-manager Issues Certificates

When you deploy Harbor with `cert-manager` integration, the flow works like this:

```
Helm Chart Deploy
      │
      ▼
Creates Ingress with annotation:
  cert-manager.io/cluster-issuer: "some-issuer"
      │
      ▼
cert-manager ingress-shim detects annotation
      │
      ▼
Creates a Certificate resource automatically
      │
      ▼
Certificate triggers CertificateRequest → Order → Challenge
      │
      ▼
Let's Encrypt validates domain ownership
      │
      ▼
Issues TLS cert → stores in Kubernetes Secret
      │
      ▼
Ingress uses that Secret for HTTPS
```

### The Two Challenge Types

| Challenge Type | How It Works | Requires |
|----------------|-------------|---------|
| **HTTP-01** (`http-01-dev`) | Let's Encrypt sends an HTTP request to `http://<domain>/.well-known/acme-challenge/<token>` | Public HTTP access to the domain |
| **DNS-01** (`letsencrypt-dns01`) | cert-manager creates a TXT DNS record `_acme-challenge.<domain>` | DNS API access (Route53, Cloudflare, etc.) |

**Both challenge types talk to the same Let's Encrypt backend and share the same rate limits.**

---

## The Incident

### What Happened

The Harbor deployment in `new_dev` used `ClusterIssuer/http-01-dev` initially. Over time, the certificate was reissued multiple times (due to redeployments, Terraform applies, namespace recreation, etc.).

**Let's Encrypt Rate Limit hit:**

```
429 urn:ietf:params:acme:error:rateLimited:
too many certificates (5) already issued for this exact set of identifiers
in the last 168h0m0s, retry after 2026-04-20 20:38:25 UTC
```

Let's Encrypt enforces: **maximum 5 certificates per exact set of domain names per 168 hours (7 days)**.

The domain in question: `registry-dev.workspace.icsdev.net`

### Why Switching to DNS-01 Did NOT Fix It

Switching the annotation from:
```yaml
cert-manager.io/cluster-issuer: "http-01-dev"
```
to:
```yaml
cert-manager.io/cluster-issuer: "letsencrypt-dns01"
```

**did not work** because:

1. **Same Let's Encrypt account, same domain** — the rate limit is tracked per domain across ALL your ACME orders, regardless of challenge method. HTTP-01 and DNS-01 are just different ways to prove ownership; the certificate issuance quota is shared.

2. **IncorrectIssuer loop** — cert-manager detected that the existing `harbor-ingress` Secret was originally issued by `Issuer.cert-manager.io/` (the old http-01 issuer). When you changed to `dns-01`, cert-manager flagged the secret with `IncorrectIssuer` and triggered a full re-issuance, which hit the rate limit immediately.

3. **Retry storm** — cert-manager kept retrying every few minutes, accumulating 7 failed issuance attempts, each burning through the rate limit window.

### The kubectl Evidence

```
Status:
  Conditions:
    Message: Issuing certificate as Secret was previously issued by "Issuer.cert-manager.io/"
    Reason:  IncorrectIssuer
    Status:  False
    Type:    Ready

    Message: Failed to wait for order resource "harbor-ingress-1-2250508372" to become ready:
             order is in "errored" state: Failed to create Order: 429
             urn:ietf:params:acme:error:rateLimited: too many certificates (5) already issued
             for this exact set of identifiers in the last 168h0m0s
    Reason:  Failed
    Status:  False
    Type:    Issuing

  Failed Issuance Attempts: 7
  Not After:  2027-04-20T07:48:31Z   ← The cert in the secret was actually VALID!
  Not Before: 2026-04-20T07:48:31Z
```

**Key observation**: Despite all the failure noise, the `harbor-ingress` Secret already contained a **valid certificate** valid until 2027. The problem was purely cert-manager trying to replace it unnecessarily.

---

## Available Cluster Issuers

```
NAME                                    READY   AGE
clusterissuer/http-01-dev               True    21d
clusterissuer/letsencrypt-dns01         True    18h
```

There was also a **wildcard certificate** already issued and `Ready` in the `harbor` namespace:

```
NAME                              READY   SECRET                            AGE
harbor-ingress                    False   harbor-ingress                    18h   ← broken
wildcard-workspace-icsdev-net     True    wildcard-workspace-icsdev-net-tls 18h   ← ready ✅
```

The wildcard cert covers `*.workspace.icsdev.net`, which includes `registry-dev.workspace.icsdev.net`.

---

## The Fix

### Strategy: Stop issuing a new cert. Use the existing wildcard cert.

Instead of fighting the rate limit (which clears at `2026-04-20 20:47 UTC`), we switched Harbor's ingress to reference the already-valid wildcard secret — zero new certificate issuances required.

### Changes Made

#### 1. `helm_values/harbor.yaml` — Before

```yaml
expose:
  type: ingress
  ingress:
    hosts:
      core: registry-dev.workspace.icsdev.net
    className: nginx
    annotations:
      cert-manager.io/cluster-issuer: "letsencrypt-dns01"   # ← triggers cert-manager
      nginx.ingress.kubernetes.io/ssl-redirect: "true"
      nginx.ingress.kubernetes.io/force-ssl-redirect: "true"
      nginx.ingress.kubernetes.io/proxy-body-size: "0"
    tls:
      enabled: true
      certSource: cert-manager                               # ← asks Harbor chart to use cert-manager
      issuerName: letsencrypt-dns01
```

#### 2. `helm_values/harbor.yaml` — After

```yaml
expose:
  type: ingress
  tls:
    enabled: true
    certSource: secret                                       # ← use a pre-existing secret
    secret:
      secretName: wildcard-workspace-icsdev-net-tls         # ← the ready wildcard cert
  ingress:
    hosts:
      core: registry-dev.workspace.icsdev.net
    className: nginx
    annotations:
      nginx.ingress.kubernetes.io/ssl-redirect: "true"      # ← cert-manager annotation removed
      nginx.ingress.kubernetes.io/force-ssl-redirect: "true"
      nginx.ingress.kubernetes.io/proxy-body-size: "0"
```

**Key structural change**: In the Harbor Helm chart, `expose.tls` must be at the top level of `expose`, not nested inside `expose.ingress.tls`. Placing `certSource: secret` under `expose.ingress.tls` is ignored by the chart rendering logic.

#### 3. Applied via Terraform

```bash
cd environments/new_dev/helm
VAULT_TOKEN=<token> terraform apply -target='module.harbor[0]' -auto-approve
```

Output:
```
Apply complete! Resources: 0 added, 1 changed, 0 destroyed.
```

### Verification

```bash
kubectl get ingress harbor-ingress -n harbor -o jsonpath='{.spec.tls}' | python3 -m json.tool
```

```json
[
    {
        "hosts": [
            "registry-dev.workspace.icsdev.net"
        ],
        "secretName": "wildcard-workspace-icsdev-net-tls"
    }
]
```

```bash
kubectl get ingress harbor-ingress -n harbor -o jsonpath='{.metadata.annotations}' | python3 -m json.tool
```

```json
{
    "nginx.ingress.kubernetes.io/force-ssl-redirect": "true",
    "nginx.ingress.kubernetes.io/proxy-body-size": "0",
    "nginx.ingress.kubernetes.io/ssl-redirect": "true"
}
```

`cert-manager.io/cluster-issuer` annotation is **gone** — cert-manager will no longer attempt to issue or manage this ingress's certificate.

---

## Why This Works Long-Term

- The wildcard cert `*.workspace.icsdev.net` is valid until **2027** with auto-renewal set for **December 2026**
- cert-manager manages the wildcard cert's renewal automatically (separate from Harbor)
- Harbor itself no longer triggers any certificate issuance — it just mounts the existing secret
- The orphaned `harbor-ingress` Certificate resource will be garbage collected by cert-manager since no ingress annotation references it

---

## Lessons Learned

| # | Lesson |
|---|--------|
| 1 | **Rate limits are per-domain, not per-issuer** — switching HTTP-01 → DNS-01 does not reset Let's Encrypt rate limits |
| 2 | **IncorrectIssuer triggers re-issuance** — changing the `cluster-issuer` annotation forces cert-manager to replace the cert, burning rate limit quota |
| 3 | **Wildcard certs are efficient** — a single `*.workspace.icsdev.net` cert covers all subdomains; individual apps can reference it without triggering new issuances |
| 4 | **`certSource: secret` vs `certSource: cert-manager`** — use `secret` when the TLS secret already exists externally; use `cert-manager` only when you want Harbor's Helm chart to drive issuance |
| 5 | **Harbor chart TLS structure matters** — `expose.tls` must be at the top level of `expose`, not nested inside `expose.ingress` |
| 6 | **Check existing valid certs before re-issuing** — `kubectl describe certificate` shows `Not After` even when `Ready: False`; a cert can be valid in the secret even while cert-manager is failing to replace it |

---

## Let's Encrypt Rate Limit Reference

| Limit | Value |
|-------|-------|
| Certificates per Registered Domain | 50 per week |
| **Certificates per Exact Set of Identifiers** | **5 per week** ← this one was hit |
| Failed Validations | 5 per account per hostname per hour |
| New Orders | 300 per 3 hours |

Reference: https://letsencrypt.org/docs/rate-limits/

---

## Related Files

| File | Purpose |
|------|---------|
| `helm_values/harbor.yaml` | Harbor Helm values — TLS configuration lives here |
| `environments/new_dev/helm/main.tf` | Terraform module call for Harbor |
| `environments/new_dev/helm/terraform.tfvars` | `cert_issuer = "http-01-dev"` (original issuer) |
| `environments/new_dev/helm/issuers.tf` | ClusterIssuer definitions |
| `modules/harbor/main.tf` | Harbor Helm release resource |
