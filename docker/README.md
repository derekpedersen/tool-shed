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
- install.ps1: PowerShell wrapper for Docker installation on Windows
- uninstall.ps1: Windows PowerShell wrapper for Docker uninstallation
- update.ps1: Windows PowerShell wrapper for Docker updates

## Usage

From repo root:

```bash
bash ./.scripts/install.sh docker
bash ./.scripts/uninstall.sh docker
bash ./.scripts/update.sh docker
```

PowerShell (Windows):

```powershell
pwsh ./docker/install.ps1
pwsh ./docker/uninstall.ps1
```

Standalone update:

```bash
bash docker/update.sh
```

## Notes

- On macOS, if `/Applications/Docker.app` already exists, install treats Docker as already installed.
- Homebrew cask remains the preferred manager on macOS when the app is not already present.

