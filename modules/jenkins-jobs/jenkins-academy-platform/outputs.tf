# ============================================================================
# Jenkins Academy Platform Module - Outputs
# ============================================================================

# ============================================================================
# ECR Repository Outputs
# ============================================================================
output "ecr_repository_arn" {
  description = "ARN of the ECR repository"
  value       = data.aws_ecr_repository.existing_academy_platform.arn
}

output "ecr_repository_url" {
  description = "URL of the ECR repository"
  value       = local.ecr_repository_url
}

output "ecr_repository_name" {
  description = "Name of the ECR repository"
  value       = var.ecr_repository_name
}

# ============================================================================
# IAM Policy Outputs
# ============================================================================
output "jenkins_ecr_policy_arn" {
  description = "ARN of the Jenkins ECR IAM policy"
  value       = var.create_jenkins_iam_policy ? aws_iam_policy.jenkins_ecr_academy_platform[0].arn : null
}

output "jenkins_ecr_policy_name" {
  description = "Name of the Jenkins ECR IAM policy"
  value       = var.create_jenkins_iam_policy ? aws_iam_policy.jenkins_ecr_academy_platform[0].name : null
}

# ============================================================================
# Helm Deployment Outputs
# ============================================================================
output "helm_release_name" {
  description = "Name of the Helm release"
  value       = var.deploy_via_helm ? helm_release.academy_platform[0].name : null
}

output "helm_release_namespace" {
  description = "Namespace of the Helm release"
  value       = var.kubernetes_namespace
}

output "helm_release_status" {
  description = "Status of the Helm release"
  value       = var.deploy_via_helm ? helm_release.academy_platform[0].status : null
}

# ============================================================================
# Application Information
# ============================================================================
output "application_name" {
  description = "Name of the application"
  value       = "academy-platform"
}

output "environment" {
  description = "Deployment environment"
  value       = var.environment
}

output "image_repository" {
  description = "Docker image repository URL"
  value       = local.ecr_repository_url
}

output "image_tag" {
  description = "Docker image tag"
  value       = var.image_tag
}



# ============================================================================
# Jenkins Pipeline Information
# ============================================================================
output "jenkins_job_url" {
  description = "Jenkins job URL"
  value       = var.jenkins_url != "" && var.jenkins_job_name != "" ? "${var.jenkins_url}/job/${var.jenkins_job_name}" : null
}

output "jenkins_build_triggered" {
  description = "Whether Jenkins build was triggered"
  value       = var.trigger_jenkins_build
}