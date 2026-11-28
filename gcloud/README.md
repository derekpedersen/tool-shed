# Google Cloud SDK

The Google Cloud SDK provides the `gcloud` command-line interface for authenticating to Google Cloud, managing projects, and deploying cloud resources. Official site: https://cloud.google.com/sdk

## What it is used for

- Authenticating to Google Cloud projects
- Managing compute, storage, networking, and container resources
- Deploying applications and infrastructure to GCP
- Working with GKE, Cloud Run, and other Google Cloud services

## Files

- bash.sh: shell helpers for Google Cloud workflows
- install.sh: install Google Cloud SDK directly for the gcloud module
- uninstall.sh: uninstall Google Cloud SDK directly for the gcloud module
- install.windows.ps1: PowerShell wrapper for Google Cloud SDK installation on Windows
- update.sh: update Google Cloud CLI using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for Google Cloud CLI uninstallation

## Aliases

Accepted alias names: google-cloud

## Usage

From repo root:

```bash
bash ./.scripts/install.sh gcloud
bash ./.scripts/uninstall.sh gcloud
bash ./.scripts/update.sh gcloud
```

Standalone update:

```bash
bash gcloud/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./gcloud/install.windows.ps1
pwsh ./gcloud/uninstall.windows.ps1
```

