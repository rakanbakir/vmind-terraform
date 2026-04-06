module "opencost" {
  source = "../../../modules/opencost"

  cluster_name = local.cluster_name
  environment  = var.environment
  common_tags  = local.common_tags

  deploy_opencost         = var.deploy_opencost
  opencost_chart_version  = var.opencost_chart_version
  opencost_namespace      = var.opencost_namespace
  opencost_enable_ingress = var.opencost_enable_ingress
  opencost_hostname       = var.opencost_hostname

  # Removed AWS-specific arguments for VKE compatibility
}

