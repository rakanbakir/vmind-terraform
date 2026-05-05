#!/bin/bash
set -euo pipefail

# ============================================================================
# Vault Migration Script
# Source: https://vault-dev.dev.magicai-testing-domain.work (AWS KMS, Raft HA)
# Destination: https://vault-dev.workspace.icsdev.net (Shamir, File standalone)
# ============================================================================

SOURCE_VAULT="https://vault-dev.workspace.icsdev.net"
DEST_VAULT="https://vault-prod.workspace.icsdev.net"

EXPORT_DIR="./vault-export"
mkdir -p "$EXPORT_DIR/secrets" "$EXPORT_DIR/policies"

echo "============================================"
echo "  Vault Migration: Export Phase"
echo "============================================"

# --- Step 1: Export all policies ---
echo ""
echo "[1/4] Exporting policies..."
export VAULT_ADDR="$SOURCE_VAULT"


# --- Step 1: Export all policies (dynamic) ---
ALL_POLICIES=$(vault policy list 2>/dev/null | tr -d '\r')
POLICY_COUNT=0
for policy in $ALL_POLICIES; do
  echo "  Exporting policy: $policy"
  vault policy read "$policy" > "$EXPORT_DIR/policies/${policy}.hcl" 2>/dev/null || echo "  WARNING: Policy not found, skipping: $policy"
  POLICY_COUNT=$((POLICY_COUNT+1))
done
echo "  -> Exported $POLICY_COUNT policies"

# --- Step 2: Export all KV secrets ---
echo ""
echo "[2/4] Exporting secrets..."

# Recursively export all KV secrets (including nested folders)
SECRET_COUNT=0
SECRET_MOUNTS=$(vault secrets list -format=json | jq -r 'to_entries[] | select(.value.type=="kv") | .key')

list_all_secrets() {
  local mount="$1"
  local prefix="$2"
  local keys
  keys=$(vault kv list -format=json "$mount$prefix" 2>/dev/null | jq -r '.[]' || true)
  for key in $keys; do
    if [[ "$key" == */ ]]; then
      # Recurse into subfolder
      list_all_secrets "$mount" "$prefix$key"
    else
      spath="${mount}${prefix}${key}"
      safe_name=$(echo "$spath" | sed 's|/|__|g')
      echo "  Exporting: $spath"
      vault kv get -format=json "$spath" > "$EXPORT_DIR/secrets/${safe_name}.json" 2>/dev/null || echo "  WARNING: Could not export $spath"
      SECRET_COUNT=$((SECRET_COUNT+1))
    fi
  done
}

for mount in $SECRET_MOUNTS; do
  echo "  Recursively listing secrets under mount: $mount"
  list_all_secrets "$mount" ""
done
echo "  -> Exported $SECRET_COUNT secrets (recursive)"

# --- Step 3: Export Kubernetes auth config ---
  # --- Step 2: Export all KV secrets (dynamic) ---
echo ""
echo "[3/4] Exporting Kubernetes auth configuration..."
vault read -format=json auth/kubernetes/config > "$EXPORT_DIR/k8s-auth-config.json" 2>/dev/null || echo "  WARNING: Could not read k8s auth config"

  # Dynamic export of all KV secrets
if [ -f "$EXPORT_DIR/userpass-list.json" ]; then
  USER_LIST=$(jq -r '.[]' "$EXPORT_DIR/userpass-list.json" 2>/dev/null || echo "")
  if [ -n "$USER_LIST" ]; then
    for user in $USER_LIST; do
      echo "  Exporting userpass user: $user"
      vault read -format=json "auth/userpass/users/$user" > "$EXPORT_DIR/userpass-${user}.json" 2>/dev/null || true
    done
  else
    echo "  No userpass users to export."
  fi
fi

echo ""
echo "============================================"
echo "  Export complete! Files saved to: $EXPORT_DIR"
echo "============================================"
echo ""
echo "Review the exported data, then run: bash vault-import.sh"
