# Vault Installation Guide for vmind-terraform

This guide walks through installing HashiCorp Vault on Kubernetes for the vmind-terraform environment.

## Current Status

Vault is already installed and initialized with:
- **Seal Type**: Shamir (manual unsealing)
- **Storage**: File-based storage
- **HA Mode**: Disabled
- **Status**: Sealed (requires manual unsealing after restarts)

## Quick Start

### 1. Set Kubeconfig (if needed)

If you encounter AWS authentication errors, set the correct kubeconfig:

```bash
export KUBECONFIG=/home/rakan/Bitbucket/vmind-terraform/vke-dev-cluster.yaml
```

### 2. Check Vault Status

```bash
kubectl get pods -n vault
kubectl exec -n vault vault-0 -c vault -- vault status
```

### 3. Unseal Vault (Required After Restarts)

If Vault shows `Sealed: true`, you need to unseal it:

```bash
# Unseal with your stored unseal keys (need 3 out of 5)
kubectl exec -n vault vault-0 -c vault -- vault operator unseal <unseal-key-1>
kubectl exec -n vault vault-0 -c vault -- vault operator unseal <unseal-key-2>
kubectl exec -n vault vault-0 -c vault -- vault operator unseal <unseal-key-3>
```

### 4. Login to Vault

```bash
kubectl exec -n vault vault-0 -c vault -- vault login <root-token>
```

## Installation Details

Vault was installed using the following configuration:

### Terraform Variables

In your `terraform.tfvars`:
```hcl
deploy_vault = true
vault_ha_enabled = false  # No HA for this environment
vault_replicas = 1
vault_auto_unseal_enabled = false  # No KMS auto-unseal
```

### Helm Values

Vault uses basic configuration without HA or auto-unseal:
- Single replica deployment
- File-based storage
- Manual unsealing with Shamir keys

## Key Management

### ⚠️ IMPORTANT: Backup Your Keys

Store these securely (outside the cluster):
- **Root Token**: Used for administrative access
- **Unseal Keys**: Required to unseal Vault after restarts (3 of 5 needed)

### Recovery Process

If you lose the unseal keys:
1. Vault data becomes inaccessible
2. You would need to reinitialize Vault (losing all data)
3. Always keep multiple copies of keys in secure locations

## Daily Operations

### Check Status
```bash
kubectl exec -n vault vault-0 -c vault -- vault status
```

### View Logs
```bash
kubectl logs -n vault vault-0 -f
```

### Access Vault UI
```bash
kubectl port-forward -n vault svc/vault 8200:8200
# Then visit: http://localhost:8200
```

## Troubleshooting

### Vault Pod Not Ready
- Check if Vault is sealed: `kubectl exec -n vault vault-0 -- vault status`
- If sealed, unseal using your unseal keys

### Connection Issues
- Verify pod is running: `kubectl get pods -n vault`
- Check logs: `kubectl logs -n vault vault-0`

### Authentication Issues
- Ensure you're using the correct root token
- Check token expiration

## Security Notes

- **No TLS**: Vault is running without TLS encryption
- **Manual Unsealing**: Requires human intervention after restarts
- **File Storage**: Data persists in pod storage (backup PVCs regularly)

## Related Documentation

- [External Secrets Setup](../terraform-aws-eks-environments/ESO-QUICKSTART.md) - Using Vault with External Secrets Operator
- [Application Secrets](../terraform-aws-eks-environments/EXTERNAL-SECRETS-USAGE.md) - Managing application secrets</content>
<parameter name="filePath">/home/rakan/Bitbucket/vmind-terraform/VAULT-README.md