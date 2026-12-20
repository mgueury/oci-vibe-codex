---
name: deploy
description: Publish the current Hello World, Orbital Defense, or mobile app exercise to private OCI Object Storage and create a time-limited, read-only link.
---

# Deploy the Current Exercise

1. Run from the current exercise directory (`hello`, `space-invaders`, or `mobile`). Use `bucket_publish_private.sh` from the parent lab directory. It uses the configured Object Storage region and reuses the bucket recorded in the lab's `.private-bucket` file.
2. For the first Hello World publish, if there is no saved bucket or explicitly supplied bucket, ask for the compartment OCID from Lab 1. Set `compartment_ocid` to that value as a quoted shell variable in the same command that runs the publisher. Later publishes use the saved bucket. If the learner specifies a different private bucket, append its quoted name as the second argument to the publisher.
3. Request approval for the publisher with OCI network access before running it. In Codex CLI, use `sandbox_permissions: "require_escalated"` for the publisher command below when the tool supports it. Ask only to run this command for the current exercise. The sandbox can block OCI network access with `[Errno 1] Operation not permitted`. If a sandboxed attempt hits that error before reaching OCI, request approval to retry the same command with network access. If approval is denied or unavailable, stop and point the learner to the lab’s Known issues section. Pass the compartment OCID on standard input and print the publisher’s URL only after it succeeds.

   ```bash
   set -euo pipefail
   lab_root=$(cd .. && pwd)
   exercise=$(basename "$PWD")
   link=$(printf '%s\n' "${compartment_ocid:-}" |
     "$lab_root/bucket_publish_private.sh" "$exercise")
   printf '%s\n' "$link"
   ```

4. On success, show the bare URL on its own line in the final Codex response so the Cloud Shell terminal can detect it. Copy it exactly as printed. Do not wrap it in Markdown link syntax, brackets, angle brackets, or backticks, and do not put punctuation after it. Report the expiry on a separate line if the publisher provides it. On failure, report the publisher's error.
