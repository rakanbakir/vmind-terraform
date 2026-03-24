# Harbor Container Registry - Deployment Status

**Deployment Date**: March 24, 2026  
**Status**: ✅ **OPERATIONAL**

## Quick Status

| Component | Status | Details |
|-----------|--------|---------|
| **Harbor Core** | ✅ Running | API/UI backend (10.43.77.55:80) |
| **Harbor Registry** | ✅ Running | Image storage (2/2 containers ready) |
| **PostgreSQL Database** | ✅ Running | Metadata storage, 1Gi persistent volume |
| **Redis Cache** | ✅ Running | Caching layer, 1Gi persistent volume |
| **Jobservice** | ✅ Running | Background job processor |
| **Trivy Scanner** | ✅ Running | Image vulnerability scanning |
| **Portal UI** | ✅ Running | Web interface |
| **Ingress** | ✅ Active | registry-dev.workspace.icsdev.net (nginx class) |
| **TLS Certificate** | ⏳ Issuing | Being issued by cert-manager's http-01-dev ClusterIssuer |

## Access Information

```
Registry Hostname:  registry-dev.workspace.icsdev.net
Protocol:          HTTPS (TLS auto-managed by cert-manager)
Default Username:  admin
Default Password:  changeme-harbor

API Endpoint:      https://registry-dev.workspace.icsdev.net/api/v2.0/
Registry Endpoint: registry-dev.workspace.icsdev.net:443
```

## Storage Allocation

| Component | Size | Storage Class | Status |
|-----------|------|---|--------|
| Registry Volume | 10Gi | csi-cinder-sc-retain | ✅ Bound |
| Database Volume | 1Gi | csi-cinder-sc-retain | ✅ Bound |
| Trivy Volume | 5Gi | csi-cinder-sc-retain | ✅ Bound |
| Jobservice Volume | 1Gi | csi-cinder-sc-retain | ✅ Bound |
| Redis Volume | 1Gi | csi-cinder-sc-retain | ✅ Bound |
| **Total** | **19Gi** | - | ✅ All Bound |

## Pod Status

```bash
# All pods running in harbor namespace:
✅ harbor-core-674b7c47d9-9djcx         (1/1 Ready)
✅ harbor-registry-6f67b79797-fn7lk     (2/2 Ready)
✅ harbor-database-0                    (1/1 Ready)
✅ harbor-redis-0                       (1/1 Ready)
✅ harbor-jobservice-6b47c786-b5m42     (1/1 Ready)
✅ harbor-trivy-0                       (1/1 Ready)
✅ harbor-portal-7685976bcb-vsqlz       (1/1 Ready)
✅ harbor-exporter-657fccc4f-h59nc      (1/1 Ready)
```

## Known Issues & Status

### 1. TLS Certificate Issuance Warning (Non-Blocking)

**Issue**: Certificate shows warning: "Issuing certificate as Secret was previously issued by 'Issuer.cert-manager.io/'"

**Status**: ⏳ **IN PROGRESS** - Self-healing, expected to complete within 5-10 minutes

**Details**:
- Cause: Migrating certificate issuance from previous issuer configuration
- Impact: None - Harbor functions normally while certificate is being re-issued
- Expected Resolution: Automatic within 5-10 minutes after cert-manager initialization

**To Speed Up Resolution**:
```bash
# Monitor progress
export KUBECONFIG=/home/rakan/Bitbucket/vmind-terraform/vke-dev-cluster.yaml
kubectl get certificate -n harbor
kubectl describe certificate harbor-ingress -n harbor

# If certificate remains unready after 10 minutes, restart cert-manager:
kubectl rollout restart deployment/cert-manager -n cert-manager

# Or trigger certificate recreation:
kubectl delete certificate harbor-ingress -n harbor
kubectl delete secret harbor-ingress -n harbor
# Wait 30 seconds for automatic recreation
```

## Next Steps

### 1. **Change Default Admin Password** ⚠️ CRITICAL

```bash
# Login to Harbor UI at https://registry-dev.workspace.icsdev.net
# Username: admin
# Password: changeme-harbor
# → Click user icon → Change Password
```

### 2. **Test Image Push/Pull**

```bash
# Login to Harbor from Docker
docker login registry-dev.workspace.icsdev.net
# Username: admin
# Password: changeme-harbor

# Push test image
docker tag alpine:latest registry-dev.workspace.icsdev.net/library/alpine:latest
docker push registry-dev.workspace.icsdev.net/library/alpine:latest

# Pull image back
docker pull registry-dev.workspace.icsdev.net/library/alpine:latest
```

### 3. **Setup Jenkins Integration**

See [HARBOR-README.md](HARBOR-README.md#jenkins-integration) for Jenkins CI/CD integration steps.

### 4. **Configure Kubernetes Pull Secrets**

```bash
# Create docker-registry secret for Kubernetes
kubectl create secret docker-registry harbor-pull-secret \
  --docker-server=registry-dev.workspace.icsdev.net \
  --docker-username=admin \
  --docker-password=changeme-harbor \
  --docker-email=admin@harbor.local \
  -n your-namespace
```

## Terraform Management

### Current Configuration

```hcl
# environments/dev/terraform.tfvars
harbor_enable_deployment      = true
harbor_namespace              = "harbor"
harbor_chart_version          = "1.15.0"
harbor_hostname               = "registry-dev.workspace.icsdev.net"
harbor_admin_password         = "changeme-harbor"  # CHANGE THIS!
harbor_storage_size           = "10Gi"
harbor_enable_ingress         = true
```

### To Disable Harbor

```bash
cd environments/dev
terraform apply -var="harbor_enable_deployment=false" -var-file=terraform.tfvars
```

### To Update Harbor Configuration

Edit `helm_values/harbor.yaml`, then:
```bash
cd environments/dev
terraform apply --auto-approve -var-file=terraform.tfvars
```

## Documentation

- **Full Documentation**: [HARBOR-README.md](HARBOR-README.md)
- **Troubleshooting Guide**: [HARBOR-README.md#troubleshooting](HARBOR-README.md#troubleshooting)
- **Security Best Practices**: [HARBOR-README.md#security-best-practices](HARBOR-README.md#security-best-practices)
- **Kubernetes Integration**: [HARBOR-README.md#kubernetes-integration](HARBOR-README.md#kubernetes-integration)
- **Jenkins Integration**: [HARBOR-README.md#jenkins-integration](HARBOR-README.md#jenkins-integration)

## Monitoring

### View Logs

```bash
export KUBECONFIG=/home/rakan/Bitbucket/vmind-terraform/vke-dev-cluster.yaml

# Harbor Core logs
kubectl logs -f deployment/harbor-core -n harbor

# Registry logs
kubectl logs -f deployment/harbor-registry -n harbor

# All Harbor logs
kubectl logs -f -l app=harbor -n harbor --all-containers=true
```

### Check Storage Usage

```bash
# Storage utilization
kubectl exec -it -n harbor deployment/harbor-registry -- du -sh /storage
```

### Prometheus Metrics

Harbor exports metrics on:
- Core: `:8001/metrics`
- Registry: `:5001/metrics`
- Exporter: `:8001/metrics`

Metrics are automatically scraped (if kube-prometheus-stack is enabled).

## Support & Troubleshooting

- Certificate issues: See [HARBOR-README.md#issue-cert-manager-issuer-warning-for-tls-certificate](HARBOR-README.md#issue-cert-manager-issuer-warning-for-tls-certificate)
- Login issues: See [HARBOR-README.md#issue-cannot-login-to-harbor](HARBOR-README.md#issue-cannot-login-to-harbor)
- Image push/pull issues: See [HARBOR-README.md#issue-images-cannot-be-pushed](HARBOR-README.md#issue-images-cannot-be-pushed)
- Storage issues: See [HARBOR-README.md#issue-storage-quota-exceeded](HARBOR-README.md#issue-storage-quota-exceeded)

## Summary

✅ Harbor Container Registry is **successfully deployed** on the VKE dev cluster with:
- ✅ All 8 core components running
- ✅ 19Gi persistent storage allocated and bound
- ✅ HTTPS ingress configured via nginx
- ✅ TLS certificate being issued by cert-manager (auto-healing in progress)
- ✅ Trivy vulnerability scanning enabled
- ✅ Prometheus metrics export enable  d
- ✅ Comprehensive documentation provided

🚀 **Status**: Ready for testing and integration with Jenkins CI/CD pipeline.
