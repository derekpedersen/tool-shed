# Go

Go is a fast, statically typed language designed for command-line tooling, cloud services, and backend systems. Official site: https://go.dev/

## What it is used for

- Building CLI tools and developer utilities
- Creating microservices and backend APIs
- Managing infrastructure and automation tooling
- Working with Go-based developer ecosystems and repositories

## Files

- install.sh: install Go directly for the golang module
- uninstall.sh: uninstall Go directly for the golang module
- install.windows.ps1: PowerShell wrapper for Go installation on Windows
- update.sh: update Go using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for Go uninstallation

## Aliases

Accepted alias names: go, golang

## Usage

From repo root:

```bash
bash ./.scripts/install.sh golang
bash ./.scripts/uninstall.sh golang
bash golang/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./golang/install.windows.ps1
pwsh ./golang/uninstall.windows.ps1
```

