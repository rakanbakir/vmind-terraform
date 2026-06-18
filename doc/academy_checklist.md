# 🚀 Website Connectivity & Health Checklist

---

## 1. 🔗 Frontend ↔ Backend URL

> ⚠️ Must match in **3 places**

| # | Location | Key | Expected Value (dev) |
|---|----------|-----|----------------------|
| 1 | `values-dev.yaml` → `configmap` | `NEXT_PUBLIC_API_BASE_URL` | `https://be-ics-academy-dev.workspace.icsdev.net/api` |
| 2 | `Dockerfile` → `ARG` | `NEXT_PUBLIC_API_BASE_URL` | same as above |
| 3 | Jenkins → build args / env vars | `NEXT_PUBLIC_API_BASE_URL` | same as above |

- [ ] All 3 values are identical and point to the correct environment
- [ ] Backend ingress is reachable: `curl -I https://be-ics-academy-dev.workspace.icsdev.net/api/health`
- [ ] Frontend can reach backend from inside the cluster (service DNS resolves)
- [ ] No CORS errors in browser console

---

## 2. 🗄️ PostgreSQL

- [ ] `postgres.host` in `values-dev.yaml` is correct (service name or external host)
- [ ] `postgres.database`, `postgres.username` match the actual DB
- [ ] Password is stored securely in **Vault** and synced via ExternalSecret
- [ ] Secret key `DB_PASSWORD` is mounted correctly in the pod
- [ ] Backend can connect: check pod logs for DB connection errors
- [ ] Run: `kubectl exec -it <be-pod> -n ics-academy-dev -- nc -zv postgres 5432`

---

## 3. 🔴 Redis

- [ ] `REDIS_HOST` / `REDIS_PORT` set correctly in `values-dev.yaml` configmap (BE side)
- [ ] Redis password in Vault and synced via ExternalSecret
- [ ] Connectivity check: `kubectl exec -it <be-pod> -n ics-academy-dev -- nc -zv redis 6379`
- [ ] Check backend logs for Redis connection established message

---

## 4. 🔍 Meilisearch

- [ ] `MEILI_HOST` URL correct in backend configmap
- [ ] `MEILI_MASTER_KEY` stored in Vault and synced
- [ ] Connectivity: `curl http://meilisearch:7700/health` from inside cluster
- [ ] Indexes are created and data is seeded

---

## 5. 📋 EventStore

- [ ] `EVENTSTORE_CONNECTION_STRING` correct in backend configmap
- [ ] Credentials in Vault and synced
- [ ] Connectivity: `kubectl exec -it <be-pod> -n ics-academy-dev -- nc -zv eventstore 2113`
- [ ] Check backend logs for EventStore subscription status

---

## 6. 🪣 S3 / MinIO

> ⚠️ Check in **Vault secret + configmap**

| Key | Where |
|-----|-------|
| `S3_ENDPOINT` / `NEXT_PUBLIC_FILE_URL` | configmap (values-dev.yaml) |
| `S3_ACCESS_KEY` | Vault → ExternalSecret |
| `S3_SECRET_KEY` | Vault → ExternalSecret |
| `S3_BUCKET` | configmap or Vault |

- [ ] `NEXT_PUBLIC_FILE_URL` in FE configmap points to correct MinIO endpoint and bucket
- [ ] Bucket exists and is accessible: `curl https://minio-dev.workspace.icsdev.net/<bucket>/`
- [ ] Backend can upload/download files (test via API)
- [ ] Bucket policy allows public read (if assets are public)
- [ ] S3 credentials are synced from Vault — check ExternalSecret status:
  ```bash
  kubectl get externalsecret -n ics-academy-dev
  ```

---

## 7. 🔐 Keycloak

> ⚠️ Check in **3 places**: Vault secret, FE configmap, BE configmap

| Key | FE | BE |
|-----|----|----|
| `NEXT_PUBLIC_KEYCLOAK_URL` | ✅ | — |
| `NEXT_PUBLIC_KEYCLOAK_REALM` | ✅ | — |
| `NEXT_PUBLIC_KEYCLOAK_CLIENT_ID` | ✅ | — |
| `KEYCLOAK_CLIENT_SECRET` | Vault | Vault |
| `NEXT_PUBLIC_REDIRECT_URI` | ✅ | — |

- [ ] Realm `academy-ics-dev` exists in Keycloak admin panel
- [ ] Client `academy-platform` exists under that realm
- [ ] Redirect URI `https://fe-ics-academy-dev.workspace.icsdev.net/auth/callback` is whitelisted in Keycloak client
- [ ] Client secret matches what's stored in Vault
- [ ] `AUTH_SECRET` is in Vault and synced to pod (never in Dockerfile or configmap)
- [ ] Login flow works end-to-end in browser

---

## 8. 🔒 Vault & ExternalSecrets

- [ ] `vaultSecret.enabled: true` in values file
- [ ] `ClusterSecretStore` is uncommented and deployed
- [ ] All `ExternalSecret` resources show `Ready` status:
  ```bash
  kubectl get externalsecret -n ics-academy-dev
  kubectl describe externalsecret fe-ics-academy-dev-vault-secrets -n ics-academy-dev
  ```
- [ ] Vault Kubernetes auth role is bound to the correct ServiceAccount
- [ ] Secrets are refreshing on schedule (`refreshInterval: 5m`)

---

## 9. 🌐 Ingress & TLS

- [ ] Ingress is created for FE and BE
- [ ] TLS secret exists: `kubectl get secret fe-ics-academy-dev-tls -n ics-academy-dev`
- [ ] cert-manager issued certificate is valid and not expired:
  ```bash
  kubectl get certificate -n ics-academy-dev
  ```
- [ ] `https://fe-ics-academy-dev.workspace.icsdev.net` loads without SSL errors

---

## 10. 🐳 Pods Health

```bash
# Quick health check all pods
kubectl get pods -n ics-academy-dev
kubectl get pods -n ics-academy-be  # or BE namespace

# Check any crashlooping pod
kubectl logs <pod-name> -n ics-academy-dev --previous
```

- [ ] All pods are `Running` — no `CrashLoopBackOff` or `Pending`
- [ ] All readiness/liveness probes passing
- [ ] HPA is functioning: `kubectl get hpa -n ics-academy-dev`

---

## 11. 🟣 Strapi Health

- [ ] Strapi pod is `Running` with no `CrashLoopBackOff`:
  ```bash
  kubectl get pods -n strapi-prod
  ```
- [ ] All required Vault secrets are present and synced (`APP_KEYS`, `API_TOKEN_SALT`, `ADMIN_JWT_SECRET`, `TRANSFER_TOKEN_SALT`, `JWT_SECRET`, `DATABASE_USERNAME`, `DATABASE_PASSWORD`):
  ```bash
  kubectl get externalsecret strapi-prod-vault-externalsecret -n strapi-prod
  kubectl get secret strapi-prod-vault-secrets -n strapi-prod -o jsonpath='{.data}' | python3 -c "import sys,json,base64; [print(k) for k in json.load(sys.stdin)]"
  ```
- [ ] Strapi `/_health` endpoint returns `200`:
  ```bash
  curl -I https://strapi-prod.workspace.icsdev.net/_health
  ```
- [ ] Strapi admin panel loads: `https://strapi-prod.workspace.icsdev.net/admin`
- [ ] MySQL StatefulSet is `Running`:
  ```bash
  kubectl get statefulset strapi-prod-mysql -n strapi-prod
  ```
- [ ] Check Strapi pod logs for startup errors:
  ```bash
  kubectl logs -n strapi-prod -l app.kubernetes.io/name=strapi --tail=50
  ```
- [ ] HPA is scaling correctly (not stuck at 0 replicas):
  ```bash
  kubectl get hpa -n strapi-prod
  ```

---

## 12. 🗃️ Strapi MySQL Database Dump

> Use these commands to take a manual backup or verify DB connectivity.

**Port-forward MySQL to localhost:**
```bash
kubectl port-forward svc/strapi-prod-mysql 3306:3306 -n strapi-prod
```

**Dump the database:**
```bash
# Get the DB password from the k8s secret first
DB_PASS=$(kubectl get secret strapi-prod-vault-secrets -n strapi-prod \
  -o jsonpath='{.data.DATABASE_PASSWORD}' | base64 -d)

# Run mysqldump
mysqldump -h 127.0.0.1 -P 3306 -u strapi -p"$DB_PASS" \
  --single-transaction --routines --triggers \
  strapi_prod > strapi_prod_$(date +%Y%m%d_%H%M%S).sql

echo "Dump complete: strapi_prod_$(date +%Y%m%d_%H%M%S).sql"
```

**Verify dump:**
```bash
wc -l strapi_prod_*.sql          # should be non-zero
head -5 strapi_prod_*.sql        # should show mysqldump header
```

**Restore from dump (if needed):**
```bash
mysql -h 127.0.0.1 -P 3306 -u strapi -p"$DB_PASS" strapi_prod < strapi_prod_<timestamp>.sql
```

**Run dump directly inside the MySQL pod (no port-forward needed):**
```bash
kubectl exec -it strapi-prod-mysql-0 -n strapi-prod -- \
  mysqldump -u strapi -p"$DB_PASS" \
  --single-transaction strapi_prod > strapi_prod_$(date +%Y%m%d_%H%M%S).sql
```

- [ ] Dump file is non-empty and contains expected tables
- [ ] Automated backup CronJob is healthy:
  ```bash
  kubectl get cronjob strapi-prod-mysql-backup -n strapi-prod
  kubectl get jobs -n strapi-prod
  ```
- [ ] Last backup job succeeded (check `COMPLETIONS` column — should not be `Failed`)

---

## 13. 🏠 Landing Page Health

- [ ] Landing page pod is `Running`:
  ```bash
  kubectl get pods -n landing-page-prod   # adjust namespace as needed
  ```
- [ ] Landing page ingress is reachable:
  ```bash
  curl -I https://workspace.icsdev.net    # or your landing page domain
  ```
- [ ] TLS certificate is valid and not expired:
  ```bash
  kubectl get certificate -n landing-page-prod
  ```
- [ ] All static assets load without 404 errors (check browser DevTools → Network tab)
- [ ] No `CrashLoopBackOff` or `Pending` pods:
  ```bash
  kubectl logs -n landing-page-prod -l app.kubernetes.io/name=landing-page --tail=30
  ```
- [ ] Check pod logs for build or runtime errors:
  ```bash
  kubectl logs -n landing-page-prod <pod-name> --previous 2>/dev/null || echo "No previous logs"
  ```
- [ ] Verify the correct image tag is deployed (matches latest Jenkins build):
  ```bash
  kubectl get deployment -n landing-page-prod -o jsonpath='{.items[*].spec.template.spec.containers[*].image}'
  ```

---

## 14. 💾 Database Backups

### Strapi MySQL
- [ ] CronJob `strapi-prod-mysql-backup` is not suspended
- [ ] Last backup job completed successfully (not `Failed`)
- [ ] Backup files are stored in the expected destination (S3/MinIO bucket or PVC)
- [ ] Backup schedule is set correctly (daily at 2 AM)
- [ ] Retention policy is in place (old backups are cleaned up)
- [ ] A test restore has been performed and verified at least once

### Academy Platform PostgreSQL (be-academy)
- [ ] Backup CronJob exists and is not suspended
- [ ] Last backup job completed successfully
- [ ] Backup files are stored in S3/MinIO with correct prefix
- [ ] Backup schedule is confirmed and documented
- [ ] A test restore has been performed and verified at least once

### Keycloak PostgreSQL
- [ ] Backup CronJob exists and is not suspended
- [ ] Last backup job completed successfully
- [ ] Backup stored in correct S3/MinIO bucket
- [ ] A test restore has been performed and verified at least once

### Harbor PostgreSQL
- [ ] Harbor internal DB backup is configured
- [ ] Backup job runs on schedule and completes successfully
- [ ] Backup stored in correct destination

### General
- [ ] All backup destinations (MinIO buckets / PVCs) have sufficient storage
- [ ] Backup alerts are configured — notify on job failure
- [ ] Backup documentation is up to date (retention, schedule, restore procedure)

---

## 15. 📊 Monitoring, Loki & Alerting

### Prometheus & Grafana
- [ ] Grafana is accessible and login works: `https://grafana-prod.workspace.icsdev.net`
- [ ] Prometheus is scraping all targets (no targets in `DOWN` state in Grafana → Connections → Data sources)
- [ ] All key dashboards load with data (no "No data" panels):
  - [ ] Kubernetes cluster overview
  - [ ] Node resource usage (CPU, memory, disk)
  - [ ] Pod/namespace metrics
  - [ ] Academy Platform dashboard
  - [ ] Strapi dashboard
- [ ] Grafana storage PVC is not full

### Loki Log Aggregation
- [ ] Loki pod is `Running` (`loki-0`)
- [ ] Promtail DaemonSet is running on all nodes
- [ ] Loki gateway nginx resolver points to the correct CoreDNS IP (`10.152.183.10` for MicroK8s)
- [ ] Promtail is successfully pushing logs (no `context deadline exceeded` errors in promtail logs)
- [ ] Logs are visible in Grafana → Explore → Loki (query `{namespace="strapi-prod"}`)
- [ ] Loki chunks cache and results cache are healthy

### Alerting
- [ ] Alertmanager is running and accessible
- [ ] Microsoft Teams webhook URL is configured and reachable
- [ ] Test alert fires and appears in Teams channel
- [ ] Firing alerts are reviewed and resolved (check FIRING-ALERTS.md)
- [ ] Critical alert rules are in place for:
  - [ ] Pod `CrashLoopBackOff`
  - [ ] Node memory/CPU pressure
  - [ ] PVC usage above 80%
  - [ ] Certificate expiry within 14 days
  - [ ] Backup job failures
- [ ] No alert rules are silenced indefinitely without justification

---

## 16. 🔑 Clean Exposed Secrets

> ⚠️ All default/placeholder passwords below **must be rotated** and stored in Vault. No plaintext secrets in `terraform.tfvars`, Helm values, or ConfigMaps.

### terraform.tfvars — Placeholder Values to Replace
- [ ] `harbor_admin_password` — replace `changeme-harbor` → store real value in Vault at `harbor/prod`
- [ ] `keycloak_opt_admin_password` — replace `changeme-keycloak` → store in Vault at `keycloak/prod`
- [ ] `keycloak_opt_postgres_password` — replace `changeme-postgres` → store in Vault at `keycloak/prod`
- [ ] `minio_root_password` — replace `changeme-minio` → store in Vault at `minio/prod`
- [ ] `sonarqube_monitoring_passcode` — replace `changeme-sonarqube` → store in Vault at `sonarqube/prod`

### Strapi (Vault: `secret/strapi/prod`)
- [ ] `APP_KEYS` — generated with real random values (not `CHANGE_ME_*`)
- [ ] `API_TOKEN_SALT` — generated with real random value
- [ ] `ADMIN_JWT_SECRET` — generated with real random value
- [ ] `TRANSFER_TOKEN_SALT` — generated with real random value
- [ ] `JWT_SECRET` — generated with real random value
- [ ] `DATABASE_PASSWORD` — replace `dev_password` with a strong production password
- [ ] `DATABASE_USERNAME` — replace `strapi` if using a default/generic username

### Academy Platform Backend (Vault: `secret/be-academy/prod` or equivalent)
- [ ] `DB_PASSWORD` — strong production password, not a dev placeholder
- [ ] `REDIS_PASSWORD` — rotated from default
- [ ] `KEYCLOAK_CLIENT_SECRET` — real client secret from Keycloak admin
- [ ] `AUTH_SECRET` — real random value, not a placeholder
- [ ] `MEILI_MASTER_KEY` — real random value

### Keycloak (Vault: `secret/keycloak/prod`)
- [ ] `admin_password` — rotated from `changeme-keycloak`
- [ ] `postgres_password` — rotated from `changeme-postgres`

### Harbor (Vault: `secret/harbor/prod`)
- [ ] `HARBOR_ADMIN_PASSWORD` — rotated from `changeme-harbor`
- [ ] `POSTGRES_PASSWORD` — strong production password
- [ ] `REDIS_PASSWORD` — strong production password
- [ ] `secretKey` — real random value

### MinIO (Vault: `secret/minio/prod`)
- [ ] `root_password` — rotated from `changeme-minio`
- [ ] `access-key` / `secret-key` for service accounts — real credentials

### Jenkins (Vault: `secret/jenkins/prod`)
- [ ] `admin_password` — not default `admin`
- [ ] `ahmad_password`, `viewer_password` — rotated from defaults
- [ ] `datadog_api_key` — real API key set
- [ ] `jira_webhook_secret` — real secret set

### Grafana (Vault: `secret/grafana/prod`)
- [ ] `admin-password` — rotated from default `admin`
- [ ] `viewer-password`, `mohammad-password` — non-default values

### ArgoCD (Vault: `secret/argocd/prod`)
- [ ] `admin_password` — bcrypt hash of a strong password
- [ ] `server_secret_key` — real random value
- [ ] `webhook_secret` — real random value

### General
- [ ] No `changeme-*` or `dev_*` strings remain anywhere in `terraform.tfvars`
- [ ] No passwords are hardcoded in any Helm values files (`values-prod.yaml`, etc.)
- [ ] No passwords are exposed in ConfigMaps (only Vault-backed Secrets)
- [ ] Git history does not contain any real credentials (check with `git log -S "changeme"`)
- [ ] All Vault secrets have appropriate policies — no service has broader access than it needs
