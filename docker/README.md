# Docker

Docker packages applications and dependencies into portable containers so they run consistently across local machines, CI, and production. Official site: https://www.docker.com/

## What it is used for

- Running local services and developer stacks in containers
- Packaging app dependencies for reliable builds and testing
- Supporting microservice and multi-container development workflows
- Creating repeatable CI/CD environments

## Files

- bash.sh: shell helpers for Docker workflows
- install.sh: install Docker directly for the Docker module
- uninstall.sh: uninstall Docker directly for the Docker module
- update.sh: update Docker tools using the standalone module updater
- install.windows.ps1: PowerShell wrapper for Docker installation on Windows
- uninstall.windows.ps1: Windows PowerShell wrapper for Docker uninstallation

## Usage

From repo root:

```bash
bash ./.scripts/install.sh docker
bash ./.scripts/uninstall.sh docker
bash ./.scripts/update.sh docker
```

PowerShell (Windows):

```powershell
pwsh ./docker/install.windows.ps1
pwsh ./docker/uninstall.windows.ps1
```

Standalone update:

```bash
bash docker/update.sh
```

