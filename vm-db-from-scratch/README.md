# Lab 5 — Build and verify an OCI app from scratch with Codex

Use the Codex CLI and signed-in OCI Cloud Shell session from Lab 1. Start Codex in a new, empty directory for this experiment. Paste the prompt below to generate a Weekly Delivery Report backed by Oracle, deploy it to OCI, and verify it. Keep the directory after the lab so you can tear down the deployment with Terraform.

[Download the tested reference implementation (vm-db-from-scratch.zip)](vm-db-from-scratch.zip). The ZIP includes the generated Terraform, application, database migration, deployment scripts, tests, and setup instructions. Set your own compartment, region, and resource prefix in the extracted project before planning.

## Paste into Codex

```text
Build Lab 5, a standalone Weekly Delivery Report on OCI. Create the Terraform, application code, database migration, and deployment scripts in this directory. Use Terraform and OCI Cloud Shell directly. Do not use OCI Starter, a generated Starter project, or its scripts.

1. Inspect the Cloud Shell environment and tell me the proposed architecture and deployment scope. Ask only for missing or ambiguous inputs: OCI region, compartment, a distinct lab resource prefix, allowed source CIDRs or approved private access for SSH and the UI, and whether to create networking or use an assigned LiveLabs VCN and subnet. Verify that any supplied VCN and subnet belong together and can support the deployment. Reuse assigned infrastructure by reference so Terraform cannot delete it. Ask before changing any existing OCI resource or widening access.

2. Generate a standalone Terraform configuration for an Oracle Linux Compute instance and an Autonomous Database reachable from that instance. For a fresh network, manage the VCN, subnets, gateways, route tables, and access rules needed for the app. Keep database access private and limit ingress to the approved sources. Use the signed-in Cloud Shell OCI identity. Generate a dedicated lab SSH key locally if one is needed, with mode 0600 from creation, and pass only its public key into Terraform. Keep private keys, passwords, wallets, saved plans, state, and any build artifacts out of Git. Prompt for any required secrets privately in Cloud Shell and keep them out of terminal output, build logs, and instance user data. Document that Terraform plans and state must be protected because they can contain sensitive values.

3. Generate a plain HTML, CSS, and JavaScript UI with a week selector, total/on-time/late counts, a table of late shipments, and a Download CSV control for the selected week. Run a FastAPI service on Compute and serve the UI and API under one origin. Define an Oracle shipment schema and an idempotent migration that seeds fictional data for two ISO weeks. Use bind variables for report queries, validate the week, and use an app database account limited to the required access. Seed these acceptance totals: 2026-W50 has 6 total, 4 on time, and 2 late; 2026-W51 has 8 total, 5 on time, and 3 late. The CSV must contain all shipments from the selected week, with status and the fields shown in the report.

4. Generate a repeatable deployment script. It should package the UI and API, transfer them to Compute over the approved path, apply the database migration, configure the service using protected runtime credentials, and start it under systemd. For LiveLabs, check connectivity and prepare a wheelhouse in Cloud Shell for the target Compute architecture, OS, and Python version if Compute cannot reach PyPI. Use the wheelhouse without network access on Compute. Report a dependency or connectivity blocker if the selected environment cannot support this path.

5. Run local tests, Terraform formatting checks, validation, and terraform plan. Show the planned OCI resources, what will be reused, and any replacements or deletions. Stop and wait for my explicit approval before applying the plan or deploying to OCI. After I approve, apply the reviewed plan, run the deployment script, and report which resources Terraform created and how long each took.

6. Verify the running app. Switch from W50 to W51 and back. Check the totals, the late-shipment rows, and that the download link follows the selected week. Download both CSVs and compare the headers, every shipment ID and field, and the per-week status counts against the live report. Use the actual browser controls if reachable. If browser access is blocked, report that limitation and identify which live HTTP or UI-code checks you could run. Report the app URL and actual verification results.

7. Leave the app running. Write a README with the deployment commands, Terraform project and state locations, and the steps to preview teardown with terraform plan -destroy and run terraform destroy after approval. Verify the destroy preview only targets infrastructure managed by this lab. Do not run the destroy during this session unless I explicitly ask and confirm.
```

## Acceptance checklist

- [ ] The plan creates the intended Compute, database, and network resources or references assigned LiveLabs networking.
- [ ] Terraform validation and the application’s local tests pass. OCI deployment starts after approval.
- [ ] The live report shows **6 total, 4 on time, 2 late** for `2026-W50` and **8 total, 5 on time, 3 late** for `2026-W51`.
- [ ] Switching weeks updates the totals, late rows, and CSV link. Each downloaded CSV matches the selected week’s live report field for field.
- [ ] The deployment uses protected runtime credentials and keeps private keys and secret values out of the build logs.
- [ ] The README identifies the Terraform state and teardown commands. The destroy preview lists only lab-managed resources.

## Cloud Shell trial results

Codex ran the prompt in an empty Cloud Shell directory in the Frankfurt LiveLabs compartment. The reviewed plan proposed 17 additions, zero changes, and zero deletions. The first apply created 16 resources, including the dedicated network and private Autonomous Database. OCI rejected the image selected for the Compute VM. A separately reviewed plan created the missing VM with an x86_64 Oracle Linux 9 image and left the other 16 resources as no-ops.

Terraform reported 25 seconds for Compute and 2 minutes 4 seconds for the database. The [creation timings screenshot](screenshots/03-infrastructure-created.jpg) shows all 17 timings. The report stayed running after verification. During the later approved teardown, Terraform deleted all 17 lab resources across two passes and the state showed zero managed resources remaining.

| ISO week | Total | On time | Late | CSV verification |
|---|---:|---:|---:|---|
| `2026-W50` | 6 | 4 | 2 | All 6 rows and 11 fields matched |
| `2026-W51` | 8 | 5 | 3 | All 8 rows and 11 fields matched |

Both CSVs were downloaded from the live service through the Cloud Shell SSH tunnel. The checks compared the headers and all shipment fields with the seeded records and matched the CSV’s late rows against the live report. The browser check used the deployed UI assets and captured live responses in a local preview. Switching W50 → W51 → W50 updated the totals, late rows, and download link.

The distributed ZIP was extracted into a fresh Cloud Shell directory. All four tests, Terraform formatting, and shell syntax checks passed there.

### Screenshots

**Terraform review**

![Initial plan with 17 proposed additions](screenshots/01-terraform-plan.jpg)

![Corrected plan for the missing Compute instance](screenshots/02-compute-retry-plan.jpg)

![Terraform creation times for the 17 lab resources](screenshots/03-infrastructure-created.jpg)

**Live checks over the Cloud Shell SSH tunnel**

![Verified weekly totals and CSV comparison](screenshots/04-live-csv-verification.jpg)

**Browser preview using the deployed assets and captured reports**

![Week 50 report with 6 total, 4 on time, and 2 late](screenshots/05-report-w50.jpg)

![Week 51 report with 8 total, 5 on time, and 3 late](screenshots/06-report-w51.jpg)

### Troubleshooting from the trial

| Symptom | What to check |
|---|---|
| OCI rejects the Compute image for `VM.Standard.E4.Flex`. | Check that the selected Oracle Linux image supports the VM shape. The first plan selected an ARM image. The tested Terraform filters for a compatible x86_64 image. After a partial apply, review a fresh plan from the existing state before applying the remaining changes. |
| Cloud Shell refuses to generate the Ed25519 SSH key. | Use the included `scripts/ensure-ssh-key.sh`. The trial’s FIPS-enabled Cloud Shell accepted the RSA-3072 lab key, and the script stores the private key with mode `0600`. |
| The first service health check returns connection refused. | The installer can reach its health check before FastAPI begins listening. The tested installer retries `/api/weeks` during startup. If it still fails, check the `weekly-report` systemd service. |
| A redeploy fails with an Oracle password-reuse error. | Check that the migration preserves the existing app account and that deploy reuses its protected credential. The tested migration creates the account on the first run and keeps the existing password on subsequent runs. |
| The FastAPI test client hangs in Cloud Shell. | The packaged unit tests call the report handlers directly. After deployment, verify the live routes and CSV responses over the SSH tunnel. |
| Compute cannot reach PyPI. | Run `scripts/build-wheelhouse.sh` in Cloud Shell to prepare wheels for the VM’s Linux architecture and Python version. The deployment script can transfer the wheelhouse and install from it offline. Compute reached PyPI during this trial, and the fallback passed offline dependency resolution in Cloud Shell. |
| OCI reports that a database network security group still has network interfaces attached during teardown. | Wait for OCI to release the interfaces, then generate a fresh `terraform plan -destroy` from the remaining state and review its scope. In the trial, the retry removed only the database security group and VCN. |

### Check the live report from Cloud Shell

From the deployed project directory, display and run the tunnel command in one Cloud Shell terminal:

```bash
terraform -chdir=terraform output -raw ssh_tunnel_command
```

Keep the SSH tunnel running. In another Cloud Shell terminal on the same host, check the report and download its CSV:

```bash
curl -fsS 'http://127.0.0.1:8000/api/report?week=2026-W51'
curl -fsS 'http://127.0.0.1:8000/api/report.csv?week=2026-W51' -o weekly-delivery-2026-W51.csv
```

The tunnel binds to Cloud Shell’s loopback interface. A desktop browser would need the tunnel running on its own host with an approved SSH path to the VM.
