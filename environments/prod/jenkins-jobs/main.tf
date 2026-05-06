# ============================================================================
# Jenkins Jobs — Prod Environment
# Dynamic job creation via ConfigMaps + Kubernetes Jobs
# ============================================================================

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

            # Try to create; if already exists then update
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
# Outputs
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
