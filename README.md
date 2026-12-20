# Build and Publish with Codex in OCI Cloud Shell

Follow Lab 1, **Set Up Codex in OCI Cloud Shell**, to install Codex CLI and prepare your API credentials and OCI compartment. Use Lab 2, **Build and Publish with Codex in OCI Cloud Shell**, for the exercise prompts and browser checks.

## Configure Codex for the Lab

Select **Public Network** in OCI Cloud Shell.

Upload `oci-vibe-codex-lab.zip` to your Cloud Shell home directory. Unzip it from there.

```bash
cd ~
unzip oci-vibe-codex-lab.zip
cd ~/oci-vibe-codex
./setup_codex.sh
```

Get your own OpenAI project key using Lab 1, Task 3 or Task 4, or use the key for your chosen provider. Enter the key at the hidden prompt. Enter your provider's base URL and model ID when prompted. For OpenAI, press Enter to use the default base URL and model, then enter your OpenAI API key. For OCI Generative AI, enter your regional base URL (ending in `/openai/v1`), OCI model ID, Generative AI project OCID, and OCI Generative AI API key. For a compatible gateway, enter the URL, model ID, and key supplied by your instructor. The project OCID is required only for the OCI Responses API. For OCI Generative AI, use the region shown in your project OCID in the base URL. For example, `ocid1.generativeaiproject.oc1.eu-frankfurt-1.<unique-id>` requires `https://inference.generativeai.eu-frankfurt-1.oci.oraclecloud.com/openai/v1`. If the regions differ, the script stops before asking for the API key and shows the base URL to use when you rerun `./setup_codex.sh`.

## Build and publish Hello World

```bash
cd ~/oci-vibe-codex/hello
../start_codex.sh
```

Use the Hello World prompt from Lab 2, review the generated page, and enter `$deploy` in Codex to publish it. When Codex asks, provide the compartment OCID from Lab 1. The first publish creates a private bucket and saves its name for the other exercises.

## Publish the game and mobile app

Open [Orbital Defense](space-invaders/README.md) or the [mobile restaurant ordering app](mobile/README.md) and follow its instructions to generate the files. Enter `$deploy` in the exercise's Codex session to publish to the bucket created by Hello World. Approve the supplied publisher if prompted.

For each exercise, open the URL on its own line in Codex’s success message and test the exercise and its assets. Each link grants read access for one hour.

### Terminal fallback

If Codex cannot access the configured OCI CLI or run the publisher, run the matching command from the extracted lab folder in your configured Bash terminal.

```bash
./bucket_publish_private.sh hello
./bucket_publish_private.sh space-invaders
./bucket_publish_private.sh mobile
```

Sign out of the lab configuration when you finish.

```bash
cd ~/oci-vibe-codex
./start_codex.sh logout
```
