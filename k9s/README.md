# k9s

k9s is a terminal-based Kubernetes dashboard for navigating clusters, pods, and workloads quickly. Official site: https://k9scli.io/

## What it is used for

- Inspecting Kubernetes resources from the terminal
- Debugging pods, services, deployments, and namespaces
- Monitoring cluster state and workloads during development
- Supporting day-to-day Kubernetes troubleshooting and operations

## Files

- install.sh: install k9s directly for the k9s module
- uninstall.sh: uninstall k9s directly for the k9s module
- update.sh: update k9s using the standalone module updater
- install.ps1: install k9s through the Windows root entrypoint
- uninstall.ps1: uninstall k9s through the Windows root entrypoint

## Usage

From repo root:

```bash
bash ./.scripts/install.sh k9s
bash ./.scripts/uninstall.sh k9s
bash k9s/update.sh
```

On Windows PowerShell:

```powershell
.\k9s\install.ps1
.\k9s\uninstall.ps1
```