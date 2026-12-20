#!/usr/bin/env bash
# Publish a lab exercise through a one-hour, read-only Object Storage link.
set -euo pipefail

if [[ $# -lt 1 || $# -gt 2 || ( "$1" != hello && "$1" != mobile && "$1" != space-invaders ) ]]; then
  echo "Usage: $0 {hello|mobile|space-invaders} [private-bucket-name]" >&2
  exit 1
fi

exercise=$1
bucket=${2:-}
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
bucket_file="$script_dir/.private-bucket"
region=${OCI_CLI_REGION:-${OCI_REGION:-${OCI_CLI_PROFILE:-}}}
: "${region:?Set OCI_CLI_REGION to your Object Storage region or run this script in Cloud Shell}"

site="$script_dir/$exercise/site"
if [[ "$exercise" == hello ]]; then
  site="$script_dir/hello"
fi

if [[ ! -s "$site/index.html" ]]; then
  echo "Generate the $exercise index.html file before publishing." >&2
  exit 1
fi

if [[ -z "$bucket" && -s "$bucket_file" ]]; then
  bucket=$(<"$bucket_file")
fi

metrics_dir=
temp_bucket_file=
cleanup() {
  if [[ -n "$temp_bucket_file" ]]; then
    rm -f -- "$temp_bucket_file"
  fi
  if [[ -n "$metrics_dir" ]]; then
    rm -rf -- "$metrics_dir"
  fi
}
trap cleanup EXIT

# Cloud Shell's OCI CLI updates this counter before sending a request.
# Codex may mount the system metrics path read-only.
if [[ -n "${OCI_CLI_METRICS_PATH:-}" && ! -w "$OCI_CLI_METRICS_PATH/num_invocations" ]]; then
  metrics_dir=$(mktemp -d)
  export OCI_CLI_METRICS_PATH="$metrics_dir"
fi

deployment="$(date -u +%Y%m%d%H%M%S)-$RANDOM"
if [[ -z "$bucket" ]]; then
  if [[ "$exercise" != hello ]]; then
    echo "Publish Hello World first or pass the name of an existing private bucket." >&2
    exit 1
  fi

  IFS= read -r -p 'OCI compartment OCID: ' compartment
  : "${compartment:?Enter the compartment OCID from Lab 1}"
  bucket="oci-vibe-codex-hello-$deployment"
  oci os bucket create --region "$region" --compartment-id "$compartment" \
    --name "$bucket" --public-access-type NoPublicAccess >/dev/null

  # Save the bucket as soon as creation succeeds so a retry can reuse it.
  temp_bucket_file=$(mktemp "$bucket_file.XXXXXX")
  printf '%s\n' "$bucket" >"$temp_bucket_file"
  mv -f -- "$temp_bucket_file" "$bucket_file"
fi

bucket_access=$(oci os bucket get --region "$region" --bucket-name "$bucket" \
  --query 'data."public-access-type"' --raw-output)
if [[ "$bucket_access" != NoPublicAccess ]]; then
  echo "Choose a private Object Storage bucket." >&2
  exit 1
fi

prefix="$exercise/$deployment/"
object_name="${prefix}index.html"
if ! expires=$(date -u -d '+1 hour' '+%Y-%m-%dT%H:%M:%SZ' 2>/dev/null); then
  expires=$(date -u -v+1H '+%Y-%m-%dT%H:%M:%SZ')
fi

if [[ "$exercise" == hello ]]; then
  oci os object put --region "$region" --bucket-name "$bucket" \
    --name "$object_name" --file "$site/index.html" \
    --content-type 'text/html; charset=utf-8' --content-disposition inline \
    --no-overwrite >/dev/null

  access_uri=$(oci os preauth-request create --region "$region" --bucket-name "$bucket" \
    --name "$exercise-$deployment" --access-type ObjectRead --object-name "$object_name" \
    --time-expires "$expires" --query 'data."access-uri"' --raw-output)
else
  upload_output=$(oci os object bulk-upload --region "$region" --bucket-name "$bucket" \
    --src-dir "$site" --prefix "$prefix" --no-overwrite --no-follow-symlinks \
    --exclude '.*' --exclude '*/.*' --content-type auto --verify-checksum \
    --query 'length("upload-failures")' --raw-output)
  upload_failures=${upload_output##*$'\n'}
  if [[ "$upload_failures" != 0 ]]; then
    echo "Could not verify the upload for $exercise. The access link was not created." >&2
    exit 1
  fi

  access_uri=$(oci os preauth-request create --region "$region" --bucket-name "$bucket" \
    --name "$exercise-$deployment" --access-type AnyObjectRead --object-name "$prefix" \
    --bucket-listing-action Deny --time-expires "$expires" \
    --query 'data."access-uri"' --raw-output)
  if [[ "$access_uri" != /p/*/o/ ]]; then
    echo "OCI did not return the expected access URI for $exercise." >&2
    exit 1
  fi
  access_uri+="$object_name"
fi

if [[ "$access_uri" != /p/*/o/"$object_name" ]]; then
  echo "OCI did not return the expected address for $object_name." >&2
  exit 1
fi

printf 'Private bucket: %s\nLink expires at %s\n' "$bucket" "$expires" >&2
printf 'https://objectstorage.%s.oraclecloud.com%s\n' "$region" "$access_uri"
