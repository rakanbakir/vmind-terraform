#!/bin/bash
set -euo pipefail

# ============================================================================
# Vault Migration Script - Import Phase
# Destination: https://vault-dev.workspace.icsdev.net
# ============================================================================

DEST_VAULT="https://vault-dev.workspace.icsdev.net"
DEST_TOKEN="xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx" # Replace with actual token
EXPORT_DIR="./vault-export"

export VAULT_ADDR="$DEST_VAULT"
export VAULT_TOKEN="$DEST_TOKEN"

echo "============================================"
echo "  Vault Migration: Import Phase"
echo "  Target: $DEST_VAULT"
echo "============================================"

# --- Step 1: Enable KV v2 secret engine ---
echo ""
echo "[1/6] Enabling KV v2 secret engine..."
vault secrets enable -path=secret -version=2 kv 2>/dev/null && echo "  -> Enabled secret/ KV v2" || echo "  -> secret/ already enabled"

# --- Step 2: Import policies ---
echo ""
echo "[2/6] Importing policies..."
for policy_file in "$EXPORT_DIR"/policies/*.hcl; do
  policy_name=$(basename "$policy_file" .hcl)
  echo "  Importing policy: $policy_name"
  vault policy write "$policy_name" "$policy_file"
done
echo "  -> Policies imported"

# --- Step 3: Import secrets ---
echo ""
echo "[3/6] Importing secrets..."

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
  json_file="$EXPORT_DIR/secrets/${safe_name}.json"
  if [ -f "$json_file" ]; then
    echo "  Importing: $spath"
    # Extract just the data from the KV v2 response
    data=$(jq -c '.data.data' "$json_file")
    if [ "$data" != "null" ] && [ -n "$data" ]; then
      echo "$data" | vault kv put "$spath" -
    else
      echo "  WARNING: No data found in $json_file, skipping"
    fi
  else
    echo "  WARNING: Export file not found for $spath"
  fi
done
echo "  -> Secrets imported"

# --- Step 4: Enable and configure Kubernetes auth ---
echo ""
echo "[4/6] Configuring Kubernetes auth..."
vault auth enable kubernetes 2>/dev/null && echo "  -> Enabled kubernetes auth" || echo "  -> kubernetes auth already enabled"

# Configure kubernetes auth to use in-cluster config
vault write auth/kubernetes/config \
  kubernetes_host="https://kubernetes.default.svc:443" \
  disable_local_ca_jwt=false
echo "  -> Kubernetes auth configured for in-cluster access"

# --- Step 5: Import Kubernetes auth roles ---
echo ""
echo "[5/6] Importing Kubernetes auth roles..."
if [ -f "$EXPORT_DIR/k8s-roles-list.json" ]; then
  for role in $(jq -r '.[]' "$EXPORT_DIR/k8s-roles-list.json" 2>/dev/null); do
    role_file="$EXPORT_DIR/k8s-role-${role}.json"
    if [ -f "$role_file" ]; then
      echo "  Importing k8s role: $role"
      bound_sa=$(jq -r '.data.bound_service_account_names // [] | join(",")' "$role_file")
      bound_ns=$(jq -r '.data.bound_service_account_namespaces // [] | join(",")' "$role_file")
      policies=$(jq -r '.data.token_policies // [] | join(",")' "$role_file")
      ttl=$(jq -r '.data.token_ttl // 3600' "$role_file")

      vault write "auth/kubernetes/role/$role" \
        bound_service_account_names="$bound_sa" \
        bound_service_account_namespaces="$bound_ns" \
        policies="$policies" \
        token_ttl="${ttl}s" 2>/dev/null || echo "  WARNING: Failed to import role $role"
    fi
  done
fi
echo "  -> Kubernetes roles imported"

# --- Step 6: Enable userpass auth and import users ---
echo ""
echo "[6/6] Configuring userpass auth..."
vault auth enable userpass 2>/dev/null && echo "  -> Enabled userpass auth" || echo "  -> userpass auth already enabled"

if [ -f "$EXPORT_DIR/userpass-list.json" ]; then
  echo "  NOTE: Userpass users are exported but passwords cannot be migrated."
  echo "  You need to re-create users manually with new passwords:"
  for user in $(jq -r '.[]' "$EXPORT_DIR/userpass-list.json" 2>/dev/null); do
    user_file="$EXPORT_DIR/userpass-${user}.json"
    if [ -f "$user_file" ]; then
      policies=$(jq -r '.data.token_policies // [] | join(",")' "$user_file")
      echo "    vault write auth/userpass/users/$user password=<NEW_PASSWORD> policies=\"$policies\""
    fi
  done
fi

echo ""
echo "============================================"
echo "  Import complete!"
echo "============================================"
echo ""
echo "Next steps:"
echo "  1. Verify secrets: vault kv list secret/"
echo "  2. Verify policies: vault policy list"
echo "  3. Verify k8s auth: vault list auth/kubernetes/role"
echo "  4. Re-create userpass users with new passwords"
echo "  5. Update ExternalSecret resources to point to new Vault"
