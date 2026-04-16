# VKE Terraform Configuration

This repository contains Terraform configurations to provision supporting infrastructure for VoltaMind Kubernetes Engine (VKE) clusters on OpenStack, and deploy ArgoCD on existing Kubernetes clusters.

## Structure

```
terraform/
├── environments/
│   └── dev/
│       ├── main.tf
│       ├── outputs.tf
│       ├── providers.tf
│       ├── variables.tf
│       ├── version.tf
│       └── terraform.tfvars
├── modules/
│   ├── infra/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── version.tf
│   └── argocd/
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       └── version.tf
├── helm_values/
│   └── argocd-values.yaml
├── vke-dev-cluster.yaml
└── README.md
```

## Modules

### Infra Module

Creates the basic networking infrastructure required for VKE clusters:
- VPC (OpenStack network)
- Router with external gateway and SNAT enabled for outbound internet access
- Public and private subnets with DNS nameservers configured
- Router interfaces connecting subnets to the router

This infrastructure ensures compatibility with VoltaMind's VKE UI for manual cluster creation.

### ArgoCD Module

Deploys ArgoCD on an existing Kubernetes cluster using Helm:
- Helm release for ArgoCD with configurable version and values file
- Supports custom values for server service type, ingress, etc.
- Configured to work with manual VKE clusters via kubeconfig

## Prerequisites

- Terraform >= 0.14.0
- OpenStack provider >= 1.53.0
- Kubernetes provider >= 2.0.0
- Helm provider >= 2.12.0
- Access to VoltaMind OpenStack cloud
- Existing VKE cluster with kubeconfig (for ArgoCD deployment)
- Appropriate permissions for creating networks, routers, and subnets

## Usage

### Development Environment

1. Navigate to the dev environment:
   ```bash
   cd environments/dev
   ```

2. Initialize Terraform:
   ```bash
   terraform init
   ```

3. Validate the configuration:
   ```bash
   terraform validate
   ```

4. Review the plan:
   ```bash
   terraform plan -var='vault_root_token=hvs.xxxxx'
   ```

5. Apply the configuration:
   ```bash
   terraform apply -var='vault_root_token=hvs.xxxxx'
   ```

6. To destroy resources:
   ```bash
   terraform destroy -var='vault_root_token=hvs.xxxxx'
   ```

## Configuration

### Variables

Key variables in `terraform.tfvars`:
- `environment`: Environment name (dev)
- `public_subnet_cidr`: CIDR for public subnet (e.g., "10.0.1.0/24")
- `private_subnet_cidr`: CIDR for private subnet (e.g., "10.0.10.0/24")
- `external_network`: UUID of external network
- `dns_nameservers`: List of DNS servers (e.g., ["1.1.1.1"])
- OpenStack credentials: user_name, password, auth_url, user_domain_name, project_name
- Kubernetes connection (for ArgoCD): k8s_host, k8s_client_certificate, k8s_client_key, k8s_cluster_ca_certificate

### Outputs

- `Network_ID`: ID of the created network
- `Router_ID`: ID of the created router
- `Public_Subnet_ID`: ID of the public subnet
- `Private_Subnet_ID`: ID of the private subnet
- `Username`: Default username for instances (ubuntu)

## ArgoCD Deployment

The ArgoCD module deploys ArgoCD on an existing VKE cluster:

1. Ensure `vke-dev-cluster.yaml` contains the kubeconfig for your cluster
2. Update `terraform.tfvars` with the base64-encoded Kubernetes certificates from the kubeconfig
3. The module uses Helm to install ArgoCD with values from `helm_values/argocd-values.yaml`
4. Access ArgoCD via port-forwarding or ingress (if enabled)

### Accessing ArgoCD

After deployment:
```bash
# Port forward to access ArgoCD server
kubectl port-forward svc/argocd-server -n argocd 8080:443

# Get initial admin password
kubectl get secret argocd-initial-admin-secret -n argocd -o jsonpath="{.data.password}" | base64 -d
```

## Notes

- The infrastructure is designed to be compatible with VoltaMind's VKE UI for manual cluster creation
- Subnets are attached to a SNAT-enabled router for outbound internet access
- DNS nameservers are configurable per environment
- ArgoCD is deployed with ClusterIP service by default; modify `helm_values/argocd-values.yaml` for LoadBalancer or Ingress
- For production use, create a new environment directory following the dev structure