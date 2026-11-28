# Azure CLI

The Azure CLI provides shell access to Microsoft Azure services for provisioning, automation, and resource management. Official site: https://learn.microsoft.com/cli/azure/

## What it is used for

- Managing Azure subscriptions, resource groups, and services
- Provisioning infrastructure and app resources from the terminal
- Automating Azure deployments in local and CI workflows
- Working with AKS, App Service, storage, and other Azure platforms

## Files

- bash.sh: shell helpers for Azure workflows
- install.sh: install Azure CLI directly for the Azure module
- uninstall.sh: uninstall Azure CLI directly for the Azure module
- install.windows.ps1: PowerShell wrapper for Azure CLI installation on Windows
- update.sh: update Azure CLI using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for Azure CLI uninstallation

## Aliases

Accepted alias names: azure, azure-cli

## Usage

From repo root:

```bash
bash ./.scripts/install.sh az
bash ./.scripts/uninstall.sh az
bash ./.scripts/update.sh az
```

Standalone update:

```bash
bash az/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./az/install.windows.ps1
pwsh ./az/uninstall.windows.ps1
```

