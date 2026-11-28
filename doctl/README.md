# doctl

doctl is the DigitalOcean CLI for creating, inspecting, and managing cloud resources from the terminal. Official site: https://docs.digitalocean.com/reference/doctl/

## What it is used for

- Managing DigitalOcean droplets, databases, and projects
- Automating infrastructure tasks in shell scripts and CI
- Managing Kubernetes clusters and app resources on DO
- Working with cloud resources in local developer workflows

## Files

- bash.sh: shell helpers for doctl workflows
- install.sh: install doctl directly for the doctl module
- uninstall.sh: uninstall doctl directly for the doctl module
- install.windows.ps1: PowerShell wrapper for doctl installation on Windows
- update.sh: update doctl using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for doctl uninstallation

## Aliases

Accepted alias names: digitalocean, doks

## Usage

From repo root:

```bash
bash ./.scripts/install.sh doctl
bash ./.scripts/uninstall.sh doctl
bash ./.scripts/update.sh doctl
bash doctl/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./doctl/install.windows.ps1
pwsh ./doctl/uninstall.windows.ps1
```

