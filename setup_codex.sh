#!/usr/bin/env bash
# Configure Codex for the lab without changing the learner's normal Codex settings.
set -euo pipefail

IFS= read -r -p 'API base URL [https://api.openai.com/v1]: ' base_url
base_url=${base_url:-https://api.openai.com/v1}
base_url=${base_url%/}
if [[ ! "$base_url" =~ ^https://[a-zA-Z0-9.-]+(:[0-9]+)?(/[a-zA-Z0-9._~/%+-]*)?$ ]]; then
  echo 'Enter an HTTPS base URL without an API key or query string.' >&2
  exit 1
fi

oci_host='^(https://inference\.generativeai\.([a-z0-9-]+)\.oci\.oraclecloud\.com)(/|$)'
IFS= read -r -p 'Model ID [Enter for the OpenAI default]: ' model
if [[ -n "$model" && ! "$model" =~ ^[a-zA-Z0-9._:/-]+$ ]]; then
  echo 'Enter the model ID as provided, without spaces or quotes.' >&2
  exit 1
fi

project=''
if [[ "$base_url" =~ $oci_host ]]; then
  if [[ "$base_url" != "${BASH_REMATCH[1]}/openai/v1" ]]; then
    echo 'Use the OCI base URL ending in /openai/v1 without /responses.' >&2
    exit 1
  fi
  endpoint_region=${BASH_REMATCH[2]}
  : "${model:?Enter the OCI Generative AI model ID supplied for the lab}"
  IFS= read -r -p 'OCI Generative AI project OCID: ' project
  project_ocid_pattern='^ocid1\.generativeaiproject\.[a-z0-9]+\.([a-z0-9-]+)\.[a-zA-Z0-9._-]*[a-zA-Z0-9]$'
  if [[ ! "$project" =~ $project_ocid_pattern ]]; then
    echo 'Enter a Generative AI project OCID that includes its region, such as ocid1.generativeaiproject.oc1.eu-frankfurt-1.<unique-id>.' >&2
    exit 1
  fi
  project_region=${BASH_REMATCH[1]}
  # Older OCI region keys can appear in OCIDs for Ashburn and Phoenix.
  case "$project_region" in
    iad) project_region=us-ashburn-1 ;;
    phx) project_region=us-phoenix-1 ;;
  esac
  if [[ "$endpoint_region" != "$project_region" ]]; then
    printf 'OCI region mismatch. The API base URL uses %s, but the project OCID uses %s.\n' \
      "$endpoint_region" "$project_region" >&2
    printf 'Rerun ./setup_codex.sh with https://inference.generativeai.%s.oci.oraclecloud.com/openai/v1\n' \
      "$project_region" >&2
    exit 1
  fi
fi

IFS= read -r -s -p 'API key: ' api_key
printf '\n'
: "${api_key:?Enter the API key for the endpoint you selected}"

if ! command -v codex >/dev/null 2>&1; then
  if [[ ! -x "$HOME/.local/bin/codex" ]]; then
    curl -fsSL https://chatgpt.com/codex/install.sh | CODEX_NON_INTERACTIVE=1 sh
  fi
  export PATH="$HOME/.local/bin:$PATH"
  codex --version
fi

umask 077
export CODEX_HOME="$HOME/.codex-oci-lab"
mkdir -p "$CODEX_HOME"
settings=$(mktemp "$CODEX_HOME/config.toml.XXXXXX")
trap 'rm -f -- "$settings"' EXIT
{
  printf 'cli_auth_credentials_store = "file"\n'
  if [[ -n "$model" ]]; then
    printf 'model = "%s"\n' "$model"
  fi
  if [[ -n "$project" ]]; then
    printf 'model_provider = "oci_lab"\nweb_search = "disabled"\n'
    printf '\n[model_providers.oci_lab]\n'
    printf 'name = "OCI Generative AI"\nbase_url = "%s"\n' "$base_url"
    printf 'wire_api = "responses"\nsupports_websockets = false\nrequires_openai_auth = true\n'
    printf 'http_headers = { "OpenAI-Project" = "%s" }\n' "$project"
  else
    printf 'openai_base_url = "%s"\n' "$base_url"
  fi
} >"$settings"

printf '%s\n' "$api_key" | codex -c 'cli_auth_credentials_store="file"' login --with-api-key
mv -f -- "$settings" "$CODEX_HOME/config.toml"
codex login status
