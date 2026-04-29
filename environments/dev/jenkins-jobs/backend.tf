terraform {
  backend "s3" {
    bucket                      = "vmind-terraform-state"
    key                         = "dev/jenkins-jobs/terraform.tfstate"
    region                      = "tr-ist-01"
    endpoint                    = "https://pvos-tr-ist-01.portvmind.com"
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    force_path_style            = true
    insecure                    = true
    skip_requesting_account_id  = true
  }
}
