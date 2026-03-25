# Jenkins Academy Platform CI/CD Module

This Terraform module creates the necessary AWS resources for Jenkins to build, push Docker images to ECR, and deploy the Academy Platform application to EKS.

## Features

- **ECR Repository**: Creates and configures ECR repository for Magic AI Docker images
- **IAM Policies**: Creates IAM policies for Jenkins to access ECR
- **Jenkins Integration**: Optional Jenkins pipeline triggering
- **Helm Deployment**: Alternative deployment via Helm (vs ArgoCD)
- **Environment Support**: Configurable for any environment (dev, prod, staging, etc.)

## Architecture

```
Jenkins Pipeline → ECR Repository → ArgoCD/Helm → EKS Cluster
     ↓              ↓              ↓              ↓
  Build & Test   Push Image    Update Config   Deploy App
```

## Usage

### Basic Usage

```hcl
module "jenkins_magic_ai" {
  source = "./modules/jenkins-jobs/jenkins-magic-ai"

  environment = "dev"

  # ECR Configuration
  create_ecr_repository = true
  ecr_repository_name   = "magicai"

  # Jenkins IAM Policy
  create_jenkins_iam_policy = true

  # Database Configuration
  database_host     = "magic-ai-dev-mysql.c7uym2444x1m.eu-central-1.rds.amazonaws.com"
  database_username = "admin"
  database_password = "your-db-password"

  # Redis Configuration
  redis_host = "magic-ai-redis.magic-ai-dev.svc.cluster.local"

  # Ingress Configuration
  enable_ingress = true
  ingress_host   = "magic-ai-dev.yourdomain.com"

  # Resource Configuration
  replica_count = 1
  cpu_request   = "500m"
  memory_request = "512Mi"
  cpu_limit     = "1000m"
  memory_limit  = "1Gi"

  tags = {
    Environment = "dev"
    Application = "magic-ai"
    ManagedBy   = "terraform"
  }
}
```

### Advanced Usage with Jenkins Pipeline Trigger

```hcl
module "jenkins_magic_ai_prod" {
  source = "./modules/jenkins-jobs/jenkins-magic-ai"

  environment = "prod"

  # ECR Configuration
  create_ecr_repository = true
  ecr_repository_name   = "magicai"
  scan_on_push         = true

  # Jenkins Integration
  trigger_jenkins_build = true
  jenkins_url          = "https://jenkins.yourdomain.com"
  jenkins_username     = "jenkins-user"
  jenkins_api_token    = "your-jenkins-api-token"
  jenkins_job_name     = "magic-ai-pipeline"

  # Production Database
  database_host     = "database-1.cudsgqw6qp57.us-east-1.rds.amazonaws.com"
  database_username = "admin"
  database_password = "your-prod-db-password"

  # Production Redis
  redis_host     = "magic-ai-redis.magic-ai-prod.svc.cluster.local"
  redis_password = "secure-redis-password"

  # Production Resources
  replica_count = 3
  cpu_request   = "1000m"
  memory_request = "1Gi"
  cpu_limit     = "2000m"
  memory_limit  = "2Gi"

  tags = {
    Environment = "prod"
    Application = "magic-ai"
    ManagedBy   = "terraform"
  }
}
```

### Alternative: Direct Helm Deployment

```hcl
module "jenkins_magic_ai_helm" {
  source = "./modules/jenkins-jobs/jenkins-magic-ai"

  environment = "dev"
  deploy_via_helm = true

  # Helm Configuration
  helm_release_name = "magic-ai-dev"
  kubernetes_namespace = "test"

  # ECR Repository (pre-existing)
  create_ecr_repository = false
  ecr_repository_url    = "055370383517.dkr.ecr.us-east-1.amazonaws.com/magicai"

  # ... other configurations
}
```

## Requirements

- Terraform >= 1.0
- AWS Provider >= 5.0
- Helm Provider (if using Helm deployment)
- Kubernetes Provider (if using Helm deployment)

## Providers

| Name | Version |
|------|---------|
| aws | ~> 5.0 |
| helm | ~> 2.0 (optional) |
| kubernetes | ~> 2.0 (optional) |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| environment | Environment name (e.g., dev, prod, staging) | `string` | `"dev"` | no |
| create_ecr_repository | Whether to create ECR repository | `bool` | `true` | no |
| ecr_repository_name | Name of the ECR repository | `string` | `"magicai"` | no |
| create_jenkins_iam_policy | Whether to create IAM policy for Jenkins ECR access | `bool` | `true` | no |
| trigger_jenkins_build | Whether to trigger Jenkins build after resource creation | `bool` | `false` | no |
| deploy_via_helm | Whether to deploy via Helm (alternative to ArgoCD) | `bool` | `false` | no |
| values_file_path | Path to Helm values file (relative to environment directory) | `string` | `""` | no |
| database_host | Database host | `string` | `""` | no |
| database_username | Database username | `string` | `""` | no |
| database_password | Database password | `string` | `""` | no |
| redis_host | Redis host | `string` | `""` | no |
| enable_ingress | Whether to enable ingress | `bool` | `false` | no |
| ingress_host | Ingress host | `string` | `""` | no |
| tags | Common tags to apply to all resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| ecr_repository_arn | ARN of the ECR repository |
| ecr_repository_url | URL of the ECR repository |
| jenkins_ecr_policy_arn | ARN of the Jenkins ECR IAM policy |
| helm_release_name | Name of the Helm release |
| application_name | Name of the application |
| environment | Deployment environment |
| image_repository | Docker image repository URL |
| jenkins_job_url | Jenkins job URL |

## Jenkins Pipeline Integration

This module is designed to work with the Jenkins pipeline in the `magic-ai` repository on the `feature/add-helm-chart` branch. The pipeline:

1. Builds the Docker image using the `Dockerfile` in the `src/` directory
2. Runs Laravel tests
3. Pushes the image to ECR
4. Updates the ArgoCD configuration in the `helm-appofapps` repository

### Required Jenkins Credentials

- `bitbucket-credentials`: Bitbucket username/password for cloning repositories
- AWS credentials with ECR access (configured via IAM roles or credentials)

#### Manually Creating Bitbucket Credentials in Jenkins

If the credentials are not automatically created, you can manually add them through the Jenkins UI:

1. **Access Jenkins Web Interface**:
   - Navigate to your Jenkins instance (e.g., `http://localhost:8080` if using port forwarding)
   - Log in with admin credentials

2. **Navigate to Credentials Management**:
   - Click on "Manage Jenkins" in the left sidebar
   - Click on "Manage Credentials"
   - Click on "Jenkins" under "Stores scoped to Jenkins"
   - Click on "Global credentials (unrestricted)"
   - Click on "Add Credentials" in the left sidebar

3. **Add Bitbucket Credentials**:
   - **Kind**: Select "Username with password"
   - **Scope**: Select "Global"
   - **Username**: Enter your Bitbucket username
   - **Password**: Enter your Bitbucket app password (not your regular password)
   - **ID**: Enter `bitbucket-credentials` (this must match the ID used in the job template)
   - **Description**: Enter "Bitbucket repository access credentials"
   - Click "OK" to save

4. **Verify Credentials**:
   - The credentials should now appear in the list with ID `bitbucket-credentials`
   - Test the credentials by running a Jenkins build that uses the repository

**Note**: Use a Bitbucket App Password instead of your regular password for better security. You can create an App Password in your Bitbucket account settings under "Personal Bitbucket Settings" > "App passwords".

### Jenkins Environment Variables

The pipeline expects these environment variables to be configured in Jenkins:

- `AWS_REGION`: AWS region (e.g., `us-east-1`)
- `ECR_REGISTRY`: ECR registry URL
- `ECR_REPOSITORY`: ECR repository name

## ArgoCD Integration

The module integrates with ArgoCD through the `helm-appofapps` repository. The Jenkins pipeline automatically updates the image tags in the ArgoCD configuration files:

- `values-dev.yaml`: Development environment configuration
- `values-prod.yaml`: Production environment configuration



- Database passwords and Redis passwords are marked as sensitive
- Jenkins API tokens should be stored securely
- ECR repositories include image scanning on push
- Repository policies can be configured to restrict access

## Usage Examples

For complete usage examples, see the environment-specific configurations in the `environments/` directory:

- `environments/dev/jenkins-jobs/`: Development environment configuration
- `environments/prod/jenkins-jobs/`: Production environment configuration

## Contributing

1. Update documentation for any new features
2. Add examples for new use cases
3. Test changes in both dev and prod environments
4. Follow Terraform best practices

## License

This module is part of the terraform-aws-eks-environments project.