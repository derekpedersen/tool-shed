# Helm

Helm is the package manager for Kubernetes that helps define, install, and upgrade applications using reusable charts. Official site: https://helm.sh/

## What it is used for

- Packaging and deploying Kubernetes applications with charts
- Managing release lifecycle and configuration across environments
- Reusing standardized deployment templates in local and cluster workflows
- Supporting local Kubernetes app installation and operations

## Files

- bash.sh: shell helpers for Helm workflows and version helpers
- install.sh: install Helm directly for the Helm module
- uninstall.sh: uninstall Helm directly for the Helm module
- update.sh: update Helm using the standalone module updater
- install.windows.ps1: PowerShell wrapper for Helm installation on Windows
- uninstall.windows.ps1: Windows PowerShell wrapper for Helm uninstallation
- set-version.sh: set and display the local Helm chart version

## Usage

From repo root:

```bash
bash ./.scripts/install.sh helm
bash ./.scripts/uninstall.sh helm
bash helm/update.sh
```

Then use the installed helpers from your shell:

```bash
helm-set-version
helm-show-version
```

PowerShell (Windows):

```powershell
pwsh ./helm/install.windows.ps1
pwsh ./helm/uninstall.windows.ps1
```

