# Test Environment

This folder contains the Terraform configuration for the test environment. Below is a brief overview of the files and their purposes:

## Files

- **main.tf**: Contains the main Terraform configuration, including resource definitions.
- **variables.tf**: Declares the variables used in the configuration.
- **terraform.tfvars**: Provides values for the variables declared in `variables.tf`.
- **providers.tf**: Specifies the providers used in the configuration.
- **outputs.tf**: Defines the outputs of the Terraform configuration.
- **terraform.tfstate**: Stores the state of the infrastructure managed by Terraform.
- **terraform.tfstate.backup**: Backup of the Terraform state file.

## Usage

1. Initialize the Terraform configuration:
   ```bash
   terraform init
   ```

2. Validate the configuration:
   ```bash
   terraform validate
   ```

3. Apply the configuration:
   ```bash
   terraform apply --auto-approve
   ```

4. Destroy the infrastructure (if needed):
   ```bash
   terraform destroy --auto-approve
   ```

## Notes

- Ensure that the `terraform.tfvars` file contains the correct values for your environment.
- The `terraform.tfstate` file should not be manually edited.
- Use `terraform plan` to preview changes before applying them.
