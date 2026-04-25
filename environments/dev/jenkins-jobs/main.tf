# This file contains DRY (Don't Repeat Yourself) approach for creating Jenkins jobs
# All jobs are defined in locals.tf and created dynamically
# ============================================================================
# ============================================================================
# Jenkins Magic AI CI/CD Module for Development - COMMENTED OUT FOR OPENSTACK
# ============================================================================
# module "jenkins_magic_ai_dev" {
#   source = "../../../modules/jenkins-jobs/jenkins-magic-ai"

#   # Environment Configuration
#   environment = "dev"

#   # ECR Repository Configuration
#   ecr_repository_name     = "magicai"
#   create_ecr_repository   = false # Repository already exists
#   enable_lifecycle_policy = true
#   keep_last_images        = 20

#   # Jenkins IAM Policy
#   create_jenkins_iam_policy      = false
#   jenkins_iam_policy_name_prefix = "jenkins-dev"

#   # Database Configuration (from existing RDS)
#   database_host     = "magic-ai-dev-mysql.c7uym2444x1m.eu-central-1.rds.amazonaws.com"
#   database_port     = 3306
#   database_name     = "magicai"
#   database_username = "admin"
#   database_password = var.magic_ai_dev_db_password

#   # Redis Configuration
#   redis_host     = "magic-ai-redis.magic-ai-dev.svc.cluster.local"
#   redis_port     = 6379
#   redis_password = "" # No password for dev Redis

#   # Ingress Configuration
#   enable_ingress = true
#   ingress_host   = "staging.dev.magicai-testing-domain.work"
#   ingress_class  = "alb"

#   # Resource Configuration
#   cpu_request    = "500m"
#   memory_request = "512Mi"
#   cpu_limit      = "1000m"
#   memory_limit   = "1Gi"

#   # Helm values file path
#   values_file_path = "${path.module}/values/dev.yaml.tpl"

#   # Jenkins Job Configuration
#   create_jenkins_job = true
#   jenkins_url        = "http://jenkins.test.svc.cluster.local" # Update with actual Jenkins URL
#   git_repository_url = "https://bitbucket.org/icsjo/magic-ai.git"
#   git_branch         = "DEV"
#   jenkinsfile_path   = "JenkinsfileDEV"
# }

# ============================================================================
# Jenkins Academy Platform CI/CD Module for Development - COMMENTED OUT FOR OPENSTACK
# ============================================================================
# module "jenkins_academy_platform_dev" {
#   source = "../../../modules/jenkins-jobs/jenkins-academy-platform"

#   # Environment Configuration
#   environment = "dev"

#   # ECR Repository Configuration
#   ecr_repository_name     = "be-academy-app"
#   create_ecr_repository   = false # Repository already exists
#   enable_lifecycle_policy = true
#   keep_last_images        = 20

#   # Jenkins IAM Policy
#   create_jenkins_iam_policy      = false
#   jenkins_iam_policy_name_prefix = "jenkins-dev"

#   # Resource Configuration
#   cpu_request    = "500m"
#   memory_request = "512Mi"
#   cpu_limit      = "1000m"
#   memory_limit   = "1Gi"

#   # Helm values file path
#   values_file_path = "${path.module}/values/academy-platform-dev.yaml.tpl"

#   # Jenkins Job Configuration
#   create_jenkins_job = true
#   jenkins_url        = "http://jenkins.test.svc.cluster.local" # Update with actual Jenkins URL
#   git_repository_url = "https://bitbucket.org/icsjo/be_academy_platform.git"
#   git_branch         = "DEV"
#   jenkinsfile_path   = "Jenkinsfile"
# }

# ============================================================================
# Jenkins Server Configuration (if deploying Jenkins separately) - COMMENTED OUT FOR OPENSTACK
# ============================================================================
# module "jenkins_server" {
#   count  = var.deploy_jenkins_server ? 1 : 0
#   source = "../../../modules/jenkins-jobs/jenkins-magic-ai"

#   # Use the module as a Jenkins server deployment
#   deploy_via_helm      = true
#   helm_release_name    = "jenkins"
#   kubernetes_namespace = "jenkins"

#   # Jenkins-specific configuration
#   image_tag     = "latest"
#   replica_count = 1

#   # Service configuration
#   additional_helm_values = {
#     "controller.serviceType"   = "ClusterIP"
#     "controller.adminPassword" = var.jenkins_admin_password
#   }

#   # Tags
#   tags = merge(
#     local.common_tags,
#     {
#       Application = "jenkins"
#       Component   = "ci-server"
#     }
#   )
# }

# ============================================================================
# Jenkins Agents Namespace (managed by main infrastructure)
# ============================================================================
# Note: jenkins-agents namespace is created by main infrastructure deployment

# ============================================================================
# Service Account for Jenkins Agents (managed by main infrastructure)
# ============================================================================
# Note: jenkins-agent service account is created by main infrastructure deployment

# ============================================================================
# Service Account Token Secret for Jenkins Agents (managed by main infrastructure)
# ============================================================================
# Note: jenkins-agent-token secret is created by main infrastructure deployment

# ============================================================================
# Vault: Read Jenkins credentials at apply time
# ============================================================================
data "vault_kv_secret_v2" "jenkins" {
  mount = "secret"
  name  = "jenkins/${var.environment}"
}

# ============================================================================
# ClusterRoleBinding for Jenkins Agents
# ============================================================================
resource "kubernetes_cluster_role_binding_v1" "jenkins_agent" {
  metadata {
    name = "jenkins-agent-cluster-admin"
  }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "cluster-admin"
  }
  subject {
    kind      = "ServiceAccount"
    name      = "jenkins-agent"
    namespace = "jenkins-agents"
  }
}
# ============================================================================
# ConfigMaps for Jenkins Job Templates
# ============================================================================
resource "kubernetes_config_map_v1" "jenkins_job_templates" {
  for_each = local.jenkins_jobs

  metadata {
    name      = "${replace(each.key, "_", "-")}-template"
    namespace = "jenkins"
  }

  data = {
    (each.value.configmap_key) = each.value.use_template ? templatefile(
      "${path.module}/jobs-configuration/${each.value.xml_file}",
      each.value.template_vars
    ) : file("${path.module}/jobs-configuration/${each.value.xml_file}")
  }
}

# ============================================================================
# Kubernetes Jobs to Create Jenkins Jobs
# ============================================================================
resource "kubernetes_job_v1" "create_jenkins_jobs" {
  for_each = local.jenkins_jobs

  metadata {
    name      = "create-${replace(each.key, "_", "-")}"
    namespace = "jenkins"
  }

  spec {
    template {
      metadata {
        name = "create-${replace(each.key, "_", "-")}"
      }

      spec {
        service_account_name = "jenkins"
        restart_policy       = "Never"

        container {
          name  = "create-job"
          image = "eclipse-temurin:17-jre"

          command = ["/bin/sh", "-c"]
          args = [<<-EOT
            #!/bin/sh
            set -e

            apt-get update && apt-get install -y curl > /dev/null 2>&1

            echo "Waiting for Jenkins to be ready..."
            until curl -f -u ${var.jenkins_admin_username}:'${data.vault_kv_secret_v2.jenkins.data["admin_password"]}' ${var.jenkins_url}/api/json > /dev/null 2>&1; do
              sleep 10
            done

            echo "Jenkins is ready. Creating job: ${each.key}..."
            curl -s -u ${var.jenkins_admin_username}:'${data.vault_kv_secret_v2.jenkins.data["admin_password"]}' ${var.jenkins_url}/jnlpJars/jenkins-cli.jar -o /tmp/jenkins-cli.jar

            JOB_XML=$(cat /tmp/job-template.xml)
            echo "$JOB_XML" > /tmp/job.xml

            # Try to create, if exists then update
            java -jar /tmp/jenkins-cli.jar -s ${var.jenkins_url} -auth ${var.jenkins_admin_username}:'${data.vault_kv_secret_v2.jenkins.data["admin_password"]}' create-job ${each.key} < /tmp/job.xml 2>/dev/null || \
            java -jar /tmp/jenkins-cli.jar -s ${var.jenkins_url} -auth ${var.jenkins_admin_username}:'${data.vault_kv_secret_v2.jenkins.data["admin_password"]}' update-job ${each.key} < /tmp/job.xml

            echo "✅ Jenkins job '${each.key}' created/updated successfully!"
          EOT
          ]

          volume_mount {
            name       = "job-template"
            mount_path = "/tmp/job-template.xml"
            sub_path   = each.value.configmap_key
          }
        }

        volume {
          name = "job-template"
          config_map {
            name = kubernetes_config_map_v1.jenkins_job_templates[each.key].metadata[0].name
          }
        }
      }
    }
  }

  depends_on = [kubernetes_config_map_v1.jenkins_job_templates]
}

# ============================================================================
# Outputs for Created Jobs
# ============================================================================
output "jenkins_jobs_created" {
  description = "List of Jenkins jobs that were created"
  value       = var.create_jenkins_job ? keys(local.jenkins_jobs) : []
}

output "jenkins_jobs_configmaps" {
  description = "ConfigMap names for Jenkins jobs"
  value = {
    for k, v in kubernetes_config_map_v1.jenkins_job_templates : k => v.metadata[0].name
  }
}
