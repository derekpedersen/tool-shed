# yq

yq is a command-line tool for processing YAML data, making it easier to query, transform, and inspect configuration files. Official site: https://mikefarah.gitbook.io/yq/

## What it is used for

- Querying and transforming YAML files from the shell
- Inspecting Kubernetes and config manifests
- Supporting automation and config review tasks
- Making YAML easier to use in local tooling and scripts

## Files

- update.sh: update yq using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for yq uninstallation

## Usage

From repo root:

```bash
bash ./.scripts/install.sh yq
bash ./.scripts/uninstall.sh yq
bash yq/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./yq/install.windows.ps1
pwsh ./yq/uninstall.windows.ps1
```

