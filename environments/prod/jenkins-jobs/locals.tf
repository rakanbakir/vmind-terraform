locals {
  common_tags = {
    Environment = "prod"
    Terraform   = "true"
    Component   = "jenkins"
  }

  # Derive the full branch name from the suffix variable (e.g. "vmind" → "PROD-vmind", "" → "PROD")
  git_branch = var.git_branch_suffix != "" ? "PROD-${var.git_branch_suffix}" : "PROD"

  # ============================================================================
  # Jenkins Jobs Configuration — Prod
  # ============================================================================
  jenkins_jobs = {

    "be-academy-prod-pipeline" = {
      xml_file      = "be-academy-cicd-job.xml"
      configmap_key = "jenkins-job-template.xml"
      description   = "CI/CD pipeline for BE Academy Platform (prod)"
      use_template  = true
      template_vars = {
        git_repository_url  = var.be_academy_git_url
        git_branch          = local.git_branch
        jenkinsfile_path    = "JenkinsfilePROD"
        environment         = var.environment
        environment_choices = [var.environment]
      }
    }

    "fe-academy-prod-pipeline" = {
      xml_file      = "fe-academy-cicd-job.xml"
      configmap_key = "jenkins-job-template.xml"
      description   = "CI/CD pipeline for FE Academy Platform (prod)"
      use_template  = true
      template_vars = {
        git_repository_url             = var.fe_academy_git_url
        git_branch                     = local.git_branch
        jenkinsfile_path               = "JenkinsfilePROD"
        environment                    = var.environment
        environment_choices            = [var.environment]
        target_namespace               = var.fe_academy_prod_namespace
        next_public_app_url            = var.fe_academy_prod_app_url
        next_public_file_url           = var.fe_academy_prod_file_url
        next_public_keycloak_url       = var.fe_academy_prod_keycloak_url
        next_public_keycloak_realm     = var.fe_academy_prod_keycloak_realm
        next_public_keycloak_client_id = var.fe_academy_prod_keycloak_client_id
        next_public_redirect_uri       = var.fe_academy_prod_redirect_uri
      }
    }

    "landing-page-prod-pipeline" = {
      xml_file      = "landing-page-k8s-cicd-job.xml"
      configmap_key = "jenkins-job-template.xml"
      description   = "CI/CD pipeline for Landing Page prod (Kubernetes deployment)"
      use_template  = true
      template_vars = {
        git_repository_url  = var.landing_page_git_url
        git_branch          = local.git_branch
        jenkinsfile_path    = "JenkinsfilePROD"
        environment         = var.environment
        environment_choices = [var.environment]
        target_namespace    = var.landing_page_prod_namespace
      }
    }

    "strapi-prod-pipeline" = {
      xml_file      = "strapi-cicd-job.xml"
      configmap_key = "jenkins-job-template.xml"
      description   = "CI/CD pipeline for Strapi CMS (prod)"
      use_template  = true
      template_vars = {
        git_repository_url  = var.strapi_git_url
        git_branch          = local.git_branch
        jenkinsfile_path    = "JenkinsfilePROD"
        environment         = var.environment
        environment_choices = [var.environment]
      }
    }

  }
}
