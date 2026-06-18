#!/bin/bash

# Health check script for dev environment apps
# Exit code 0 = all healthy, 1 = any failure

ENDPOINTS=(
    "https://registry-dev.workspace.icsdev.net/api/v2.0/health"
    "https://jenkins-dev.workspace.icsdev.net/login"
    "https://grafana-dev.workspace.icsdev.net/api/health"
    "https://argocd-dev.workspace.icsdev.net/api/version"
    "https://keycloak-dev.workspace.icsdev.net/realms/master"
    "https://minio-dev.workspace.icsdev.net/minio/health/ready"
    "https://vault-dev.workspace.icsdev.net/v1/sys/health"
    "https://sonarqube-dev.workspace.icsdev.net/api/system/status"
)

FAILED=0

for endpoint in "${ENDPOINTS[@]}"; do
    echo "Checking $endpoint..."
    if ! curl -f -s --max-time 10 "$endpoint" > /dev/null; then
        echo "FAILED: $endpoint"
        FAILED=1
    else
        echo "OK: $endpoint"
    fi
done

if [ $FAILED -eq 1 ]; then
    echo "Some health checks failed"
    exit 1
else
    echo "All health checks passed"
    exit 0
fi