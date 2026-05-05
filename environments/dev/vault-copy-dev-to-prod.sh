#!/bin/bash
set -euo pipefail

# ============================================================================
# Vault Copy Script: dev → prod paths
# Copies all secrets with /dev in the path to equivalent /prod paths
# Source & Destination: https://vault-prod.workspace.icsdev.net
# ============================================================================

VAULT_ADDR="${VAULT_ADDR:-https://vault-prod.workspace.icsdev.net}"
export VAULT_ADDR

if [ -z "${VAULT_TOKEN:-}" ]; then
  echo "ERROR: VAULT_TOKEN is not set. Export it before running this script."
  echo "  export VAULT_TOKEN=<your-token>"
  exit 1
fi

echo "============================================"
echo "  Vault Dev → Prod Secret Copy"
echo "  Vault: $VAULT_ADDR"
echo "============================================"
echo ""

COPY_COUNT=0
SKIP_COUNT=0
ERROR_COUNT=0

# Recursive function to find all leaf secrets under a given path
copy_secrets_recursive() {
  local prefix="$1"

  local keys
  keys=$(vault kv list -format=json "$prefix" 2>/dev/null | jq -r '.[]' || true)

  if [ -z "$keys" ]; then
    return
  fi

  for key in $keys; do
    local full_path="${prefix%/}/$key"
    if [[ "$key" == */ ]]; then
      # Recurse into subfolder
      copy_secrets_recursive "$full_path"
    else
      # Leaf node - check if path contains /dev
      if [[ "$full_path" == *"/dev"* ]] || [[ "$full_path" == *"/dev/"* ]]; then
        local prod_path
        prod_path=$(echo "$full_path" | sed 's|/dev/|/prod/|g; s|/dev$|/prod|g')

        echo "  Copying: $full_path"
        echo "       →  $prod_path"

        # Check if prod path already exists
        if vault kv get "$prod_path" > /dev/null 2>&1; then
          echo "  [SKIP] $prod_path already exists"
          SKIP_COUNT=$((SKIP_COUNT + 1))
        else
          # Get the secret data and put it to the prod path
          local data
          data=$(vault kv get -format=json "$full_path" | jq -c '.data.data')

          if [ "$data" != "null" ] && [ -n "$data" ]; then
            echo "$data" | vault kv put "$prod_path" -
            echo "  [OK] Copied successfully"
            COPY_COUNT=$((COPY_COUNT + 1))
          else
            echo "  [WARNING] No data found at $full_path, skipping"
            ERROR_COUNT=$((ERROR_COUNT + 1))
          fi
        fi
        echo ""
      fi
    fi
  done
}

echo "[1/1] Listing and copying dev → prod secrets..."
echo ""

# Start recursive copy from the secret/ mount
copy_secrets_recursive "secret/"

echo "============================================"
echo "  Copy complete!"
echo "  Copied:  $COPY_COUNT secrets"
echo "  Skipped: $SKIP_COUNT secrets (already exist)"
echo "  Errors:  $ERROR_COUNT secrets"
echo "============================================"
