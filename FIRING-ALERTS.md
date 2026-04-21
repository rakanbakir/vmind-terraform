# Firing Alerts — vmind dev cluster

> Last checked: April 20, 2026  
> Cluster kubeconfig: `~/.kube/vke-cluster-dev-kubeconfig.yaml`  
> Total firing: **16 alerts** (5 critical, 8 warning, 3 info)

---

## 🔴 Critical (5)

| # | Alert | Namespace | Summary | Action |
|---|-------|-----------|---------|--------|
| 1 | `CertManagerCertNotReady` | `cert-manager` | `harbor` — `wildcard-workspace-icsdev-net-tls` is `False` with `IncorrectIssuer` — secret was issued by `letsencrypt-dns01` but cert spec now uses `http-01-dev` | Delete the old TLS secret to force cert-manager to reissue via correct issuer: `kubectl delete secret wildcard-workspace-icsdev-net-tls -n harbor` |
| 2 | `CertManagerCertNotReady` | `cert-manager` | `mahmoud-rumaneh-4pksd5-dev-ingress-tls-tessstmahmoud-mahmoudrumaneh-gleeze-com` — cert shows **-20563 days** to expiry (stale broken test cert) | ✅ **Resolved** — certificate and ingress deleted from cluster |
| 3 | `CertManagerCertNotReady` | `cert-manager` | `be-academy-demo-tls` — cert is actually `Ready=True`, alert is **stale** | ✅ **Resolved** — cert confirmed `Ready=True` in `academy-platform-demo`, alert will auto-resolve |
| 4 | `RedisMissingMaster` | `redis` | Redis master is running (`role:master`, 1 replica connected) but **no ServiceMonitor** existed — Prometheus had zero `redis_instance_info` metrics so alert always fired | ✅ **Fixed in Terraform** — enabled `metrics.enabled: true` + `metrics.serviceMonitor.enabled: true` with `release: kube-prometheus-stack` label in `helm_values/redis.yaml`, apply with `terraform apply -target=module.redis` |
| 5 | `KubeProxyDown` | `-` | kube-proxy disappeared from Prometheus targets — VKE managed cluster, no kube-proxy pods deployed | ✅ **Fixed in Terraform** — added `kubeProxy.enabled: false` and `defaultRules.disabled.KubeProxyDown: true` to `helm_values/kube-prometheus-stack.yaml`, apply with `terraform apply -target=module.monitoring` |

---

## 🟡 Warning (8)

| # | Alert | Namespace | Summary | Action |
|---|-------|-----------|---------|--------|
| 6 | `PrometheusOperatorSyncFailed` | `monitoring` | Alertmanager config invalid — `timeout` field not valid in `http_config` for current Alertmanager version | ✅ **Fixed in Terraform** — removed `http_config.timeout` from `helm_values/kube-prometheus-stack.yaml`, apply with `terraform apply -target=module.monitoring` |
| 7 | `CertManagerCertExpirySoon` | `cert-manager` | `harbor` — `wildcard-workspace-icsdev-net-tls` is `False` with `IncorrectIssuer` — secret was previously issued by `letsencrypt-dns01` but cert spec now uses `http-01-dev` | Delete the TLS secret to force reissue: `kubectl delete secret wildcard-workspace-icsdev-net-tls -n harbor` |
| 8 | `CertManagerCertExpirySoon` | `cert-manager` | `mahmoud-rumaneh-4pksd5-dev-ingress-tls-tessstmahmoud-mahmoudrumaneh-gleeze-com` — **-20563d** past expiry | ✅ **Resolved** — certificate and ingress no longer exist in cluster |
| 9 | `CertManagerCertExpirySoon` | `cert-manager` | `be-academy-demo-tls` — **-10242d** past expiry | ✅ **Resolved** — cert is `Ready=True`, stale alert will auto-resolve |
| 10 | `KubeCPUOvercommit` | `-` | Cluster has overcommitted CPU resource requests | Review resource requests across namespaces; reduce requests or add nodes |
| 11 | `KubeJobFailed` | `academy-platform-dev` | `postgres-backup-29610720` — backup CronJob failed 13h ago | Check job logs: `kubectl logs -n academy-platform-dev job/postgres-backup-29610720`; fix backup config and delete failed job |
| 12 | `KubeJobFailed` | `academy-platform-demo` | `postgres-backup-29610720` — backup CronJob failed 13h ago | Check job logs: `kubectl logs -n academy-platform-demo job/postgres-backup-29610720`; fix backup config and delete failed job |
| 13 | `KubeJobFailed` | `jenkins-agents` | `magic-ai-dev-cronjob-29602851` — CronJob failed **6 days ago** | Check job logs: `kubectl logs -n jenkins-agents job/magic-ai-dev-cronjob-29602851`; delete stale failed job |

---

## 🔵 Info (3)

| # | Alert | Namespace | Pod | Action |
|---|-------|-----------|-----|--------|
| 14 | `CPUThrottlingHigh` | `monitoring` | `prometheus-blackbox-exporter-66b944f8db-29zkb` | Increase CPU limits for blackbox-exporter in Helm values |
| 15 | `CPUThrottlingHigh` | `cert-manager` | `cert-manager-cainjector-7dbc5f985c-dlnhv` | Increase CPU limits for cert-manager-cainjector |
| 16 | `CPUThrottlingHigh` | `monitoring` | `prometheus-kube-prometheus-stack-prometheus-0` | Increase CPU limits for Prometheus in `kube-prometheus-stack.yaml` |

---

## Remediation Commands

### Fix #1/#7 — harbor wildcard cert IncorrectIssuer
```bash
export KUBECONFIG=~/.kube/vke-cluster-dev-kubeconfig.yaml
# Delete the TLS secret — cert-manager will reissue it via http-01-dev
kubectl delete secret wildcard-workspace-icsdev-net-tls -n harbor
# Watch reissuance
kubectl get certificate wildcard-workspace-icsdev-net-tls -n harbor -w
```

### Fix #2/#8 — Delete stale test cert
```bash
# ✅ Already resolved — certificate and ingress no longer exist in cluster
```

### Fix #4 — Investigate Redis missing master
```bash
export KUBECONFIG=~/.kube/vke-cluster-dev-kubeconfig.yaml
kubectl exec -n redis redis-master-0 -c redis -- redis-cli info replication | grep role
kubectl get pods -n redis
```

### Fix #5 — Silence KubeProxyDown (false positive for VKE)
Add to `helm_values/kube-prometheus-stack.yaml`:
```yaml
kubeProxy:
  enabled: false
```

### Fix #6 — PrometheusOperatorSyncFailed (Terraform)
```bash
cd environments/dev
terraform apply -target=module.monitoring
```

### Fix #11, #12, #13 — Delete failed jobs
```bash
export KUBECONFIG=~/.kube/vke-cluster-dev-kubeconfig.yaml
kubectl delete job postgres-backup-29610720 -n academy-platform-dev
kubectl delete job postgres-backup-29610720 -n academy-platform-demo
kubectl delete job magic-ai-dev-cronjob-29602851 -n jenkins-agents
```

### Fix #14, #15, #16 — CPU throttling
Check current limits then increase in respective Helm values:
```bash
export KUBECONFIG=~/.kube/vke-cluster-dev-kubeconfig.yaml
kubectl get pod prometheus-blackbox-exporter-66b944f8db-29zkb -n monitoring -o jsonpath='{.spec.containers[*].resources}'
kubectl get pod cert-manager-cainjector-7dbc5f985c-dlnhv -n cert-manager -o jsonpath='{.spec.containers[*].resources}'
```
