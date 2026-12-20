#!/usr/bin/env bash
set -euo pipefail

export CODEX_HOME="$HOME/.codex-oci-lab"
if [[ ! -s "$CODEX_HOME/config.toml" ]]; then
  echo 'Run ./setup_codex.sh from the lab directory first.' >&2
  exit 1
fi
# Set the lab defaults while allowing explicit CLI options to override them.
exec codex -c 'sandbox_mode="workspace-write"' -c 'approval_policy="on-request"' "$@"
