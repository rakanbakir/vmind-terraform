#!/bin/bash
set -euo pipefail

# ============================================================================
# Vault Migration Script
# Source: https://vault-dev.dev.magicai-testing-domain.work (AWS KMS, Raft HA)
# Destination: https://vault-dev.workspace.icsdev.net (Shamir, File standalone)
# ============================================================================

SOURCE_VAULT="https://vault-dev.workspace.icsdev.net"
DEST_VAULT="https://vault-dev.workspace.icsdev.net"

EXPORT_DIR="./vault-export"
mkdir -p "$EXPORT_DIR/secrets" "$EXPORT_DIR/policies"

echo "============================================"
echo "  Vault Migration: Export Phase"
echo "============================================"

# --- Step 1: Export all policies ---
echo ""
echo "[1/4] Exporting policies..."
export VAULT_ADDR="$SOURCE_VAULT"

POLICIES=(
  argocd-dev
  be-academy-demo-policy
  be-academy-policy
  fe-academy-demo
  fe-academy-dev
  grafana-dev
  jenkins-dev
  magic-ai-dev
  read-all-secrets
  redis-dev
  strapi-dev-policy
  vault-snapshot
)

for policy in "${POLICIES[@]}"; do
  echo "  Exporting policy: $policy"
  vault policy read "$policy" > "$EXPORT_DIR/policies/${policy}.hcl" 2>/dev/null || echo "  WARNING: Policy not found, skipping: $policy"
done
echo "  -> Exported ${#POLICIES[@]} policies"

# --- Step 2: Export all KV secrets ---
echo ""
echo "[2/4] Exporting secrets..."

# All known secret paths (leaf nodes only)
SECRET_PATHS=(
  "secret/argocd/dev"
  "secret/be-academy/app"
  "secret/be-academy/demo/app"
  "secret/grafana/dev"
  "secret/jenkins/dev"
  "secret/magic-ai/dev/all"
  "secret/redis/dev"
  "secret/secret/grafana/dev"
  "secret/strapi/dev"
)

for spath in "${SECRET_PATHS[@]}"; do
  safe_name=$(echo "$spath" | sed 's|/|__|g')
  echo "  Exporting: $spath"
  vault kv get -format=json "$spath" > "$EXPORT_DIR/secrets/${safe_name}.json" 2>/dev/null || echo "  WARNING: Could not export $spath"
done
echo "  -> Export complete"

# --- Step 3: Export Kubernetes auth config ---
echo ""
echo "[3/4] Exporting Kubernetes auth configuration..."
vault read -format=json auth/kubernetes/config > "$EXPORT_DIR/k8s-auth-config.json" 2>/dev/null || echo "  WARNING: Could not read k8s auth config"

# Export Kubernetes auth roles
echo "  Listing Kubernetes auth roles..."
vault list -format=json auth/kubernetes/role > "$EXPORT_DIR/k8s-roles-list.json" 2>/dev/null || echo "  WARNING: No k8s roles found"

if [ -f "$EXPORT_DIR/k8s-roles-list.json" ]; then
  for role in $(jq -r '.[]' "$EXPORT_DIR/k8s-roles-list.json" 2>/dev/null); do
    echo "  Exporting k8s role: $role"
    vault read -format=json "auth/kubernetes/role/$role" > "$EXPORT_DIR/k8s-role-${role}.json" 2>/dev/null || true
  done
fi

# --- Step 4: Export userpass users ---
echo ""
echo "[4/4] Exporting userpass auth users..."
vault list -format=json auth/userpass/users > "$EXPORT_DIR/userpass-list.json" 2>/dev/null || echo "  WARNING: No userpass users found"

if [ -f "$EXPORT_DIR/userpass-list.json" ]; then
  for user in $(jq -r '.[]' "$EXPORT_DIR/userpass-list.json" 2>/dev/null); do
    echo "  Exporting userpass user: $user"
    vault read -format=json "auth/userpass/users/$user" > "$EXPORT_DIR/userpass-${user}.json" 2>/dev/null || true
  done
fi

echo ""
echo "============================================"
echo "  Export complete! Files saved to: $EXPORT_DIR"
echo "============================================"
echo ""
echo "Review the exported data, then run: bash vault-import.sh"
