# Local values
locals {
  common_tags = {
    Environment = "dev"
    Terraform   = "true"
    Component   = "jenkins"
  }

  # Environment-specific configurations
  environment      = "dev"
  target_namespace = var.environment == "prod" ? "applications" : "test"
  pod_name_pattern = "magic-ai-${var.environment}"

  # ============================================================================
  # Jenkins Jobs Configuration - Define all jobs here
  # ============================================================================
  jenkins_jobs = {
    "magic-ai-dev-pipeline" = {
      xml_file      = "magic-ai-cicd-job.xml"
      configmap_key = "jenkins-job-template.xml"
      description   = "Main CI/CD pipeline for Magic AI"
      use_template  = true
      template_vars = {
        git_repository_url  = "https://bitbucket.org/icsjo/magic-ai.git"
        git_branch          = "DEV"
        jenkinsfile_path    = "JenkinsfileDEV"
        environment         = "dev"
        environment_choices = ["dev"]
      }
    }
    "be-academy-dev-pipeline" = {
      xml_file      = "be-academy-cicd-job.xml"
      configmap_key = "jenkins-job-template.xml"
      description   = "Main CI/CD pipeline for Academy Platform"
      use_template  = true
      template_vars = {
        git_repository_url  = "https://bitbucket.org/icsjo/be_academy_platform.git"
        git_branch          = "DEV-vmind"
        jenkinsfile_path    = "JenkinsfileDEV"
        environment         = "dev"
        environment_choices = ["dev"]
      }
    }
    "fe-academy-dev-pipeline" = {
      xml_file      = "fe-academy-cicd-job.xml"
      configmap_key = "jenkins-job-template.xml"
      description   = "Main CI/CD pipeline for FE Academy Platform"
      use_template  = true
      template_vars = {
        git_repository_url             = "https://bitbucket.org/icsjo/fe-academy.git"
        git_branch                     = "DEV-vmind"
        jenkinsfile_path               = "JenkinsfileDEV"
        environment                    = "dev"
        environment_choices            = ["dev"]
        target_namespace               = "academy-platform-dev"
        next_public_app_url            = "https://academyplatform-api.dev.magicai-testing-domain.work"
        next_public_file_url           = "https://fe-academy-file.dev.magicai-testing-domain.work"
        next_public_keycloak_url       = "https://keycloak-dev.dev.magicai-testing-domain.work"
        next_public_keycloak_realm     = "academy-dev"
        next_public_keycloak_client_id = "frontend-app"
        next_public_redirect_uri       = "http://fe-academy.dev.magicai-testing-domain.work/auth/callback"
      }
    }
    "fe-academy-demo-pipeline" = {
      xml_file      = "fe-academy-demo-cicd-job.xml"
      configmap_key = "jenkins-job-template.xml"
      description   = "Demo CI/CD pipeline for FE Academy Platform"
      use_template  = true
      template_vars = {
        git_repository_url             = "https://bitbucket.org/icsjo/fe-academy.git"
        git_branch                     = "DEMO-vmind"
        jenkinsfile_path               = "JenkinsfileDEMO"
        environment                    = "demo"
        environment_choices            = ["demo"]
        target_namespace               = "academy-platform-demo"
        next_public_app_url            = "https://demo-be-academy.workspace.icsdev.net"
        next_public_file_url           = "https://file-demo-fe-academy.workspace.icsdev.net"
        next_public_keycloak_url       = "https://keycloak-demo.demo.magicai-testing-domain.work"
        next_public_keycloak_realm     = "academy-demo"
        next_public_keycloak_client_id = "frontend-app"
        next_public_redirect_uri       = "http://fe-academy-demo.demo.magicai-testing-domain.work/auth/callback"
      }
    }
    "be-academy-demo-pipeline" = {
      xml_file      = "be-academy-demo-cicd-job.xml"
      configmap_key = "jenkins-job-template.xml"
      description   = "Demo CI/CD pipeline for BE Academy Platform"
      use_template  = true
      template_vars = {
        git_repository_url  = "https://bitbucket.org/icsjo/be_academy_platform.git"
        git_branch          = "DEMO-vmind"
        jenkinsfile_path    = "JenkinsfileDEMO"
        environment         = "demo"
        environment_choices = ["demo"]
        target_namespace    = "academy-platform-demo"
      }
    }
    "landing-page-dev-pipeline" = {
      xml_file      = "landing-page-cicd-job.xml"
      configmap_key = "jenkins-job-template.xml"
      description   = "CI/CD pipeline for Landing Page"
      use_template  = true
      template_vars = {
        git_repository_url  = "https://bitbucket.org/icsjo/landing_page_academy_platform.git"
        git_branch          = "DEV"
        jenkinsfile_path    = "JenkinsfileDEV"
        environment         = "dev"
        environment_choices = ["dev"]
        target_s3_bucket    = "landing.workspace.icsdev.net"
        aws_region          = "eu-central-1"
      }
    }
    "magic-ai-logs-fetcher" = {
      xml_file      = "magic-ai-logs-fetcher-job.xml"
      configmap_key = "magicai-logs-job.xml"
      description   = "Fetch logs from Magic AI pods"
      use_template  = true
      template_vars = {
        target_namespace = local.target_namespace # Dynamically set based on environment
        pod_name_pattern = local.pod_name_pattern # Dynamically set based on environment
      }
    }
    "magic-ai-seeder" = {
      xml_file      = "magic-ai-seeder-job.xml"
      configmap_key = "magicai-seeder-job.xml"
      description   = "Run Laravel database seeders"
      use_template  = true
      template_vars = {
        target_namespace = local.target_namespace # Dynamically set based on environment
        pod_name_pattern = local.pod_name_pattern # Dynamically set based on environment
      }
    }
    "magic-ai-migrations" = {
      xml_file      = "magic-ai-migrations-job.xml"
      configmap_key = "magicai-migrations-job.xml"
      description   = "Run Laravel database migrations"
      use_template  = true
      template_vars = {
        target_namespace = local.target_namespace # Dynamically set based on environment
        pod_name_pattern = local.pod_name_pattern # Dynamically set based on environment
      }
    }
    "magic-ai-cache-clear" = {
      xml_file      = "magic-ai-cache-clear-job.xml"
      configmap_key = "magicai-cache-clear-job.xml"
      description   = "Clear all Laravel caches"
      use_template  = true
      template_vars = {
        target_namespace = local.target_namespace # Dynamically set based on environment
        pod_name_pattern = local.pod_name_pattern # Dynamically set based on environment
      }
    }
    "redis-cache-clear" = {
      xml_file      = "redis-cache-clear-job.xml"
      configmap_key = "redis-cache-clear-job.xml"
      description   = "Clear Redis cache databases with keys"
      use_template  = false
      template_vars = {}
    }
    "strapi-dev-pipeline" = {
      xml_file      = "strapi-cicd-job.xml"
      configmap_key = "jenkins-job-template.xml"
      description   = "Main CI/CD pipeline for Strapi CMS"
      use_template  = true
      template_vars = {
        git_repository_url  = "https://bitbucket.org/icsjo/strapi.git"
        git_branch          = "DEV"
        jenkinsfile_path    = "JenkinsfileDEV"
        environment         = "dev"
        environment_choices = ["dev"]
      }
    }
  }
}