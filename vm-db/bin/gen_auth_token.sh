#!/usr/bin/env bash
if [ "$PROJECT_DIR" = "" ]; then
  echo "ERROR: PROJECT_DIR undefined. Please use starter.sh." >&2
  exit 1
fi

. "$BIN_DIR/shared_bash_function.sh"

generate_auth_token() {
  local secrets_file="$PROJECT_DIR/secrets.tfvars" token
  if [[ -n "${TF_VAR_auth_token:-}" && "$TF_VAR_auth_token" != __TO_FILL__ ]] ||
    { [ -f "$secrets_file" ] && grep -Eq '^[[:space:]]*auth_token[[:space:]]*=[[:space:]]*"[^"]' "$secrets_file"; }; then
    echo "OCI auth token is already configured."
    return 0
  fi
  if ! grep -Eq '^[[:space:]]*auth_token[[:space:]]*=[[:space:]]*"__TO_FILL__"' "$PROJECT_DIR/terraform.tfvars"; then
    echo 'File terraform.tfvars does not contain: auth_token="__TO_FILL__"'
    return 0
  fi

  get_user_details
  TF_VAR_home_region_key=$(oci iam tenancy get --tenancy-id "$TF_VAR_tenancy_ocid" | jq -er '.data["home-region-key"]') || return 1
  TF_VAR_home_region=$(oci iam region list --all |
    jq -er --arg key "$TF_VAR_home_region_key" '.data[] | select(.key == $key) | .name') || return 1
  export TF_VAR_home_region_key TF_VAR_home_region

  echo "Generating a new OCI auth token (home region $TF_VAR_home_region)"
  token=$(
    set -o pipefail
    oci iam auth-token create --description OCI_STARTER_TOKEN \
      --user-id "$TF_VAR_current_user_ocid" --region "$TF_VAR_home_region" 2>/dev/null |
      jq -er '.data.token | strings | select(length > 0)' 2>/dev/null
  ) || {
    echo "ERROR: Could not generate an OCI auth token. Generate one in the OCI Console and save it in secrets.tfvars." >&2
    return 1
  }
  store_terraform_secret auth_token "$token"
}

generate_auth_token
