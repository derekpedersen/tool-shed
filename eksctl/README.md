# eksctl

eksctl is the official CLI for creating and managing Amazon EKS clusters from the shell. Official site: https://eksctl.io/

## What it is used for

- Creating and managing EKS clusters locally and in CI
- Automating Kubernetes node group and cluster configuration
- Provisioning AWS-based Kubernetes workloads with repeatable automation
- Supporting local cluster bootstrap and testing flows

## Files

- install.sh: install eksctl directly for the eksctl module
- uninstall.sh: uninstall eksctl directly for the eksctl module
- install.windows.ps1: PowerShell wrapper for eksctl installation on Windows
- update.sh: update eksctl using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for eksctl uninstallation

## Usage

From repo root:

```bash
bash ./.scripts/install.sh eksctl
bash ./.scripts/uninstall.sh eksctl
bash ./.scripts/update.sh eksctl
```

PowerShell (Windows):

```powershell
pwsh ./eksctl/install.windows.ps1
pwsh ./eksctl/uninstall.windows.ps1
```

Standalone update:

```bash
bash eksctl/update.sh
```

