# kubeseal

kubeseal encrypts Kubernetes Secrets so they can be safely stored and distributed in GitOps workflows. Official site: https://github.com/bitnami-labs/sealed-secrets

## What it is used for

- Sealing sensitive Kubernetes configuration before committing it
- Supporting GitOps and secret delivery workflows
- Reducing the risk of exposing plaintext secrets in version control
- Working with sealed secret flows in Kubernetes environments

## Files

- install.sh: install kubeseal directly for the kubeseal module
- uninstall.sh: uninstall kubeseal directly for the kubeseal module
- update.sh: update kubeseal using the standalone module updater
- install.ps1: install kubeseal through the Windows root entrypoint
- uninstall.ps1: uninstall kubeseal through the Windows root entrypoint

## Usage

From repo root:

```bash
bash ./.scripts/install.sh kubeseal
bash ./.scripts/uninstall.sh kubeseal
bash kubeseal/update.sh
```

On Windows PowerShell:

```powershell
.\kubeseal\install.ps1
.\kubeseal\uninstall.ps1
```