# kind

kind creates local Kubernetes clusters for development and testing using containers on your workstation. Official site: https://kind.sigs.k8s.io/

## What it is used for

- Running local Kubernetes clusters for dev and testing
- Supporting app validation in an isolated cluster environment
- Working with Kubernetes manifests and local service testing
- Creating lightweight, container-based cluster workflows

## Files

- install.sh: install kind directly for the kind module
- uninstall.sh: uninstall kind directly for the kind module
- update.sh: update kind using the standalone module updater
- install.ps1: install kind through the Windows root entrypoint
- uninstall.ps1: uninstall kind through the Windows root entrypoint

## Usage

From repo root:

```bash
bash ./.scripts/install.sh kind
bash ./.scripts/uninstall.sh kind
bash kind/update.sh
```

On Windows PowerShell:

```powershell
.\kind\install.ps1
.\kind\uninstall.ps1
```