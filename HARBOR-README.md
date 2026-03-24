# Harbor Container Registry

## Overview

Harbor is an open-source container image registry built on Docker distribution. This deployment provides a private container registry for the VKE development environment at `registry-dev.workspace.icsdev.net`.

**Current Deployment:**
- **Namespace**: `harbor`
- **Chart Version**: 1.15.0
- **URL**: https://registry-dev.workspace.icsdev.net
- **Default Credentials**: `admin` / `changeme-harbor` (change immediately after first login)
- **Storage Backend**: OpenStack Cinder CSI
- **TLS**: Auto-managed by cert-manager with Let's Encrypt staging issuer

---

## Architecture

### Components

| Component | Purpose | Storage | Resources | Replicas |
|-----------|---------|---------|-----------|----------|
| **Core** | Main Harbor API/UI | None (ephemeral) | 250m CPU, 256Mi RAM | 1 |
| **Registry** | Docker image storage | 10Gi PVC | 250m CPU, 256Mi RAM | 1 |
| **Database** | PostgreSQL metadata | 5Gi PVC | Internal | 1 |
| **Redis** | Caching layer | 2Gi PVC | Internal | 1 |
| **Jobservice** | Background jobs/GC | None (ephemeral) | 250m CPU, 256Mi RAM | 1 |
| **Trivy** | Image vulnerability scanner | None (ephemeral) | 200m CPU, 512Mi RAM | 1 |
| **Portal** | Web UI frontend | None (ephemeral) | 100m CPU, 128Mi RAM | 1 |

### Storage Configuration

Harbor uses OpenStack Cinder volumes with:
- **Storage Class**: `csi-cinder-sc-retain`
- **Reclaim Policy**: Retain (data preserved if PVC deleted)
- **Access Mode**: ReadWriteOnce
- **Total Storage**: 17Gi (10Gi registry + 5Gi database + 2Gi redis)

**Storage Volumes:**
```bash
# View Harbor persistent volumes
kubectl get pvc -n harbor
kubectl get pv | grep harbor
```

---

## Access & Initial Setup

### Access Harbor UI

```bash
# Open in browser
https://registry-dev.workspace.icsdev.net

# Login credentials
Username: admin
Password: changeme-harbor
```

### Change Default Password

1. Login to Harbor UI
2. Click user icon → Change Password
3. Set strong password for admin account
4. Update terraform.tfvars with new password:
   ```hcl
   harbor_admin_password = "your-new-strong-password"
   ```

### Configure DNS (if not already resolved)

Add to `/etc/hosts` on client machines:
```
43.229.92.242 registry-dev.workspace.icsdev.net
```

Or update your DNS provider to point `registry-dev.workspace.icsdev.net` to the nginx ingress LoadBalancer IP (`43.229.92.242`).

---

## Docker/Podman Configuration

### Login to Harbor from Docker/Podman

```bash
# Docker
docker login https://registry-dev.workspace.icsdev.net
# Username: admin
# Password: changeme-harbor

# Podman
podman login registry-dev.workspace.icsdev.net
# Username: admin
# Password: changeme-harbor
```

### Push Image to Harbor

```bash
# 1. Build or pull an image
docker pull alpine:latest

# 2. Tag for Harbor
docker tag alpine:latest registry-dev.workspace.icsdev.net/library/alpine:latest

# 3. Push to Harbor
docker push registry-dev.workspace.icsdev.net/library/alpine:latest

# 4. Verify in Harbor UI
# Navigate to: Harbor UI → Projects → library → Repositories
```

### Pull Image from Harbor

```bash
# Pull image from Harbor
docker pull registry-dev.workspace.icsdev.net/library/alpine:latest

# Use in Kubernetes pod
kubectl run test-pod --image=registry-dev.workspace.icsdev.net/library/alpine:latest
```

---

## Kubernetes Integration

### Create Image Pull Secret

For Kubernetes pods to pull images from Harbor:

```bash
# Create docker-registry secret in namespace
kubectl create secret docker-registry harbor-pull-secret \
  --docker-server=registry-dev.workspace.icsdev.net \
  --docker-username=admin \
  --docker-password=changeme-harbor \
  --docker-email=admin@harbor.local \
  -n your-namespace

# Link secret to service account
kubectl patch serviceaccount default -p '{"imagePullSecrets": [{"name": "harbor-pull-secret"}]}' -n your-namespace
```

### Use in Pod Spec

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: example-pod
  namespace: default
spec:
  imagePullSecrets:
  - name: harbor-pull-secret
  containers:
  - name: example-container
    image: registry-dev.workspace.icsdev.net/library/alpine:latest
    imagePullPolicy: IfNotPresent
```

---

## Project Management

### Create New Project

1. Login to Harbor UI
2. Click **Projects** → **New Project**
3. Enter project name (e.g., `myapp`)
4. Choose access level:
   - **Public**: Anyone can pull images
   - **Private**: Only members can pull images
5. Click **OK**

### Add Project Members

1. Select project from Projects list
2. Click **Members** tab
3. Click **Add Member**
4. Select user and role:
   - **Developer**: Can push/pull
   - **Guest**: Can only pull
   - **Maintainer**: Full project access

### Project Quotas

Set storage limits per project:
1. Project settings → Configure
2. Set quota in GiB (default: unlimited)
3. Saves automatically

---

## Image Scanning with Trivy

### Enable Trivy Scanning

Trivy is already enabled and configured. It automatically scans images for vulnerabilities.

### View Scan Results

1. Login to Harbor UI
2. Navigate to project → image repository
3. Click on image tag
4. Scroll to **Scan Results** section
5. View vulnerability details (Critical, High, Medium, Low)

### Automated Scanning on Push

All images are automatically scanned when pushed to Harbor. Scanning results appear in the artifact details.

### Configure Scanning Schedule

1. Harbor UI → Administration → Configuration → Vulnerability
2. Set scanning schedule (default: daily)
3. Save

---

## Jenkins Integration

### Push Build Artifacts to Harbor

Update Jenkins pipeline to push images to Harbor after build:

```groovy
pipeline {
    agent any
    
    environment {
        REGISTRY = "registry-dev.workspace.icsdev.net"
        PROJECT = "library"
    }
    
    stages {
        stage('Build Image') {
            steps {
                script {
                    sh """
                        docker build -t ${REGISTRY}/${PROJECT}/myapp:${BUILD_NUMBER} .
                    """
                }
            }
        }
        
        stage('Push to Harbor') {
            steps {
                script {
                    withCredentials([usernamePassword(
                        credentialsId: 'harbor-credentials',
                        usernameVariable: 'HARBOR_USER',
                        passwordVariable: 'HARBOR_PASS'
                    )]) {
                        sh """
                            docker login -u ${HARBOR_USER} -p ${HARBOR_PASS} ${REGISTRY}
                            docker push ${REGISTRY}/${PROJECT}/myapp:${BUILD_NUMBER}
                        """
                    }
                }
            }
        }
    }
}
```

### Configure Harbor Credentials in Jenkins

1. Jenkins UI → Manage Jenkins → Credentials
2. Click **System** → **Global credentials (unrestricted)**
3. Click **Add Credentials**
4. Select **Username with password**
5. Enter:
   - **Username**: `admin`
   - **Password**: Harbor admin password
   - **ID**: `harbor-credentials`
   - **Description**: `Harbor Registry Credentials`
6. Click **Create**

---

## Backup & Restoration

### Backup Harbor Data

Harbor data is stored in PersistentVolumes. To backup:

```bash
# 1. Create backup of database
kubectl exec -it -n harbor deployment/harbor-database -- \
  pg_dump -U postgres harbordb > harbor-db-backup.sql

# 2. Backup registry images (copy from volume)
kubectl exec -it -n harbor deployment/harbor-registry -- \
  tar czf /tmp/harbor-registry-backup.tar.gz /storage

# 3. Copy backup from pod
kubectl cp harbor/harbor-registry:/tmp/harbor-registry-backup.tar.gz ./
```

### Restore from Backup

```bash
# 1. Restore database
kubectl exec -i -n harbor deployment/harbor-database -- \
  psql -U postgres harbordb < harbor-db-backup.sql

# 2. Restore registry images
kubectl cp ./harbor-registry-backup.tar.gz harbor/harbor-registry:/tmp/
kubectl exec -it -n harbor deployment/harbor-registry -- \
  tar xzf /tmp/harbor-registry-backup.tar.gz -C /
```

---

## Monitoring & Observability

### Prometheus Integration

Harbor exports metrics on ports 8001 (Core), 5001 (Registry), 8001 (Exporter).

**ServiceMonitor** (if enabled):
```bash
# Check if ServiceMonitor is created
kubectl get servicemonitor -n harbor
```

### Grafana Dashboards

Harbor metrics are available in Prometheus. Create Grafana dashboard using:
- **Data Source**: Prometheus
- **Queries**:
  - `harbor_core_requests_total` - Total requests
  - `harbor_registry_storage_bytes` - Storage usage
  - `harbor_trivy_image_scanned_total` - Scanned images

### View Logs

```bash
# Core service logs
kubectl logs -f deployment/harbor-core -n harbor

# Registry logs
kubectl logs -f deployment/harbor-registry -n harbor

# Database logs
kubectl logs -f deployment/harbor-database -n harbor

# All Harbor component logs
kubectl logs -f -l app=harbor -n harbor
```

---

## Maintenance

### Database Maintenance

```bash
# Vacuum PostgreSQL (reclaim space)
kubectl exec -it -n harbor deployment/harbor-database -- \
  psql -U postgres -c "VACUUM FULL;"

# Database size
kubectl exec -it -n harbor deployment/harbor-database -- \
  psql -U postgres -c "SELECT pg_size_pretty(pg_database.datsize) FROM pg_database WHERE datname = 'harbordb';"
```

### Garbage Collection

Harbor automatically runs garbage collection to clean up unused image layers.

**Trigger manual GC:**
1. Harbor UI → Administration → Configuration → Garbage Collection
2. Click **Run Now** button
3. Monitor progress in System Jobs

### Registry Storage Cleanup

```bash
# Check registry storage usage
kubectl exec -it -n harbor deployment/harbor-registry -- \
  du -sh /storage

# Delete unused image layers (requires registry restart)
kubectl exec -it -n harbor deployment/harbor-registry -- \
  registry garbage-collect redis://harbor-redis:6379
```

---

## Troubleshooting

### Issue: Cannot Login to Harbor

**Symptoms**: 401 Unauthorized error

**Solutions**:
```bash
# Check Harbor Core pod status
kubectl get pods -n harbor -l app=harbor-core

# Check logs
kubectl logs -f deployment/harbor-core -n harbor

# Verify database connectivity
kubectl exec -it -n harbor deployment/harbor-database -- \
  psql -U postgres -c "SELECT version();"

# Restart Harbor Core if needed
kubectl rollout restart deployment/harbor-core -n harbor
```

### Issue: Images Cannot Be Pushed

**Symptoms**: Push fails with authentication error

**Solutions**:
```bash
# Verify Docker credentials
docker login registry-dev.workspace.icsdev.net -u admin

# Check Harbor Core logs
kubectl logs -f deployment/harbor-core -n harbor

# Check Registry logs
kubectl logs -f deployment/harbor-registry -n harbor

# Verify storage space
kubectl exec -it -n harbor deployment/harbor-registry -- \
  df -h /storage
```

### Issue: Storage Quota Exceeded

**Symptoms**: Error: "Project quota exceeded"

**Solutions**:
```bash
# Check current storage usage
kubectl exec -it -n harbor deployment/harbor-registry -- \
  du -sh /storage

# Increase registry storage size (requires PVC edit)
kubectl patch pvc harbor-registry -n harbor \
  -p '{"spec":{"resources":{"requests":{"storage":"20Gi"}}}}'

# Run garbage collection
# (See Maintenance section above)
```

### Issue: Trivy Scanner Not Working

**Symptoms**: "Scan not available" or scan fails

**Solutions**:
```bash
# Check Trivy pod status
kubectl get pods -n harbor -l app=harbor-trivy

# Check Trivy logs
kubectl logs -f deployment/harbor-trivy -n harbor

# Restart Trivy
kubectl rollout restart deployment/harbor-trivy -n harbor

# Verify Trivy database is updated
kubectl exec -it -n harbor deployment/harbor-trivy -- \
  trivy image --severity CRITICAL alpine:latest
```

### Issue: Ingress Not Accessible

**Symptoms**: cannot reach registry-dev.workspace.icsdev.net

**Solutions**:
```bash
# Check ingress
kubectl get ingress -n harbor
kubectl describe ingress -n harbor

# Check cert-manager certificate
kubectl get certificate -n harbor
kubectl describe certificate -n harbor

# Check cert-manager issue (if cert is not ready)
kubectl describe clusterissuer http-01-dev

# Verify DNS resolution
nslookup registry-dev.workspace.icsdev.net
dig registry-dev.workspace.icsdev.net

# Test ingress endpoint
curl -vk https://registry-dev.workspace.icsdev.net/api/v2.0/systeminfo
```

### Issue: cert-manager Issuer Warning for TLS Certificate

**Symptoms**: Certificate shows "Issuing certificate as Secret was previously issued by 'Issuer.cert-manager.io/'"

**What This Means**: 
Non-blocking warning during certificate migration. Harbor's Helm chart creates a certificate managed by cert-manager, which may show this informational message when transitioning between issuers or after cert-manager restarts.

**Solutions**:
```bash
# This is typically self-healing. The certificate will eventually be issued.
# Monitor progress with:
kubectl get certificate -n habitat
kubectl describe certificate harbor-ingress -n harbor

# If certificate remains unready after 5+ minutes:
# 1. Restart cert-manager to clear state
kubectl rollout restart deployment/cert-manager -n cert-manager

# 2. Force certificate renewal by deleting and re-creating:
kubectl delete certificate harbor-ingress -n harbor
kubectl delete secret harbor-ingress -n harbor
# Wait 30 seconds for automatic recreation

# 3. Verify new certificate is ready:
kubectl get certificate -n harbor
kubectl get secret harbor-ingress -n harbor

# 4. Test HTTPS access once certificate is ready:
curl -vk https://registry-dev.workspace.icsdev.net/api/v2.0/systeminfo
```

**Expected Outcome**: Certificate becomes READY=True within 5 minutes, and Harbor is accessible over HTTPS at `registry-dev.workspace.icsdev.net`.

---

## Security Best Practices

### Change Default Credentials

✅ **CRITICAL**: Change admin password immediately after deployment:
```bash
# Update in Harbor UI or via CLI:
curl -X PUT https://registry-dev.workspace.icsdev.net/api/v2.0/users/1 \
  -H "Content-Type: application/json" \
  -u admin:changeme-harbor \
  -d '{"password":"NewStrongPassword123!"}'
```

### Enable HTTPS Verification

Update docker/podman config to verify certificates:
```json
{
  "insecure-registries": []  // Remove Harbor if present
}
```

### Implement Access Control

1. Create projects per team/application
2. Use private projects for sensitive images
3. Manage project members with appropriate roles
4. Enable audit logging

### Regular Image Scanning

- Review Trivy scanning results regularly
- Remove images with critical vulnerabilities
- Update base images in CI/CD pipelines

### Backup Strategy

- Regular database backups
- Test backup restoration regularly
- Store backups in secure location

---

## Scaling & Production Readiness

### For Production Deployments

Current Harbor configuration is suitable for development. For production:

```hcl
# Update helm_values/harbor.yaml:
core:
  replicas: 3              # HA setup
  resources:
    requests:
      cpu: 500m            # Increase resources
      memory: 512Mi
    limits:
      cpu: 2000m
      memory: 2Gi

registry:
  replicas: 3              # Multiple replicas for load balancing
  persistence:
    size: 100Gi            # Larger storage

database:
  persistence:
    size: 50Gi             # Larger database storage
```

### Enable Replication

Harbor supports image replication to other registries:

1. Harbor UI → Administration → Configuration → Replication
2. Add replication endpoint (e.g., Docker Hub, ECR)
3. Create replication rules
4. Monitor replication status

---

## Terraform Management

### Disable Harbor Deployment

```bash
# In terraform.tfvars:
harbor_enable_deployment = false

# Or via CLI:
terraform apply -var="harbor_enable_deployment=false"
```

### Update Harbor Configuration

Changes in `helm_values/harbor.yaml`:
```bash
cd environments/dev
terraform apply --auto-approve -var-file=terraform.tfvars
```

### Upgrade Harbor Version

Update in `terraform.tfvars`:
```hcl
harbor_chart_version = "1.16.0"  # Update version
```

Then apply:
```bash
terraform apply --auto-approve -var-file=terraform.tfvars
```

---

## Additional Resources

- **Harbor Official Docs**: https://goharbor.io/docs/
- **Harbor API Reference**: https://github.com/goharbor/harbor/tree/main/api
- **Trivy Scanner Docs**: https://aquasecurity.github.io/trivy/
- **Kubernetes Docker Registry**: https://kubernetes.io/docs/concepts/containers/images/

---

## Support & Troubleshooting Contacts

For issues specific to this VKE deployment, refer to:
- [TROUBLESHOOTING](/TROUBLESHOOTING/README.md)
- [Main README](README.md)
- [Infrastructure Diagram](infrastructure-diagram.md)
