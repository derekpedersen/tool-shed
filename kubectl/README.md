# kubectl

kubectl is the official Kubernetes command-line tool for interacting with clusters, workloads, and configuration. Official site: https://kubernetes.io/docs/reference/kubectl/

## What it is used for

- Managing Kubernetes resources and workloads from the shell
- Debugging deployments, pods, and service state
- Applying manifests and inspecting cluster configuration
- Supporting local and production Kubernetes operations

## Files

- bash.sh: shell helpers for kubectl workflows
- install.sh: install kubectl directly for the kubectl module
- uninstall.sh: uninstall kubectl directly for the kubectl module
- install.windows.ps1: PowerShell wrapper for kubectl installation on Windows
- update.sh: update kubectl using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for kubectl uninstallation

## Aliases

Accepted alias names: kubernetes-cli

## Usage

From repo root:

```bash
bash ./.scripts/install.sh kubectl
bash ./.scripts/uninstall.sh kubectl
bash kubectl/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./kubectl/install.windows.ps1
pwsh ./kubectl/uninstall.windows.ps1
```

