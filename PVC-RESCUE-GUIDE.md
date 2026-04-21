# PVC Rescue Guide — Lost PVCs on OpenStack Cinder CSI

## Problem

Multiple `PersistentVolumeClaims` across the cluster entered a `Lost` status. This happens when:

1. The `PersistentVolume` (PV) object is deleted from Kubernetes (accidentally or via Helm/Terraform destroy)
2. The underlying **OpenStack Cinder volume still exists** on the cloud (because `StorageClass` uses `reclaimPolicy: Retain`)
3. The PVC still holds a reference to the deleted PV name — making it permanently stuck in `Lost`

Any pod using a `Lost` PVC will fail to start after its next restart.

---

## Affected PVCs (Initial State)

| Namespace | PVC Name | Old PV Name | Cinder Volume ID | Status |
|---|---|---|---|---|
| `monitoring` | `alertmanager-kube-prometheus-stack-alertmanager-db-...` | `pvc-19a8819a-...` | `5e24604f-de1b-4fe4-9957-0e4b5641978e` | ✅ Rescued |
| `monitoring` | `prometheus-kube-prometheus-stack-prometheus-db-...` | `pvc-323dc4e8-...` | `af167749-7c2a-403b-ac3c-b463a93f4ff2` | ✅ Rescued |
| `vault` | `data-vault-0` | `pvc-31b4ebbf-...` | `bf174a31-4039-408f-98fb-a2d9b155a133` | ✅ Rescued |
| `vault` | `audit-vault-0` | `pvc-4e439bc6-...` | `e96e0bd2-36b9-46c1-8f99-60fd0cbd9563` | ✅ Rescued |
| `academy-platform-dev` | `be-academy-dev-postgres-pvc` | `pvc-07f37912-...` | `edc08467-68f9-4793-83a5-369ad38bb58e` | ✅ Rescued |
| `academy-platform-demo` | `be-academy-demo-postgres-pvc` | `pvc-7cd82bee-...` | `b2b11c21-5219-4e39-8f25-9980fc1ac516` | ✅ Rescued |
| `academy-platform-demo` | `be-academy-demo-redis-master-pvc` | `pvc-034fd020-...` | `15acb517-7a06-422e-87d6-946ad8f2b2e6` | ✅ Rescued |

---

## Prerequisites

- `kubectl` access to the cluster
- The **OpenStack Cinder volume ID** for each Lost PVC (found in OpenStack dashboard → Volumes, search by the old PV name e.g. `pvc-19a8819a-f990-4f66-9f4e-d461c367e99f`)

```bash
export KUBECONFIG=~/.kube/vke-cluster-dev-kubeconfig.yaml
```

---

## Step-by-Step Rescue Procedure

### Step 1 — Identify Lost PVCs

```bash
kubectl get pvc -A | grep Lost
```

### Step 2 — Find the Cinder Volume ID

Go to **OpenStack Dashboard → Volumes** and search for the old PV name (e.g. `pvc-19a8819a-f990-4f66-9f4e-d461c367e99f`).

Copy the **Id** field of that volume. The volume should be in `available` or `in-use` state — `Retain` policy keeps it alive even after the PV is deleted.

### Step 3 — Create a new PV pointing to the existing Cinder volume

```yaml
# Example: alertmanager
apiVersion: v1
kind: PersistentVolume
metadata:
  name: alertmanager-rescued          # New PV name (descriptive)
  annotations:
    pv.kubernetes.io/provisioned-by: cinder.csi.openstack.org
spec:
  capacity:
    storage: 10Gi                     # Must match original PVC request
  accessModes:
    - ReadWriteOnce
  persistentVolumeReclaimPolicy: Retain
  storageClassName: csi-cinder-sc-retain
  volumeMode: Filesystem
  claimRef:
    namespace: monitoring             # PVC namespace
    name: alertmanager-kube-prometheus-stack-alertmanager-db-alertmanager-kube-prometheus-stack-alertmanager-0
  csi:
    driver: cinder.csi.openstack.org
    volumeHandle: 5e24604f-de1b-4fe4-9957-0e4b5641978e   # Cinder volume ID
    fsType: ext4
```

```bash
kubectl apply -f pv-rescue.yaml
```

### Step 4 — Scale down the owning workload

```bash
kubectl scale statefulset <name> -n <namespace> --replicas=0
```

If the pod is stuck in `Pending`, force delete it:

```bash
kubectl delete pod <pod-name> -n <namespace> --force --grace-period=0
```

### Step 5 — Proactively clear stale VolumeAttachments

Before deleting the PVC, find and remove any stale `VolumeAttachment` objects that are stuck with a `deletionTimestamp` (these block the CSI driver from re-attaching the volume):

```bash
# Find all stuck VolumeAttachments
kubectl get volumeattachment -o json | python3 -c "
import sys,json
for i in json.load(sys.stdin)['items']:
    pv = i['spec']['source'].get('persistentVolumeName','')
    dt = i['metadata'].get('deletionTimestamp','')
    if dt:
        print(i['metadata']['name'], pv, dt)
"

# Remove the finalizer to unblock deletion
kubectl patch volumeattachment <va-name> \
  -p '{"metadata":{"finalizers":null}}' --type=merge
```

### Step 6 — Delete the Lost PVC and recreate it

`spec.volumeName` is immutable, so the PVC must be deleted and recreated with the new PV name.

```bash
# Remove PVC finalizer first (required when pod was using it)
kubectl patch pvc <pvc-name> -n <namespace> -p '{"metadata":{"finalizers":null}}'

# Delete the Lost PVC
kubectl delete pvc <pvc-name> -n <namespace>
```

Recreate pointing to the new PV:

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: alertmanager-kube-prometheus-stack-alertmanager-db-alertmanager-kube-prometheus-stack-alertmanager-0
  namespace: monitoring
spec:
  accessModes:
    - ReadWriteOnce
  volumeMode: Filesystem
  storageClassName: csi-cinder-sc-retain
  volumeName: alertmanager-rescued    # Must match the new PV name from Step 3
  resources:
    requests:
      storage: 10Gi
```

```bash
kubectl apply -f pvc-rescue.yaml

# Verify it binds
kubectl get pvc <pvc-name> -n <namespace>
# STATUS should be: Bound
```

### Step 7 — Scale the workload back up

```bash
kubectl scale statefulset <name> -n <namespace> --replicas=1
```

---

## Special Case: Volume Still Physically Attached to Old Node

Sometimes the Cinder volume is still physically attached to an old node on OpenStack (status `in-use`), causing:

```
AttachVolume.Attach failed: volume is already attached to instances: <openstack-instance-id>
```

### Option A — Detach via OpenStack Dashboard (preferred)

Go to **OpenStack → Volumes → Manage Attachments → Detach** from the old instance.

> ⚠️ This is safe — the volume is orphaned (no Kubernetes pod is using it on that node). The `Retain` policy left it attached but unmounted.

### Option B — Pin the PV to the node where the volume is already attached

If the OpenStack volume state is `in-use` and the **Detach** button is not available (volume shows no detach option in UI), identify which Kubernetes node corresponds to the OpenStack instance:

```bash
# Find node → OpenStack instance mapping
kubectl get nodes -o json | python3 -c "
import sys,json
[print(n['metadata']['name'], n['spec'].get('providerID',''))
 for n in json.load(sys.stdin)['items']]
"
```

Then pin the PV's `nodeAffinity` to force the pod to schedule on that node:

```bash
kubectl patch pv <pv-name> -p '{
  "spec": {
    "nodeAffinity": {
      "required": {
        "nodeSelectorTerms": [{
          "matchExpressions": [{
            "key": "kubernetes.io/hostname",
            "operator": "In",
            "values": ["<node-name-where-volume-is-attached>"]
          }]
        }]
      }
    }
  }
}'
```

Then force delete the stuck pod so it reschedules to the pinned node:

```bash
kubectl delete pod <pod-name> -n <namespace> --force --grace-period=0
```

> ⚠️ **Note**: This node affinity is permanent on the PV. If the node is later recycled/replaced, you must either detach the Cinder volume on OpenStack and remove the affinity, or migrate the data first.

---

## Verification

After completing all steps:

```bash
# Check PVC is Bound
kubectl get pvc -n <namespace>

# Check pod is Running
kubectl get pod -n <namespace>

# Check VolumeAttachment is attached=true
kubectl get volumeattachment | grep <pv-name>
```

---

## Root Cause Summary

The PV objects were deleted from Kubernetes (likely via a Helm uninstall or Terraform destroy of the storage resources) while the `StorageClass` was set to `reclaimPolicy: Retain`. This orphaned the Cinder volumes on OpenStack — they survived but lost their Kubernetes binding. The fix is to manually recreate PV objects that point back to the surviving Cinder volumes, then rebind the PVCs to them.

**No data was lost** in any of the rescued volumes.
