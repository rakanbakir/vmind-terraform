# Jenkins Environments

This directory contains environment-specific configurations for Jenkins and Jenkins-related services within the broader EKS infrastructure.

## Directory Structure

```
environments/
├── dev/jenkins/
│   ├── main.tf                 # Jenkins dev environment configuration
│   ├── backend.tfvars         # S3 backend configuration for dev
│   ├── jenkins-dev.tfvars     # Dev-specific variables
│   └── values/
│       └── dev.yaml.tpl       # Dev Helm values template
└── prod/jenkins/
    ├── main.tf                 # Jenkins prod environment configuration
    ├── backend.tfvars         # S3 backend configuration for prod
    ├── jenkins-prod.tfvars     # Prod-specific variables
    └── values/
        └── prod.yaml.tpl       # Prod Helm values template
```

## Helm Values Templates

Each environment includes a `values/` directory containing Helm chart value templates:

- **`values/dev.yaml.tpl`**: Development environment configuration
  - Development database connections
  - Lower resource limits
  - Ingress enabled for testing
  - Development-specific environment variables

- **`values/prod.yaml.tpl`**: Production environment configuration
  - Production database connections
  - Higher resource limits and autoscaling
  - Security-hardened settings
  - Production-specific environment variables

These templates are used by the Jenkins Magic AI module to configure application deployments via Helm.

These configurations allow you to deploy and manage Jenkins-related infrastructure separately from the main EKS cluster infrastructure. This includes:

- **Magic AI CI/CD Pipeline**: ECR repositories, IAM policies, and Helm deployments
- **Jenkins Server**: Optional separate Jenkins deployment
- **Environment-specific configurations**: Dev vs Prod settings

## Architecture Overview

```
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│   Jenkins       │    │  Jenkins Magic   │    │     ArgoCD      │
│   Pipeline      │───▶│   AI Module      │───▶│   Application   │
│                 │    │                  │    │   Deployment    │
└─────────────────┘    └──────────────────┘    └─────────────────┘
         │                       │                       │
         ▼                       ▼                       ▼
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│     ECR         │    │     IAM          │    │     EKS         │
│  Repository     │    │   Policies       │    │   Cluster       │
└─────────────────┘    └──────────────────┘    └─────────────────┘
```

## Usage

### Development Environment

```bash
# Navigate to dev jenkins directory
cd environments/dev/jenkins-jobs

# Initialize Terraform with backend
terraform init -backend-config=backend.tfvars

# Plan the deployment
terraform plan -var-file=jenkins-dev.tfvars

# Apply the changes
terraform apply -var-file=jenkins-dev.tfvars
```

### Production Environment

```bash
# Navigate to prod jenkins directory
cd environments/prod/jenkins-jobs

# Initialize Terraform with backend
terraform init -backend-config=backend.tfvars

# Plan the deployment
terraform plan -var-file=jenkins-prod.tfvars

# Apply the changes
terraform apply -var-file=jenkins-prod.tfvars
```

## Key Differences: Dev vs Prod

### Development Environment
- **Replicas**: Single replica deployments
- **Ingress**: Enabled for testing (`staging.dev.magicai-testing-domain.work`)
- **Resources**: Lower limits (500m CPU, 512Mi memory)
- **ECR Retention**: 20 images
- **Database**: Development MySQL instance
- **Redis**: No password required
- **Helm Values**: Custom development configuration in `values/dev.yaml.tpl`

### Production Environment
- **Replicas**: 3 replica deployments for high availability
- **Ingress**: Disabled (internal access only via ArgoCD)
- **Resources**: Higher limits (1000m CPU, 1Gi memory)
- **ECR Retention**: 50 images
- **Database**: Production MySQL instance
- **Redis**: Secure password protected
- **Helm Values**: Production-optimized configuration in `values/prod.yaml.tpl`

## Integration with Main Infrastructure

### Main Infrastructure Responsibilities
The main EKS infrastructure (`environments/dev/` and `environments/prod/`) handles:
- EKS cluster creation and management
- VPC, subnets, and networking setup
- Security groups and IAM roles
- Jenkins server deployment
- ArgoCD installation and configuration
- Core monitoring stack (Prometheus, Grafana)

### Jenkins Environment Responsibilities
The Jenkins environment configurations handle:
- Magic AI application CI/CD pipeline infrastructure
- ECR repositories with lifecycle policies
- IAM policies for Jenkins ECR access
- Environment-specific deployment configurations
- Database and Redis connection configurations
- Helm values templates for application deployment

## State Management

Each Jenkins environment maintains its own Terraform state in separate S3 buckets:

- **Dev**: `icsjo-dev-terraform-state` with key `jenkins/terraform.tfstate`
- **Prod**: `icsjo-prod-terraform-state` with key `jenkins/terraform.tfstate`

This separation allows:
- Independent deployments of Jenkins infrastructure
- Isolated state management from main infrastructure
- Parallel development and production updates
- Reduced blast radius for changes

## CI/CD Pipeline Integration

### Jenkins Pipeline Flow
1. **Code Commit**: Developer pushes to `feature/add-helm-chart` branch
2. **Jenkins Build**: Pipeline builds Docker image using `Dockerfile`
3. **ECR Push**: Image pushed to environment-specific ECR repository
4. **ArgoCD Update**: Jenkins updates helm-appofapps repository
5. **Auto Deploy**: ArgoCD syncs new image to EKS cluster

### Required Jenkins Credentials
- `bitbucket-credentials`: For cloning repositories
- AWS IAM permissions for ECR access
- ArgoCD repository write access

## Security Considerations

### Authentication & Authorization
- Database passwords stored as sensitive Terraform variables
- Redis passwords encrypted in production
- IAM policies follow least-privilege principles
- ECR repositories have image scanning enabled

### Best Practices
- Use AWS Secrets Manager for production secrets
- Rotate database passwords regularly
- Enable CloudTrail for audit logging
- Implement network policies for pod security

## Monitoring & Alerting

### Development
- Basic health checks via Kubernetes probes
- Application logs available in EKS
- Helm values template configures development-specific settings

### Production
- Kubernetes probes for health monitoring
- Application logs and metrics via EKS
- Helm values template configures production-specific settings
- Integration with existing Prometheus/Grafana stack (configured in main infrastructure)

## Troubleshooting

### Common Issues

1. **Backend Access Denied**
   ```bash
   # Check AWS credentials
   aws sts get-caller-identity

   # Verify S3 bucket access
   aws s3 ls s3://icsjo-dev-terraform-state/
   ```

2. **EKS Cluster Connection Failed**
   ```bash
   # Update kubeconfig
   aws eks update-kubeconfig --name icsjo-dev-eks --region eu-central-1

   # Verify cluster access
   kubectl get nodes
   ```

3. **ECR Repository Not Found**
   ```bash
   # Check ECR repository exists
   aws ecr describe-repositories --repository-names magicai --region eu-central-1
   ```

4. **Helm Deployment Failed**
   ```bash
   # Check helm releases
   helm list -A

   # Check pod status
   kubectl get pods -n test
   ```

### Logs and Debugging

- **Terraform Logs**: Use `TF_LOG=DEBUG` for detailed output
- **Kubernetes Logs**: `kubectl logs -f deployment/magic-ai -n test`
- **CloudWatch Logs**: Check log groups for application logs
- **Jenkins Logs**: Available in Jenkins UI or via API

## Deployment Verification

### Post-Deployment Checks

```bash
# Verify ECR repository
aws ecr describe-repositories --repository-names magicai

# Check IAM policies
aws iam list-policies | grep jenkins

# Check Kubernetes resources
kubectl get deployments -n test
kubectl get services -n test

# Verify Helm values template is applied
kubectl get configmap -n test | grep magic-ai
```

## Related Documentation

- [Main Infrastructure README](../README.md)
- [Jenkins Magic AI Module](../../modules/jenkins-jobs/jenkins-magic-ai/README.md)
- [Magic AI Application](../../../../magic-ai/README.md)
- [ArgoCD Configuration](../../../../helm-appofapps/README.md)
- [Jenkins Pipeline](../../../../magic-ai/Jenkinsfile)

## Contributing

When making changes to Jenkins environments:

1. Test changes in development first
2. Update this documentation for any structural changes
3. Ensure backward compatibility
4. Follow Terraform best practices
5. Use descriptive commit messages

## Support

For issues or questions:
1. Check this documentation first
2. Review Jenkins pipeline logs
3. Check ArgoCD application status
4. Contact the platform team

---

**Last Updated**: September 23, 2025
**Version**: 1.1.0