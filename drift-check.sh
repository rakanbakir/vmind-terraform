#!/bin/bash

# Infra drift check script
# Check if Terraform state matches deployed infrastructure
# Exit 0 = no drift, 1 = drift detected

cd environments/dev/helm

echo "Checking Terraform drift..."
terraform plan --detailed-exitcode

# detailed-exitcode: 0 = no changes, 1 = error, 2 = changes needed
exit_code=$?

if [ $exit_code -eq 0 ]; then
    echo "No infrastructure drift detected"
    exit 0
elif [ $exit_code -eq 2 ]; then
    echo "Infrastructure drift detected - changes needed"
    exit 1
else
    echo "Terraform plan failed with error"
    exit 1
fi