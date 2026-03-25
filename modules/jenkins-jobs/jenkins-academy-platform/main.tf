# ============================================================================
# Jenkins Academy Platform CI/CD Module
# ============================================================================
# This module creates the necessary AWS resources for Jenkins to build,
# push Docker images to ECR, and deploy the Academy Platform application to EKS.
# ============================================================================

# terraform {
#   required_providers {
#     aws = {
#       source  = "hashicorp/aws"
#       version = "~> 6.0"
#     }
#     helm = {
#       source  = "hashicorp/helm"
#       version = "~> 2.0"
#     }
#     kubernetes = {
#       source  = "hashicorp/kubernetes"
#       version = "~> 2.0"
#     }
#     null = {
#       source  = "hashicorp/null"
#       version = "~> 3.0"
#     }
#     template = {
#       source  = "hashicorp/template"
#       version = "~> 2.0"
#     }
#   }
# }

# ============================================================================
# Local Values
# ============================================================================
locals {
  ecr_repository_url = var.ecr_repository_url != "" ? var.ecr_repository_url : data.aws_ecr_repository.existing_academy_platform.repository_url
}

# ============================================================================
# ECR Repository (Create if doesn't exist)
# ============================================================================
resource "aws_ecr_repository" "academy_platform" {
  count = var.create_ecr_repository ? 1 : 0

  name                 = var.ecr_repository_name
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = merge(
    var.tags,
    {
      Name      = var.ecr_repository_name
      Component = "container-registry"
      ManagedBy = "terraform"
    }
  )
}

# ============================================================================
# ECR Repository Data Source (for existing or created repository)
# ============================================================================
data "aws_ecr_repository" "existing_academy_platform" {
  name = var.create_ecr_repository ? aws_ecr_repository.academy_platform[0].name : var.ecr_repository_name
}

# ============================================================================
# ECR Repository Policy
# ============================================================================
resource "aws_ecr_repository_policy" "academy_platform" {
  count = var.enable_repository_policy ? 1 : 0

  repository = data.aws_ecr_repository.existing_academy_platform.name
  policy     = data.aws_iam_policy_document.ecr_repository_policy[0].json
}

data "aws_iam_policy_document" "ecr_repository_policy" {
  count = var.enable_repository_policy ? 1 : 0

  statement {
    sid    = "AllowPushPull"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = var.allowed_principal_arns
    }

    actions = [
      "ecr:GetDownloadUrlForLayer",
      "ecr:BatchGetImage",
      "ecr:BatchCheckLayerAvailability",
      "ecr:PutImage",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
      "ecr:DescribeRepositories",
      "ecr:GetRepositoryPolicy",
      "ecr:ListImages",
      "ecr:DeleteRepository",
      "ecr:BatchDeleteImage",
      "ecr:SetRepositoryPolicy",
      "ecr:DeleteRepositoryPolicy",
      "ecr:GetLifecyclePolicy",
      "ecr:PutLifecyclePolicy",
      "ecr:DeleteLifecyclePolicy",
    ]
  }
}

# ============================================================================
# ECR Lifecycle Policy
# ============================================================================
resource "aws_ecr_lifecycle_policy" "academy_platform" {
  count = var.enable_lifecycle_policy ? 1 : 0

  repository = data.aws_ecr_repository.existing_academy_platform.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep last ${var.keep_last_images} images"
        selection = {
          tagStatus   = "any"
          countType   = "imageCountMoreThan"
          countNumber = var.keep_last_images
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}

# ============================================================================
# IAM Policy for Jenkins to Access ECR
# ============================================================================
resource "aws_iam_policy" "jenkins_ecr_academy_platform" {
  count = var.create_jenkins_iam_policy ? 1 : 0

  name        = "${var.jenkins_iam_policy_name_prefix}-magic-ai-ecr"
  description = "IAM policy for Jenkins to access Magic AI ECR repository"
  policy      = data.aws_iam_policy_document.jenkins_ecr_policy[0].json

  tags = merge(
    var.tags,
    {
      Name      = "${var.jenkins_iam_policy_name_prefix}-magic-ai-ecr"
      Component = "iam-policy"
      Service   = "jenkins"
      ManagedBy = "terraform"
    }
  )
}

data "aws_iam_policy_document" "jenkins_ecr_policy" {
  count = var.create_jenkins_iam_policy ? 1 : 0

  statement {
    sid    = "ECRAccess"
    effect = "Allow"

    actions = [
      "ecr:GetAuthorizationToken",
      "ecr:BatchCheckLayerAvailability",
      "ecr:GetDownloadUrlForLayer",
      "ecr:BatchGetImage",
      "ecr:DescribeRepositories",
      "ecr:ListImages",
      "ecr:DescribeImages",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
      "ecr:PutImage",
      "ecr:BatchDeleteImage",
      "ecr:DeleteRepository",
      "ecr:CreateRepository"
    ]

    resources = ["*"]
  }

  statement {
    sid    = "ECRKMSAccess"
    effect = "Allow"

    actions = [
      "kms:Decrypt",
      "kms:DescribeKey",
      "kms:Encrypt",
      "kms:GenerateDataKey",
      "kms:ReEncryptFrom",
      "kms:ReEncryptTo"
    ]

    resources = ["*"]
  }
}

# ============================================================================
# Jenkins Pipeline Trigger (Optional)
# ============================================================================
resource "null_resource" "trigger_jenkins_build" {
  count = var.trigger_jenkins_build ? 1 : 0

  triggers = {
    always_run = timestamp()
  }

  provisioner "local-exec" {
    command = <<-EOT
      #!/bin/bash
      set -e

      echo "Triggering Jenkins build for Magic AI..."

      # This would typically use Jenkins API or webhook
      # For now, we'll use curl to trigger the build
      if [ -n "${var.jenkins_url}" ] && [ -n "${var.jenkins_job_name}" ]; then
        curl -X POST "${var.jenkins_url}/job/${var.jenkins_job_name}/build" \
          --user "${var.jenkins_username}:${var.jenkins_api_token}" \
          --data-urlencode "ENVIRONMENT=${var.environment}" \
          --data-urlencode "FORCE_DEPLOY=${var.force_deploy}"
      else
        echo "Jenkins URL or job name not provided. Skipping build trigger."
      fi
    EOT

    environment = {
      JENKINS_URL       = var.jenkins_url
      JENKINS_USERNAME  = var.jenkins_username
      JENKINS_API_TOKEN = var.jenkins_api_token
      ENVIRONMENT       = var.environment
      FORCE_DEPLOY      = var.force_deploy
    }
  }

  depends_on = [
    data.aws_ecr_repository.existing_academy_platform,
    aws_iam_policy.jenkins_ecr_academy_platform
  ]
}

# ============================================================================
# Helm Release for Magic AI (Alternative to ArgoCD)
# ============================================================================
resource "helm_release" "academy_platform" {
  count = var.deploy_via_helm ? 1 : 0

  name             = var.helm_release_name
  repository       = var.helm_chart_repository
  chart            = var.helm_chart_name
  version          = var.helm_chart_version
  namespace        = var.kubernetes_namespace
  create_namespace = var.create_namespace
  wait             = var.wait_for_deployment
  timeout          = var.deployment_timeout

  # Dynamic values based on environment
  values = var.values_file_path != "" ? [
    templatefile(var.values_file_path, {
      image_repository = local.ecr_repository_url
      image_tag        = var.image_tag
      environment      = var.environment
      replica_count    = var.replica_count

      # Database configuration
      db_host     = var.database_host
      db_port     = var.database_port
      db_name     = var.database_name
      db_username = var.database_username
      db_password = var.database_password

      # Redis configuration
      redis_host     = var.redis_host
      redis_port     = var.redis_port
      redis_password = var.redis_password

      # Ingress configuration
      ingress_enabled = var.enable_ingress
      ingress_host    = var.ingress_host
      ingress_class   = var.ingress_class

      # Resource limits
      cpu_request    = var.cpu_request
      memory_request = var.memory_request
      cpu_limit      = var.cpu_limit
      memory_limit   = var.memory_limit
    })
  ] : []

  # Dynamic set blocks for Helm values
  dynamic "set" {
    for_each = concat([
      {
        name  = "image.repository"
        value = local.ecr_repository_url
      },
      {
        name  = "image.tag"
        value = var.image_tag
      },
      {
        name  = "replicaCount"
        value = tostring(var.replica_count)
      }
      ], [for k, v in var.additional_helm_values : {
        name  = k
        value = v
    }])

    content {
      name  = set.value.name
      value = set.value.value
    }
  }

  depends_on = [
    data.aws_ecr_repository.existing_academy_platform
  ]
}

